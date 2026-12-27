# Errors, concurrency and delivery

## Error format and recovery

Business APIs document `application/problem+json`: `title`, numeric HTTP `status`, stable `code`, and `correlationId`; optional `type`, `instance`, `reason`, validation `errors` and rejected `operation` add context. Health probes return plain text instead. OAuth token error conventions are a provider integration decision; the current expected provider view documents a problem response but clients rely only on non-success status.

| HTTP | Implemented User Management examples | Client action |
|---|---|---|
| 400 | `VALIDATION_FAILED` | Correct the request; do not replay the same invalid command |
| 401 | `AUTHENTICATION_REQUIRED`, `INVALID_IDENTITY`, `SESSION_INVALID` | Authenticate again or restore current session admission |
| 403 | `ACCESS_DENIED` | Obtain the required workload scope or current business authority; no privilege escalation |
| 404 | `NOT_FOUND` | Check identity/resource scope; do not enumerate foreign resources |
| 409 | `REVISION_CONFLICT`, `IDEMPOTENCY_KEY_REUSED`, `RESOURCE_CONFLICT`, `PROFILE_EXISTS` | Refetch/reconcile; changed intent needs a new operation ID |
| 415 | `HTTP_ERROR` | Send a documented JSON request Content-Type |
| 422 | `CONFIRMATION_REQUIRED`, `CONFIRMATION_INVALID`, `CONFIRMATION_EXPIRED` | Obtain exact current approval; never invent consent |
| 503 | `DEPENDENCY_UNAVAILABLE` | Restore authority and reconcile mutations before retrying |
| 500 | `INTERNAL_ERROR` | Preserve correlation ID; investigate and reconcile |

Every service returns the same problem shape with its own stable codes; the codes of each operation are listed in the HTTP reference. Learning Tracking, School Management, Scheduling and Chat answer on their public routes (`/api/v1`) with the code of the kind of refusal — `VALIDATION_FAILED`, `ACCESS_DENIED`, `NOT_FOUND`, `RESOURCE_CONFLICT`, `BUSINESS_RULE_REJECTED`, `DEPENDENCY_UNAVAILABLE`, in School Management `RESOURCE_GONE` for an invitation that is no longer open (410) and in Scheduling `OPERATION_PENDING` for a command whose outcome is still being settled (202, reason `RECONCILIATION_PENDING`) — state the reason in `title` and send the stable code of that reason as `reason`, for example `"code": "RESOURCE_CONFLICT", "reason": "THEORY_RECORD_EXISTS"`. A client that acts on one refusal and not on another of the same kind compares `reason`; `title` and `detail` are text for a person and are never parsed (RFC 9457). The service-to-service routes of Learning Tracking, School Management and Scheduling (`/internal/v1`) carry no `reason`: there `code` is the code of the reason itself, such as `PROGRAMME_VERSION_UNVERIFIED` or `IDENTITY_UNRESOLVED`, because Scheduling stores that code with a planning request and passes it on. School Management and Scheduling answer a failure of their database with 500 `INTERNAL_ERROR`; they no longer have `RETRY_REQUIRED` or `DATABASE_UNAVAILABLE`, so a command that fails this way has an unknown outcome and is looked up by its operation identity. User Management response lists and examples are operation-specific: reads have no revision/idempotency or human-confirmation errors; public writes have no MCP-confirmation errors. Bootstrap can reject an inactive target with 422 `USER_INACTIVE`. Problem details must not expose other schools' identifiers, database messages or secrets.

## Idempotency and revisions

User Management uses a UUID `Idempotency-Key` and a canonical command fingerprint bound to the actor/workload/channel and exact fields. Identical retries return the recorded outcome after current admission checks. Different payloads with the same key conflict. A create can return 201 again on a completed identical replay; `ALREADY_EXISTS` role reuse returns 200. Receipt `code` is `APPLIED` for an ordinary successful mutation. Fetch the resource to obtain its current state.

Profile revision is a positive integer for update/deactivation. Creation requires expectedRevision to be null/absent. Student profile creation forbids school and invitation; staff roles require them. Unknown JSON members are rejected. Nullable contact fields remain required JSON properties for ProfileRequest.

Scheduling request revision freezes input/proposal identity. Lesson concurrency revision, practical fact version, practical aggregate revision and event aggregateVersion are separate counters. Confirming a stale proposal must not silently update its basis. Current resources, verified legal rules and global reservations are rechecked atomically at commit. Intervals use UTC instants; school-local planning dates use Europe/Vilnius and require DST-aware conversion.

An ambiguous commit is not a rollback. Scheduling commands return/retain `ReconciliationPending`; query by the same operation identity and keep protective reservations while uncertain. Vehicle Saga must block first, then reduce availability; activate first, then release a block. Unknown outcomes must never trigger unsafe compensation.

## Events and notifications

See the [event catalog](<../Async Api/docs/EVENT_CATALOG.md>). Producer/consumer AsyncAPI views share identical payload schemas and headers; `.v1` is the logical event address version. Azure Service Bus uses a physical topic per producer family, with filtered service subscriptions. Transport `Subject`/application properties, payload and business identity remain distinct.

At-least-once delivery requires consumer Inbox/deduplication and monotonic aggregate revisions. Outbox change and business change must commit locally together. A redelivery with the same eventId is not a second business fact; a later record revision supersedes previous credit. Retry transient failures with bounded backoff; poison messages go to DLQ for investigation. The consumers listed in the event catalog are implemented.

Five services publish through their Outbox: User Management, School Management, Scheduling, Vehicle Management and Learning Tracking. User Management's Azure SDK adapter sets MessageId, Subject and correlation/application properties. The local stack uses the Service Bus emulator; delivery over Azure Service Bus (a lesson event reaching Notifications) was verified on the deployed environment on 2026-12-04 (`Infrastructure/DEPLOYMENT.md`).

Notifications supports `Pending`, `Sending`, `Sent`, `Failed`, `Cancelled`, `DeliveryUnknown`. `Sent` means provider acceptance. `DeliveryUnknown` requires reconciliation and provider idempotency evidence before retry; do not send a duplicate blindly. Current DB policy restricts notification intents to Scheduling/LearningTracking. The legacy MaintenanceScheduled subscription conflicts with that policy and remains a documented optional-design gate.

## Lists, pagination and limits

Existing list responses are arrays; cursor pagination is not implemented or guaranteed. Consumers must not assume `nextCursor`, totals or stable snapshot semantics. Availability and personal lesson queries require bounded `from`/`to` intervals: Scheduling rejects a window longer than 31 days with `QUERY_WINDOW_EXCEEDED` and a lesson list of more than 1000 rows with `RESULT_LIMIT_EXCEEDED`.

The gateway enforces fixed one-minute windows: 300 requests per client address, 20 for the anonymous authentication routes per address and 120 per signed-in user. A rejected request is answered with 429 `RATE_LIMITED` and `Retry-After`; owners add their own limits, and Authentication counts its 30 per minute by the client address the gateway forwards (see the [implemented architecture](<../../Microservices architecture/IMPLEMENTED-ARCHITECTURE.md>)). Clients should apply bounded retry budgets and avoid automatic mutation retries without reconciliation. The limits are configured values; no load test has measured them.
