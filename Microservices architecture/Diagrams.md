# Architecture Diagrams

**Status:** Implemented and deployed to Azure (public address verified on 2026-12-04, `Infrastructure/DEPLOYMENT.md`). Diagram 04 shows the deployed topology and diagram 07 the telemetry path.

The following diagrams describe the Vairas microservices and MCP-based AI assistant.

[Architecture overview](README.md)

## 01. Bounded Context Map

Business responsibilities, ownership boundaries and logical integration between six business contexts and two supporting contexts.

[Detailed document](assets/diagrams/01-bounded-context-map.md)

```mermaid
flowchart TB
    subgraph BUSINESS["Vairas — business bounded contexts"]
        USER["User Management<br/>Profiles, contacts, user status"]
        SCHOOL["School Management<br/>Schools, memberships, enrollments, groups"]
        SCHED["Scheduling<br/>Lessons, proposals, conflicts, reservations"]
        VEH["Vehicle Management<br/>Vehicles, eligibility, activation state"]
        LEARN["Learning Tracking<br/>Practical records, hours, assessments"]
        DOC["Document Management<br/>Contracts, templates, document output"]
    end
    subgraph SUPPORT["Supporting bounded contexts"]
        AUTH["Authentication<br/>Identity, credentials, sessions"]
        NOTIF["Notifications<br/>Email templates and delivery"]
    end
    AUTH -.->|IdentityId| USER
    SCHOOL -->|Profile IDs| USER
    SCHED -->|Enrollment and group validation| SCHOOL
    SCHED -->|Eligibility REST| VEH
    VEH -->|Saga booking-block REST| SCHED
    SCHED -.->|LessonCompleted event| LEARN
    LEARN -->|Enrollment ID validation| SCHOOL
    DOC -->|Enrollment data| SCHOOL
    DOC -->|Confirmed training facts| LEARN
    SCHED -.->|Lesson events| NOTIF
    LEARN -.->|Assessment events| NOTIF
```

## 02. Container Architecture

Application containers, external entry points, synchronous and asynchronous integration, persistence and observability.

> **Status:** Implemented. The same containers run in the local stack and on the Azure VM (diagram 04); Chat owns a ninth database.

[Detailed document](assets/diagrams/02-container-architecture.md)

```mermaid
flowchart TB
    WEB["Angular Web App<br/>Chat UI"]
    GW["YARP API Gateway / BFF<br/>Routing + authorization + rate limiting"]
    CHAT["Chat Backend<br/>Assistant tool loop, previews + confirmations"]
    MODEL["Azure OpenAI deployment<br/>chat completions"]
    MCP["Vairas MCP Server<br/>Curated business tools"]
    subgraph BUSINESSES["Six business microservices"]
        USER["User Management"]
        SCHOOL["School Management"]
        SCHED["Scheduling"]
        VEH["Vehicle Management"]
        LEARN["Learning Tracking"]
        DOC["Document Management"]
    end
    subgraph SUPPORT["Supporting services"]
        AUTH["Authentication"]
        NOTIF["Notifications"]
    end
    ASB{{"Azure Service Bus<br/>Topics + subscriptions"}}
    DB[("Eight service-owned PostgreSQL databases")]
    BLOB[("Azure Blob Storage")]
    OBS["Azure Monitor + Application Insights<br/>OpenTelemetry traces and logs"]
    WEB -->|HTTPS| GW
    GW -->|/chat HTTPS| CHAT
    CHAT <-->|Model inference with read/preview tools| MODEL
    CHAT -->|MCP tools, delegated user token| MCP
    MCP -->|Authorized REST; user and school scope enforced| GW
    GW -->|Business REST endpoints| USER & SCHOOL & SCHED & VEH & LEARN & DOC & AUTH & NOTIF
    SCHED -->|REST vehicle eligibility| VEH
    VEH -->|REST deactivation Saga| SCHED
    SCHED -->|REST enrollment permission| SCHOOL
    SCHOOL & USER & SCHED & VEH & LEARN -.->|Domain events| ASB
    ASB -.->|Subscriptions| SCHOOL & SCHED & LEARN & DOC & NOTIF
    USER & SCHOOL & SCHED & VEH & LEARN & DOC & AUTH & NOTIF -->|Each service only its own DB| DB
    DOC -->|File objects| BLOB
    GW & CHAT & MCP & AUTH & USER & SCHOOL & SCHED & VEH & LEARN & DOC & NOTIF -.->|Traces, logs, metrics| OBS
```

## 03. Service Communications

Inter-service HTTPS/REST calls and asynchronous domain events delivered through Azure Service Bus. Solid arrows denote synchronous calls; dashed arrows denote event publication or consumption.

> **Status:** Service Bus uses one topic per publishing service (`vairas.scheduling.events.v1`, `vairas.school.events.v1`, `vairas.learning.events.v1`, `vairas.user.deactivated.v1`, `vairas-vehicle`) with SQL-filtered subscriptions; the per-event addresses in the AsyncAPI files are logical names. The graph below is the implemented call graph (the edges follow the HTTP clients in each service (`Integrations/`), checked on 2026-12-03. Vehicle Management publishes to `vairas-vehicle`, which has no consumer yet; the other four topics have two consumer subscriptions each (the local emulator adds one audit subscription per topic).)

[Detailed document](assets/diagrams/03-service-communications.md)

```mermaid
flowchart TB
    CHAT["Chat Backend"]
    MODEL["Azure OpenAI deployment<br/>(local: deterministic double)"]
    MCP["Vairas MCP Server<br/>Tool allowlist and auth context"]
    GW["YARP Gateway<br/>184 public routes"]
    subgraph CORE["Service-to-service HTTPS / REST (every service also asks Authentication for workload tokens and session validation, and User Management for the caller's profile)"]
        SCHOOL["School Management"]
        USER["User Management"]
        AUTH["Authentication"]
        SCHED["Scheduling"]
        VEH["Vehicle Management"]
        LEARN["Learning Tracking"]
        DOC["Document Management"]
        NOTIF["Notifications"]
    end
    SB{{"Azure Service Bus<br/>5 topics / 8 consumer subscriptions"}}
    CHAT <-->|Model inference| MODEL
    CHAT -->|MCP tools, delegated user token| MCP
    CHAT -->|Assistant access| SCHOOL
    MCP -->|Business REST via gateway; principal and school scope| GW
    MCP -->|Assistant access| SCHOOL
    MCP -->|Recovery lookup of a confirmed action| SCHED
    CHAT -->|Caller profile via the Gateway| GW
    GW -->|Authorized API routing| SCHOOL & USER & AUTH & SCHED & VEH & LEARN & DOC & NOTIF
    USER -->|Profile provisioning authority| SCHOOL
    SCHOOL -->|Status, role bindings, display names for administrators| USER
    SCHOOL -->|Two-phase eligibility change, lesson impacts| SCHED
    SCHOOL -->|Programme applicability, completion evidence| LEARN
    SCHED -->|Access, snapshots, coordination, draft references| SCHOOL
    SCHED -->|Vehicle ownership and eligibility| VEH
    SCHED -->|Planning inputs, training requirement, assessment evidence| LEARN
    SCHED -->|Was this exact lesson action confirmed?| CHAT
    VEH -->|Vehicle authority| SCHOOL
    VEH -->|Deactivation Saga block / release| SCHED
    VEH -->|Teacher binding, user status| USER
    LEARN -->|Learning authority, roster, planning resources| SCHOOL
    LEARN -->|Lesson sources, allocations, assessment appointments| SCHED
    DOC -->|Document authority| SCHOOL
    DOC -->|Profile fields| USER
    DOC -->|Evidence and owner decisions| LEARN
    NOTIF -->|Recipients, school| SCHOOL
    NOTIF -->|Lesson and assessment sources| SCHED & LEARN
    NOTIF -->|Notification binding| USER
    NOTIF -->|Verified e-mail| AUTH
    SCHOOL & USER & SCHED & VEH & LEARN -.->|Publish domain events| SB
    SB -.->|Filtered subscriptions| SCHOOL & SCHED & LEARN & DOC & NOTIF
```

## 04. Azure Deployment

Implemented Azure placement of the frontend, gateway, services, storage, messaging, secrets, model and monitoring, as recorded in `Infrastructure/DEPLOYMENT.md` (repository [Vairas.Infrastructure](https://github.com/MikitaBeliayev-Diploma/Vairas.Infrastructure)).

> **Status:** Implemented and deployed. The public address `https://vairas-diploma.austriaeast.cloudapp.azure.com` was verified on 2026-12-04; the VM is deallocated between demonstrations. This diagram replaces the earlier proposal (Azure Container Apps, Foundry Agent Service, Static Web Apps, Azure Container Registry, Communication Services Email), which was not built.

[Detailed document](assets/diagrams/04-azure-deployment.md)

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

## 05. Service Health and Readiness

Liveness and readiness endpoints for all eight services, the API Gateway and the MCP adapter. The deployment script on the Azure VM and the local launcher wait for `/health/ready` of every service; no orchestrator probes the containers continuously.

[Detailed document](assets/diagrams/05-health-endpoints.md)

```mermaid
flowchart TB
    P["Deployment script on the Azure VM, local launcher<br/>wait for /health/ready of every service"]
    subgraph EDGE["Edge and interface containers"]
        GW["YARP Gateway / BFF<br/>GET /health/live<br/>GET /health/ready"]
        MCP["MCP Adapter<br/>GET /health/live<br/>GET /health/ready"]
    end
    subgraph BUSINESS["Business service containers"]
        SCHOOL["School Management<br/>GET /health/live<br/>GET /health/ready"]
        USER["User Management<br/>GET /health/live<br/>GET /health/ready"]
        SCHED["Scheduling<br/>GET /health/live<br/>GET /health/ready"]
        VEH["Vehicle Management<br/>GET /health/live<br/>GET /health/ready"]
        LEARN["Learning Tracking<br/>GET /health/live<br/>GET /health/ready"]
        DOC["Document Management<br/>GET /health/live<br/>GET /health/ready"]
    end
    subgraph SUPPORT["Supporting service containers"]
        AUTH["Authentication<br/>GET /health/live<br/>GET /health/ready"]
        NOTIF["Notifications<br/>GET /health/live<br/>GET /health/ready"]
    end
    P --> GW & MCP
    P --> SCHOOL & USER & SCHED & VEH & LEARN & DOC
    P --> AUTH & NOTIF
    DB[("Service-owned PostgreSQL")]
    CONFIG["Local configuration / startup state"]
    SCHED -.->|Readiness: own DB| DB
    VEH -.->|Readiness: own DB| DB
    AUTH -.->|Readiness: own DB| DB
    GW -.->|Readiness: local routing / auth config| CONFIG
    NOTE["Liveness: process responsive (no network dependency).<br/>Readiness: critical local prerequisites; do not turn transient email or broker failure into restarts."]
    NOTE -.-> P
```

## 06. Correlation ID Propagation

A lesson-creation request carries a correlation ID and W3C tracing context through HTTP calls, the transactional Outbox and asynchronous event processing.

[Detailed document](assets/diagrams/06-correlation-id-propagation.md)

```mermaid
sequenceDiagram
    autonumber
    actor Client as Angular / MCP
    participant GW as API Gateway
    participant S as Scheduling
    participant SM as School Management
    participant V as Vehicle Management
    participant DB as Scheduling DB
    participant OUT as Outbox dispatcher
    participant SB as Azure Service Bus
    participant N as Notifications

    Client->>GW: POST CreateLesson (optional traceparent)
    GW->>GW: Validate or generate X-Correlation-ID
    GW->>GW: Start / continue W3C trace context
    GW->>S: HTTPS + X-Correlation-ID + traceparent
    S->>SM: Validate enrollment (same correlation ID + trace context)
    SM-->>S: Allowed
    S->>V: Check vehicle eligibility (same context)
    V-->>S: Eligible
    S->>DB: Atomic reservation + Outbox(eventId, correlationId, trace context)
    DB-->>S: Committed
    S-->>GW: 201 Created
    GW-->>Client: 201 Created + X-Correlation-ID

    Note over OUT,SB: Later, asynchronously (no synchronous dependency)
    OUT->>SB: MessageId=eventId, CorrelationId=correlationId
    Note over OUT,SB: W3C context through SDK Diagnostic-Id / traceparent
    SB->>N: Event delivery + same correlation ID and trace context
    N->>N: Log correlationId + traceId + spanId + eventId
    N-->>SB: Complete after durable processing
    Note over GW,S: HTTP spans use parent-child relationships
    Note over OUT,N: Async processing may link separate traces
```

## 07. Distributed Tracing and Observability

Application, agent, model and MCP telemetry connects with business-service spans, asynchronous message processing and centralized monitoring.

> **Status:** Tracing is implemented with OpenTelemetry in all eleven services, including Service Bus publish and process spans. Locally the traces go to an OTLP collector with the Jaeger UI on `http://localhost:16686`; in the Azure deployment an OpenTelemetry Collector on the VM forwards the traces and metrics of all services, and the logs of six of them, to Application Insights. No alert rules or dashboards are configured.

[Detailed document](assets/diagrams/07-distributed-tracing.md)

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

## 08. Database Ownership

Nine independently owned PostgreSQL databases (eight business services and the Chat Backend) and service credentials on one PostgreSQL Flexible Server (`psql-vairas-pl` in the Azure deployment). Each service has its own roles: `<prefix>_migration` owns the schema, `<prefix>_runtime` is what the service runs with, and some services add a worker, outbox or delivery role; Scheduling adds `v_scheduling_reservation_authority` for the cross-school availability read and Chat adds `vairas_chat_operator`. Services access only their own databases; cross-service identifiers are logical references without cross-database foreign keys.

> **Status:** Implemented with the nine databases shown; the Chat Backend database holds conversations, runs, tool invocations and confirmations. Each service has separate roles for migration and runtime, and where needed for outbox delivery.

[Detailed document](assets/diagrams/08-database-ownership.md)

```mermaid
flowchart TB
    subgraph PG["Azure Database for PostgreSQL Flexible Server"]
        UDB[("User DB")]
        SDB[("School DB")]
        BDB[("Scheduling DB")]
        VDB[("Vehicle DB")]
        LDB[("Learning DB")]
        DDB[("Document DB")]
        ADB[("Authentication DB")]
        NDB[("Notifications DB")]
        CDB[("Chat DB")]
    end
    U["User Management"] -->|v_user_management_runtime| UDB
    SM["School Management"] -->|v_school_management_runtime| SDB
    S["Scheduling"] -->|v_scheduling_runtime| BDB
    V["Vehicle Management"] -->|v_vehicle_management_runtime| VDB
    L["Learning Tracking"] -->|v_learning_tracking_runtime| LDB
    D["Document Management"] -->|v_document_management_runtime| DDB
    A["Authentication"] -->|v_authentication_runtime| ADB
    N["Notifications"] -->|v_notifications_runtime| NDB
    C["Chat Backend"] -->|vairas_chat_runtime| CDB
    NOTE["No access to another service DB<br/>Cross-service IDs are logical only"]
    NOTE -.-> PG
```

## 09. Vehicle Deactivation Saga

Vehicle Management coordinates a vehicle deactivation or reactivation with a Scheduling booking block, so a vehicle is never taken out of service while lessons depend on it. Fleet maintenance is excluded by the business analysis (section 2.3) and is not part of the system; the `maintenance` table and the `UnderMaintenance` status are reserved and unused.

[Detailed document](assets/diagrams/09-vehicle-deactivation-saga.md)

```mermaid
sequenceDiagram
    actor Admin
    participant V as Vehicle Management / Saga
    participant VDB as Vehicle DB
    participant S as Scheduling
    participant SDB as Scheduling DB
    participant MQ as Azure Service Bus

    Admin->>V: POST state-change-operations (Deactivate, Idempotency-Key, expectedVehicleRevision)
    V->>VDB: Persist Pending operation
    V-->>Admin: 202 Accepted + operationId
    Note over V: Background worker advances the operation step by step

    V->>S: POST /internal/v1/vehicle-blocks (schoolId, operationId, vehicleId)
    S->>SDB: BEGIN, lock vehicle guard row
    S->>SDB: Check active reservations ending in the future and existing blocks

    alt Lessons or assessments still use the vehicle
        S->>SDB: Save Rejected outcome + commit
        S-->>V: 409 FUTURE_LESSONS_EXIST
        V->>VDB: Mark operation Rejected
        Note over Admin,V: Administrator reschedules the affected lessons first
    else Vehicle is free
        S->>SDB: Save block + outcome + commit
        S-->>V: 201 Active (blockId)
        V->>VDB: SchedulingBlocked
        V->>S: GET block outcome (re-verify before the change)
        V->>VDB: Vehicle Inactive + Completed + Outbox atomically
        VDB-->>MQ: Publish VehicleDeactivated from Outbox
    end

    opt Reply lost or dependency unavailable
        Note over V,S: NeedsRecovery: read the stored outcome by operationId, then retry with back-off
        Note over V,S: The protective block is kept while the outcome is uncertain
    end

    opt Change refused for good after the block (actor lost the right)
        V->>S: POST vehicle-blocks/{blockId}/release (CompensateFailedTransition)
        V->>VDB: Mark operation Rejected, vehicle stays Active
    end

    Note over Admin,MQ: Reactivation: Vehicle Active + Outbox (VehicleActivated) first, then release of the block (Reactivated)
```

## 10. AI Assistant and MCP Architecture

The Chat Backend runs the assistant: it sends the conversation and seven read/preview tools to an Azure OpenAI chat-completions deployment and executes the tool calls the model asks for through the MCP Server. The MCP Server sends business calls to the owning services through the Gateway with a token delegated for exactly that user, session, school and tool; its admission checks (session validation in Authentication, assistant access in School Management) and the recovery lookup in Scheduling are direct service-to-service calls. The Chat Backend checks assistant access in School Management directly as well. The model never receives a write tool: a change is prepared as a preview and executed only after the person confirms exactly that preview.

[Detailed document](assets/diagrams/10-ai-agent-mcp-architecture.md)

```mermaid
flowchart LR
    U["Angular SPA<br/>Assistant page + confirmation card"]
    GW["YARP Gateway<br/>Authentication, routing, rate limits"]
    CHAT["Chat Backend<br/>Tool loop, previews, confirmations, audit"]
    CDB[("Chat database<br/>conversations, runs, tool calls, confirmations")]
    PROMPT["Prompt templates<br/>Prompts/*.md, versioned"]
    LLM["Azure OpenAI deployment<br/>chat completions"]
    AUTH["Authentication<br/>Delegated token exchange"]
    MCP["Vairas MCP Server<br/>Tool catalogue, two admissions per call"]
    subgraph API["Owning services"]
        SM["School Management"]
        SC["Scheduling"]
        LT["Learning Tracking"]
        UM["User Management"]
    end
    U -->|HTTPS + user JWT| GW
    GW -->|/api/v1/chat| CHAT
    CHAT --- CDB
    PROMPT -.->|system message| CHAT
    CHAT -->|messages + 7 read/preview tools| LLM
    LLM -->|text or tool call| CHAT
    CHAT -->|token exchange: user, session, school| AUTH
    CHAT -->|MCP tools/call, delegated token| MCP
    MCP -->|token exchange per owner and tool| AUTH
    MCP -->|business REST with delegated token| GW
    GW -->|/api routing, delegation policy| SM & SC & LT & UM
    SC -->|was this exact action confirmed?| CHAT
    NOTE["The model has no write tool and no database access.<br/>Owners authorize every call for the real user.<br/>A change needs an exact human confirmation."]
    NOTE -.-> CHAT
```

**Considered alternative.** An earlier design placed the tool loop in Microsoft Foundry Agent Service, with the agent calling the MCP Server through a protected `/mcp` route of the Gateway. It was not adopted: keeping the loop in the Chat Backend lets the service enforce the tool limits, bind every tool call to the user's own session and school, persist each run and tool call for the audit, and gate execution on a confirmation stored in its own database — none of which an externally hosted agent runtime can guarantee. The MCP Server is therefore reachable only from the Chat Backend and is not routed through the Gateway.

## 11. AI Assistant Tool Sequence

One assistant request from message to outcome. Reading returns facts at once. A change is only prepared; it is executed after the person approves exactly the shown preview, and the owning service checks everything again at that moment.

[Detailed document](assets/diagrams/11-ai-agent-tool-sequence.md)

```mermaid
sequenceDiagram
    actor User
    participant Web as Angular SPA
    participant Chat as Chat Backend
    participant LLM as Azure OpenAI deployment
    participant MCP as MCP Server
    participant Owner as Scheduling (owning service)

    User->>Web: Message
    Web->>Chat: POST chat/sessions/{id}/messages (via Gateway)
    Chat->>Chat: Store message, start run (prompt version recorded)
    Chat->>LLM: System prompt + recent user messages + 7 tools
    LLM-->>Chat: Tool call

    alt Read tool (lessons, enrollments, progress, free slots)
        Chat->>MCP: tools/call with delegated token
        MCP->>Owner: REST through Gateway, owner authorizes the real user
        Owner-->>MCP: Facts
        MCP-->>Chat: Schema-validated result
        Chat->>LLM: Tool result
        LLM-->>Chat: Answer text
        Chat-->>Web: Answer
    else Preview tool (booking or move, practical or theory)
        Chat->>MCP: tools/call preview
        MCP->>Owner: Preview request
        Owner-->>MCP: Advisory preview + source revisions, nothing reserved
        MCP-->>Chat: Preview
        Chat->>Chat: Store invocation AwaitingConfirmation, digest, expiry (5 min)
        Chat-->>Web: Answer + confirmation card
        User->>Web: Tick the box and confirm
        Web->>Chat: POST action-previews/{id}/executions (operationId, fingerprint, approved)
        Chat->>MCP: Repeat the preview with the stored arguments
        MCP-->>Chat: Fresh preview
        Chat->>Chat: Same result? otherwise 409 PREVIEW_STALE. Record confirmation: owner, same digest, before expiry
        Chat->>MCP: Confirmed action (execution-scoped token)
        MCP->>Owner: Confirmed booking or rescheduling
        Owner->>Chat: Was this exact action confirmed by this user?
        Chat-->>Owner: Yes, with confirmation time
        Owner->>Owner: Re-check the preview basis, rules and resources, reserve atomically
        Owner-->>Chat: Committed / Rejected (PREVIEW_STALE, RESOURCE_UNAVAILABLE ...)
        Chat-->>Web: Outcome shown on the card
    end

    opt Preview cannot be executed
        Web->>Chat: Execution after expiry, or with another fingerprint
        Chat-->>Web: 409 PREVIEW_NOT_EXECUTABLE (expired) or CONFIRMATION_MISMATCH (other fingerprint), no call to the owner
    end

    Note over Chat: Every prepared change is in the school audit — requester, channel, digest, confirmer, outcome
```

## Implemented diagrams

The diagrams above include the Azure deployment (diagram 04). These three show exactly what the code does today.

| # | Diagram |
|---|---|
| 12 | [Implemented system](assets/diagrams/12-implemented-system.svg) |
| 13 | [Implemented authentication](assets/diagrams/13-implemented-authentication.svg) |
| 14 | [Implemented MCP confirmation](assets/diagrams/14-implemented-mcp-confirmation.svg) |
