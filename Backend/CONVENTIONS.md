# Backend code conventions

How a Vairas backend service is laid out and named. `Vairas.UserManagement` is the reference implementation: when a
rule here is unclear, read that service. The other services are brought to these rules one at a time.

The rules change structure and names only. A refactoring that follows them must not change behaviour, the JSON of a
response, the database model or the content of a published event.

## Layers

Each service has four projects. A project may reference only the ones below it in this table.

| Project | Holds | Must not hold |
|---|---|---|
| `Vairas.<Service>` (API) | Controllers, requests, responses, HTTP host configuration, security, outgoing HTTP clients, background workers | Business rules, EF Core queries |
| `Vairas.<Service>.Persistence` | `DbContext`, entity configurations, repositories, unit of work, migrations | Business rules, business exceptions thrown by hand |
| `Vairas.<Service>.Business` | Services, commands, DTOs, validators, interfaces of everything the services depend on | ASP.NET Core, EF Core, HTTP or SQL details |
| `Vairas.<Service>.Domain` | Entities with their behaviour, enumerations, exceptions, entity metadata, error codes | References to any other project |

The project is spelled `Persistence`. The older spelling `Persistance` is a typo and is corrected when a service is
refactored.

## Folders

Types are grouped by kind. The namespace of a type equals its folder, with no exceptions (`Program.cs` has top-level
statements and no namespace). One type per file, the file named after the type.

```
Vairas.<Service>
  DependencyInjection.cs
  Program.cs
  Usings.cs
  Controllers/
    VairasApiBaseController.cs
    <Feature>/            <Feature>Controller.cs, Requests/, Responses/
    Common/Responses/     responses returned by more than one controller
  Mappings/               one file per entity
  Constants/              one class per topic
  Configuration/          <Subject>Configuration.cs, one per concern
  Integrations/           typed HTTP clients of other services
  Utils/                  extension methods
  Middleware/  Workers/
  Security/
    Authorization/        policies, requirements, handlers
    Actors/               who is calling: interface and implementation together
    Delegation/           shared read-preview delegation policy (copy)
    ConfirmedActions/     shared confirmed-action contract (copy)
Vairas.<Service>.Business
  DependencyInjection.cs
  Usings.cs
  Commands/  Dtos/  Mappings/  Interfaces/  Services/
  Models/  Events/  Constants/  Options/  Requests/
Vairas.<Service>.Domain
  Usings.cs
  Entities/  Exceptions/  Metadata/  Constants/
Vairas.<Service>.Persistence
  DependencyInjection.cs
  UnitOfWork.cs
  Usings.cs
  Repositories/  EntityTypeConfigurations/  DataAccess/  Migrations/
```

Requests and responses live next to the controller that uses them, not in one folder for the whole API. Nothing lies
directly in `Security/`: every file belongs to a topic folder.

`Security/Delegation` and `Security/ConfirmedActions` are copies of the policies shared by all services. The source
is `Vairas.McpServer/security`; `python Vairas.McpServer/scripts/sync-policy.py --write` distributes it and the same
script without `--write` checks the copies. A copy takes the namespace of its folder
(`Vairas.<Service>.Security.Delegation`), and that is the only difference from the source the script allows. These
files are never edited in a service: change the source, then sync. A service is switched to this layout by adding it
to `BY_TOPIC` in the script.

`Business/Models` is for types that stay inside the business layer or describe the caller (`ActorContext`).
`Business/Requests` is for the body of an outgoing call to another service, not for incoming HTTP requests.

## Models per layer

Data crosses a layer boundary as a type that belongs to the layer it enters.

| Layer | Incoming | Outgoing |
|---|---|---|
| API | `<Name>Request` | `<Name>Response` |
| Business | `<Verb><Noun>Command` | `<Name>Dto` |
| Domain | entity | entity |

- A controller receives a `Request`, maps it to a command, calls a service, maps the returned `Dto` to a `Response`.
- A service never returns an entity and never accepts a `Request`.
- The `Response` types own the JSON contract. Renaming or reordering their properties changes the public API.
- Mapping is written by hand as extension methods in a `Mappings` folder: `request.ToCommand(...)`,
  `entity.ToDto()`, `dto.ToResponse()`. No mapping library.
- Domain enumerations (`UserStatus`, `ProfileKind`) are used in every layer; they are not duplicated per layer.

## Naming

| Kind | Pattern | Example |
|---|---|---|
| Service | `<Noun>Service` / `I<Noun>Service` | `UserProfileService` |
| Repository | `<Entity>Repository` / `I<Entity>Repository` | `UserProfileRepository` |
| Unit of work | `UnitOfWork` / `IUnitOfWork` | |
| Entity configuration | `<Entity>EntityTypeConfiguration` | `UserProfileEntityTypeConfiguration` |
| Host configuration | `<Subject>Configuration` | `AuthenticationConfiguration` |
| Constants | `<Topic>Constants`, `ApiErrorCodes` | `SecurityConstants` |
| Typed HTTP client | `<Service or subject>Client` | `SchoolAuthorityClient` |
| Base controller | `VairasApiBaseController` | |
| Command | `<Verb><Noun>Command` | `DeactivateUserCommand` |
| DTO | `<Name>Dto` | `UserProfileDto` |
| HTTP models | `<Name>Request`, `<Name>Response` | `ProfileRequest`, `UserProfileResponse` |
| Mapping class | `<Entity>Mappings` | `UserProfileMappings` |
| Authorization | `<Subject>Requirement`, `<Subject>AuthorizationHandler` | `ProfileEntryRequirement` |
| Exception | `<Category>Exception`, all derived from `VairasBaseException` | `NotFoundException` |
| Entity metadata | `<Entity>Metadata` | `UserProfileMetadata` |
| Middleware | `<Subject>Middleware` | `ReadPreviewDelegationMiddleware` |

Avoid `Store`, `Manager`, `Helper`, `Result` and `Info` in type names: they do not say which pattern the type follows.
Asynchronous methods end with `Async`. Repository reads start with `Find` when the result may be missing.

## Services

- One public method per operation, taking a typed command: `CreateUserAsync(CreateUserCommand, ...)`. No single
  `ExecuteAsync` that switches on a kind.
- Steps shared by several operations live in one private method that the public methods call. When the order of the
  steps decides which error the caller sees, say so in a comment on that method and keep the order.
- A service is one class in one file. No `partial` split. When it grows past about 300 lines, extract a collaborator
  with its own interface (as `ProfileAuthorizationService` was extracted) rather than splitting the file.
- A method does one thing and fits on a screen. Prefer a named private method to a comment that explains a block.
- State changes of an entity are methods on the entity (`user.Deactivate(now)`), not assignments in a service.

## Data access

- One repository per aggregate, with an interface in `Business/Interfaces`. Methods are named after what the business
  needs (`FindByIdentityIdAsync`), not after SQL. No generic `IRepository<T>`.
- `IUnitOfWork` owns the transaction, `SaveChangesAsync` and locks. A repository never saves or commits.
- A repository may return a DTO for a read that joins several tables; it returns entities for anything that is
  changed afterwards.
- Entity mapping is one `IEntityTypeConfiguration<T>` per entity in `EntityTypeConfigurations/`, applied with
  `ApplyConfigurationsFromAssembly`.
- An enumeration is stored as text holding the C# name of the value: `HasConversion<string>()` on the property in
  its entity configuration. There are no PostgreSQL enum types and no `MapEnum`. Earlier migrations must apply to an
  empty database without `MapEnum` too: a default written as an enum value becomes `defaultValueSql`.
- Columns are the snake_case form of the property names. The `DbContext` sets them in `OnModelCreating`, after
  the entity configurations are applied, with `NpgsqlSnakeCaseNameTranslator.ConvertToSnakeCase`; there is no
  separate conventions class. The package `EFCore.NamingConventions` is not used: it also renames the columns of
  the EF migration history table, and migrations then fail on a database created before it was added.
- Identifiers are assigned by the application: every `Guid` identifier of an entity is `required`.
- Database failures are not translated: an exception from EF Core or Npgsql leaves the persistence layer as it is
  and becomes 500 `INTERNAL_ERROR`. Conflicts a client can cause are detected by the service before saving (locks,
  revision check, the operation journal), not by catching a constraint violation.
- After any change to the mapping, `dotnet ef migrations has-pending-model-changes` must report no changes.

A service whose rows are separated by school with row-level security (reference: VehicleManagement):

- A transaction is opened with `IUnitOfWork.BeginTransactionAsync(schoolId, write, ct)`. It sets the school for
  row-level security, a lock timeout and, for a write, the lock of the school. This raw SQL lives only in
  `UnitOfWork`.
- One operation may run several short transactions in a row on the same `DbContext` (read, call another service,
  write). Closing a transaction clears the change tracker, so the next transaction reads the current rows and
  changes of a rolled-back transaction are never saved later. An entity read in a closed transaction is a snapshot:
  read it again before changing it.
- A query does not see unsaved changes. The service calls `SaveChangesAsync` inside the transaction before it
  builds the answer from a query.
- Leases and retry times use the database clock: `IUnitOfWork.GetDatabaseTimeAsync`.
- The work queue of a background worker, read through database functions that bypass row-level security, has its
  own repository (`IWorkQueueRepository`).

## Dependency registration

Each layer registers its own services in `DependencyInjection.cs` at the root of its project:

```csharp
builder.Services.AddBusiness().AddPersistence(connectionString).AddApi(builder.Configuration);
```

`AddPersistence` receives the connection string; `Program.cs` reads it from configuration and fails at startup when
it is missing. No connection string is kept in code. `AddApi` calls the `<Subject>Configuration` classes in
`Configuration/`, one per concern.

## Errors

- Expected failures are exceptions from `Domain/Exceptions`, all derived from `VairasBaseException`. There is one
  exception per kind of answer and no more: `BadRequestException`, `UnauthorizedException`, `ForbiddenException`,
  `NotFoundException`, `ConflictException`, `UnprocessableEntityException`, `ServiceUnavailableException`. Do not add
  a subclass for every cause; the cause goes into the message.
- Two additions exist where the answer cannot be expressed otherwise. A service that itself limits how often
  something may be asked (Authentication: attempts per account, password-hashing slots) has an eighth exception,
  `TooManyRequestsException` (429). And the token exchange of Authentication throws `TokenExchangeException`
  (API project, `Security/Tokens`), the only exception that carries a reason: RFC 8693 requires a refused exchange
  to name it in the `error` field (`invalid_grant`, `invalid_scope`, `invalid_target`, `unsupported_grant_type`).
- Throw the exception where the failure is detected: `throw new NotFoundException()`, or with a more precise message
  from `Domain/Constants/ErrorMessages`: `throw new ConflictException(ErrorMessages.IdempotencyKeyReused)`. No factory
  class, no error code at the throw site.
- Error codes exist only in the API (`Constants/ApiErrorCodes`), one per exception type. `Utils/ExceptionExtensions`
  chooses the HTTP status and the code from the type; anything that is not a `VairasBaseException` is 500
  `INTERNAL_ERROR`.
- `ApiExceptionHandler` logs every exception whole (type, message, stack trace, inner exceptions) with the
  correlation ID: as an error for 5xx, as a warning otherwise. Background workers log their failures the same way.
  The client sees only the status, the code and the title.
- Every problem response is written by `HttpContext.WriteProblemAsync` (`Utils/HttpContextExtensions`), also for
  authentication challenges and bare status codes, which never pass through an exception.
- A service whose refusals other code acts on (LearningTracking, ChatBackend) keeps the reason on the exception:
  `VairasBaseException(FailureReason)`, where `FailureReason(Code, Message)` comes from `Domain/Constants/FailureReasons`.
  Its public routes answer `code` (the kind, as everywhere) and `reason` (the code of the reason) side by side; the
  sentence stays in `title`. A client never compares `title`, and `detail` is not used for codes: RFC 9457 keeps
  both for people and names extension members as the place for what a program reads. A reason code a client acts on
  is part of the public API and is pinned by a test.
- A reason code that is stored in the database and returned to the client (the `errorCode` of a state change
  operation) is not an API error code. Its vocabulary is a class in `Business/Constants`
  (`StateChangeFailureCodes`); the value is chosen from the exception type. A code sent by another service is
  stored as it came.

## Entity metadata

`Domain/Metadata/<Entity>Metadata` holds what both the database mapping and validation need to know about an entity:
the table name, constraint names and maximum lengths. `IEntityTypeConfiguration<T>` and the FluentValidation
validators read the same constants, so a limit is written once. The SQL text of check constraints stays in the
configuration.

## Constants

A string that is part of a contract or is written in more than one place is a named constant. Constants are grouped by
what they mean, one class per topic, in the `Constants/` folder of the layer that owns them:

| Class | Holds |
|---|---|
| `ApiConstants` | header names, problem fields and titles |
| `ApiErrorCodes` | the `code` values of problem responses |
| `ConfigurationConstants` | configuration section and key names |
| `SecurityConstants` | authentication schemes, claim names |
| `AuthorizationPolicies` | policy names and workload scopes |
| `IntegrationConstants` | the outgoing HTTP client and the routes it calls |
| `TelemetryConstants` | names of traces and metrics |

`Business/Constants` holds business vocabularies (outcome codes, target kinds); `Domain/Constants` holds the error
messages. Routes stay on the controller attributes.

## Usings

Every project has a `Usings.cs` in its root with all its `global using` directives. Source files have no `using`
lines. Exceptions: generated migrations and the shared security copies, which are not edited in a service.

## Controllers

- Controllers derive from `VairasApiBaseController`. A helper needed by more than one controller (reading a claim,
  the correlation id, turning a command receipt into a response) is a protected member of the base class.
- A controller maps the request to a command, calls one service method and maps the result. No business rules.

## Outgoing HTTP calls

- Another service is called through a typed client: a class that receives `HttpClient` in its constructor,
  implements an interface from `Business/Interfaces` and is registered with `AddTypedClient`. The class lives in
  `Integrations/` of the API project.
- Clients of Vairas services derive from `DependencyClient`, which adds the workload token and turns every transport
  failure into `ServiceUnavailableException`.
- No `IHttpClientFactory.CreateClient(name)` in a client class. The one exception is `WorkloadTokenProvider`: it is a
  singleton that caches the token, and a singleton must not hold an `HttpClient`.

## Mappings

Hand-written extension methods, one class per entity in `Mappings/` of each layer: everything that converts to or
from `UserProfile` data is in `UserProfileMappings`. Not grouped by direction (requests, responses).

## HTTP pipeline

- Every step of the pipeline is a middleware class in `Middleware/`, added with `app.UseMiddleware<T>()`. No inline
  `app.Use(...)` lambdas in `Program.cs`.
- Environment checks use the built-in `IsDevelopment()` / `IsProduction()`. Custom environment names are not compared
  as strings; a feature that must be off in production is written as `!IsProduction()`.
- Health checks use the built-in ones: `AddDbContextCheck<VairasDbContext>` for the database, tagged `ready`. Its
  test query reads every table of the service, so readiness also fails when migrations are missing or a grant is
  lost. The check does not inspect database roles; those are set up and verified by the SQL scripts in `database/`.

## Integration events

An event is a typed record serialized by a factory in `Business/Events`. Property names and their order are part of
the contract with the consuming services, so a test pins the exact JSON of every event.

## Stored formats

Some JSON is written to the database and read back by later versions of the code: the fingerprint of a command and
the saved answer of a command that is replayed for a repeated request.

- A command carries everything its operation needs (school, vehicle, idempotency key). The fingerprint is computed
  from an explicit list of fields in `CommandFingerprint`, never by serializing the whole command: a new property
  must not change the hash of an old request.
- The saved answer is the business DTO. The names and the order of its properties do not change.
- All stored JSON uses one set of serializer options (`StoredJson.Options`).
- A test pins every fingerprint, the exact JSON of a saved answer and the reading of a row written by an earlier
  version.

## Tests

Every project that is tested has its own test project named after it:

| Test project | Kind | What it uses |
|---|---|---|
| `Vairas.X.Domain.Tests` | Unit | The entities only, nothing mocked |
| `Vairas.X.Business.Tests` | Unit | Services, validators and mappings; repositories, the unit of work and outgoing clients are Moq mocks |
| `Vairas.X.Tests` | Integration | The API over HTTP (`WebApplicationFactory`) against PostgreSQL in a Testcontainers container |

- `Business.Tests` references only Business and Domain, so a unit test cannot open a database or an HTTP
  connection. Unit tests run without Docker.
- A dependency is replaced by a Moq mock set up in the test or in the shared base class of the test fixture. A
  hand-written substitute of a repository or of the database (an in-memory store) is not written.
- A unit test asserts the decision of the service: the returned value or the exception type, and what was handed
  to the repositories. HTTP statuses and error codes belong to the integration tests.
- Persistence has no test project. Repositories, the schema, grants and transactions are exercised through the API
  integration tests; the few tests that look at the database directly live in the `Database/` folder of
  `Vairas.X.Tests`.
- `Vairas.X.Tests` is laid out as `Api/` (one class per topic), `Database/`, `Infrastructure/` (the shared
  environment, the API factory, doubles of the neighbouring services) and folders mirroring the API project for unit
  tests of its own classes. All integration tests of a run share one container; every test starts from empty tables.
- Unit tests carry `Category("Unit")`, integration tests `Category("Integration")`. `scripts/verify.ps1` runs the
  unit tests first and checks the line coverage of Business by its unit tests (at least 70%), then the integration
  tests.

## Formatting

- CSharpier with `printWidth: 120` (`dotnet csharpier format .`); settings in `.csharpierrc.yaml` and `.editorconfig`.
- Braces on every block.
- Methods, constructors, operators and local functions have a block body with braces, never `=>`. Only properties
  and lambdas use `=>`. The rule is in `.editorconfig` as a warning; `dotnet format style --diagnostics IDE0022
  IDE0021 IDE0023 IDE0024 IDE0061 --severity warn` converts what is left.
- Migrations and the security files shared between services are excluded from formatting (`.csharpierignore`): the
  shared files are formatted in their source, not in a service.
- Comments are English and explain why, not what.

## Not used

MediatR and AutoMapper (commercial licences, and the indirection is not needed at this size), a generic repository,
the Result pattern (failures are exceptions translated by `ApiExceptionHandler`), the Specification pattern.

## Checklist for a refactored service

1. Build has no new warnings; every test of the service passes.
2. Tests of the services that reference it pass with `-p:EnableServiceIntegrationTests=true`.
3. `dotnet ef migrations has-pending-model-changes` reports no changes.
4. The exported OpenAPI document differs only where the plan says it should; contract copies and hashes are updated.
5. `dotnet csharpier check .` is clean and the one-type-per-file check reports no violations.
