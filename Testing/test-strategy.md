# Test strategy

What is tested, at which level, with which tool, and what the tests do not prove. Figures are from the latest CI runs (2026-12-03/04) and the consolidated local run of 2026-12-03; the logs are in [proofs/](proofs/README.md). The entry page for the review is [README.md](README.md).

## Goals

1. Business rules are right: hours count only when both sides confirmed, a booking never breaks a rule or double-books, another school's data is never shown.
2. Services agree with each other: contracts, events and the two-phase changes between School Management, Scheduling and Vehicle Management.
3. A user can complete the main flows in the browser.
4. A regression is caught before it is merged.

## Levels

| Level | What it covers | Tools | Where |
|---|---|---|---|
| Unit | Business rules in the `.Business` projects against an in-memory store with a controllable clock: normal cases, boundaries, refusals, idempotent repeats, revision conflicts | NUnit or xUnit, depending on the service | `Vairas.<Service>.Tests`, category `Unit` |
| Integration | One service with its real PostgreSQL 17 database in a container: migrations, constraints, triggers, row-level security, roles, the HTTP pipeline, authentication and authorization (401, 403, 404), problem responses | Testcontainers, `WebApplicationFactory` | the same test projects |
| Multi-service | Several real services in one process talking over HTTP: Authentication, User Management, School Management, Scheduling, then Learning Tracking and Notifications | `FourServiceTests`, `FiveServiceTests`, `SixServiceTests` | Scheduling, Learning Tracking, Notifications |
| Contract | Gateway routes exist in the owners' OpenAPI; event payloads match their schemas; the assistant tool catalogue is identical in Chat and the MCP server; the delegation policy copies are byte-identical | `RouteContractTests`, `EventContractTests`, `sync-policy.py`, `import-contracts.py` | Gateway, Learning Tracking, MCP server |
| Broker | Outbox delivery, duplicates, ordering and dead-lettering against the Service Bus emulator | category `Broker`, run by `scripts/test-broker.ps1` | Learning Tracking, Notifications |
| Frontend unit and component | Pages and stores with mocked API clients: forms and validation, role-dependent behaviour, error and pending states | Vitest, Angular TestBed | `Frontend/src/**/*.spec.ts` (40 files, 196 tests) |
| End-to-end | The browser application against the full local stack: sign-in, schedule, planning, records, documents, the assistant with confirmation; three viewports and both themes | Playwright core under `node --test` | `Frontend/e2e` |
| Scenarios | The 19 main business flows through the gateway, as a client would call them, on the full stack with a mail catcher and a broker | `Backend/local/scenarios.py` | workspace tooling |
| Assistant | 12 reference dialogues and 10 concurrent conversations through the gateway | `Vairas.ChatBackend/scripts/eval-dialogues.py` | Chat |

The backend suites run 1305 tests in their CI workflows (the broker category excluded).

## What a test must contain

- Each rule has at least one test for the allowed case and one for the refusal, and the refusal test checks that nothing was written.
- A cross-tenant test accompanies every read and write that takes an identifier: the foreign identifier must answer `404`.
- A command test repeats the request with the same idempotency key and checks that the outcome is identical and nothing is duplicated.
- Time is a parameter: unit tests use a clock they control, including a clock that steps backwards.
- A defect found in a live run gets a test that fails before the fix.

## Coverage

Coverage is measured with coverlet for the backend and with V8 through Vitest for the frontend. The threshold is 70 % of lines per service; the build fails below it.

| Part | Lines |
|---|---|
| Backend, all services | 84.48 % (lowest service 77.18 %, highest 99.14 %) |
| Frontend | 74.80 % |

Migrations and test assemblies are excluded by each service's `coverage.runsettings`. Coverage is a floor, not a target: the review criterion is the list above.

## Test data

All data is synthetic. Unit tests build their world in memory (`TestWorld` in each test project). Integration tests create a database per test class and seed through the public API or the owner connection. The scenarios create a school, its people and its resources through the gateway. No test uses a real person's data, and the services refuse real-person processing without an explicit configuration switch.

## Automation

Each of the 12 code repositories has `.github/workflows/ci-cd.yml`, which runs on every push and pull request on a clean Ubuntu runner:

- backend services: `scripts/verify.ps1` — restore with the vulnerability audit, build, check that the EF model has no pending migration, unit tests with the 70 % line-coverage gate on the business assemblies, PostgreSQL integration tests in Testcontainers. The sibling repositories are cloned next to the service, so the multi-service and contract tests run too;
- Vehicle Management: build and all tests with coverage collection (the 70 % gate is not yet enforced there);
- frontend: Prettier check, ESLint, Vitest with the 70 % line threshold, production build.

Test results (TRX) and coverage (cobertura, LCOV/HTML for the frontend) are uploaded as build artifacts. Only after `verify` passes on `main` does the `image` job publish the container image to GitHub Container Registry. The end-to-end and scenario runs need the full stack and run locally or on an opt-in self-hosted runner.

## What the tests do not prove

- The assistant was exercised with a deterministic model double. Behaviour with a real language model — answer quality, latency, resistance to manipulation — has a prepared procedure (`AI Assistant/evaluation.md`) but no run.
- There are no load tests; the performance targets of the business analysis are unverified.
- Backup and restore, and a usability study, have not been carried out.
- The multi-service tests are skipped when the sibling repositories are not checked out; the CI clones them, a single-repository local run without them does not include those tests.
- The mandatory scheduling rules in the tests are a synthetic catalogue, not the legal values.
