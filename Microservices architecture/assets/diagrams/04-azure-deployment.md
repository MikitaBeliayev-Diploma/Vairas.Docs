# Azure Deployment

Implemented Azure placement of the frontend, gateway, services, storage, messaging, secrets, model and monitoring, as recorded in `Infrastructure/DEPLOYMENT.md` (repository [Vairas.Infrastructure](https://github.com/MikitaBeliayev-Diploma/Vairas.Infrastructure)).

> **Status:** Implemented and deployed. The public address `https://vairas-diploma.austriaeast.cloudapp.azure.com` was verified on 2026-12-04; the VM is deallocated between demonstrations. This diagram replaces the earlier proposal (Azure Container Apps, Foundry Agent Service, Static Web Apps, Azure Container Registry, Communication Services Email), which was not built.

## Diagram

```mermaid
flowchart TB
    B["Browser"]
    subgraph GH["GitHub"]
        CI["GitHub Actions<br/>build, tests, coverage gate"]
        GHCR["GitHub Container Registry<br/>service and frontend images"]
    end
    subgraph AZURE["Azure - resource group rg-vairas"]
        subgraph VM["VM vm-vairas - Ubuntu 24.04, Docker Compose, Austria East"]
            CADDY["Caddy<br/>Let's Encrypt TLS, ports 443 and 80"]
            FE["Frontend<br/>Angular on nginx"]
            GW["YARP Gateway"]
            SVC["Ten service containers<br/>Authentication, User Management, School Management,<br/>Scheduling, Vehicle Management, Learning Tracking,<br/>Notifications, Document Management, Chat Backend, MCP Server"]
            AV["ClamAV<br/>Document scanning"]
            OTEL["OpenTelemetry Collector"]
        end
        DB[("Azure Database for PostgreSQL Flexible Server 17<br/>psql-vairas-pl, Poland Central<br/>Nine databases, roles per service")]
        BUS{{"Azure Service Bus Standard<br/>5 topics, 8 filtered subscriptions"}}
        BLOB[("Azure Blob Storage<br/>Private, VNet rule, no keys")]
        KV["Azure Key Vault<br/>All secrets of the deployment"]
        OAI["Azure OpenAI, Poland Central<br/>gpt-4.1-mini, keys disabled"]
        AI["Application Insights + Log Analytics"]
    end
    MAIL["Gmail SMTP<br/>System mailbox"]
    B -->|HTTPS 443| CADDY
    CADDY -->|Web application| FE
    CADDY -->|/api| GW
    GW -->|HTTPS on localhost| SVC
    CI -->|Push images| GHCR
    GHCR -.->|Images pulled at deployment| VM
    SVC -->|TLS, own database only| DB
    SVC -.->|AMQP, integration events| BUS
    SVC -->|Document Management, managed identity| BLOB
    SVC -->|Chat Backend, managed identity| OAI
    SVC -->|Document Management| AV
    SVC -->|Authentication, registration and reset codes| MAIL
    VM -.->|Secrets read at deployment, managed identity| KV
    GW & SVC -.->|OTLP| OTEL
    OTEL -.->|Traces, metrics, logs| AI
```

## Notes

- One Ubuntu 24.04 VM (`vm-vairas`, Austria East) runs Docker Compose with Caddy, the Frontend, the Gateway, the ten other services, ClamAV and the OpenTelemetry Collector. Service ports are not published on the VM: inbound traffic is limited to 443 and 80, and SSH is closed.
- PostgreSQL Flexible Server and Azure OpenAI are in Poland Central; the VM, Service Bus, Blob Storage, Key Vault and monitoring are in Austria East.
- Secrets are read from Key Vault with the VM's managed identity at deployment. Blob Storage and Azure OpenAI are accessed with the same identity and have key access disabled.
- The resources were created step by step with the Azure CLI; `infra/main.bicep` records the same configuration. GitHub Actions builds the images and publishes them to GHCR; a release is started manually with `az vm run-command` (there is no automatic deployment).
- All eleven services send traces and metrics through the Collector to Application Insights; logs arrive from six of them (School Management, Scheduling, Vehicle Management, Learning Tracking, Notifications, Document Management). No Azure Monitor alert rules or dashboards are configured.
- Authentication sends registration and password-reset codes through Gmail SMTP; external e-mail delivery of Notifications is switched off in this deployment.

[Back to architecture overview](../../README.md)
