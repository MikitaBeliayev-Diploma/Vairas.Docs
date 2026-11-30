# Vairas Scheduling API

School-scoped scheduling, atomic reservations, physical lifecycle and durable owner coordination. Learning credit and vehicle lifecycle belong to their owners.

Generated from `Communication/Api/scheduling.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 54 operations.

Server: `https://localhost:7300` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/api/v1/practical-lessons/booking-previews` | [previewPracticalBooking](#previewpracticalbooking) | Validate an exact practical booking without reserving or writing facts. |
| POST | `/api/v1/practical-lessons/{lessonId}/rescheduling-previews` | [previewPracticalRescheduling](#previewpracticalrescheduling) | Validate a move while excluding the lesson's existing reservations. |
| POST | `/api/v1/practical-lessons/confirmed-bookings` | [executeConfirmedLessonBooking](#executeconfirmedlessonbooking) | Execute exactly one human-confirmed practical lesson booking. |
| POST | `/api/v1/practical-lessons/confirmed-reschedulings` | [executeConfirmedLessonRescheduling](#executeconfirmedlessonrescheduling) | Move exactly one human-confirmed practical lesson with optimistic version checking. |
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
| GET | `/api/v1/schools/{schoolId}/lesson-reviews` | [listLessonReviews](#listlessonreviews) | List bookings an administrator must review because a participant's account was deactivated. |
| POST | `/api/v1/schools/{schoolId}/lesson-reviews/{reviewId}/resolution` | [resolveLessonReview](#resolvelessonreview) | Record the administrator's decision once; cancel or reschedule the booking through its own command first. |
| POST | `/api/v1/practical-lessons` | [createPracticalLesson](#createpracticallesson) | Atomically reserve a practical lesson and all its resources. |
| POST | `/internal/v1/delegated/practical-lessons` | [createPracticalLessonDelegated](#createpracticallessondelegated) | Atomically reserve a practical lesson and all its resources. |
| POST | `/api/v1/theory-lessons` | [createTheoryLesson](#createtheorylesson) | Reserve a theory group, teacher and the exact participant roster. |
| POST | `/internal/v1/delegated/theory-lessons` | [createTheoryLessonDelegated](#createtheorylessondelegated) | Reserve a theory group, teacher and the exact participant roster. |
| GET | `/api/v1/practical-lessons/{lessonId}` | [getPracticalLesson](#getpracticallesson) | Read an authorized practical or theory lesson. |
| GET | `/api/v1/theory-lessons/{lessonId}` | [getTheoryLesson](#gettheorylesson) | Read an authorized practical or theory lesson. |
| POST | `/api/v1/practical-lessons/{lessonId}/rescheduling` | [reschedulePracticalLesson](#reschedulepracticallesson) | Replace the slot atomically; conflicts retain the original allocation. |
| POST | `/api/v1/theory-lessons/{lessonId}/rescheduling` | [rescheduleTheoryLesson](#rescheduletheorylesson) | Replace the slot atomically; conflicts retain the original allocation. |
| POST | `/internal/v1/delegated/lessons/{lessonId}/rescheduling` | [rescheduleLessonDelegated](#reschedulelessondelegated) | Replace the slot atomically; conflicts retain the original allocation. |
| POST | `/api/v1/practical-lessons/{lessonId}/cancellation` | [cancelPracticalLesson](#cancelpracticallesson) | Cancel a scheduled lesson and release reservations with retained history. |
| POST | `/api/v1/theory-lessons/{lessonId}/cancellation` | [cancelTheoryLesson](#canceltheorylesson) | Cancel a scheduled lesson and release reservations with retained history. |
| POST | `/internal/v1/delegated/lessons/{lessonId}/cancellation` | [cancelLessonDelegated](#cancellessondelegated) | Cancel a scheduled lesson and release reservations with retained history. |
| POST | `/api/v1/practical-lessons/{lessonId}/completion` | [completePracticalLesson](#completepracticallesson) | Assigned teacher records physical completion, without awarding learning credit. |
| POST | `/api/v1/theory-lessons/{lessonId}/completion` | [completeTheoryLesson](#completetheorylesson) | Assigned teacher records physical completion, without awarding learning credit. |
| PATCH | `/api/v1/lessons/{lessonId}/actual-interval` | [correctLessonActualInterval](#correctlessonactualinterval) | Correct a completed physical interval with explicit School correction authority and reason. |
| GET | `/api/v1/users/me/lessons` | [getMyLessons](#getmylessons) | List the authenticated student's or assigned teacher's own lessons; with scope "school" an administrator lists every lesson of the School. |
| GET | `/api/v1/schools/{schoolId}/lessons` | [listSchoolLessons](#listschoollessons) | List every lesson of the School in a bounded window. Administrators only. |
| GET | `/api/v1/scheduling-operations/{operationId}` | [getSchedulingOperation](#getschedulingoperation) | Reconcile an ambiguous command using the same operation identity. |
| GET | `/api/v1/schools/{schoolId}/availability` | [findAvailableLessons](#findavailablelessons) | Find bounded provisional slots without exposing foreign calendars. |
| GET | `/internal/v1/notifications/lessons/{lessonId}` | [getLessonNotificationSource](#getlessonnotificationsource) | Read the current lesson revision, state, interval and committed enrollment recipients. |
| GET | `/api/v1/scheduling-requests` | [listSchedulingRequests](#listschedulingrequests) | List the latest authorized school scheduling requests without browser identifier tracking. |
| POST | `/api/v1/scheduling-requests` | [createSchedulingDraft](#createschedulingdraft) | Save an incomplete school-scoped draft without proposing or reserving lessons. |
| GET | `/api/v1/scheduling-requests/{requestId}/proposals/{revision}` | [getScheduleProposal](#getscheduleproposal) | Read an existing generated proposal without rerunning the solver. |
| PUT | `/api/v1/scheduling-requests/{requestId}` | [reviseSchedulingDraft](#reviseschedulingdraft) | Create a new editable revision and supersede any pending source proposal. |
| GET | `/api/v1/scheduling-requests/{requestId}` | [getSchedulingRequest](#getschedulingrequest) | Read the latest authorized revision with safe missing-input categories. |
| GET | `/api/v1/scheduling-requests/{requestId}/inputs` | [getSchedulingRequestInputs](#getschedulingrequestinputs) | Read the persisted inputs of the latest authorized request revision without making it editable. |
| POST | `/api/v1/scheduling-requests/{requestId}/submissions` | [submitSchedulingRequest](#submitschedulingrequest) | Validate authoritative inputs and freeze the exact request revision. |
| POST | `/api/v1/scheduling-requests/{requestId}/proposals` | [generateScheduleProposal](#generatescheduleproposal) | Generate an unconfirmed proposal or prove infeasibility within the bounded input space. |
| POST | `/api/v1/scheduling-requests/{requestId}/confirmations` | [confirmScheduleProposal](#confirmscheduleproposal) | Revalidate and atomically reserve every lesson in an exact proposal. |
| POST | `/internal/v1/delegated/scheduling-requests/{requestId}/confirmations` | [confirmScheduleProposalDelegated](#confirmscheduleproposaldelegated) | Revalidate and atomically reserve every lesson in an exact proposal. |
| POST | `/api/v1/schools/{schoolId}/scheduling-rule-versions` | [createSchoolRuleVersion](#createschoolruleversion) | Publish a new immutable School rule without weakening verified law. |
| GET | `/api/v1/schools/{schoolId}/scheduling-rule-versions` | [listSchoolRuleVersions](#listschoolruleversions) | List the School rule history and applicable legal baseline; effectiveOnly returns the rules in force now. |
| GET | `/api/v1/schools/{schoolId}/scheduling-rule-versions/{ruleVersionId}` | [getSchoolRuleVersion](#getschoolruleversion) | Read the identity, revision and verification state of an authorized School rule version. |
| POST | `/api/v1/assessment-appointments` | [scheduleAssessmentAppointment](#scheduleassessmentappointment) | Schedule an appointment from current authoritative assessment/readiness evidence. |
| GET | `/api/v1/assessment-appointments` | [listAssessmentAppointments](#listassessmentappointments) | List authorized enrollment assessment allocations, including repeated appointments. |
| GET | `/api/v1/assessment-appointments/{appointmentId}` | [getAssessmentAppointment](#getassessmentappointment) | Read an authorized assessment time/resource allocation. |
| POST | `/api/v1/assessment-appointments/{appointmentId}/cancellation` | [cancelAssessmentAppointment](#cancelassessmentappointment) | Cancel an appointment without changing Learning readiness or results. |

## AssistantPreviews

Advisory previews of a booking or a move prepared for the assistant; nothing is reserved.

### previewPracticalBooking

`POST /api/v1/practical-lessons/booking-previews`

Validate an exact practical booking without reserving or writing facts.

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
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
}
```

Response 200

```json
{
  "previewVersion": "1",
  "kind": "example",
  "arguments": {},
  "sourceRevisions": {},
  "display": {}
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2c4d38e9-5f2c-5468-8591-193cb7243d63"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### previewPracticalRescheduling

`POST /api/v1/practical-lessons/{lessonId}/rescheduling-previews`

Validate a move while excluding the lesson's existing reservations.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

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
  "previewVersion": "1",
  "kind": "example",
  "arguments": {},
  "sourceRevisions": {},
  "display": {}
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2287eed0-ae92-50f8-857b-565c765a8941"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## ConfirmedLessons

Execution of a lesson change that a person confirmed in the assistant.

### executeConfirmedLessonBooking

`POST /api/v1/practical-lessons/confirmed-bookings`

Execute exactly one human-confirmed practical lesson booking.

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

Response 201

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

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### executeConfirmedLessonRescheduling

`POST /api/v1/practical-lessons/confirmed-reschedulings`

Move exactly one human-confirmed practical lesson with optimistic version checking.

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
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "version": 1,
  "code": "EXAMPLE_CODE",
  "httpStatus": 1
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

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


## LessonReviews

Reviews of lessons affected by a deactivated account, and their resolution.

### listLessonReviews

`GET /api/v1/schools/{schoolId}/lesson-reviews`

List bookings an administrator must review because a participant's account was deactivated.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `includeResolved` | query | no | boolean |

Response 200

```json
[
  {
    "reviewId": "a602e099-bba0-5075-bcac-3ddafe42e93e",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "targetKind": "example",
    "targetId": "d615ba36-081d-5315-8e37-45256818f629",
    "reasonCode": "Agreed with the learner.",
    "subjectRole": "example",
    "subjectUserId": "bd6bd805-fb7b-50f7-b1ec-c9abf9082772",
    "sourceEventId": "352342fb-e3ef-5927-aa43-e3f45378f2d0",
    "raisedAt": "2026-12-01T10:00:00Z",
    "resolvedAt": "2026-12-01T10:00:00Z",
    "resolvedByUserId": "84ebdcae-28cf-5f35-abd5-eea43e6f8604",
    "resolutionNote": "Agreed with the learner."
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
  "correlationId": "40373026-20a5-5d31-a6d9-0e1f10875b4d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### resolveLessonReview

`POST /api/v1/schools/{schoolId}/lesson-reviews/{reviewId}/resolution`

Record the administrator's decision once; cancel or reschedule the booking through its own command first.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `reviewId` | path | yes | string (uuid) |

Request

```json
{
  "note": "Agreed with the learner."
}
```

Response 200

```json
{
  "reviewId": "a602e099-bba0-5075-bcac-3ddafe42e93e",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "targetKind": "example",
  "targetId": "d615ba36-081d-5315-8e37-45256818f629",
  "reasonCode": "Agreed with the learner.",
  "subjectRole": "example",
  "subjectUserId": "bd6bd805-fb7b-50f7-b1ec-c9abf9082772",
  "sourceEventId": "352342fb-e3ef-5927-aa43-e3f45378f2d0",
  "raisedAt": "2026-12-01T10:00:00Z",
  "resolvedAt": "2026-12-01T10:00:00Z",
  "resolvedByUserId": "84ebdcae-28cf-5f35-abd5-eea43e6f8604",
  "resolutionNote": "Agreed with the learner."
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "ccd76fc0-d034-5e8d-87e8-2ee1bbb79d73"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Lessons

Booking, rescheduling, cancelling and completing practical and theory lessons; lesson lists and availability.

### createPracticalLesson

`POST /api/v1/practical-lessons`

Atomically reserve a practical lesson and all its resources.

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
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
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
  "code": "RESOURCE_UNAVAILABLE",
  "correlationId": "635a940a-f71b-5440-9bee-b7e811fbce6c"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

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

### createTheoryLesson

`POST /api/v1/theory-lessons`

Reserve a theory group, teacher and the exact participant roster.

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
  "startsAt": "2026-12-02T16:00:00Z",
  "endsAt": "2026-12-02T16:45:00Z",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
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
  "correlationId": "0c0efc6a-1473-5d21-a499-c6a6029bf0e2"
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

### getPracticalLesson

`GET /api/v1/practical-lessons/{lessonId}`

Read an authorized practical or theory lesson.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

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
  "correlationId": "d5abf5a0-d5c1-51d5-8d53-43bc6edf1ee3"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getTheoryLesson

`GET /api/v1/theory-lessons/{lessonId}`

Read an authorized practical or theory lesson.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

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
  "correlationId": "9326fe94-91c0-52ae-b035-0a0f87ac8f98"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### reschedulePracticalLesson

`POST /api/v1/practical-lessons/{lessonId}/rescheduling`

Replace the slot atomically; conflicts retain the original allocation.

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
  "correlationId": "0d7d71a5-4559-5705-82fa-67f0e74a6fee"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### rescheduleTheoryLesson

`POST /api/v1/theory-lessons/{lessonId}/rescheduling`

Replace the slot atomically; conflicts retain the original allocation.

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
  "correlationId": "a8e4dc49-1c42-593b-9d2b-a2ddaf8cb36e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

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

### cancelPracticalLesson

`POST /api/v1/practical-lessons/{lessonId}/cancellation`

Cancel a scheduled lesson and release reservations with retained history.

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
  "correlationId": "bf5505b7-fc7a-53a5-9cfd-2dffb4ab378b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### cancelTheoryLesson

`POST /api/v1/theory-lessons/{lessonId}/cancellation`

Cancel a scheduled lesson and release reservations with retained history.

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
  "correlationId": "5bd5531a-5ce2-53df-b957-05203a47c281"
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

### completePracticalLesson

`POST /api/v1/practical-lessons/{lessonId}/completion`

Assigned teacher records physical completion, without awarding learning credit.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedVersion": 1,
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z"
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
  "correlationId": "7ec53ca6-ab0f-59ba-b691-8742235a0460"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### completeTheoryLesson

`POST /api/v1/theory-lessons/{lessonId}/completion`

Assigned teacher records physical completion, without awarding learning credit.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedVersion": 1,
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z"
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
  "correlationId": "1ae06ff6-2af8-5545-9005-823f20122449"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### correctLessonActualInterval

`PATCH /api/v1/lessons/{lessonId}/actual-interval`

Correct a completed physical interval with explicit School correction authority and reason.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedVersion": 1,
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z",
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
  "correlationId": "9b54072b-9dc9-5665-b67c-d889759dba1c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getMyLessons

`GET /api/v1/users/me/lessons`

List the authenticated student's or assigned teacher's own lessons; with scope "school" an administrator lists every lesson of the School.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `from` | query | no | string (date-time) |
| `to` | query | no | string (date-time) |
| `scope` | query | no | string |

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
  "correlationId": "9145e662-7f4b-52c5-8951-c9bd712ba8da"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listSchoolLessons

`GET /api/v1/schools/{schoolId}/lessons`

List every lesson of the School in a bounded window. Administrators only.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `from` | query | no | string (date-time) |
| `to` | query | no | string (date-time) |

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
  "correlationId": "cd653f64-f15a-50d2-ba86-3091c2048547"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchedulingOperation

`GET /api/v1/scheduling-operations/{operationId}`

Reconcile an ambiguous command using the same operation identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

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
  "correlationId": "ed599c55-c5e0-55d3-9a8d-34d5ccf4397b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### findAvailableLessons

`GET /api/v1/schools/{schoolId}/availability`

Find bounded provisional slots without exposing foreign calendars.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `branchId` | query | no | string (uuid) |
| `teacherId` | query | no | string (uuid) |
| `category` | query | no | string |
| `from` | query | no | string (date-time) |
| `to` | query | no | string (date-time) |
| `durationMinutes` | query | no | integer/string (int32) |
| `enrollmentId` | query | no | string (uuid) |
| `studentId` | query | no | string (uuid) |
| `vehicleId` | query | no | string (uuid) |
| `groupId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "slots": [
    {
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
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
  "correlationId": "0a041aa1-8936-5a27-9468-73cae6e87ac7"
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

### listSchedulingRequests

`GET /api/v1/scheduling-requests`

List the latest authorized school scheduling requests without browser identifier tracking.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `offset` | query | no | integer/string (int32) |
| `limit` | query | no | integer/string (int32) |

Response 200

```json
{
  "items": [
    {
      "request": {
        "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
        "revision": 1,
        "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
        "status": "Draft",
        "missingItems": [
          "example"
        ]
      },
      "inputs": {
        "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
      },
      "createdAt": "2026-12-01T10:00:00Z",
      "modifiedAt": "2026-12-01T10:00:00Z",
      "hasProposal": true
    }
  ],
  "nextOffset": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "76c44b04-f606-557e-abe1-d5daf28d1249"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### createSchedulingDraft

`POST /api/v1/scheduling-requests`

Save an incomplete school-scoped draft without proposing or reserving lessons.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "groupIds": [
    "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
  ],
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ],
  "vehicleIds": [
    "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
  ],
  "planningStart": "2026-12-01",
  "planningEnd": "2026-12-01",
  "ruleVersionIds": [
    "eeb76411-82b1-5378-ac5b-faf1425370be"
  ],
  "windows": [
    {
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "expectedRevision": 1,
  "recurrences": [
    {
      "frequency": "Daily",
      "interval": 1,
      "weekdays": [
        1
      ],
      "localStartTime": "10:00:00",
      "startsOn": "2026-12-01",
      "endsOn": "2026-12-01",
      "occurrenceCount": 1,
      "demandId": "fccf536d-bc0c-5036-b757-f1e8911e9165"
    }
  ]
}
```

Response 201

```json
{
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Draft",
  "missingItems": [
    "example"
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
  "correlationId": "76c44b04-f606-557e-abe1-d5daf28d1249"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getScheduleProposal

`GET /api/v1/scheduling-requests/{requestId}/proposals/{revision}`

Read an existing generated proposal without rerunning the solver.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `requestId` | path | yes | string (uuid) |
| `revision` | path | yes | integer (int32) |

Response 200

```json
{
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "status": "Draft",
  "lessons": [
    {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
      "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
      "category": "B",
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "theoryLessons": [
    {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
      "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
      "category": "B",
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "issues": [
    "example"
  ],
  "unmetPreferences": [
    "example"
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
  "correlationId": "ad9ee005-d687-5c4d-800f-25710a697215"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### reviseSchedulingDraft

`PUT /api/v1/scheduling-requests/{requestId}`

Create a new editable revision and supersede any pending source proposal.

| Parameter | In | Required | Type |
|---|---|---|---|
| `requestId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "groupIds": [
    "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
  ],
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ],
  "vehicleIds": [
    "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
  ],
  "planningStart": "2026-12-01",
  "planningEnd": "2026-12-01",
  "ruleVersionIds": [
    "eeb76411-82b1-5378-ac5b-faf1425370be"
  ],
  "windows": [
    {
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "expectedRevision": 1,
  "recurrences": [
    {
      "frequency": "Daily",
      "interval": 1,
      "weekdays": [
        1
      ],
      "localStartTime": "10:00:00",
      "startsOn": "2026-12-01",
      "endsOn": "2026-12-01",
      "occurrenceCount": 1,
      "demandId": "fccf536d-bc0c-5036-b757-f1e8911e9165"
    }
  ]
}
```

Response 200

```json
{
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Draft",
  "missingItems": [
    "example"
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
  "correlationId": "46c25e4b-ffef-5716-b642-991e2bba9120"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchedulingRequest

`GET /api/v1/scheduling-requests/{requestId}`

Read the latest authorized revision with safe missing-input categories.

| Parameter | In | Required | Type |
|---|---|---|---|
| `requestId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Draft",
  "missingItems": [
    "example"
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
  "correlationId": "46c25e4b-ffef-5716-b642-991e2bba9120"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchedulingRequestInputs

`GET /api/v1/scheduling-requests/{requestId}/inputs`

Read the persisted inputs of the latest authorized request revision without making it editable.

| Parameter | In | Required | Type |
|---|---|---|---|
| `requestId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "groupIds": [
    "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
  ],
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ],
  "vehicleIds": [
    "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
  ],
  "planningStart": "2026-12-01",
  "planningEnd": "2026-12-01",
  "ruleVersionIds": [
    "eeb76411-82b1-5378-ac5b-faf1425370be"
  ],
  "windows": [
    {
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "expectedRevision": 1,
  "recurrences": [
    {
      "frequency": "Daily",
      "interval": 1,
      "weekdays": [
        1
      ],
      "localStartTime": "10:00:00",
      "startsOn": "2026-12-01",
      "endsOn": "2026-12-01",
      "occurrenceCount": 1,
      "demandId": "fccf536d-bc0c-5036-b757-f1e8911e9165"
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
  "correlationId": "b5ae32c9-ecf7-5596-b9cb-53a015b2988a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### submitSchedulingRequest

`POST /api/v1/scheduling-requests/{requestId}/submissions`

Validate authoritative inputs and freeze the exact request revision.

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
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Draft",
  "missingItems": [
    "example"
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
  "correlationId": "6425f875-7e34-503f-a79b-a8ea84ca0df2"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### generateScheduleProposal

`POST /api/v1/scheduling-requests/{requestId}/proposals`

Generate an unconfirmed proposal or prove infeasibility within the bounded input space.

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
  "requestId": "0438c7f3-e5c9-5a27-aed2-75137a50a482",
  "revision": 1,
  "status": "Draft",
  "lessons": [
    {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
      "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
      "category": "B",
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "theoryLessons": [
    {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
      "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
      "category": "B",
      "startsAt": "2026-12-01T10:00:00Z",
      "endsAt": "2026-12-01T10:45:00Z"
    }
  ],
  "issues": [
    "example"
  ],
  "unmetPreferences": [
    "example"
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
  "correlationId": "c52cd61d-d7ec-51fd-b5b7-2b571ac1877e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### confirmScheduleProposal

`POST /api/v1/scheduling-requests/{requestId}/confirmations`

Revalidate and atomically reserve every lesson in an exact proposal.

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
  "correlationId": "55679f42-df77-5d23-be0e-1317e26c4555"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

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

### createSchoolRuleVersion

`POST /api/v1/schools/{schoolId}/scheduling-rule-versions`

Publish a new immutable School rule without weakening verified law.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "ruleType": "example",
  "value": 1,
  "expectedRevision": 1,
  "unit": "example",
  "scopeKind": "example",
  "effectiveFrom": "2026-12-01T10:00:00Z",
  "sourceReference": "example",
  "ruleId": "4af7fd47-a885-5798-aece-9e01d712fb49",
  "scopeResourceId": "c69638a2-03d3-5628-89e7-cb7cb4e7dbc5",
  "severity": "example",
  "effectiveTo": "2026-12-01T10:45:00Z",
  "reason": "Agreed with the learner."
}
```

Response 201

```json
{
  "ruleVersionId": "eeb76411-82b1-5378-ac5b-faf1425370be",
  "ruleId": "4af7fd47-a885-5798-aece-9e01d712fb49",
  "revision": 1,
  "status": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "691bc81f-9101-502d-a325-bfa798a39860"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listSchoolRuleVersions

`GET /api/v1/schools/{schoolId}/scheduling-rule-versions`

List the School rule history and applicable legal baseline; effectiveOnly returns the rules in force now.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `ruleId` | query | no | string (uuid) |
| `effectiveOnly` | query | no | boolean |
| `limit` | query | no | integer/string (int32) |

Response 200

```json
[
  {
    "ruleVersionId": "eeb76411-82b1-5378-ac5b-faf1425370be",
    "ruleId": "4af7fd47-a885-5798-aece-9e01d712fb49",
    "revision": 1,
    "ruleType": "example",
    "sourceKind": "example",
    "severity": "example",
    "scopeKind": "example",
    "scopeResourceId": "c69638a2-03d3-5628-89e7-cb7cb4e7dbc5",
    "value": 1.5,
    "unit": "example",
    "effectiveFrom": "2026-12-01T10:00:00Z",
    "effectiveTo": "2026-12-01T10:45:00Z",
    "verificationStatus": "example",
    "superseded": true,
    "effectiveNow": true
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
  "correlationId": "691bc81f-9101-502d-a325-bfa798a39860"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getSchoolRuleVersion

`GET /api/v1/schools/{schoolId}/scheduling-rule-versions/{ruleVersionId}`

Read the identity, revision and verification state of an authorized School rule version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `ruleVersionId` | path | yes | string (uuid) |

Response 200

```json
{
  "ruleVersionId": "eeb76411-82b1-5378-ac5b-faf1425370be",
  "ruleId": "4af7fd47-a885-5798-aece-9e01d712fb49",
  "revision": 1,
  "status": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "1a039420-67bb-5d2f-a263-3bf369aeb79a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### scheduleAssessmentAppointment

`POST /api/v1/assessment-appointments`

Schedule an appointment from current authoritative assessment/readiness evidence.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "readinessEvaluationId": "c0eb9f43-4500-511b-bfaa-7937bae9d257",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
  "reason": "Agreed with the learner.",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0"
}
```

Response 201

```json
{
  "appointmentId": "a8df0f06-c3b7-5da9-8d37-477702a0f05f",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Scheduled",
  "version": 1,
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
  "correlationId": "d170aee5-0b5f-559d-a616-c1670859bad4"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listAssessmentAppointments

`GET /api/v1/assessment-appointments`

List authorized enrollment assessment allocations, including repeated appointments.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `enrollmentId` | query | no | string (uuid) |

Response 200

```json
[
  {
    "appointmentId": "a8df0f06-c3b7-5da9-8d37-477702a0f05f",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
    "readinessEvaluationId": "c0eb9f43-4500-511b-bfaa-7937bae9d257",
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
    "status": "Scheduled",
    "version": 1,
    "startsAt": "2026-12-01T10:00:00Z",
    "endsAt": "2026-12-01T10:45:00Z"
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
  "correlationId": "d170aee5-0b5f-559d-a616-c1670859bad4"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getAssessmentAppointment

`GET /api/v1/assessment-appointments/{appointmentId}`

Read an authorized assessment time/resource allocation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `appointmentId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "appointmentId": "a8df0f06-c3b7-5da9-8d37-477702a0f05f",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Scheduled",
  "version": 1,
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
  "correlationId": "66db5dd8-af49-5563-aafe-3709f4467f50"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### cancelAssessmentAppointment

`POST /api/v1/assessment-appointments/{appointmentId}/cancellation`

Cancel an appointment without changing Learning readiness or results.

| Parameter | In | Required | Type |
|---|---|---|---|
| `appointmentId` | path | yes | string (uuid) |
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
  "appointmentId": "a8df0f06-c3b7-5da9-8d37-477702a0f05f",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "status": "Scheduled",
  "version": 1,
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
  "correlationId": "bfa31db0-a3bb-5868-ba4b-6a0e508ef9b8"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`
