# Vairas.Docs

Source documentation for all 11 backend services and the Angular frontend: [implemented architecture](<Microservices architecture/IMPLEMENTED-ARCHITECTURE.md>), [API contracts](Communication/README.md), [database models](Database/README.md), and [frontend architecture](Frontend/architecture.md). Application sources remain in the separate service repositories and `Frontend`. The eleven service repositories and the Frontend each have a CI workflow that builds, tests and publishes a container image; the system is deployed to Azure (`Infrastructure/DEPLOYMENT.md` in the [Vairas.Infrastructure](https://github.com/MikitaBeliayev-Diploma/Vairas.Infrastructure) repository) and a release is started manually.

Developer and diploma documentation for Vairas, a driving-school training platform with an MCP-based AI assistant.

Repository: [MikitaBeliayev-Diploma/Vairas.Docs](https://github.com/MikitaBeliayev-Diploma/Vairas.Docs).

This repository contains documentation, machine-readable contracts, database schemas, DDL/migrations, access-role definitions and synthetic seed data. Application code, executable tests, validation utilities and dependency caches belong outside this repository.

## Expert reviews

| Area | Expert | Materials and review arrangements |
|---|---|---|
| Database | Aleksei Khariukov, aleksei.khariukov@esdc.lt | [Database requirements and materials](Database/README.md). The expert will send the table of available slots. |
| Microservices | Pavlo Andriiash, pavlo.andriiash@esdc.lt | [Architecture requirements and materials](<Microservices architecture/README.md>). [Book a review](https://bookings.cloud.microsoft/book/Microservices@esdc.lt/). |
| AI assistant | Aliaksei Dzemidchuk, aliaksei.dzemidchuk@esdc.lt | [AI assistant materials and criteria table](<AI Assistant/README.md>). |
| Automated tests | Yevheniia Kashcheieva, yevheniia.kashcheieva@esdc.lt | [Automated tests: all repositories, coverage, CI runs, how to run](Testing/README.md). |

- [Contract review and backend integration guide](Communication/guides/getting-started.md)
- [Test strategy](Testing/test-strategy.md)
- [API reference](Communication/reference/README.md), [OpenAPI/AsyncAPI/MCP contracts](Communication/README.md)
- [Architecture and diagrams](<Microservices architecture/README.md>)
- [Database documentation](Database/README.md)
- [Business Analysis](<Business Analysis/BA_Belyaev_Mikita.docx>)
- [Implementation coverage](Communication/README.md#implementation-coverage) and [documentation versioning](Communication/guides/versioning.md)

This repository contains documentation. The existing User Management solution is in the separate sibling `Backend/Vairas.UserManagement` checkout. To run it, use .NET SDK 10 and PostgreSQL, apply its documented migrations/grants and configure credentials and Auth/School/Chat providers outside Git. From that solution directory run:

```powershell
dotnet restore Vairas.UserManagement.slnx
dotnet build Vairas.UserManagement.slnx --no-restore
dotnet run --project Vairas.UserManagement --launch-profile https
```

The User Management launch profile above is separate from the complete isolated HTTPS stack. Follow the service READMEs for runtime configuration and [Getting Started](Communication/guides/getting-started.md) for contracts. Historical proposed specifications do not themselves establish runtime functionality.

Store secrets in environment variables, user-secrets or an external secret store. Never commit passwords, private keys, bearer/refresh tokens or connection credentials.
