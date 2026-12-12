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
| `Vairas.<Service>.Domain` | Entities with their behaviour, enumerations | References to any other project |

The project is spelled `Persistence`. The older spelling `Persistance` is a typo and is corrected when a service is
refactored.

## Folders

Types are grouped by kind. The namespace of a type equals its folder. One type per file, the file named after the type.

```
Vairas.<Service>
  DependencyInjection.cs
  Program.cs
  Controllers/  Requests/  Responses/  Mappings/
  Configuration/  Security/  Integrations/  Middleware/  Workers/  HealthChecks/
Vairas.<Service>.Business
  DependencyInjection.cs
  BusinessErrors.cs
  Commands/  Dtos/  Mappings/  Interfaces/  Services/
  Models/  Events/  Constants/  Exceptions/  Options/  Requests/
Vairas.<Service>.Domain
  Entities/
Vairas.<Service>.Persistence
  DependencyInjection.cs
  UnitOfWork.cs
  Repositories/  Configurations/  DataAccess/  Migrations/
```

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
| Entity configuration | `<Entity>Configuration` | `UserProfileConfiguration` |
| Command | `<Verb><Noun>Command` | `DeactivateUserCommand` |
| DTO | `<Name>Dto` | `UserProfileDto` |
| HTTP models | `<Name>Request`, `<Name>Response` | `ProfileRequest`, `UserProfileResponse` |
| Mapping class | `<Subject>Mappings` | `ResponseMappings` |
| Health check | `<Subject>HealthCheck` | `DatabaseHealthCheck` |
| Authorization | `<Subject>Requirement`, `<Subject>AuthorizationHandler` | `ProfileEntryRequirement` |
| Exception factory | `BusinessErrors` | `BusinessErrors.Forbidden()` |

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
- Entity mapping is one `IEntityTypeConfiguration<T>` per entity in `Configurations/`, applied with
  `ApplyConfigurationsFromAssembly`. Rules for the whole model (column naming, PostgreSQL enumerations) are extension
  methods in `DataAccess/`.
- The persistence layer translates database failures to business exceptions in one place
  (`DatabaseExceptionTranslator`) and does not throw them anywhere else.
- After any change to the mapping, `dotnet ef migrations has-pending-model-changes` must report no changes.

## Dependency registration

Each layer registers its own services in `DependencyInjection.cs` at the root of its project:

```csharp
builder.Services.AddBusiness().AddPersistence(builder.Configuration).AddApi(builder.Configuration);
```

`AddApi` calls the `Configure*` classes in `Configuration/`, one per concern.

## Constants

Strings that are part of a contract are named constants, grouped in `Constants/` (outcome codes, target kinds) or
next to their only user (authorization policy names in `Security/AuthorizationPolicies`). Error codes that appear
once stay inside the `BusinessErrors` factory method that produces them.

## Integration events

An event is a typed record serialized by a factory in `Business/Events`. Property names and their order are part of
the contract with the consuming services, so a test pins the exact JSON of every event.

## Formatting

- CSharpier with `printWidth: 120` (`dotnet csharpier format .`); settings in `.csharpierrc.yaml` and `.editorconfig`.
- Braces on every block; no unused `using` directives.
- Migrations and the security files shared between services are excluded from formatting (`.csharpierignore`): the
  shared files must stay byte-identical across services.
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
