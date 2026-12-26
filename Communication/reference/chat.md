# Vairas Chat Backend API

Private school-scoped conversations. PreviewOnlyV1 records consent only. Explicitly enabled ConfirmedLessonActionsV1 executes exact Administrator-approved practical booking and rescheduling with owner receipts and uncertainty recovery. Recorded-evidence queries always report executionAllowed=false; separate Scheduling-only authorization binds one command.

Generated from `Communication/Api/chat.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 14 operations.

Server: `https://localhost:7800` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/api/v1/chat/sessions` | [createChatSession](#createchatsession) | Start a private conversation with the assistant in the selected school. |
| GET | `/api/v1/chat/sessions` | [listChatSessions](#listchatsessions) | List the caller's own conversations in the selected school. |
| GET | `/api/v1/chat/sessions/{sessionId}` | [getChatSession](#getchatsession) | Read one of the caller's conversations. |
| GET | `/api/v1/chat/sessions/{sessionId}/messages` | [getChatHistory](#getchathistory) | Read the messages of one of the caller's conversations in order. |
| POST | `/api/v1/chat/sessions/{sessionId}/messages` | [sendChatMessage](#sendchatmessage) | Send a message; the assistant answers from fresh owner facts and may prepare one change preview. |
| GET | `/api/v1/chat/sessions/{sessionId}/runs/{runId}` | [getAssistantRun](#getassistantrun) | Read the state of one assistant run. |
| POST | `/api/v1/chat/sessions/{sessionId}/archive` | [archiveChatSession](#archivechatsession) | Archive a conversation; no further message is accepted. |
| GET | `/api/v1/chat/action-previews/{previewId}` | [getChatActionPreview](#getchatactionpreview) | Read a prepared change exactly as the caller is asked to confirm it. |
| POST | `/api/v1/chat/action-previews/{previewId}/confirmations` | [recordExactChatApproval](#recordexactchatapproval) | Record the caller's explicit approval of exactly one preview; nothing is executed. |
| POST | `/api/v1/chat/action-previews/{previewId}/executions` | [executeConfirmedChatLessonAction](#executeconfirmedchatlessonaction) | Approve and execute exactly one prepared lesson change through the owning service. |
| GET | `/api/v1/chat/action-previews/{previewId}/execution` | [getChatLessonExecution](#getchatlessonexecution) | Read the outcome of an executed lesson change. |
| POST | `/internal/v1/chat/lesson-authorizations/validate` | [authorizeExactChatLessonAction](#authorizeexactchatlessonaction) | Tell the owning service whether one exact lesson action was confirmed by its user. |
| GET | `/api/v1/schools/{schoolId}/assistant-audit` | [getAssistantAudit](#getassistantaudit) | List who requested and confirmed assistant-prepared changes in the school, with outcomes. |
| POST | `/internal/v1/chat/confirmations/validate` | [queryRecordedChatConfirmation](#queryrecordedchatconfirmation) | Tell a workload whether one exact preview was confirmed by one identity. |

## chat

Conversations with the assistant, prepared change previews, their explicit confirmation and the school audit.

### createChatSession

`POST /api/v1/chat/sessions`

Start a private conversation with the assistant in the selected school.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "executionProfile": "example"
}
```

Response 201

```json
{
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "executionProfile": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "0c005159-7051-522a-b441-8ac2f3197283"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### listChatSessions

`GET /api/v1/chat/sessions`

List the caller's own conversations in the selected school.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `before` | query | no | string (date-time) |
| `beforeId` | query | no | string (uuid) |
| `limit` | query | no | integer/string (int32) |

Response 200

```json
[
  {
    "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "status": "example",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "executionProfile": "example"
  }
]
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "0c005159-7051-522a-b441-8ac2f3197283"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getChatSession

`GET /api/v1/chat/sessions/{sessionId}`

Read one of the caller's conversations.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `sessionId` | path | yes | string (uuid) |

Response 200

```json
{
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "executionProfile": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "78207ea3-898c-57b8-af08-caadda276b16"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getChatHistory

`GET /api/v1/chat/sessions/{sessionId}/messages`

Read the messages of one of the caller's conversations in order.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `sessionId` | path | yes | string (uuid) |
| `after` | query | no | integer/string (int64) |
| `limit` | query | no | integer/string (int32) |

Response 200

```json
[
  {
    "messageId": "4ad37420-ebb8-5439-8591-38a64fb1b9ce",
    "sequenceNo": 1,
    "role": "example",
    "text": "Example text.",
    "createdAt": "2026-12-01T10:00:00Z"
  }
]
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "ff938424-1da5-580a-b591-75b58081428b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### sendChatMessage

`POST /api/v1/chat/sessions/{sessionId}/messages`

Send a message; the assistant answers from fresh owner facts and may prepare one change preview.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `sessionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "text": "What lessons do I have this week?"
}
```

Response 200

```json
{
  "messageId": "4ad37420-ebb8-5439-8591-38a64fb1b9ce",
  "text": "Example text.",
  "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
  "runId": "0a5acd03-d1b4-558c-b1d8-8d1dfdd2937e"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The previous message is still being answered.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "635a940a-f71b-5440-9bee-b7e811fbce6c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getAssistantRun

`GET /api/v1/chat/sessions/{sessionId}/runs/{runId}`

Read the state of one assistant run.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `sessionId` | path | yes | string (uuid) |
| `runId` | path | yes | string (uuid) |

Response 200

```json
{
  "runId": "0a5acd03-d1b4-558c-b1d8-8d1dfdd2937e",
  "status": "example",
  "errorCode": "EXAMPLE_CODE",
  "messageId": "4ad37420-ebb8-5439-8591-38a64fb1b9ce"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "0cf57792-830f-586f-a589-725489621f83"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### archiveChatSession

`POST /api/v1/chat/sessions/{sessionId}/archive`

Archive a conversation; no further message is accepted.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `sessionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1
}
```

Response 200

```json
{
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "executionProfile": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "ce621157-debe-5c99-9117-1c8ad04c6d49"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getChatActionPreview

`GET /api/v1/chat/action-previews/{previewId}`

Read a prepared change exactly as the caller is asked to confirm it.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `previewId` | path | yes | string (uuid) |

Response 200

```json
{
  "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "kind": "example",
  "arguments": {},
  "display": {},
  "sourceRevisions": {},
  "argumentsFingerprint": "abababababababababababababababababababababababababababababababab",
  "expiresAt": "2026-12-01T10:45:00Z",
  "status": "example",
  "executionAllowed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "9adb9fd3-3fa8-5e75-8075-a43b8f1b1bd7"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### recordExactChatApproval

`POST /api/v1/chat/action-previews/{previewId}/confirmations`

Record the caller's explicit approval of exactly one preview; nothing is executed.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `previewId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |
| `Origin` | header | yes | string |

Request

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "argumentsFingerprint": "abababababababababababababababababababababababababababababababab",
  "approved": true
}
```

Response 200

```json
{
  "confirmationId": "afcfc1d5-8934-5029-b71e-55a330ba45f8",
  "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "confirmedAt": "2026-12-01T10:00:00Z",
  "expiresAt": "2026-12-01T10:45:00Z",
  "executionAllowed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "4d2c8222-41ee-548e-8d82-963c9368733d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### executeConfirmedChatLessonAction

`POST /api/v1/chat/action-previews/{previewId}/executions`

Approve and execute exactly one prepared lesson change through the owning service.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `previewId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |
| `Origin` | header | yes | string |

Request

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "argumentsFingerprint": "abababababababababababababababababababababababababababababababab",
  "approved": true
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "version": 1,
  "code": "EXAMPLE_CODE",
  "httpStatus": 1
}
```

Response 409

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "version": 1,
  "code": "EXAMPLE_CODE",
  "httpStatus": 1
}
```

Statuses: `200`, `201`, `202`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getChatLessonExecution

`GET /api/v1/chat/action-previews/{previewId}/execution`

Read the outcome of an executed lesson change.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `previewId` | path | yes | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "version": 1,
  "code": "EXAMPLE_CODE",
  "httpStatus": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "ef01c87e-94e7-5ae0-bcfb-5e55c817fd5d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getAssistantAudit

`GET /api/v1/schools/{schoolId}/assistant-audit`

List who requested and confirmed assistant-prepared changes in the school, with outcomes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `limit` | query | no | integer/string (int32) |
| `before` | query | no | string (date-time) |
| `beforeOperationId` | query | no | string (uuid) |
| `outcome` | query | no | string |
| `tool` | query | no | string |
| `operationId` | query | no | string (uuid) |

Response 200

```json
[
  {
    "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
    "tool": "example",
    "outcome": "example",
    "recordedAt": "2026-12-01T10:00:00Z",
    "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
    "channel": "example",
    "requestDigest": "abababababababababababababababababababababababababababababababab",
    "requestedAt": "2026-12-01T10:00:00Z",
    "confirmedByUserId": "edced95c-3263-5141-8ba6-808fc75be3a0",
    "confirmedAt": "2026-12-01T10:00:00Z",
    "errorCode": "EXAMPLE_CODE"
  }
]
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "65e8f42b-acf6-52a2-9f9e-4bd4536a258f"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## Vairas.ChatBackend

Evidence that one exact lesson action was confirmed, read by the owning service.

### authorizeExactChatLessonAction

`POST /internal/v1/chat/lesson-authorizations/validate`

Tell the owning service whether one exact lesson action was confirmed by its user.

Request

```json
{
  "action": {
    "binding": {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "conversationId": "081840cb-9d42-5174-ae54-79c50cd97f40",
      "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
      "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
      "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
      "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
      "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
      "kind": "example",
      "actionDigest": "abababababababababababababababababababababababababababababababab",
      "commandDigest": "abababababababababababababababababababababababababababababababab"
    },
    "arguments": {},
    "sourceRevisions": {}
  },
  "reconcile": true
}
```

Response 200

```json
{
  "allowed": true,
  "confirmedAt": "2026-12-01T10:00:00Z",
  "expiresAt": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "f7bef987-152a-5812-a500-93569781ab11"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## chat-internal

Evidence of a recorded confirmation, read by workloads.

### queryRecordedChatConfirmation

`POST /internal/v1/chat/confirmations/validate`

Tell a workload whether one exact preview was confirmed by one identity.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "sessionId": "7ab0160a-ef63-5e91-9170-af019ceed33a",
  "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
  "identityId": "bf402a10-ebfa-5298-9fbe-3fb2c1968698",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "argumentsFingerprint": "abababababababababababababababababababababababababababababababab"
}
```

Response 200

```json
{
  "confirmed": true,
  "executionAllowed": true,
  "confirmedAt": "2026-12-01T10:00:00Z",
  "expiresAt": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "RESOURCE_CONFLICT",
  "correlationId": "8a64f268-71c1-571c-aa3e-14b84a57aecf"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`
