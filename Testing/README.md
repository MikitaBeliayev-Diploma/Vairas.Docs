# Vairas automated tests — criterion materials

**Start here.** Vairas is split into 13 repositories in the GitHub organisation
[MikitaBeliayev-Diploma](https://github.com/MikitaBeliayev-Diploma): 11 backend services, the Angular frontend and this
documentation repository. Every code repository has its own tests and its own CI workflow; this page gathers all of
them in one place, so this folder (`Vairas.Docs/Testing`) is the only place you need to look at.

| Document | Contents |
|---|---|
| this page | requirements → evidence, all repositories with test counts, coverage and CI runs, how to run, where the reports are |
| [test-strategy.md](test-strategy.md) | test levels, tools, rules every test follows, test data, known gaps with justification |
| [proofs/](proofs/README.md) | logs of the consolidated coverage run, the 19 full-stack scenarios and the browser end-to-end run |

No keys or passwords are stored in any repository. Tests use synthetic data only; databases are throw-away
PostgreSQL containers started by Testcontainers.

## Requirements → evidence

| Requirement | Evidence | Where to look |
|---|---|---|
| **Unit tests for core business logic, common and edge cases** | Unit tests (category `Unit`, counts per service in the table below) on the `.Business` / `.Domain` projects of every service, run against an in-memory store and a controllable clock: allowed case and refusal for each rule, boundaries, idempotent repeats, revision conflicts, a clock that steps backwards | e.g. [Scheduling tests](https://github.com/MikitaBeliayev-Diploma/Vairas.Scheduling/tree/main/Vairas.Scheduling.Tests): `BusinessTests.cs`, `IndependentRuleTests.cs`, `ClockRegressionTests.cs`, `RuleEngineRegressionTests.cs` |
| **Integration tests: API endpoints** | `WebApplicationFactory` hosts each service's real HTTP pipeline; requests go through routing, validation, problem responses | category `Integration` in every `Vairas.<Service>.Tests`; Gateway: `RouteContractTests` (every gateway route exists in the owner's OpenAPI) |
| **Integration tests: database** | real PostgreSQL 17 in a container: EF migrations, constraints, triggers, row-level security, database roles; the CI also checks that the EF model has no pending migration | `PostgresTests.cs`, `PostgresFixture.cs` in each service |
| **Integration tests: authentication / authorization** | real JWTs from Authentication; 401 without a token, 403 for a wrong role, 404 for another school's identifier (cross-tenant), delegated assistant tokens limited to read tools | `ForeignRejectionTests.cs`, `LessonActionPolicyTests.cs` (Scheduling), Authentication and User Management test projects, MCP `ConfirmedActionPolicyTests` |
| Multi-service and contract tests | several real services in one process over HTTP (`FourServiceTests`, `FiveServiceTests`, `SixServiceTests`); event payloads against AsyncAPI schemas (`EventContractTests`); broker delivery against the Service Bus emulator (category `Broker`) | Scheduling, Learning Tracking, Notifications, MCP server |
| **UI tests (component and e2e)** | **component/unit:** 196 Vitest + Angular TestBed tests in 40 spec files (forms, validation, role-dependent behaviour, error and pending states). **e2e:** Playwright against the full local stack — 10 browser scenarios (sign-in, administration, schedule, records, assistant booking with confirmation, three viewports and both themes) | [Frontend `src/**/*.spec.ts`](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend), [`e2e/live.spec.mjs`](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend/blob/main/e2e/live.spec.mjs), [`e2e/theme.spec.mjs`](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend/blob/main/e2e/theme.spec.mjs); run log [proofs/logs/r18-12-fe-e2e-after-logins.txt](proofs/logs/r18-12-fe-e2e-after-logins.txt) — 9 passed, 1 skipped, 0 failed |
| **≥ 70 % code coverage with a report** | backend **86.0 %** of lines over all 11 services (lowest 77.18 %); frontend **74.8 %** of lines | table below; per-repository reports in `docs/coverage/` of each repository |
| **All tests run in CI** | all 12 code repositories run `.github/workflows/ci-cd.yml` on every push and pull request; build, unit tests with the 70 % gate, PostgreSQL integration tests; frontend: Prettier, ESLint, Vitest with coverage gate, production build. Latest runs are all green (links below) | the Actions tab of each repository |
| Full business flows | 19 end-to-end business scenarios through the gateway on the full stack (mail catcher, Service Bus emulator, model double) — 19 of 19 passed | [proofs/logs/r18-10-scenarios-after-start.txt](proofs/logs/r18-10-scenarios-after-start.txt), source `Backend/local/scenarios.py` |

## Repositories, test counts, coverage and CI

Test counts are from the latest green CI run of each repository (2026-12-03/04; DocumentManagement and Notifications
2026-12-25, after their code was restructured into `Domain.Tests`, `Business.Tests` and `Tests`). Line coverage is the
consolidated measurement of all test projects of the service with coverlet
([log](proofs/logs/r18-05-coverage-aggregate.txt); the two restructured services were measured again, their numbers
are in `docs/coverage` of each repository, and the backend total is recomputed with them);
the CI gate column is the unit-test line coverage of the business assemblies that the CI enforces at ≥ 70 %.

| Repository | Tests in CI | Line coverage (all tests) | CI gate: unit coverage of business logic | Latest CI run | Coverage report |
|---|---:|---:|---|---|---|
| [Vairas.Authentication](https://github.com/MikitaBeliayev-Diploma/Vairas.Authentication) | 186 (127 unit + 59 integration) | 86.86 % | Business 94.25 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.Authentication/actions/runs/47270039315) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.Authentication/tree/main/docs/coverage) |
| [Vairas.UserManagement](https://github.com/MikitaBeliayev-Diploma/Vairas.UserManagement) | 101 (54 + 47) | 82.10 % | Business 93.39 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.UserManagement/actions/runs/47270050623) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.UserManagement/tree/main/docs/coverage) |
| [Vairas.SchoolManagement](https://github.com/MikitaBeliayev-Diploma/Vairas.SchoolManagement) | 163 (134 + 29) | 80.57 % | Business 89.40 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.SchoolManagement/actions/runs/47270061336) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.SchoolManagement/tree/main/docs/coverage) |
| [Vairas.Scheduling](https://github.com/MikitaBeliayev-Diploma/Vairas.Scheduling) | 171 (143 + 28) | 86.53 % | Business 91.10 %, Domain 94.65 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.Scheduling/actions/runs/47270056368) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.Scheduling/tree/main/docs/coverage) |
| [Vairas.VehicleManagement](https://github.com/MikitaBeliayev-Diploma/Vairas.VehicleManagement) | 62 | 82.42 % | measured in CI: 76.24 % total, Business 93.59 % (no failing gate, see gaps) | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.VehicleManagement/actions/runs/47270072413) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.VehicleManagement/tree/main/docs/coverage) |
| [Vairas.LearningTracking](https://github.com/MikitaBeliayev-Diploma/Vairas.LearningTracking) | 116 (98 + 18) | 84.70 % | Business 96.37 %, Domain 100 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.LearningTracking/actions/runs/47270066636) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.LearningTracking/tree/main/docs/coverage) |
| [Vairas.DocumentManagement](https://github.com/MikitaBeliayev-Diploma/Vairas.DocumentManagement) | 376 (324 + 51 + 1) | 88.22 % | Business 98.45 %, Domain 94.07 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.DocumentManagement/actions/runs/51837991486) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.DocumentManagement/tree/main/docs/coverage) |
| [Vairas.Notifications](https://github.com/MikitaBeliayev-Diploma/Vairas.Notifications) | 213 (169 + 42 + 2) | 88.17 % | Business 98.22 %, Domain 97.43 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.Notifications/actions/runs/51860128540) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.Notifications/tree/main/docs/coverage) |
| [Vairas.ChatBackend](https://github.com/MikitaBeliayev-Diploma/Vairas.ChatBackend) | 103 (64 + 27 + 12) | 89.68 % | Business 87.94 %, Domain 83.60 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.ChatBackend/actions/runs/47259385397) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.ChatBackend/tree/main/docs/coverage) |
| [Vairas.McpServer](https://github.com/MikitaBeliayev-Diploma/Vairas.McpServer) | 98 (84 + 14), plus contract runs of 7 sibling suites | 77.18 % | Business 90.21 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.McpServer/actions/runs/47270032903) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.McpServer/tree/main/docs/coverage) |
| [Vairas.Gateway](https://github.com/MikitaBeliayev-Diploma/Vairas.Gateway) | 138 (137 + 1 service test) | 99.14 % | whole gateway 98.98 % | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.Gateway/actions/runs/47270045024) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.Gateway/tree/main/docs/coverage) |
| **Backend total** | **1727** | **86.0 %** (about 20 400 of 23 700 lines) | every service ≥ 70 % | | |
| [Vairas.Frontend](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend) | 196 component/unit tests (40 files); 10 e2e scenarios run locally | **74.80 %** lines, 72.57 % statements | Vitest threshold 70 % lines | [green](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend/actions/runs/47227767067) | [docs/coverage](https://github.com/MikitaBeliayev-Diploma/Vairas.Frontend/tree/main/docs/coverage) (HTML: `docs/coverage/html/index.html`); CI artifact `frontend-coverage` |

Every CI run also uploads the TRX test results and the cobertura coverage XML as a build artifact
(`vairas-<service>-verification`), so the numbers can be checked from the run page.

## How to run the tests

Requirements: .NET SDK 10, Docker (PostgreSQL tests start a throw-away container), PowerShell 7 for the scripts,
Node.js 22 for the frontend.

**One backend service** (from its repository root, e.g. `Vairas.Scheduling`):

```powershell
dotnet test Vairas.Scheduling.slnx                     # unit + PostgreSQL integration tests
./scripts/verify.ps1                                    # exactly what CI runs: build, migrations check, unit tests with the 70 % gate, integration tests
./scripts/verify.ps1 -SkipIntegration                   # without Docker: unit tests with the coverage gate only
dotnet test Vairas.Scheduling.slnx --collect:"XPlat Code Coverage" --settings coverage.runsettings --results-directory TestResults   # raw cobertura XML
```

Some test projects reference sibling services (multi-service tests); clone all repositories side by side in one
`Backend` folder, as the CI does. Without the siblings those tests are skipped.

**All backend services with consolidated coverage** (from the `Backend` folder with all services checked out):

```powershell
py -3 local/coverage.py --filter "TestCategory!=Broker" --threshold 70
```

**Frontend** (from `Vairas.Frontend`):

```powershell
npm ci
npm test                  # component/unit tests (Angular + Vitest)
npm run test:coverage     # coverage with the 70 % line threshold; report in coverage/vairas
npm run test:theme        # Playwright: three viewports and both themes (needs the dev server on https://localhost:4200)
npm run test:e2e          # Playwright live scenarios (needs the local backend stack, see Backend/local/README.md)
```

**Full-stack business scenarios**: `Backend/local/Run-Scenarios.ps1` starts the whole stack in Docker and runs the 19
scenarios through the gateway.

## Known gaps

Details and justification are in [test-strategy.md — what the tests do not prove](test-strategy.md#what-the-tests-do-not-prove).

- The browser e2e suite and the 19 full-stack scenarios need the whole stack (11 services, PostgreSQL, Service Bus
  emulator, mail catcher) and run locally; in GitHub Actions they are an opt-in job for a self-hosted runner. Their logs
  are in [proofs/](proofs/README.md).
- Broker tests (category `Broker`) need the Service Bus emulator and are excluded from the hosted CI runs.
- Vehicle Management's workflow runs all tests with coverage but does not yet fail the build below 70 %; its measured
  coverage is 76.24 % in CI and 82.42 % in the consolidated run.
- No load tests.
