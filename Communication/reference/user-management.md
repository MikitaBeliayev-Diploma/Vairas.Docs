# Vairas User Management API

Global profiles and idempotent commands. Internal operations require a workload JWT. Delegated and platform mutations additionally require a user JWT in X-User-Authorization. Mutations return operation receipts; fetch current resource state separately.

Generated from `Communication/Api/user-management.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 19 operations.

Server: `https://localhost:7001` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/internal/v1/profiles/assistant-actor` | [readAssistantActorBinding](#readassistantactorbinding) | Resolve the profile and role identifiers bound to an authenticated identity for the assistant. |
| GET | `/internal/v1/users/{userId}/document-profile` | [getDocumentProfile](#getdocumentprofile) | Read current name and profile revision without contacts or credentials. |
| GET | `/internal/v1/users/{userId}/status` | [getUserStatus](#getuserstatus) | Read operational status using a permitted workload identity. |
| GET | `/internal/v1/users/{userId}/contact` | [getUserContact](#getusercontact) | Read a minimal contact projection for a configured notification/document workload. |
| GET | `/internal/v1/users/{userId}/role-profiles` | [getUserRoleProfiles](#getuserroleprofiles) | Resolve a global user to its role identifiers and current status, for deactivation reconciliation. |
| GET | `/internal/v1/profiles/{kind}/{profileId}` | [getProfileBinding](#getprofilebinding) | Resolve a role identifier to its global user and active state. |
| POST | `/internal/v1/users/{userId}/deactivate` | [deactivateUser](#deactivateuser) | Deactivate a global user using both platform-operator and workload authorization. |
| POST | `/internal/v1/users/{userId}/administrator-profile/bootstrap` | [bootstrapAdministratorProfile](#bootstrapadministratorprofile) | Bootstrap an administrator after checking platform and school authority. |
| GET | `/internal/v1/users/{userId}/notification-binding` | [getNotificationContactBinding](#getnotificationcontactbinding) | Resolve the canonical user's immutable Authentication binding and current activity. |
| GET | `/api/v1/users/me` | [getMyProfile](#getmyprofile) | Read the current user's global profile and role bindings. |
| POST | `/api/v1/users/me` | [createMyProfile](#createmyprofile) | Create a profile bound to the authenticated identity. |
| PUT | `/api/v1/users/me` | [replaceMyProfile](#replacemyprofile) | Replace personal information using the expected resource revision. |
| GET | `/internal/v1/delegated/users/me` | [getMyProfileDelegated](#getmyprofiledelegated) | Read the current user's global profile and role bindings. |
| POST | `/internal/v1/delegated/users/me` | [createMyProfileDelegated](#createmyprofiledelegated) | Create a profile bound to the authenticated identity. |
| PUT | `/internal/v1/delegated/users/me` | [replaceMyProfileDelegated](#replacemyprofiledelegated) | Replace personal information using the expected resource revision. |
| GET | `/api/v1/users/me/{role}-profile` | [getMyRoleProfile](#getmyroleprofile) | Read a role profile; it does not establish school membership. |
| POST | `/api/v1/users/me/{role}-profile` | [createMyRoleProfile](#createmyroleprofile) | Create or reuse a stable role profile after current authorization checks. |
| GET | `/internal/v1/delegated/users/me/{role}-profile` | [getMyRoleProfileDelegated](#getmyroleprofiledelegated) | Read a role profile; it does not establish school membership. |
| POST | `/internal/v1/delegated/users/me/{role}-profile` | [createMyRoleProfileDelegated](#createmyroleprofiledelegated) | Create or reuse a stable role profile after current authorization checks. |

## AssistantActor

Resolves the profile and role identifiers bound to an identity for the assistant.

### readAssistantActorBinding

`POST /internal/v1/profiles/assistant-actor`

Resolve the profile and role identifiers bound to an authenticated identity for the assistant.

Required workload scope and local client allowlist: profiles.binding.read.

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
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "status": "example",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "administratorId": "30dd6e46-250e-5930-8f67-4a9fb40410e1"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "6de3926d-7e79-5022-85ee-96a9c8e46b6b"
}
```

Statuses: `200`, `400`, `401`, `403`, `409`, `415`, `500`, `503`


## DocumentProfile

Personal fields Document Management needs for a generated document.

### getDocumentProfile

`GET /internal/v1/users/{userId}/document-profile`

Read current name and profile revision without contacts or credentials.

Required workload scope and local client allowlist: profiles.binding.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "revision": 1
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "57a5ffa8-7d0c-57cb-bab3-01d1f82a48d0"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`


## InternalProfiles

Workload reads of user status, contact and role bindings, deactivation and administrator bootstrap.

### getUserStatus

`GET /internal/v1/users/{userId}/status`

Read operational status using a permitted workload identity.

Required workload scope and local client allowlist: profiles.status.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "active": true
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "469312b0-2392-5dbb-89f1-a9fb4732be7d"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### getUserContact

`GET /internal/v1/users/{userId}/contact`

Read a minimal contact projection for a configured notification/document workload.

Required workload scope and local client allowlist: profiles.contact.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "email": "learner@example.test"
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "0b4ee724-c71f-5372-90eb-f6e9f14553af"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### getUserRoleProfiles

`GET /internal/v1/users/{userId}/role-profiles`

Resolve a global user to its role identifiers and current status, for deactivation reconciliation.

Required workload scope and local client allowlist: profiles.binding.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "status": "Active",
  "revision": 1,
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "administratorId": "30dd6e46-250e-5930-8f67-4a9fb40410e1"
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "703e223e-2e50-5646-88b0-9ae9f0da7566"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### getProfileBinding

`GET /internal/v1/profiles/{kind}/{profileId}`

Resolve a role identifier to its global user and active state.

Required workload scope and local client allowlist: profiles.binding.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `kind` | path | yes | string |
| `profileId` | path | yes | string (uuid) |

Response 200

```json
{
  "kind": "Student",
  "profileId": "0ab3a27d-7c67-57be-ba76-bd35dc851f69",
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "active": true
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "36dcdf6e-f820-5eeb-9750-f3a4a72e5cf4"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### deactivateUser

`POST /internal/v1/users/{userId}/deactivate`

Deactivate a global user using both platform-operator and workload authorization.

Required workload scope and local client allowlist: profiles.deactivate.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "181c4128-d184-5c6e-b35d-13c948ad790b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### bootstrapAdministratorProfile

`POST /internal/v1/users/{userId}/administrator-profile/bootstrap`

Bootstrap an administrator after checking platform and school authority.

Required workload scope and local client allowlist: profiles.bootstrap.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f18296cd-7473-5819-9739-11bb4ad08edd"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`


## NotificationBinding

Contact binding the Notifications service needs to deliver a message.

### getNotificationContactBinding

`GET /internal/v1/users/{userId}/notification-binding`

Resolve the canonical user's immutable Authentication binding and current activity.

Required workload scope and local client allowlist: profiles.binding.read.

| Parameter | In | Required | Type |
|---|---|---|---|
| `userId` | path | yes | string (uuid) |

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "active": true,
  "revision": 1
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "9c53f93a-028a-5ab7-99be-6955ae94f559"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`


## Profiles

The signed-in person's global profile and their student, teacher or administrator role profiles.

### getMyProfile

`GET /api/v1/users/me`

Read the current user's global profile and role bindings.

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "status": "Active",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "updatedAt": "2026-12-01T10:00:00Z",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "administratorId": "30dd6e46-250e-5930-8f67-4a9fb40410e1"
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "fb0022ae-419b-530a-accf-8ca261970d69"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### createMyProfile

`POST /api/v1/users/me`

Create a profile bound to the authenticated identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "expectedRevision": 1,
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 201

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "fb0022ae-419b-530a-accf-8ca261970d69"
}
```

Statuses: `201`, `400`, `401`, `403`, `409`, `415`, `500`, `503`

### replaceMyProfile

`PUT /api/v1/users/me`

Replace personal information using the expected resource revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "expectedRevision": 1,
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "fb0022ae-419b-530a-accf-8ca261970d69"
}
```

Statuses: `200`, `400`, `401`, `403`, `409`, `415`, `500`, `503`

### getMyProfileDelegated

`GET /internal/v1/delegated/users/me`

Read the current user's global profile and role bindings.

Required workload scope and local client allowlist: profiles.mcp.write.

Response 200

```json
{
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "status": "Active",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "updatedAt": "2026-12-01T10:00:00Z",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "administratorId": "30dd6e46-250e-5930-8f67-4a9fb40410e1"
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "c766a363-03ae-57c2-ac4d-8e6d59d44758"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### createMyProfileDelegated

`POST /internal/v1/delegated/users/me`

Create a profile bound to the authenticated identity.

Required workload scope and local client allowlist: profiles.mcp.write.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "expectedRevision": 1,
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 201

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "c766a363-03ae-57c2-ac4d-8e6d59d44758"
}
```

Statuses: `201`, `400`, `401`, `403`, `409`, `415`, `422`, `500`, `503`

### replaceMyProfileDelegated

`PUT /internal/v1/delegated/users/me`

Replace personal information using the expected resource revision.

Required workload scope and local client allowlist: profiles.mcp.write.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "firstName": "Jonas",
  "lastName": "Jonaitis",
  "emailAddress": "learner@example.test",
  "phoneNumber": "+37060000000",
  "expectedRevision": 1,
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "c766a363-03ae-57c2-ac4d-8e6d59d44758"
}
```

Statuses: `200`, `400`, `401`, `403`, `409`, `415`, `422`, `500`, `503`

### getMyRoleProfile

`GET /api/v1/users/me/{role}-profile`

Read a role profile; it does not establish school membership.

| Parameter | In | Required | Type |
|---|---|---|---|
| `role` | path | yes | string |

Response 200

```json
{
  "kind": "Student",
  "profileId": "0ab3a27d-7c67-57be-ba76-bd35dc851f69",
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "active": true
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "0449e0e7-ae0f-54cf-8c9e-afc58178ee38"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### createMyRoleProfile

`POST /api/v1/users/me/{role}-profile`

Create or reuse a stable role profile after current authorization checks.

| Parameter | In | Required | Type |
|---|---|---|---|
| `role` | path | yes | string |
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0449e0e7-ae0f-54cf-8c9e-afc58178ee38"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### getMyRoleProfileDelegated

`GET /internal/v1/delegated/users/me/{role}-profile`

Read a role profile; it does not establish school membership.

Required workload scope and local client allowlist: profiles.mcp.write.

| Parameter | In | Required | Type |
|---|---|---|---|
| `role` | path | yes | string |

Response 200

```json
{
  "kind": "Student",
  "profileId": "0ab3a27d-7c67-57be-ba76-bd35dc851f69",
  "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
  "active": true
}
```

Response 404

```json
{
  "title": "The resource was not found.",
  "status": 404,
  "code": "NOT_FOUND",
  "correlationId": "eb61c9c9-ba25-5cc6-a2f7-dfecfcda3417"
}
```

Statuses: `200`, `401`, `403`, `404`, `500`, `503`

### createMyRoleProfileDelegated

`POST /internal/v1/delegated/users/me/{role}-profile`

Create or reuse a stable role profile after current authorization checks.

Required workload scope and local client allowlist: profiles.mcp.write.

| Parameter | In | Required | Type |
|---|---|---|---|
| `role` | path | yes | string |
| `Idempotency-Key` | header | no | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "outcome": "Applied",
  "code": "EXAMPLE_CODE",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "resultingRevision": 1,
  "recordedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "eb61c9c9-ba25-5cc6-a2f7-dfecfcda3417"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`
