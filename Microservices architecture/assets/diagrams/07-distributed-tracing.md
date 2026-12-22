# Distributed Tracing and Observability

Application, agent, model and MCP telemetry connects with business-service spans, asynchronous message processing and centralized monitoring.

> **Status:** Tracing is implemented with OpenTelemetry in all eleven services, including Service Bus publish and process spans. Locally the traces go to an OTLP collector with the Jaeger UI on `http://localhost:16686`; in the Azure deployment an OpenTelemetry Collector on the VM forwards the traces and metrics of all services, and the logs of six of them, to Application Insights. No alert rules or dashboards are configured.

## Diagram

```mermaid
flowchart TB
    WEB["Angular chat user"]
    GW["YARP Gateway / BFF"]
    CHAT["Chat Backend"]
    MODEL["Azure OpenAI deployment<br/>Called by the Chat Backend over HTTPS"]
    MCP["Vairas MCP Server<br/>Tool execution spans"]
    S["Scheduling<br/>REST and DB spans"]
    SCHOOL["School Management<br/>Enrollment auth span"]
    VEH["Vehicle Management<br/>Eligibility span"]
    OUT["Scheduling Outbox dispatcher<br/>Publish span"]
    BUS{{"Azure Service Bus<br/>CorrelationId + trace context"}}
    N["Notifications consumer<br/>Process span"]
    OTEL["OpenTelemetry + W3C trace context<br/>service.name, traceId, spanId, correlationId"]
    COL["OpenTelemetry Collector on the Azure VM<br/>Jaeger receives OTLP in the local stack"]
    AI["Azure Monitor / Application Insights<br/>Distributed trace analysis"]
    LOG["Log Analytics workspace<br/>30-day retention"]
    WEB -->|HTTPS trace context| GW
    GW --> CHAT
    CHAT -->|Model call| MODEL
    CHAT -->|MCP tools/call, delegated token| MCP
    MCP -->|/api REST| GW
    GW --> S
    S --> SCHOOL
    S --> VEH
    S -.->|Persist outbox metadata| OUT
    OUT -->|MessageId + CorrelationId| BUS
    BUS -->|Consumer context or span links| N
    GW & CHAT & MCP & S & SCHOOL & VEH & OUT & N -.->|OTel export| OTEL
    OTEL -->|OTLP| COL
    COL -->|Traces and metrics of all eleven services, logs of six| AI
    AI -->|Workspace storage| LOG
    NOTE["Correlation ID is not an authorization credential."]
    NOTE -.-> OTEL
```

## Design rules

- Instrument **Gateway, MCP adapter, Authentication, every business service, Notifications and outbox / subscriber workers** with OpenTelemetry.
- Trace entry requests, outgoing HTTP calls, the Scheduling booking transaction, Saga steps, message publication and message handling. Record producer and consumer causal relationships even if asynchronous traces are separate.
- Each app sets distinct `service.name`; record `traceId`, `spanId`, `correlationId`, and appropriate `eventId` / `operationId` for investigations.
- Application traces and metrics are exported over OTLP: to Jaeger in the local stack and, on the Azure VM, through an OpenTelemetry Collector to **Azure Monitor / Application Insights** (Log Analytics workspace, 30-day retention). Six services also export their logs this way (School Management, Scheduling, Vehicle Management, Learning Tracking, Notifications, Document Management); the other five do not export logs. No Azure Monitor alert rules or dashboards are configured.
- Useful monitors: REST p95 latency/error rate, Saga failures/recovery age, outbox age, Service Bus dead-letter count, consumer lag, and scheduling conflict rejects. Define alert thresholds when operational data exists.
- Gateway routing/authentication/rate limiting and **downstream service-level school authorization** remain separate controls. Monitoring is not an access-control decision point.

[Back to architecture overview](../../README.md)
