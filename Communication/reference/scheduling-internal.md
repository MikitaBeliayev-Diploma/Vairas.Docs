# Vairas Scheduling API — internal operations

School-scoped scheduling, atomic reservations, physical lifecycle and durable owner coordination. Learning credit and vehicle lifecycle belong to their owners.

Generated from `Communication/Api/scheduling-internal.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 17 operations.

Server: `https://localhost:7300` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/internal/v1/lesson-actions/resolve` | [resolveLessonAction](#resolvelessonaction) | Recover an existing command or durably fence its late execution; never dispatch a new command. |
| GET | `/internal/v1/lessons/{lessonId}/training-source` | [getLessonTrainingSource](#getlessontrainingsource) | Return one consistent physical source revision to the authorized Learning workload. |
| POST | `/internal/v1/vehicle-blocks` | [createVehicleBookingBlock](#createvehiclebookingblock) | Acquire an immediate durable vehicle booking block. |
| GET | `/internal/v1/vehicle-blocks/by-operation/{operationId}` | [getVehicleBlockCommandOutcome](#getvehicleblockcommandoutcome) | Resolve a lost vehicle block acknowledgement. |
| POST | `/internal/v1/vehicle-blocks/{blockId}/release` | [releaseVehicleBookingBlock](#releasevehiclebookingblock) | Release one precisely identified block using a distinct command identity. |
| POST | `/internal/v1/school-eligibility-operations` | [prepareSchoolEligibility](#prepareschooleligibility) | Freeze eligibility and protect roster additions before School changes become effective. |
| GET | `/internal/v1/school-eligibility-operations/{operationId}` | [getSchoolEligibilityOutcome](#getschooleligibilityoutcome) | Resolve School coordination by its exact immutable operation identity. |
| POST | `/internal/v1/school-eligibility-operations/{operationId}/{decision}` | [finishSchoolEligibility](#finishschooleligibility) | Finalize only after verifying the authoritative School decision. |
| GET | `/internal/v1/schools/{schoolId}/lesson-impacts` | [getSchoolLessonImpacts](#getschoollessonimpacts) | Return only the owning school's future allocations for preparing an exact change. |
| POST | `/internal/v1/learning/allocations` | [getLearningAllocations](#getlearningallocations) | Return existing curriculum allocations without treating planned time as learning credit. |
| GET | `/internal/v1/learning/assessment-appointments/{appointmentId}` | [getLearningAssessmentAppointment](#getlearningassessmentappointment) | Return an exact retained calendar appointment and pinned definition identity. |
| POST | `/internal/v1/delegated/practical-lessons` | [createPracticalLessonDelegated](#createpracticallessondelegated) | Atomically reserve a practical lesson and all its resources. |
| POST | `/internal/v1/delegated/theory-lessons` | [createTheoryLessonDelegated](#createtheorylessondelegated) | Reserve a theory group, teacher and the exact participant roster. |
| POST | `/internal/v1/delegated/lessons/{lessonId}/rescheduling` | [rescheduleLessonDelegated](#reschedulelessondelegated) | Replace the slot atomically; conflicts retain the original allocation. |
| POST | `/internal/v1/delegated/lessons/{lessonId}/cancellation` | [cancelLessonDelegated](#cancellessondelegated) | Cancel a scheduled lesson and release reservations with retained history. |
| GET | `/internal/v1/notifications/lessons/{lessonId}` | [getLessonNotificationSource](#getlessonnotificationsource) | Read the current lesson revision, state, interval and committed enrollment recipients. |
| POST | `/internal/v1/delegated/scheduling-requests/{requestId}/confirmations` | [confirmScheduleProposalDelegated](#confirmscheduleproposaldelegated) | Revalidate and atomically reserve every lesson in an exact proposal. |

## ConfirmedLessons

Execution of a lesson change that a person confirmed in the assistant.

### resolveLessonAction

`POST /internal/v1/lesson-actions/resolve`

Recover an existing command or durably fence its late execution; never dispatch a new command.

Request

```json
{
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
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "163f99dd-aaa5-5b37-b4b3-e6030b9d989e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Internal

Workload-to-workload operations; require a workload token and are not routed through the Gateway.

### getLessonTrainingSource

`GET /internal/v1/lessons/{lessonId}/training-source`

Return one consistent physical source revision to the authorized Learning workload.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "lessonRevision": 1,
  "kind": "Practical",
  "physicallyCompleted": true,
  "sourceValid": true,
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
  "groupMembershipRevision": 1,
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "4dd84608-235d-5ffc-91c4-ba66b0063e05"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### createVehicleBookingBlock

`POST /internal/v1/vehicle-blocks`

Acquire an immediate durable vehicle booking block.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "reason": "Agreed with the learner.",
  "conflictPolicy": "example"
}
```

Response 201

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "status": "example",
  "updatedAt": "2026-12-01T10:00:00Z",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "status": "example",
  "updatedAt": "2026-12-01T10:00:00Z",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "errorCode": "EXAMPLE_CODE"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getVehicleBlockCommandOutcome

`GET /internal/v1/vehicle-blocks/by-operation/{operationId}`

Resolve a lost vehicle block acknowledgement.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "status": "example",
  "updatedAt": "2026-12-01T10:00:00Z",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "94fe6fa7-0d3c-522c-9cde-6190109661cf"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### releaseVehicleBookingBlock

`POST /internal/v1/vehicle-blocks/{blockId}/release`

Release one precisely identified block using a distinct command identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `blockId` | path | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "releaseOperationId": "1d9afc2a-1ec5-56fb-93f6-844a68125df6",
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "status": "example",
  "updatedAt": "2026-12-01T10:00:00Z",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "56e9d027-0c6f-5f23-9f4b-889b526b9150"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### prepareSchoolEligibility

`POST /internal/v1/school-eligibility-operations`

Freeze eligibility and protect roster additions before School changes become effective.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "beforeRevision": 1,
  "afterRevision": 1,
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "effectiveFrom": "2026-12-01T10:00:00Z",
  "reducesEligibility": true,
  "resourceKind": "example",
  "resourceId": "c47ba561-f5ad-51d1-a3ee-3191a04a43c4",
  "rosters": [
    {
      "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
      "expectedRevision": 1,
      "membershipRevision": 1,
      "participants": [
        {
          "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
          "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b"
        }
      ]
    }
  ]
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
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
  "correlationId": "9c50cf10-d8b6-5606-860a-3927f5865467"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchoolEligibilityOutcome

`GET /internal/v1/school-eligibility-operations/{operationId}`

Resolve School coordination by its exact immutable operation identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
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
  "correlationId": "c629a28a-0450-592e-b3a9-d333a4457206"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### finishSchoolEligibility

`POST /internal/v1/school-eligibility-operations/{operationId}/{decision}`

Finalize only after verifying the authoritative School decision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `decision` | path | yes | string |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "example",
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
  "correlationId": "adf4e79b-6a4a-53c6-9e9a-b426aca66e1e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchoolLessonImpacts

`GET /internal/v1/schools/{schoolId}/lesson-impacts`

Return only the owning school's future allocations for preparing an exact change.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `targetKind` | query | no | string |
| `targetId` | query | no | string (uuid) |
| `from` | query | no | string (date-time) |

Response 200

```json
[
  {
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "kind": "Practical",
    "status": "Scheduled",
    "version": 1,
    "startsAt": "2026-12-01T10:00:00Z",
    "endsAt": "2026-12-01T10:45:00Z",
    "actualStart": "2026-12-01T10:00:00Z",
    "actualEnd": "2026-12-01T10:45:00Z",
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
    "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
    "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
    "groupMembershipRevision": 1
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
  "correlationId": "ee3d3134-2105-5a48-90bc-128b875dae68"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## LearningIntegration

Facts Learning Tracking reads to keep training records consistent.

### getLearningAllocations

`POST /internal/v1/learning/allocations`

Return existing curriculum allocations without treating planned time as learning credit.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "groupIds": [
    "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
  ]
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "revision": 1,
  "items": [
    {
      "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
      "kind": "Practical",
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
      "minutes": 1,
      "status": "example"
    }
  ]
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "4309b761-f11f-59e7-ab3f-0d4782ddc426"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getLearningAssessmentAppointment

`GET /internal/v1/learning/assessment-appointments/{appointmentId}`

Return an exact retained calendar appointment and pinned definition identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `appointmentId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "status": "example",
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "410b5969-f60c-5651-bb4c-b95389b7ca3d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Lessons

Booking, rescheduling, cancelling and completing practical and theory lessons; lesson lists and availability.

### createPracticalLessonDelegated

`POST /internal/v1/delegated/practical-lessons`

Atomically reserve a practical lesson and all its resources.

Requires scheduling.mcp.write, an independently validated X-User-Authorization token and an exact X-Confirmation-ID.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "category": "B",
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "reason": "Agreed with the learner."
}
```

Response 201

```json
{
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "Practical",
  "status": "Scheduled",
  "version": 1,
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "groupMembershipRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "b8e71e99-a135-5de9-9dbc-581e4dcbd665"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### createTheoryLessonDelegated

`POST /internal/v1/delegated/theory-lessons`

Reserve a theory group, teacher and the exact participant roster.

Requires scheduling.mcp.write, an independently validated X-User-Authorization token and an exact X-Confirmation-ID.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "category": "B",
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "reason": "Agreed with the learner."
}
```

Response 201

```json
{
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "Practical",
  "status": "Scheduled",
  "version": 1,
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "groupMembershipRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f25fb766-6a58-5edd-96f0-0481fbf0faa4"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### rescheduleLessonDelegated

`POST /internal/v1/delegated/lessons/{lessonId}/rescheduling`

Replace the slot atomically; conflicts retain the original allocation.

Requires scheduling.mcp.write, an independently validated X-User-Authorization token and an exact X-Confirmation-ID.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedVersion": 1,
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "Practical",
  "status": "Scheduled",
  "version": 1,
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "groupMembershipRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "45997bb1-3758-5c04-b762-651e1de008ae"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### cancelLessonDelegated

`POST /internal/v1/delegated/lessons/{lessonId}/cancellation`

Cancel a scheduled lesson and release reservations with retained history.

Requires scheduling.mcp.write, an independently validated X-User-Authorization token and an exact X-Confirmation-ID.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedVersion": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "Practical",
  "status": "Scheduled",
  "version": 1,
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "groupMembershipRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "cdeb6100-e213-53b8-b8d4-b117c71bea47"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## NotificationSource

Facts the Notifications service reads to compose a message for the right recipients.

### getLessonNotificationSource

`GET /internal/v1/notifications/lessons/{lessonId}`

Read the current lesson revision, state, interval and committed enrollment recipients.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
  "revision": 1,
  "kind": "example",
  "status": "example",
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "assessedAt": "2026-12-01T10:00:00Z",
  "outcome": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9203239f-aab1-5be9-9092-4fb788fcfdac"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Planning

Scheduling drafts, submitted requests, generated proposals, confirmation, school rules and assessment appointments.

### confirmScheduleProposalDelegated

`POST /internal/v1/delegated/scheduling-requests/{requestId}/confirmations`

Revalidate and atomically reserve every lesson in an exact proposal.

Requires scheduling.mcp.write, an independently validated X-User-Authorization token and an exact X-Confirmation-ID.

| Parameter | In | Required | Type |
|---|---|---|---|
| `requestId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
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
  "status": "Pending",
  "lessonIds": [
    "bc47dd24-95b5-5473-a75b-2d9119b80423"
  ],
  "code": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "d489f703-eb7d-5bca-a174-797e6521831f"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`
