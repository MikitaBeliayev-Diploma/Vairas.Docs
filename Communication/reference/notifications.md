# Vairas Notifications API

School templates, authorized status and Pending cancellation. Durable Scheduling/Learning consumption, current owner/contact revalidation and Gmail API delivery run through configured background workers. Workers default to disabled until external credentials are supplied.

Generated from `Communication/Api/notifications.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 8 operations.

Server: `https://localhost:7600` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/api/v1/schools/{schoolId}/notification-templates` | [getNotificationTemplates](#getnotificationtemplates) | List school templates under current school administrator authority. |
| POST | `/api/v1/schools/{schoolId}/notification-templates` | [createNotificationTemplate](#createnotificationtemplate) | Create an active template. One active template per school and type. |
| GET | `/api/v1/schools/{schoolId}/notification-templates/{templateId}` | [getNotificationTemplate](#getnotificationtemplate) | Read one school template. |
| PUT | `/api/v1/schools/{schoolId}/notification-templates/{templateId}` | [updateNotificationTemplate](#updatenotificationtemplate) | Update template content with its expected revision. |
| POST | `/api/v1/schools/{schoolId}/notification-templates/{templateId}/archive` | [archiveNotificationTemplate](#archivenotificationtemplate) | Archive an active template without changing historical notifications. |
| GET | `/api/v1/schools/{schoolId}/notifications` | [listNotifications](#listnotifications) | List the school's recent notifications with their delivery state, newest first; no text and no address. |
| GET | `/api/v1/schools/{schoolId}/notifications/{notificationId}` | [getNotificationStatus](#getnotificationstatus) | Read status as the recipient or a current school administrator. |
| POST | `/api/v1/schools/{schoolId}/notifications/{notificationId}/cancel` | [cancelPendingNotification](#cancelpendingnotification) | Cancel a Pending notification. Sending and DeliveryUnknown cannot be recalled. |

## Notifications

Notification templates of a school and the delivery state of individual notifications.

### getNotificationTemplates

`GET /api/v1/schools/{schoolId}/notification-templates`

List school templates under current school administrator authority.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
    "type": "LessonScheduled",
    "subjectTemplate": "example",
    "bodyTemplate": "example",
    "status": "Active",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "updatedAt": "2026-12-01T10:00:00Z",
    "audience": "example"
  }
]
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "67f1ffb2-9f68-5fe2-93b5-482eb2ea3421"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### createNotificationTemplate

`POST /api/v1/schools/{schoolId}/notification-templates`

Create an active template. One active template per school and type.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "type": "LessonScheduled",
  "subjectTemplate": "example",
  "bodyTemplate": "example",
  "audience": "example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
    "type": "LessonScheduled",
    "subjectTemplate": "example",
    "bodyTemplate": "example",
    "status": "Active",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "updatedAt": "2026-12-01T10:00:00Z",
    "audience": "example"
  },
  "replayed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "67f1ffb2-9f68-5fe2-93b5-482eb2ea3421"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### getNotificationTemplate

`GET /api/v1/schools/{schoolId}/notification-templates/{templateId}`

Read one school template.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |

Response 200

```json
{
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "type": "LessonScheduled",
  "subjectTemplate": "example",
  "bodyTemplate": "example",
  "status": "Active",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "updatedAt": "2026-12-01T10:00:00Z",
  "audience": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f3dd1a4a-f332-54b0-a9b9-c7ddc2991442"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### updateNotificationTemplate

`PUT /api/v1/schools/{schoolId}/notification-templates/{templateId}`

Update template content with its expected revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "subjectTemplate": "example",
  "bodyTemplate": "example",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
    "type": "LessonScheduled",
    "subjectTemplate": "example",
    "bodyTemplate": "example",
    "status": "Active",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "updatedAt": "2026-12-01T10:00:00Z",
    "audience": "example"
  },
  "replayed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f3dd1a4a-f332-54b0-a9b9-c7ddc2991442"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### archiveNotificationTemplate

`POST /api/v1/schools/{schoolId}/notification-templates/{templateId}/archive`

Archive an active template without changing historical notifications.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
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
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
    "type": "LessonScheduled",
    "subjectTemplate": "example",
    "bodyTemplate": "example",
    "status": "Active",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "updatedAt": "2026-12-01T10:00:00Z",
    "audience": "example"
  },
  "replayed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "06ab9d65-fc51-5577-aa70-a9f8c79a02ba"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### listNotifications

`GET /api/v1/schools/{schoolId}/notifications`

List the school's recent notifications with their delivery state, newest first; no text and no address.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `limit` | query | no | integer/string (int32) |
| `before` | query | no | string (date-time) |

Response 200

```json
[
  {
    "notificationId": "209acf40-7bb5-52b8-b36b-b55363a56342",
    "type": "LessonScheduled",
    "recipientUserId": "ea617a67-e357-5438-928f-8bcea557e2dc",
    "status": "Pending",
    "attemptCount": 1,
    "scheduledAt": "2026-12-01T10:00:00Z",
    "sentAt": "2026-12-01T10:00:00Z",
    "failureCode": "EXAMPLE_CODE",
    "updatedAt": "2026-12-01T10:00:00Z"
  }
]
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "3ec9059b-0d12-564b-95fe-c8a7d5b7624a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### getNotificationStatus

`GET /api/v1/schools/{schoolId}/notifications/{notificationId}`

Read status as the recipient or a current school administrator.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `notificationId` | path | yes | string (uuid) |

Response 200

```json
{
  "notificationId": "209acf40-7bb5-52b8-b36b-b55363a56342",
  "status": "Pending",
  "revision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "3e065fb4-7673-5b12-8b30-93d613374121"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`

### cancelPendingNotification

`POST /api/v1/schools/{schoolId}/notifications/{notificationId}/cancel`

Cancel a Pending notification. Sending and DeliveryUnknown cannot be recalled.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `notificationId` | path | yes | string (uuid) |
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
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "notificationId": "209acf40-7bb5-52b8-b36b-b55363a56342",
    "status": "Pending",
    "revision": 1
  },
  "replayed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "4b9ba954-eb15-5cfc-af5f-5655bae6b488"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `500`, `503`
