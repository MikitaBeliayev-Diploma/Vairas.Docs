# Communication contracts

Contracts are organized by communication type:

Start with [Getting Started](guides/getting-started.md), the [HTTP reference](reference/README.md), [profile tutorial](guides/profile-integration.md) and [booking tutorial](guides/booking-integration.md).

The reviewed package contains 12 OpenAPI documents (including a checked consumer view), 7 AsyncAPI documents, 22 JSON event envelopes and 10 MCP tool definitions (7 offered to the model, 3 server-only). See [security](guides/security.md), [reliability](guides/errors-and-reliability.md) and [versioning](guides/versioning.md). Getting Started explains contract review and backend integration prerequisites. This directory contains documentation and contracts; executable validation tools and dependencies are maintained outside the documentation repository.

| Folder | Content |
|---|---|
| [Api](Api/) | Synchronous REST/HTTP contracts in OpenAPI 3.1 |
| [Async Api](<Async Api/>) | Asynchronous event contracts in AsyncAPI 3.0, event catalog and JSON examples |
| [mcp](mcp/) | MCP contract scope and tool-definition status |

## Synchronous API

- [Authentication](Api/authentication.openapi.yaml) — identity lifecycle and token/session interfaces
- [Chat Backend](Api/chat.openapi.yaml) — conversations, exact human approvals and restricted audit
- [Operational probes](Api/operations.openapi.yaml) — health endpoint contract
- [Document Management](Api/document-management.openapi.yaml)
- [Learning Tracking](Api/learning-tracking.openapi.yaml)
- [Notifications](Api/notifications.openapi.yaml)
- [Scheduling internal](Api/scheduling-internal.openapi.yaml)
- [Scheduling](Api/scheduling.openapi.yaml)
- [School Management](Api/school-management.openapi.yaml)
- [User Management](Api/user-management.openapi.yaml)
- [User Management dependencies](Api/user-management-dependencies.openapi.yaml)
- [Vehicle Management](Api/vehicle-management.openapi.yaml)
- [Vehicle state Saga REST contracts](Api/docs/ADR-007-saga-rest-contracts.md)

## Asynchronous API

- [Document Management](<Async Api/document-management.asyncapi.yaml>)
- [Learning Tracking](<Async Api/learning-tracking.asyncapi.yaml>)
- [Notifications](<Async Api/notifications.asyncapi.yaml>)
- [Scheduling](<Async Api/scheduling.asyncapi.yaml>)
- [School Management](<Async Api/school-management.asyncapi.yaml>)
- [User Management](<Async Api/user-management.asyncapi.yaml>)
- [Vehicle Management](<Async Api/vehicle-management.asyncapi.yaml>)
- [Integration event catalog](<Async Api/docs/EVENT_CATALOG.md>)
- [22 JSON event examples](<Async Api/examples/>)

## Publication and validation

The published OpenAPI documents in `Communication/Api` are **built from the contracts the services export** — one source of truth:

1. Each service writes `Backend/Vairas.<Service>/api/<name>.openapi.json` from its running application in its own tests.
2. `py -3 tools/publish_openapi.py` adds what a generator cannot know — licence, described server, tag descriptions and, for every operation, a request example, a success-response example and one error-response example — and writes the JSON and YAML documents here. Every example is validated against its schema; curated examples live in `tools/examples/<service>.yaml`.
3. `py -3 tools/publish_openapi.py --check` fails when a published document differs from what the current exports produce.

Validation on **2026-11-30** with Redocly CLI **1.34.3**, rule set `recommended` (configuration: `redocly.yaml`):

```
npx @redocly/cli@1.34.3 lint Communication/Api/*.openapi.yaml
```

| Result | Count |
|---|---|
| Documents | 12 |
| Errors | 0 |
| Operations | 241 in the nine service contracts and the shared probes — all with `operationId` and `summary`. Counting every document gives 256 path-and-method pairs: `scheduling-internal` repeats 12 internal operations of `scheduling`, and `user-management-dependencies` is a consumer view of 3 operations owned by Authentication and School Management |
| Request examples | 127 of 127 JSON request bodies |
| Success-response examples | 236 of 241 (the remaining operations return a file, a non-JSON document or the plain-text probes) |
| Error-response examples | 237 of 241 (the two probes and the two public OpenID documents, discovery and JWKS, have none) |
| Warnings | 6 — explained below |

The operation and example counts were recounted from the published documents on 2026-12-22; the lint result (errors, warnings) is that of 2026-11-30.

Remaining warnings, kept deliberately:

- `operation-4xx-response` (4): the OpenID discovery document, the JWKS document and the two health probes are public, parameterless reads with no client-error outcome.
- `no-ambiguous-paths` (2): `/internal/v1/vehicle-blocks/by-operation/{operationId}` and `/internal/v1/vehicle-blocks/{blockId}/release` differ by a literal segment and by HTTP method; the router resolves them unambiguously.

Two rules are switched off in `redocly.yaml` with the reason stated there: `no-server-example.com` (the documents describe the local stack) and `no-unused-components`.

`operations.openapi.yaml` and `user-management-dependencies.openapi.yaml` are hand-written. Specification validation does not establish live service behaviour or authorization; that is covered by the service tests and the local scenarios.

[Profile integration](guides/profile-integration.md) starts with user-token acquisition before the implemented profile calls; Authentication is implemented and reached through the gateway of the running stack.

## Implementation coverage

The current Backend checkout contains all 11 HTTP services: Authentication, User Management, School Management, Scheduling, Vehicle Management, Learning Tracking, Notifications, Document Management, Chat Backend, MCP Server and Gateway. Local Compose readiness and a synthetic end-to-end scenario through Gateway passed on 2026-11-25. That scenario exercised Service Bus emulator delivery, local Gmail double, practical record confirmation, assessment notification, read-only MCP tools, Chat with a local Azure OpenAI wire double, and deactivation reviews. The local model double made no cloud call. The Azure deployment was verified separately on 2026-12-04 (`Infrastructure/DEPLOYMENT.md`): all 11 services ready in `Production`, the assistant answering through Azure OpenAI with MCP tool data, and integration events delivered over Azure Service Bus. In that deployment Authentication sends its codes through Gmail SMTP; external e-mail delivery of Notifications is switched off there and remains unverified. Test results are in `Backend/local/evidence/` and should be read with their run timestamps.

School and Vehicle eligibility coordination uses synchronous owner APIs. School and Learning publish selected integration events; Scheduling consumes UserDeactivated and publishes lesson events. See the event catalog for the exact current consumers.

User Management's [dependency view](Api/user-management-dependencies.openapi.yaml) describes the interfaces it consumes. MCP input/output schemas and REST mappings are in [tools.json](mcp/tools.json). AsyncAPI channel addresses are logical event addresses; broker provisioning and deployment are separate from these interface definitions.

[Architecture overview](<../Microservices architecture/README.md>)

## Scheduling implementation update — 2026-11-24

[Explicit contract amendments](Api/docs/scheduling-implementation.md) identify changes from the archived proposal, including removal of classrooms, exact replay and the new `LessonParticipantsChanged` event. The database [implementation extension](../Database/scheduling/docs/implementation.md) preserves D-044/G-01 and records migration 003. School HTTP contracts are re-exported from the tested application; activation requires its current configuration and migration/grants.
