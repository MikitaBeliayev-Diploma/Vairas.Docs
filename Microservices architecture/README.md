# Microservices Architecture

Current implementation: [Implemented architecture](IMPLEMENTED-ARCHITECTURE.md). It supersedes implementation-status statements below. All 11 services exist in `Backend` and are deployed to Azure (`Infrastructure/DEPLOYMENT.md`, public address verified on 2026-12-04); local verification is recorded in Final Verification (`Verification/READINESS-REPORT.md` of the project workspace). Azure Container Apps and Foundry Agent Service belonged to an earlier proposal and were not built. Fleet maintenance remains outside the approved scope. MCP is internal and is not exposed as a browser `/mcp` Gateway route.

Architecture documentation for **Vairas: SaaS Platform for Driving School Training Process Management with an MCP-Based AI Assistant**.

**Status:** Implemented and deployed. The services, contracts and data stores described here exist, run locally and run in Azure on one VM with Docker Compose and managed Azure services (diagram 04; telemetry in diagram 07). The VM is deallocated between demonstrations. The as-built summary is [Implemented architecture](IMPLEMENTED-ARCHITECTURE.md).

## Diagrams

Each linked Markdown document contains a Mermaid diagram and its explanation.

[View all diagrams in one document](Diagrams.md).

| No. | Document | Purpose |
|---|---|---|
| 01 | [Bounded Context Map](assets/diagrams/01-bounded-context-map.md) | Business responsibilities, ownership boundaries and logical integration between six business contexts and two supporting contexts. |
| 02 | [Container Architecture](assets/diagrams/02-container-architecture.md) | Application containers, external entry points, synchronous and asynchronous integration, persistence and observability. |
| 03 | [Service Communications](assets/diagrams/03-service-communications.md) | Inter-service HTTPS/REST calls and asynchronous domain events delivered through Azure Service Bus. Solid arrows denote synchronous calls; dashed arrows denote event publication or consumption. |
| 04 | [Azure Deployment](assets/diagrams/04-azure-deployment.md) | Implemented Azure placement of the frontend, gateway, services, storage, messaging, secrets, model and monitoring. |
| 05 | [Service Health and Readiness](assets/diagrams/05-health-endpoints.md) | Liveness and readiness endpoints for all eight services, the API Gateway and the MCP adapter. The deployment script on the Azure VM and the local launcher wait for `/health/ready` of every service. |
| 06 | [Correlation ID Propagation](assets/diagrams/06-correlation-id-propagation.md) | A lesson-creation request carries a correlation ID and W3C tracing context through HTTP calls, the transactional Outbox and asynchronous event processing. |
| 07 | [Distributed Tracing and Observability](assets/diagrams/07-distributed-tracing.md) | Application, agent, model and MCP telemetry connects with business-service spans, asynchronous message processing and centralized monitoring. |
| 08 | [Database Ownership](assets/diagrams/08-database-ownership.md) | Nine independently owned PostgreSQL databases (eight business services and the Chat Backend) and service credentials on one PostgreSQL Flexible Server (`psql-vairas-pl` in the Azure deployment). Services access only their own databases; cross-service identifiers are logical references without cross-database foreign keys. |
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

The Angular assistant page enters through YARP. The Chat Backend owns conversations and runs the assistant: it sends the recent user messages of the conversation (up to 10, at most 16 KiB; the assistant's own earlier replies are not sent) and seven read/preview tools to an Azure OpenAI chat-completions deployment and executes the tool calls the model asks for. The model never calls Vairas APIs itself and never receives a tool that writes.

The Vairas MCP Server exposes the controlled business tools and forwards each business call through YARP to the ordinary REST APIs with a token delegated for exactly that user, session, school and tool; its admission checks in Authentication and School Management are direct calls. It is a supporting integration, not a business bounded context, and holds no business data. Only the Chat Backend can use it: MCP accepts only tokens that Authentication delegated to its audience for the Chat Backend (and the Chat Backend's own recovery token), and the Gateway has no `/mcp` route. Network placement is the deployment's concern; locally the port listens on the loopback address.

### Authorization and confirmation

- Every tool call is bound to the signed-in person: Authentication exchanges the user's token for a delegated token, and the owning service authorizes the call for the real user and school.
- A change is prepared as a preview. The Chat Backend stores the exact arguments and their digest; execution requires the conversation owner's explicit approval of that digest before the preview expires, checked again in the database.
- The owning service asks the Chat Backend whether that exact action was confirmed, then re-checks rules and resources under its write lock. A statement generated by the model can grant nothing.
- Downstream services enforce tenant isolation and scheduling rules. The model cannot authorize an inferred user or school and has no database access.
- Personal data, credentials and conversation text are kept out of telemetry.

### Tool interface

| Tool | Responsibility |
|---|---|
| `get_my_enrollments` | The signed-in person's enrollments in the selected school; with `scope: "school"` the enrollments a staff member may see (an administrator all, an instructor those of the assigned groups), with the learner's name for an administrator only |
| `get_my_lessons` | Their own lessons in a window of up to 31 days, or every lesson of the school for an administrator (`scope: "school"`) |
| `get_student_training_progress` | Training progress of one enrollment after owner access checks |
| `find_available_lessons` | Provisional free slots; nothing is reserved |
| `get_school_resources` | Branches, groups, people and vehicles of the selected school with their identifiers, so that names can be resolved; parts the caller may not see are listed as unavailable |
| `preview_lesson_booking` | Advisory preview of a practical or a theory lesson booking |
| `preview_lesson_rescheduling` | Advisory preview of moving a practical or a theory lesson |

`create_lesson_booking`, `reschedule_lesson_booking` and the recovery lookup `resolve_lesson_action` exist only as server-side tools for the Chat Backend; they are never offered to the model.

A managed agent runtime (Microsoft Foundry Agent Service calling the MCP Server through a `/mcp` Gateway route) was considered and not adopted; the reasons are given with [diagram 10](assets/diagrams/10-ai-agent-mcp-architecture.md). Prompt, reference dialogues and limits are in the [AI Assistant documentation](../AI%20Assistant/prompt-engineering.md). Predictive exam-pass ML is outside this release scope.

## Communication and consistency

- HTTPS/REST handles checks that require an immediate decision, such as enrollment authorization and vehicle eligibility. Synchronous call chains must not exceed three business services.
- Azure Service Bus carries domain events using Pub/Sub, filtered subscriptions and dead-letter queues. The implemented topology has five topics (one per publishing service) and eight filtered consumer subscriptions (plus one local audit subscription per topic); the Vehicle topic has no consumer yet.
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
- [22 JSON event examples](<../Communication/Async Api/examples/>), an [event catalog](<../Communication/Async Api/docs/EVENT_CATALOG.md>) and [Saga REST contracts](../Communication/Api/docs/ADR-007-saga-rest-contracts.md).

Contract status and implementation coverage are documented in the [Communication index](../Communication/README.md). [MCP tool-definition schemas](../Communication/mcp/README.md) remain a separate artifact.

## Expert review requirements

Expert: Pavlo Andriiash, pavlo.andriiash@esdc.lt. [Book a review](https://bookings.cloud.microsoft/book/Microservices@esdc.lt/).

| Requirement | Documentation | Implementation evidence still needed |
|---|---|---|
| At least three business services; frontend/backend/database separation alone is insufficient | Six business contexts and decomposition rationale above; diagrams 01 and 02 | Six business services are implemented (School Management, Scheduling, Learning Tracking, Vehicle Management, Document Management, User Management), plus Authentication, Notifications, Gateway, Chat Backend and MCP Server |
| Architecture, decomposition, service contracts and deployment diagram | Diagrams 01, 02 and 04; [OpenAPI/AsyncAPI](../Communication/README.md) | Deployed service interactions matching the contracts |
| A database or schema per service | Diagram 08 and [Database](../Database/README.md) | Separate service credentials and ownership in the running environment |
| Health endpoints and correlation ID logging | Diagrams 05 and 06 | Probe responses and correlated logs from each running service |
| Gateway routing, authorization and rate limiting | Diagrams 02 and 10; authorization design above | Gateway configuration and observed allowed, denied and rate-limited requests |
| Higher-grade features: message broker, resilience patterns and tracing | Diagrams 03, 07 and 09; Outbox/Inbox and recovery design | Broker delivery/recovery and distributed trace evidence |

These materials document the design. The running deployment and its checks of 2026-12-04 are recorded in `Infrastructure/DEPLOYMENT.md`.

## Infrastructure references

- [Azure Container Apps health probes](https://learn.microsoft.com/en-us/azure/container-apps/health-probes)
- [Azure Service Bus distributed tracing](https://learn.microsoft.com/en-us/azure/service-bus-messaging/service-bus-end-to-end-tracing)
- [OpenTelemetry in Azure Monitor](https://learn.microsoft.com/en-us/azure/azure-monitor/app/opentelemetry-enable)
- [Foundry Agent Service](https://learn.microsoft.com/en-us/azure/foundry/agents/overview)
- [Remote MCP server](https://learn.microsoft.com/en-us/azure/foundry/mcp/build-your-own-mcp-server)
- [MCP server authentication](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/mcp-authentication)

## Resilience of calls between services

Every outbound HTTP call has a timeout (5 seconds between services; 20 seconds for an assistant tool call and for the model call) and is made once; there is no automatic retry inside a request. This is deliberate:

- A command is safe to repeat only under its owner's rules. Each command carries an idempotency key, and the caller — the browser, the assistant or a background worker — repeats it with the same key after a timeout. A blind retry in the middle of a chain would multiply load exactly when a dependency is struggling, and could not tell a slow answer from a lost one.
- Work that must eventually complete does not depend on a request staying open. The vehicle deactivation Saga, the two-phase change between School Management and Scheduling, event publication and e-mail delivery are stored first and driven by workers. The Saga and the outboxes retry with exponential backoff (at most about 4.5 minutes between attempts); School coordination re-polls pending operations every 5 seconds; e-mail makes up to three attempts (after 1 and 5 minutes). An unknown outcome is kept in a service-specific uncertain state (`ReconciliationPending`, `NeedsRecovery`, `Unknown`, `DeliveryUnknown`) and resolved by asking the owner.
- A dependency that cannot be verified fails closed: the caller answers `503` with a stable code and nothing is written. Two exceptions: a dependency that only decorates an answer (display names) is left out of it, and a confirmed assistant action whose outcome is already uncertain is recorded as `Unknown` and reconciled.

The gateway limits requests per minute: 300 per client address, 20 for the anonymous authentication routes per address and 120 per signed-in user; the Chat Backend accepts 20 assistant messages per minute per user, and other owners keep their own limits (see the implemented architecture). A rejected request carries `Retry-After`; the Web retries only the session restore on reload (no connection, 429, 502 or 503, up to four tries), every other request is left to the person.

## Depth of synchronous calls

The rule is that a user request should not pass through more than three services in a row. Ordinary requests mostly satisfy it: browser, Gateway, owner, and the owner asks Authentication, User Management or School Management for evidence. Owners may also ask each other: Scheduling asks Vehicle Management and Learning Tracking, and Learning Tracking asks School Management, so a planning request crosses three business services (Scheduling, Learning Tracking, School Management).

The assistant's path is longer by design: Chat, MCP server, Gateway, Scheduling, and Scheduling asks Chat whether the action was confirmed. Each hop exists for a separate guarantee. The MCP server is the only component allowed to turn a tool call into a business call. The Gateway applies the same delegation policy as for a browser. Scheduling must not trust a confirmation it did not verify with the service that recorded it. The cost is bounded: every hop has its own timeout, the whole assistant run has a 60-second deadline, the action is idempotent by its operation identifier, and an unclear outcome is reconciled later instead of being retried through the chain.
