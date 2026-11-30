# Microservices Architecture

Current implementation: [Implemented architecture](IMPLEMENTED-ARCHITECTURE.md). It supersedes implementation-status statements below. All 11 services exist in `Backend`; local verification is recorded in Final Verification (`Verification/READINESS-REPORT.md` of the project workspace). The older diagrams and Azure/Foundry descriptions below are preserved as design history, not claims of deployed functionality. Fleet maintenance and production deployment remain outside the approved scope. MCP is internal and is not exposed as a browser `/mcp` Gateway route.

Architecture documentation for **Vairas: SaaS Platform for Driving School Training Process Management with an MCP-Based AI Assistant**.

**Status:** Proposed architecture. These documents describe design decisions and do not establish implementation or deployment completion.

## Diagrams

Each linked Markdown document contains a Mermaid diagram and its explanation.

[View all diagrams in one document](Diagrams.md).

| No. | Document | Purpose |
|---|---|---|
| 01 | [Bounded Context Map](assets/diagrams/01-bounded-context-map.md) | Business responsibilities, ownership boundaries and logical integration between six business contexts and two supporting contexts. |
| 02 | [Container Architecture](assets/diagrams/02-container-architecture.md) | Application containers, external entry points, synchronous and asynchronous integration, persistence and observability. |
| 03 | [Service Communications](assets/diagrams/03-service-communications.md) | Inter-service HTTPS/REST calls and asynchronous domain events delivered through Azure Service Bus. Solid arrows denote synchronous calls; dashed arrows denote event publication or consumption. |
| 04 | [Azure Deployment](assets/diagrams/04-azure-deployment.md) | Proposed Azure placement of Foundry, the Chat Backend, gateway, MCP server, business services, storage, messaging and monitoring. |
| 05 | [Service Health and Readiness](assets/diagrams/05-health-endpoints.md) | Liveness and readiness endpoints for all eight services, the API Gateway and the MCP adapter. Azure Container Apps configures probes per application. |
| 06 | [Correlation ID Propagation](assets/diagrams/06-correlation-id-propagation.md) | A lesson-creation request carries a correlation ID and W3C tracing context through HTTP calls, the transactional Outbox and asynchronous event processing. |
| 07 | [Distributed Tracing and Observability](assets/diagrams/07-distributed-tracing.md) | Application, agent, model and MCP telemetry connects with business-service spans, asynchronous message processing and centralized monitoring. |
| 08 | [Database Ownership](assets/diagrams/08-database-ownership.md) | Eight independently owned PostgreSQL databases and service credentials on one proposed PostgreSQL Flexible Server. Services access only their own databases; cross-service identifiers are logical references without cross-database foreign keys. |
| 09 | [Vehicle Deactivation Saga](assets/diagrams/09-vehicle-deactivation-saga.md) | Vehicle Management coordinates a vehicle deactivation or reactivation with a Scheduling booking block; a refused change gives the block back. Fleet maintenance is out of scope. |
| 10 | [AI Assistant and MCP Architecture](assets/diagrams/10-ai-agent-mcp-architecture.md) | The Chat Backend runs the tool loop against an Azure OpenAI deployment and calls the MCP Server; owners authorize every call for the real user. |
| 11 | [AI Assistant Tool Sequence](assets/diagrams/11-ai-agent-tool-sequence.md) | A read answers at once; a change is previewed, confirmed by the person and only then executed by the owning service. |

## Service decomposition

Boundaries follow business responsibilities and data ownership. They allow changes and deployment to be managed separately for scheduling, training records and document generation. Authentication and notification delivery are supporting capabilities.

| Service | Responsibility and owned data |
|---|---|
| School Management | Schools, memberships, groups and student enrollments |
| User Management | Profiles, contact information and user status |
| Scheduling | Lessons, schedule proposals, reservations and conflict decisions |
| Vehicle Management | Vehicles and operational eligibility |
| Learning Tracking | Practical training records, hours, learning progress and assessments |
| Document Management | Contracts, templates and generated documents |
| Authentication | Identities, credentials and sessions |
| Notifications | Email templates and delivery state |

`StudentEnrollment` belongs to School Management; learning progress belongs to Learning Tracking. Scheduling owns lesson reservations and conflict checks. Vehicle Management owns vehicle operational state.

## AI assistant and MCP integration

The Angular assistant page enters through YARP. The Chat Backend owns conversations and runs the assistant: it sends the conversation and six read/preview tools to an Azure OpenAI chat-completions deployment and executes the tool calls the model asks for. The model never calls Vairas APIs itself and never receives a tool that writes.

The Vairas MCP Server exposes the controlled business tools and forwards each business call through YARP to the ordinary REST APIs with a token delegated for exactly that user, session, school and tool; its admission checks in Authentication and School Management are direct calls. It is a supporting integration, not a business bounded context, and holds no business data. It is reachable only from the Chat Backend; the Gateway has no `/mcp` route.

### Authorization and confirmation

- Every tool call is bound to the signed-in person: Authentication exchanges the user's token for a delegated token, and the owning service authorizes the call for the real user and school.
- A change is prepared as a preview. The Chat Backend stores the exact arguments and their digest; execution requires the conversation owner's explicit approval of that digest before the preview expires, checked again in the database.
- The owning service asks the Chat Backend whether that exact action was confirmed, then re-checks rules and resources under its write lock. A statement generated by the model can grant nothing.
- Downstream services enforce tenant isolation and scheduling rules. The model cannot authorize an inferred user or school and has no database access.
- Personal data, credentials and conversation text are kept out of telemetry.

### Tool interface

| Tool | Responsibility |
|---|---|
| `get_my_enrollments` | The signed-in person's enrollments in the selected school |
| `get_my_lessons` | Their own lessons in a window of up to 31 days, or every lesson of the school for an administrator (`scope: "school"`) |
| `get_student_training_progress` | Training progress of one enrollment after owner access checks |
| `find_available_lessons` | Provisional free slots; nothing is reserved |
| `preview_lesson_booking` | Advisory preview of a practical or a theory lesson booking |
| `preview_lesson_rescheduling` | Advisory preview of moving a practical or a theory lesson |

`create_lesson_booking`, `reschedule_lesson_booking` and the recovery lookup `resolve_lesson_action` exist only as server-side tools for the Chat Backend; they are never offered to the model.

A managed agent runtime (Microsoft Foundry Agent Service calling the MCP Server through a `/mcp` Gateway route) was considered and not adopted; the reasons are given with [diagram 10](assets/diagrams/10-ai-agent-mcp-architecture.md). Prompt, reference dialogues and limits are in the [AI Assistant documentation](../AI%20Assistant/prompt-engineering.md). Predictive exam-pass ML is outside this release scope.

## Communication and consistency

- HTTPS/REST handles checks that require an immediate decision, such as enrollment authorization and vehicle eligibility. Synchronous call chains must not exceed three business services.
- Azure Service Bus carries domain events using Pub/Sub, filtered subscriptions and dead-letter queues. The proposed topology contains five topics and ten subscriptions.
- Each service owns its database and credentials. Other services obtain data through contracts or events, without direct database access or cross-service foreign keys.
- Business changes and outgoing events are persisted atomically through an Outbox. Consumers use an idempotent Inbox to handle at-least-once delivery.
- The vehicle deactivation Saga is coordinated by Vehicle Management. Scheduling serializes booking changes and vehicle blocks in its own database. No distributed two-phase commit is used.

## Operational design

Every service, the gateway and the MCP adapter expose `/health/live` and `/health/ready`. Liveness checks process responsiveness; readiness checks critical local prerequisites. The [health document](assets/diagrams/05-health-endpoints.md) defines the intended endpoint behavior.

The [correlation document](assets/diagrams/06-correlation-id-propagation.md) defines propagation across HTTP, Outbox and Service Bus boundaries. The [tracing document](assets/diagrams/07-distributed-tracing.md) describes OpenTelemetry spans, Application Insights, centralized logs and operational metrics.

## API contracts

The [communication contract index](../Communication/README.md) includes:

- [12 OpenAPI 3.1 specifications](../Communication/Api/) for REST/HTTP interfaces.
- [7 AsyncAPI 3.0 specifications](<../Communication/Async Api/>) for integration events.
- [21 JSON event examples](<../Communication/Async Api/examples/>), an [event catalog](<../Communication/Async Api/docs/EVENT_CATALOG.md>) and [Saga REST contracts](../Communication/Api/docs/ADR-007-saga-rest-contracts.md).

Contract status and implementation coverage are documented in the [Communication index](../Communication/README.md). [MCP tool-definition schemas](../Communication/mcp/README.md) remain a separate artifact.

## Expert review requirements

Expert: Pavlo Andriiash, pavlo.andriiash@esdc.lt. [Book a review](https://bookings.cloud.microsoft/book/Microservices@esdc.lt/).

| Requirement | Documentation | Implementation evidence still needed |
|---|---|---|
| At least three business services; frontend/backend/database separation alone is insufficient | Six business contexts and decomposition rationale above; diagrams 01 and 02 | At least three working business services; only User Management is present in the supplied Backend |
| Architecture, decomposition, service contracts and deployment diagram | Diagrams 01, 02 and 04; [OpenAPI/AsyncAPI](../Communication/README.md) | Deployed service interactions matching the contracts |
| A database or schema per service | Diagram 08 and [Database](../Database/README.md) | Separate service credentials and ownership in the running environment |
| Health endpoints and correlation ID logging | Diagrams 05 and 06 | Probe responses and correlated logs from each running service |
| Gateway routing, authorization and rate limiting | Diagrams 02 and 10; authorization design above | Gateway configuration and observed allowed, denied and rate-limited requests |
| Higher-grade features: message broker, resilience patterns and tracing | Diagrams 03, 07 and 09; Outbox/Inbox and recovery design | Broker delivery/recovery and distributed trace evidence |

These materials document the design; they do not certify a running multi-service deployment.

## Infrastructure references

- [Azure Container Apps health probes](https://learn.microsoft.com/en-us/azure/container-apps/health-probes)
- [Azure Service Bus distributed tracing](https://learn.microsoft.com/en-us/azure/service-bus-messaging/service-bus-end-to-end-tracing)
- [OpenTelemetry in Azure Monitor](https://learn.microsoft.com/en-us/azure/azure-monitor/app/opentelemetry-enable)
- [Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/overview)
- [Remote MCP server](https://learn.microsoft.com/en-us/azure/foundry/mcp/build-your-own-mcp-server)
- [MCP server authentication](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/mcp-authentication)
