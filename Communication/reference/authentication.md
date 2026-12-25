# Vairas Authentication API

Global identity, verified local credentials, browser-bound external OIDC login/link, sessions and scoped workload tokens. No profiles or school roles are created. Registration/challenge acknowledgments do not disclose account existence. User access tokens last at most 15 minutes; refresh tokens rotate once. Email links are delivered asynchronously through SMTP.

Generated from `Communication/Api/authentication.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 13 operations.

Server: `https://localhost:7100` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/internal/v1/identities/{identityId}/verified-email` | [getVerifiedNotificationEmail](#getverifiednotificationemail) | Read a short-lived verified-login-email decision for an authorized Notifications workload. |
| POST | `/connect/token` | [acquireUserManagementWorkloadToken](#acquireusermanagementworkloadtoken) | Obtain a scoped workload token for an allowlisted service client. |
| POST | `/internal/v1/sessions/validate` | [validateUserManagementSession](#validateusermanagementsession) | Validate current Authentication admission for an exact identity/session pair. |
| GET | `/.well-known/openid-configuration` | [getIssuerDiscovery](#getissuerdiscovery) | Return the issuer metadata required by JWT resource servers. |
| GET | `/.well-known/jwks.json` | [getSigningKeys](#getsigningkeys) | Return current and previous public RSA signing keys. |
| POST | `/api/v1/auth/registrations` | [registerIdentity](#registeridentity) | Register credentials and queue email verification without disclosing account existence. |
| POST | `/api/v1/auth/login` | [loginIdentity](#loginidentity) | Authenticate a verified local password and create a session. |
| POST | `/api/v1/auth/refresh` | [rotateRefreshToken](#rotaterefreshtoken) | Rotate a refresh credential once; detected reuse revokes the session. |
| POST | `/api/v1/auth/challenges` | [requestAccountChallenge](#requestaccountchallenge) | Queue a purpose-bound email challenge, returning a generic acknowledgment. |
| POST | `/api/v1/auth/challenges/completion` | [completeAccountChallenge](#completeaccountchallenge) | Consume a one-time challenge; password resets revoke all sessions. |
| POST | `/api/v1/auth/oidc/requests` | [beginOidc](#beginoidc) | Begin a configured external OIDC login or an authenticated explicit link. |
| POST | `/api/v1/auth/oidc/callback` | [completeOidc](#completeoidc) | Complete the single-use browser-bound OIDC exchange. |
| POST | `/api/v1/auth/sessions/{sessionId}/revocation` | [revokeOwnSession](#revokeownsession) | Revoke an owned session using a stable idempotency key. |

## VerifiedEmail

Internal read of an identity's verified e-mail address.

### getVerifiedNotificationEmail

`GET /internal/v1/identities/{identityId}/verified-email`

Read a short-lived verified-login-email decision for an authorized Notifications workload.

| Parameter | In | Required | Type |
|---|---|---|---|
| `identityId` | path | yes | string (uuid) |

Response 200

```json
{
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "eligible": true,
  "email": "learner@example.test",
  "revision": "example",
  "validUntil": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "f6a24151-e81f-550a-8e14-891de638ab3a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`


## Identity

OpenID Connect discovery, signing keys and tokens for workloads, including delegated token exchange.

### acquireUserManagementWorkloadToken

`POST /connect/token`

Obtain a scoped workload token for an allowlisted service client.

Internal client_credentials or explicitly enabled RFC 8693 ReadPreviewV1 exchange. Exchange requires subject_token/access-token type, one configured resource, school_id and a subset of read/preview scopes. Only chat-backend -> MCP -> owner is permitted; ConfirmedLessonActionsV1 additionally requires its separate enable switch and exact lesson_action binding; its second hop targets Scheduling only. No refresh token grant. Exchange success additionally returns issued_token_type. Never publish this endpoint through Gateway.

Response 200

```json
{
  "access_token": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "token_type": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "expires_in": 1,
  "scope": "example",
  "issued_token_type": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "bd5c95af-1128-5a55-a60e-3f25750c6a95"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### validateUserManagementSession

`POST /internal/v1/sessions/validate`

Validate current Authentication admission for an exact identity/session pair.

Request

```json
{
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a"
}
```

Response 200

```json
{
  "active": true,
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
  "validUntil": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "39a14b4d-08c1-5bf9-b355-16adfa92cf6c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### getIssuerDiscovery

`GET /.well-known/openid-configuration`

Return the issuer metadata required by JWT resource servers.

Statuses: `200`, `500`

### getSigningKeys

`GET /.well-known/jwks.json`

Return current and previous public RSA signing keys.

Statuses: `200`, `500`


## Authentication

Registration, sign-in, token refresh, sign-out and e-mail challenges for people.

### registerIdentity

`POST /api/v1/auth/registrations`

Register credentials and queue email verification without disclosing account existence.

Request

```json
{
  "email": "learner@example.test",
  "password": "Synthetic-Passw0rd!"
}
```

Response 202

```json
{
  "message": "Example text."
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "53b998d5-571d-5470-af6f-e218900e7291"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### loginIdentity

`POST /api/v1/auth/login`

Authenticate a verified local password and create a session.

Request

```json
{
  "email": "learner@example.test",
  "password": "Synthetic-Passw0rd!"
}
```

Response 200

```json
{
  "accessToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "refreshToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "tokenType": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "expiresIn": 1,
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "707ec0ea-7321-5f38-9c37-234c0f395639"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### rotateRefreshToken

`POST /api/v1/auth/refresh`

Rotate a refresh credential once; detected reuse revokes the session.

Request

```json
{
  "refreshToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature"
}
```

Response 200

```json
{
  "accessToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "refreshToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "tokenType": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "expiresIn": 1,
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "9c3c57a3-e898-5f4e-9622-fcbbf07fd8f9"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### requestAccountChallenge

`POST /api/v1/auth/challenges`

Queue a purpose-bound email challenge, returning a generic acknowledgment.

Request

```json
{
  "email": "learner@example.test",
  "purpose": "example"
}
```

Response 202

```json
{
  "message": "Example text."
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "042d2375-e304-5a4c-8737-fd6b64fc1f8c"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### completeAccountChallenge

`POST /api/v1/auth/challenges/completion`

Consume a one-time challenge; password resets revoke all sessions.

Request

```json
{
  "challengeToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "newPassword": "Synthetic-Passw0rd!"
}
```

Response 200

```json
{
  "message": "Example text."
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "6f0b7dbc-839f-5b38-bad5-c6ebf7e1da67"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### beginOidc

`POST /api/v1/auth/oidc/requests`

Begin a configured external OIDC login or an authenticated explicit link.

Requires a Secure HttpOnly browser correlation cookie. The frontend forwards code/state by JSON POST after the allowlisted provider redirect. Link additionally requires a currently active user bearer session. Transactions are single-use and expire after ten minutes; matching email never authorizes linking.

Request

```json
{
  "issuer": "example",
  "redirectUri": "https://localhost:7000/api/v1/example",
  "purpose": "example"
}
```

Response 200

```json
{
  "authorizationUrl": "https://localhost:7000/api/v1/example"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "1e77710a-c467-51e6-be99-f64a0143a97c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### completeOidc

`POST /api/v1/auth/oidc/callback`

Complete the single-use browser-bound OIDC exchange.

Requires a Secure HttpOnly browser correlation cookie. The frontend forwards code/state by JSON POST after the allowlisted provider redirect. Link additionally requires a currently active user bearer session. Transactions are single-use and expire after ten minutes; matching email never authorizes linking.

Request

```json
{
  "code": "EXAMPLE_CODE",
  "state": "example"
}
```

Response 200

```json
{
  "accessToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "refreshToken": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "tokenType": "eyJhbGciOiJSUzI1NiJ9.synthetic.signature",
  "expiresIn": 1,
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "4fcf284f-8665-549c-a865-78f26780757b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`

### revokeOwnSession

`POST /api/v1/auth/sessions/{sessionId}/revocation`

Revoke an owned session using a stable idempotency key.

Only the identity's own sessions. Successful and authenticated not-found outcomes retain the key binding; changed target/identity conflicts. A completed self-logout can replay its saved receipt with the original still-unexpired JWT; this exception authorizes no other action.

| Parameter | In | Required | Type |
|---|---|---|---|
| `sessionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Response 200

```json
{
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "OPERATION_CONFLICT",
  "correlationId": "388c939c-6ee2-51c6-a6b7-d923c6050815"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `429`, `500`, `503`
