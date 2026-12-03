# Authentication, authorization and tenant scope

## Public and internal routes

`/api/v1` identifies the client-facing business API, normally called by the Web application with the end user's token. `/internal/v1` identifies service-to-service operations, such as Notifications reading which identity a user is bound to. The `v1` segment is the interface's major version.

| Route family | Intended caller | User Management authorization |
|---|---|---|
| `/api/v1/users/me` | Authenticated Web client | User JWT and current-session admission |
| `/internal/v1/users/{userId}/notification-binding` | Notifications workload | Workload JWT, separate audience, `profiles.contact.read` and local client allowlist; returns the bound identity, activity and revision, no e-mail |
| `/internal/v1/users/{userId}/contact` | Notifications workload (kept, currently unused) | Same scope and allowlist; UserId and nullable e-mail |
| Internal deactivation/bootstrap commands | Allowed platform workload acting for a platform operator | Workload JWT plus independent user JWT and operation-specific authority checks |

The word `internal` is a routing convention, not an access control. Configure gateway/network ingress so internal paths are reachable only by intended workloads; the service must still verify tokens, scopes and authorization on every call. It does not mean an unauthenticated endpoint, an administrator-only API or a direct database interface. Frontend clients use the public routes. The MCP server uses the same public routes through the Gateway, with a delegated token that Authentication issued for exactly that user, session, school and tool; owners authorize the call for the real user.

## Implemented User Management

Public self-service requests use a user bearer JWT. RS256 signature, configured issuer/audience, UUID `sub` and `sid`, expiry and current Auth admission must pass. `sub` identifies an Authentication identity, not a profile. Admission can fail even when a JWT is cryptographically valid. Global profile activity is checked for existing users.

Internal status/contact/binding/name requests use workload JWTs with a separate audience. Permissions intersect token scopes and the configured client allowlist. A Notifications caller cannot obtain profile fields: it reads the identity binding from User Management and the verified e-mail address from Authentication (`internal/v1/identities/{id}/verified-email`, scope `identity.contact.read`). Internal paths must remain behind trusted routing.

Deactivation and bootstrap require both workload and end-user authorization in the same OpenAPI Security Requirement Object: `Authorization` carries the workload token; `X-User-Authorization` carries the independently validated user JWT of an active configured platform operator; bootstrap also checks School authority. The assistant reads profiles only (`internal/v1/profiles/assistant-actor`); profile changes through the assistant are refused with `ASSISTANT_WRITE_NOT_SUPPORTED`. An AdministratorProfile alone grants no school membership or platform privilege.

| Operation family | Workload scope | Additional gate |
|---|---|---|
| User status | `profiles.status.read` | Allowed workload client |
| Notification binding and contact projection | `profiles.contact.read` | Notifications client only |
| Role binding | `profiles.binding.read` | Allowed workload client |
| Name and profile revision for documents | `profiles.documents.read` | Document Management |
| Display names of up to 500 users (no contacts) | `profiles.names.read` | School Management only, requested in a separate token; School answers names to a current school administrator only |
| Global deactivation | `profiles.deactivate` | User JWT; configured platform operator |
| Administrator bootstrap | `profiles.bootstrap` | User JWT; platform operator; School first-admin policy |

User Management's outbound token uses OAuth client credentials and the configured `identity.validate school.profile-provisioning` scopes. The client caches the token only until a safety margin before expiry. It times out HTTP dependencies after five seconds and treats unavailable/malformed authoritative responses as dependency failures.

## Provider and MCP boundaries

Authentication owns credentials, sessions, refresh rotation and challenges. Profile contacts are not credentials. OIDC linking matches exact issuer/subject and requires explicit authenticated linking; matching email never authorizes an automatic merge. Refresh reuse handling must revoke the affected session family. Credential and challenge policies are defined by the Authentication contract; see [implementation coverage](../README.md#implementation-coverage) for provider availability.

MCP metadata hints are not security controls. Every private tool must bind its agent invocation to a verifiable end user, then enforce the same roles, enrollment context and business rules as Web. Shared agent credentials do not establish a user's permissions. Delegation is implemented as a token exchange in Authentication: Chat exchanges the user's token for an MCP token bound to user, session and school, and MCP exchanges that for a single-audience owner token with the tool's scope; a third hop, a scope wider than the parent's or another school is refused. Delegated tokens live at most 60 seconds; their expiry is strict, while a start up to 30 seconds ahead of the validating clock is accepted. A managed Foundry agent runtime was not adopted.

School owns memberships/invitations/enrollments. Learning Tracking owns programme requirements, practical facts and credit; Scheduling owns reservations; Vehicle Management owns operational eligibility. Never join another service's database or treat an identifier supplied by a model as permission.

## Secrets and telemetry

Use environment variables, user-secrets or an external secret store. Examples use `${...}` placeholders and synthetic identities; `.example` and `.test` addresses are documentation-only. Never commit bearer/refresh tokens, passwords, private signing keys, connection credentials, broker secrets or real approval tokens. Public JWKS contains only public signing material. Avoid logging raw JWTs, challenge/OIDC codes, invitation secrets, personal payloads or conversation contents. Correlation IDs are diagnostic identifiers, not authorization tokens.

Apply TLS outside loopback development. Restrict probe and internal ingress in deployment. Repository read access and real deployment security require independent verification.
