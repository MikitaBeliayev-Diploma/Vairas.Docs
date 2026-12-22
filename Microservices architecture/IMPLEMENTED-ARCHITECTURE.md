# Implemented Vairas architecture

This is the current implementation, separate from historical Azure/Foundry proposals. Verification workflows exist per repository (build, tests, coverage gate) and publish the container images. The system is deployed to Azure (`Infrastructure/DEPLOYMENT.md`, public address verified on 2026-12-04); a release is started manually, there is no continuous delivery.

## System boundaries

Angular 21 standalone components use Signals, RxJS, typed reactive forms, default PrimeNG Aura and Tailwind. Browser business requests enter the YARP Gateway over HTTPS. Workloads use separate scoped tokens. MCP is an internal server transport, not a public browser Gateway `/mcp` route.

```mermaid
flowchart LR
  User[Administrator / Instructor / Student] --> Web[Angular 21]
  Web -->|HTTPS JSON / JWT| Gateway[API Gateway :7000]
  subgraph Services[Authenticated service boundary]
    Gateway --> Auth[Authentication :7100]
    Gateway --> Profiles[User Management :7001]
    Gateway --> School[School Management :7200]
    Gateway --> Scheduling[Scheduling :7300]
    Gateway --> Vehicle[Vehicle Management :7400]
    Gateway --> Learning[Learning Tracking :7500]
    Gateway --> Notifications[Notifications :7600]
    Gateway --> Documents[Document Management :7700]
    Gateway --> Chat[Chat Backend :7800]
    Chat -->|Delegated MCP / HTTPS| MCP[MCP Server :7900]
    MCP -->|Delegated owner API / HTTPS| Gateway
  end
  Chat -->|Model SDK| Model[Configured model / local deterministic double]
  Documents --> Blob[Private Blob / Azurite]
  Documents --> Scan[ClamAV]
  Notifications --> Mail[Gmail / local deterministic double]
```

Eleven services retain separate directories/repositories. Gateway and MCP have no business database. Chat owns conversation/preview/execution persistence; the other eight persistent services own independent PostgreSQL databases. Services do not read each other's databases. Cross-service identifiers are logical references, not cross-database foreign keys.

## Service responsibilities

| Service | Owned data and responsibility | Consistency / dependencies |
|---|---|---|
| Authentication | Identity, credentials, sessions, refresh lineage, workload/delegation tokens | Atomic rotation/revocation; identity and session admission |
| User Management | Global profiles, contact information, profile status | Auth and School; inbound idempotency and outbound events; no school membership ownership |
| School Management | Schools, branches, memberships, invitations, groups, enrollments, programme associations | Durable Scheduling gate and Learning authority invalidation; pending recovery preserves prior associations |
| Scheduling | Drafts, immutable requests, proposals, lessons/actual intervals, reservations, rule versions | School, Vehicle, Learning; PostgreSQL exclusion/reservation and atomic batch commit |
| Learning Tracking | Enrollment-pinned programmes, records, credit, historical rosters, assessments, readiness and completion evidence | Scheduling factual sources and School authority; same-version confirmation and current publication decisions |
| Vehicle Management | Vehicles, category eligibility and availability | School permissions and Scheduling coordination; eligibility is not reservation; no fleet maintenance |
| Document Management | Templates/files, jobs, immutable document versions, publication, download grants | School/Learning authority, private storage, scanner and renderer; generation is not Ready publication |
| Notifications | Templates, immutable rendered/contact snapshots, receipts, delivery attempts/work | Owner events, recipient authority and Gmail; Sent means provider acknowledgement |
| Chat Backend | Conversations, exact previews, consent, execution/recovery records | Auth, School, model SDK, MCP and owner transport; model text cannot approve writes |
| MCP Server | Scoped read/preview/confirmed tools, no duplicate business registry | Delegation exchange, School, Gateway owner APIs; deny by default |
| API Gateway | Public routes, limits, delegated request boundary; no business database | Route-specific APIs and owner OpenAPI membership tests |

Service READMEs, `Configuration`, controllers/endpoints, `api`, tests and migrations under `Backend/Vairas.*` supply exact configuration and contracts. See [Communication](../Communication/README.md) and [Database](../Database/README.md).

## Communication and backend structure

Synchronous calls use authenticated HTTPS JSON and bounded timeouts. JWT admission is followed by current profile, school, enrollment and resource checks. Durable command identities distinguish rejection, commit and unknown outcome. A 202/pending response is not completed success.

Local producer topics carry Scheduling lessons to Learning and Notifications; School enrollment events to Learning and Documents; School authority changes to Learning; Learning assessment events to Notifications; Learning evidence/practical changes to Documents; UserDeactivated to School and Scheduling. Vehicle eligibility is checked synchronously. Outbox/inbox handling provides durability/duplicate protection where implemented, without distributed two-phase commit.

API binding delegates to business/application services and domain rules through owned persistence interfaces. Configure* classes register DI, typed validated Options, authentication, dependencies and health checks. Persistence translates provider failures before HTTP handling. Application exception categories contain safe machine codes/messages, without HTTP status values. Unexpected integrity failures return generic INTERNAL_ERROR; logs retain SQLSTATE/constraint names without database values. Client cancellation, dependency timeout and uncertain write outcome are distinct.

## Authentication and confirmation

```mermaid
sequenceDiagram
  actor User
  participant Web as Angular SessionStore
  participant Gateway
  participant Auth as Authentication
  participant Owner
  User->>Web: Sign in
  Web->>Gateway: Credentials over HTTPS
  Gateway->>Auth: Login
  Auth-->>Web: Access + rotating refresh tokens
  Web->>Gateway: Scoped API request + access token
  Gateway->>Owner: Public route
  Owner->>Auth: Current identity/session validation
  Owner->>Owner: Current school/enrollment/resource authorization
  Owner-->>Web: Minimized authorized response
  Web->>Gateway: Refresh expired access
  Gateway->>Auth: Rotate exact refresh token
  Auth->>Auth: Atomic consume predecessor / create successor
  Auth-->>Web: New token pair or safe rejection
  Note over Web,Gateway: no connection, 429, 502 or 503 on reload: retried after Retry-After (each wait at most 25 s, up to 4 tries), the unused refresh token is kept
```

```mermaid
sequenceDiagram
  actor Human
  participant Web
  participant Chat
  participant MCP
  participant Owner as Scheduling
  Human->>Web: Request lesson action
  Web->>Chat: Scoped message
  Chat->>MCP: Delegated preview arguments
  MCP->>Owner: Authorized preview
  Owner-->>MCP: Advisory preview, no business write
  MCP-->>Chat: Preview
  Chat->>Chat: Store exact arguments, digest and 5-minute expiry
  Chat-->>Web: Preview to review
  Human->>Web: Review exact details and explicitly confirm
  Web->>Chat: Exact preview/fingerprint/operation consent
  Chat->>Chat: Expiry, session, chain, integrity and replay checks
  Chat->>MCP: Repeat the preview (a difference ends in 409 PREVIEW_STALE)
  Chat->>MCP: Confirmed action delegation
  MCP->>Owner: Exact confirmed action
  Owner->>Chat: Was this exact action confirmed?
  Chat-->>Owner: Confirmation evidence
  Owner->>Owner: Current rules/resources and atomic reservations
  Owner-->>MCP: Committed / rejected
  MCP-->>Chat: Owner receipt
  Chat-->>Web: Authoritative outcome (or Unknown, settled later by recovery)
```

Confirmed lesson actions (US-019) are switched by `ConfirmedLessonActionsEnabled` in Authentication, Chat, MCP and Scheduling; the setting defaults to on in each service. Authentication additionally issues delegated tokens only with `Authentication:Delegation:Enabled`, which defaults to off, so the assistant as a whole must be enabled per deployment. The local stack enables delegation and turns confirmed actions on in Authentication in e2e mode. Chat's switch answers 503 `LESSON_ACTIONS_DISABLED`; if only Authentication, MCP or Scheduling has it off, the execution is refused downstream and Chat records the outcome as `Unknown` (`EXECUTION_OUTCOME_UNKNOWN`), which recovery settles. A conversation uses confirmed actions only with the execution profile ConfirmedLessonActionsV1. Replicated delegation policies remain synchronized; no shared business-logic library is introduced. Audience, school/session binding, delegation chain, expiry, exact payload, human consent, replay and idempotency remain server responsibilities.

## Scheduling, learning and documents

Editable Draft Input Set â†’ immutable validated request â†’ unconfirmed proposal â†’ revalidation â†’ atomic confirmation. Hard legal and school rules cannot be weakened by soft preferences. Timeout is distinct from proven infeasibility. Availability reads never reserve resources. PostgreSQL protects commit races.

School owns enrollment/group/programme association and its durable Scheduling gate. Learning revalidates that association before pinning the exact programme version. Partial failures remain pending/rejected and recover using the same operation identity. The UI verifies both authoritative outcomes.

Physical completion, validated teaching facts and credited training are separate. Practical credit is zero until instructor and student confirm the same current version. A party that has confirmed a version can neither confirm it again nor dispute it (409 `CONFIRMATION_NOT_PENDING`); a wrong record is corrected by a new version, which asks both parties again. Corrections/disputes invalidate obsolete confirmation/readiness. Theory uses historical rosters, not current membership. Automated readiness and human approval are separate; historical review echoes the authoritative invalidation timestamp.

Document states distinguish Prepared, human-reviewed, PublishedReview and PublishedReady. Immutable artifacts trace to evidence snapshots. Manual external reporting records an administrator declaration, not Regitra acknowledgement. No direct Regitra integration exists.

## Runtime and limitations

The isolated local runtime contains PostgreSQL 17, Azurite, ClamAV, all APIs over HTTPS and the synthetic model double; in e2e mode it adds the Service Bus Emulator with its SQL dependency and the synthetic mail doubles. Broker publication, outboxes and several workers are off in the services' own settings and are switched on by the local configuration. Generated Compose, broker settings, credentials, certificates and volumes remain outside repositories. Service READMEs describe their runtime dependencies and configuration.

The deployed runtime is one Azure VM (Ubuntu 24.04, Austria East) that runs the same containers with Docker Compose behind Caddy, with Azure Database for PostgreSQL Flexible Server and Azure OpenAI in Poland Central, Azure Service Bus, Blob Storage, Key Vault and Application Insights ([diagram 04](assets/diagrams/04-azure-deployment.md)). The resources were created with Azure CLI commands (`infra/main.bicep` records the same configuration), the VM is deallocated between demonstrations, no alert rules or dashboards are configured, and logs reach Application Insights from six of the eleven services.

Synthetic local evidence does not establish production availability or GDPR/legal approvals; real-model quality and the cloud deployment have their own evidence (the AI Assistant evaluation and `Infrastructure/DEPLOYMENT.md`). Historical Foundry/fleet-maintenance descriptions remain proposals where they differ from this document. All measurable NFRs and governance gates require separate evidence.

## Implemented since 2026-11-30

- **Assistant.** The system prompt is loaded from versioned template files; the model can read the school schedule for an administrator and prepare bookings and moves of practical and theory lessons; the school audit names requester, channel and confirmer. Architecture and sequence: diagrams 10 and 11.
- **Vehicle deactivation Saga.** A deactivation refused for good after its block was acquired gives the block back (`CompensateFailedTransition`) and ends `Rejected`. Diagram 09.
- **Events.** School Management publishes `StudentAssignedToGroup`, `StudentRemovedFromGroup`, `TeacherAssignedToGroup` and `SchoolMembershipEnded`; no service subscribes to them yet. Scheduling events carry the caller's correlation ID and trace context through the outbox (diagram 06 now holds for Scheduling as drawn).
- **Observability.** All eleven services export OpenTelemetry traces and metrics over OTLP, including Service Bus publish and process spans. Locally Jaeger (`http://localhost:16686`) receives OTLP directly and shows the traces; metrics are exported but not stored locally. In the Azure deployment an OpenTelemetry Collector forwards traces and metrics to Application Insights (diagram 07); logs are exported by six of the eleven services.
- **Mandatory rules** are imported from a versioned catalogue by the schema owner.
- **Capacity of the assistant path.** Authentication remembers a verified workload secret for ten minutes; the Gateway does not count the platform's own workloads against the per-address limit (`Gateway:WorkloadAddresses`).

Design choice worth knowing: Scheduling serializes every write transaction with one advisory lock (`pg_advisory_xact_lock` in `SchedulingStore`). It makes cross-school conflict checks trivially consistent and removes whole classes of races; the price is that write throughput of Scheduling is bounded by one transaction at a time. Reads are not affected.

## Implemented since 2026-12-02

- **Names of people for the school administrator.** School Management reads display names from User Management (`POST internal/v1/users/names`, workload scope `profiles.names.read`, requested in a separate token so that a deployment without it loses only the names) and answers `GET /schools/{id}/people` to a current administrator only; the school-wide enrollment list carries `studentName` for the administrator. Instructors, learners and a platform operator without membership see short references. No contacts are returned.
- **Identity holds (AC-087).** A hold on an enrollment blocks new allocations only (booking, rescheduling, previews, planning, availability); reading and completing existing lessons continue. Only an administrator is told `IDENTITY_UNRESOLVED`.
- **Readiness decision history (AC-064).** `GET /student-trainings/{id}/readiness-decisions` lists every decision with actor, time, reason, basis and later invalidation.
- **Instructor of a lesson.** The instructor named by the latest valid state of a lesson is connected to that learner for the record and progress, also without a group assignment. The school's `Assessor` permission is the school-wide assessor assignment (US-024).
- **Scheduling drafts.** Problems named by the owners (programme, references, period, vehicles) are kept with the draft as advice; the submission asks again. The cross-school reservation authority failing is 503 `RESERVATION_AUTHORITY_UNAVAILABLE`. Availability is a staff function.
- **Notifications.** Templates per audience (all, learners, instructors); administrators list recent notifications with their delivery state, without text or address.
- **Assistant audit.** Filtered by outcome, tool and operation; pages are bounded by the pair of request time and operation.
- **Time between containers.** Delegated tokens (MCP, token exchange) keep a strict expiry but accept a start up to 30 seconds ahead, like every other service; Chat never records a finish time before the start. Containers started together can briefly disagree about the time.
- **Rate limits.** The Gateway has 184 public routes (182 under `/api`, 2 under `/.well-known`) and limits per minute 300 requests per client address, 20 for the anonymous authentication routes per address (login, refresh, registration, challenges, OIDC) and 120 per signed-in user. Owners add their own limits: the Chat Backend accepts 20 messages per minute per user; Authentication 30 per minute per caller address on `/api/v1/auth/*` and 600 on `connect/token`; Learning Tracking 300 and Document Management 120 per user; MCP 120 per user; Scheduling limits availability searches per user and per school. Gateway timeouts: 30 s for APIs, 120 s for file transfer, 75 s for assistant messages (504 `UPSTREAM_TIMEOUT`).
- **Documents.** Generated journals and reports are read by administrators only; a learner reads their own published training contract.

