# Test run logs

Logs of the runs that need the full local stack and therefore are not part of the hosted CI. All data in them is
synthetic.

| Log | What it shows | Result |
|---|---|---|
| [r19-01-coverage-aggregate.txt](logs/r19-01-coverage-aggregate.txt) | consolidated line and branch coverage of all 11 backend services (coverlet, all test projects of each service, broker category excluded), measured 2026-12-25 to 2026-12-27 after the services were restructured | 83.79 % lines, every service ≥ 72 % |
| [r18-05-coverage-aggregate.txt](logs/r18-05-coverage-aggregate.txt) | the same measurement of 2026-12-03, before the restructuring (kept for history; line counts are not comparable) | 84.48 % lines, every service ≥ 77 % |
| [r18-10-scenarios-after-start.txt](logs/r18-10-scenarios-after-start.txt) | 19 business scenarios through the gateway on the full stack: registration, schools, bookings, learning records, Service Bus events, notifications, documents, assistant confirmations, expired previews | 19 of 19 passed |
| [r18-12-fe-e2e-after-logins.txt](logs/r18-12-fe-e2e-after-logins.txt) | Playwright browser scenarios against the full stack (`Frontend/e2e/live.spec.mjs`) | 9 passed, 1 skipped (no remaining training demand for the dedicated learner), 0 failed |
| [fe-e2e-2026-12-28.txt](logs/fe-e2e-2026-12-28.txt) | The same scenarios on a fresh dataset on 28 December 2026, after the theory lesson of the dataset was completed | 10 passed, 0 skipped, 0 failed |

CI logs of every repository are on its Actions page; the links to the latest runs are in [../README.md](../README.md#repositories-test-counts-coverage-and-ci).
