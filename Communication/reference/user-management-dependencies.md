# User Management dependency contracts

Exact checked consumer view of Auth, School and Chat provider path items consumed by implemented User Management clients. The providers are implemented; their own contracts are the published authentication, school-management and chat documents.

Generated from `Communication/Api/user-management-dependencies.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 4 operations.

Server: `https://localhost:7100` — Authentication in the local stack; each path item names the origin of its own provider.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/connect/token` | [acquireUserManagementWorkloadToken](#acquireusermanagementworkloadtoken) | Obtain an outbound workload token using OAuth2 client credentials |
| POST | `/internal/v1/sessions/validate` | [validateUserManagementSession](#validateusermanagementsession) | Validate current identity admission and exact session ownership |
| POST | `/internal/v1/profile-provisioning/validate` | [validateProfileProvisioning](#validateprofileprovisioning) | Check exact invitation or initial administrator bootstrap authority |
| POST | `/internal/v1/confirmations/validate` | [validateExactProfileConfirmation](#validateexactprofileconfirmation) | Validate explicit human approval bound to the exact command |

## authentication

### acquireUserManagementWorkloadToken

`POST /connect/token`

Obtain an outbound workload token using OAuth2 client credentials

Authenticate an allowlisted workload using OAuth2 client credentials and issue only its permitted scopes/audience. No end-user or school membership is implied. This proposed provider is consumed by User Management.

Response 400

```json
{
  "title": "Invalid client credentials or scope",
  "status": 400,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 401

```json
{
  "title": "Client not authenticated",
  "status": 401,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Statuses: `200`, `400`, `401`

### validateUserManagementSession

`POST /internal/v1/sessions/validate`

Validate current identity admission and exact session ownership

Require an authenticated workload with identity.validate scope. Verify the exact identity/session pair, revocation and expiry; return authoritative admission and validUntil. This is global Authentication state, not school/enrollment authorization.

Response 401

```json
{
  "title": "Workload unauthenticated",
  "status": 401,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 403

```json
{
  "title": "Workload lacks permission",
  "status": 403,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 503

```json
{
  "title": "No authoritative decision available",
  "status": 503,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Statuses: `200`, `401`, `403`, `503`


## school-management

### validateProfileProvisioning

`POST /internal/v1/profile-provisioning/validate`

Check exact invitation or initial administrator bootstrap authority

Check exact invitation or initial administrator bootstrap authority. Proposed interface; authoritative actor and school checks are mandatory.

Response 401

```json
{
  "title": "Workload unauthenticated",
  "status": 401,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 403

```json
{
  "title": "Workload lacks permission",
  "status": 403,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 503

```json
{
  "title": "Authoritative decision unavailable",
  "status": 503,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Statuses: `200`, `401`, `403`, `503`


## user-management-dependencies

### validateExactProfileConfirmation

`POST /internal/v1/confirmations/validate`

Validate explicit human approval bound to the exact command

Validate explicit human approval bound to the exact command. Proposed interface; authoritative actor and school checks are mandatory.

Response 401

```json
{
  "title": "Workload unauthenticated",
  "status": 401,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 403

```json
{
  "title": "Workload lacks permission",
  "status": 403,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Response 503

```json
{
  "title": "Confirmation provider unavailable",
  "status": 503,
  "code": "PROVIDER_REJECTED",
  "correlationId": "integration-example-01"
}
```

Statuses: `200`, `401`, `403`, `503`
