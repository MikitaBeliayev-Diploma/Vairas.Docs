# Getting started

Vairas is eleven services behind one gateway. Every public operation is reached through the gateway at one origin and is described by an OpenAPI contract in [Api](../Api/); the same contracts are rendered as a readable [HTTP reference](../reference/README.md). Events are in [Async Api](<../Async Api/>), the assistant's tools in [mcp](../mcp/README.md).

This guide starts the system locally, signs a user in and makes the first calls. It uses synthetic data only.

## What runs where

| Part | Local address | Notes |
|---|---|---|
| Gateway (all public routes) | `https://localhost:7000` | routes `/api/v1/...` to the owning service, applies rate limits |
| Web application | `https://localhost:4200` | `npm start` in `Frontend` |
| Services | `https://localhost:7001`–`7900` | reachable directly only for diagnostics; clients use the gateway |
| Traces | `http://localhost:16686` | Jaeger UI of the local OpenTelemetry collector |

The service-to-service routes under `/internal/v1/...` are not published by the gateway. They require a workload token and are documented for completeness.

## 1. Start the system

Prerequisites: Docker Desktop, .NET SDK 10, Python 3, Node.js 22.

From the `Backend` folder of the workspace:

```powershell
py -3 local/stack.py start
```

The launcher builds the eleven services, creates one PostgreSQL database per service with separate owner and runtime roles, applies the migrations, starts the Service Bus emulator, a mail catcher and the trace collector, and waits until every service answers its readiness probe. It ends with `All local APIs ready. Gateway: https://localhost:7000`. The development certificate authority is written to `local/.state/localhost.crt`.

Stop everything with `docker compose -f local/.state/compose.json down`.

## 2. Create synthetic data

```powershell
py -3 local/scenarios.py --reuse-stack
```

This walks through the main business flows through the gateway — registration and e-mail verification, a school with a branch, a group, teachers, learners and a vehicle, a programme, a planned and confirmed schedule, practical records, readiness, an assessment, documents and the assistant — and prints one `PASS` line per flow. The accounts it created (e-mail, password, identifiers) are saved in `local/.state/scenario-state.json` under the keys `administrator:credentials`, `teacher:credentials` and `student:credentials`.

## 3. Sign in

```powershell
$ca = "local/.state/localhost.crt"
$state = Get-Content local/.state/scenario-state.json -Raw | ConvertFrom-Json
$login = $state.'administrator:credentials' | ConvertTo-Json
$tokens = curl.exe -s --cacert $ca -X POST https://localhost:7000/api/v1/auth/login `
  -H "Content-Type: application/json" -d $login | ConvertFrom-Json
$auth = "Authorization: Bearer $($tokens.accessToken)"
```

The answer contains an access token valid for 15 minutes, a refresh token, and the identity and session identifiers. Every later call carries the access token; `POST /api/v1/auth/refresh` exchanges the refresh token for a new pair.

## 4. Make the first calls

```powershell
# Who am I
curl.exe -s --cacert $ca https://localhost:7000/api/v1/users/me -H $auth

# The schools I belong to, with my role in each
curl.exe -s --cacert $ca https://localhost:7000/api/v1/users/me/schools -H $auth
```

Almost every other operation is scoped to a school: the school identifier is part of the path or the `schoolId` query parameter, and the service checks the caller's membership in that school on every request. A resource of another school answers `404`, never `403`, so its existence is not revealed.

A command that changes data needs an `Idempotency-Key` header with a new UUID. Repeating the request with the same key returns the first outcome instead of executing again; that makes a retry after a timeout safe.

## 5. Read an error

Errors use one shape (RFC 9457 problem details) with a stable machine `code` and a `correlationId` that also appears in logs and traces:

```json
{ "title": "The requested time is not available.", "status": 409, "code": "RESOURCE_CONFLICT", "reason": "RESOURCE_UNAVAILABLE", "correlationId": "…" }
```

Decide on `code`, not on the text; where the answer has a `reason`, it names the exact cause within that kind of refusal. The codes and how to react to each status are in [errors and reliability](errors-and-reliability.md).

## Continue

- [Profile integration](profile-integration.md) — step by step: sign in, create a profile, read it, update it with concurrency protection.
- [Booking integration](booking-integration.md) — step by step: find a free slot and book a lesson, directly and through the assistant with a confirmation.
- [Security](security.md), [errors and reliability](errors-and-reliability.md), [versioning](versioning.md).
- Contracts are validated with Redocly (`redocly.yaml` in the documentation root) and generated from the services' own exports by `tools/publish_openapi.py`; see the [contract index](../README.md).
