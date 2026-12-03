# Vairas Learning Tracking API

Versioned curricula, confirmed practical records, teacher-confirmed attendance, derived progress, assessor readiness and immutable journal/completion evidence.

Generated from `Communication/Api/learning-tracking.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 47 operations.

Server: `https://localhost:7500` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/internal/v1/documents/evidence/{snapshotId}` | [getDocumentEvidence](#getdocumentevidence) | Expand exactly one retained enrollment evidence snapshot for document rendering. |
| GET | `/internal/v1/documents/enrollments/{enrollmentId}/revision` | [getDocumentEvidenceRevision](#getdocumentevidencerevision) | Evaluate the authoritative current dependency revision after source reconciliation. |
| POST | `/internal/v1/documents/decisions/{operationId}` | [decideDocumentRelease](#decidedocumentrelease) | Commit an idempotent Ready decision under the same local lock as evidence corrections. |
| GET | `/internal/v1/documents/decisions/{operationId}` | [getDocumentReleaseDecision](#getdocumentreleasedecision) | Recover the historical outcome of a decision after a lost response. |
| GET | `/internal/v1/student-trainings/{enrollmentId}/confirmed-practical-records` | [getConfirmedPracticalRecords](#getconfirmedpracticalrecords) | Return exact current confirmed practical versions for an authorized document workload. |
| GET | `/internal/v1/student-trainings/{enrollmentId}/completion-evidence` | [getCompletionEvidence](#getcompletionevidence) | Return prepared completion evidence and its current release eligibility. |
| POST | `/internal/v1/scheduling/planning-inputs` | [getLearningPlanningInputs](#getlearningplanninginputs) | Resolve finite versioned curriculum demands for the exact Scheduling input basis. |
| POST | `/internal/v1/scheduling/assessment-evidence` | [getLearningAssessmentEvidence](#getlearningassessmentevidence) | Verify the exact current assessment applicability and readiness basis. |
| POST | `/internal/v1/scheduling/training-requirement` | [getLearningTrainingRequirement](#getlearningtrainingrequirement) | Report whether an additional lesson of the given kind addresses an outstanding requirement of the enrollment (US-010). |
| POST | `/internal/v1/scheduling/programme-applicability` | [checkProgrammeApplicability](#checkprogrammeapplicability) | Verify a prospective School association without circularly requiring the association itself. |
| GET | `/api/v1/lessons/{lessonId}/theory-roster` | [getTheoryLessonRoster](#gettheorylessonroster) | Read the exact retained historical roster for a theory lesson. |
| GET | `/api/v1/lessons/{lessonId}/theory-records` | [listTheoryLessonRecords](#listtheorylessonrecords) | Discover existing theory records independently of browser state. |
| GET | `/api/v1/student-trainings/{enrollmentId}/practical-records` | [listPracticalRecords](#listpracticalrecords) | List practical records for one currently authorized enrollment. |
| POST | `/api/v1/lessons/{lessonId}/source-verifications` | [verifyLessonSource](#verifylessonsource) | Verify one authoritative lesson source and obtain its immutable snapshot identity. |
| POST | `/api/v1/practical-records` | [createPracticalRecord](#createpracticalrecord) | Create one practical record against a completed physical lesson. |
| GET | `/api/v1/practical-records/{recordId}` | [getPracticalRecord](#getpracticalrecord) | Read the authorized practical version and participant response history. |
| POST | `/api/v1/practical-records/{recordId}/versions` | [revisePracticalRecord](#revisepracticalrecord) | Append corrected facts. Both participants must confirm the new version. |
| POST | `/api/v1/practical-records/{recordId}/confirmations` | [confirmPracticalRecord](#confirmpracticalrecord) | Assigned instructor or enrolled student confirms the exact current revision. |
| POST | `/api/v1/practical-records/{recordId}/disputes` | [disputePracticalRecord](#disputepracticalrecord) | Dispute the current fact version while the caller has not confirmed it, permanently closing its credit. |
| POST | `/api/v1/theory-records` | [recordTheoryAttendance](#recordtheoryattendance) | Create a whole-group theory record with a complete frozen roster. |
| GET | `/api/v1/theory-records/{recordId}` | [getTheoryRecord](#gettheoryrecord) | Read the full roster only under assigned-teacher or administrator journal authority. |
| POST | `/api/v1/theory-records/{recordId}/versions` | [reviseTheoryRecord](#revisetheoryrecord) | Append a complete corrected theory version without retaining its former confirmation. |
| POST | `/api/v1/theory-records/{recordId}/confirmations` | [confirmTheoryRecord](#confirmtheoryrecord) | Teacher explicitly confirms the exact current full-roster theory version. |
| GET | `/internal/v1/notifications/assessments/{assessmentId}` | [getAssessmentNotificationSource](#getassessmentnotificationsource) | Read the current notification-safe assessment state, including corrections and invalidation. |
| POST | `/api/v1/training-programs` | [createTrainingProgram](#createtrainingprogram) | Create a school-owned programme identity. |
| GET | `/api/v1/training-programs` | [listTrainingPrograms](#listtrainingprograms) | List the current administrator's school programmes. |
| GET | `/api/v1/training-programs/{programId}/versions` | [listProgramVersions](#listprogramversions) | List all retained draft, published and retired versions in the administrator's school. |
| POST | `/api/v1/training-programs/{programId}/versions` | [createProgramVersion](#createprogramversion) | Create an editable curriculum version under optimistic programme revision. |
| PUT | `/api/v1/training-programs/{programId}/versions/{versionId}` | [editProgramDraft](#editprogramdraft) | Replace draft content; published and retired content is immutable. |
| GET | `/api/v1/training-program-versions/{versionId}` | [getProgramVersion](#getprogramversion) | Read the complete exact curriculum version. |
| POST | `/api/v1/training-program-versions/{versionId}/{transition}` | [changeProgramLifecycle](#changeprogramlifecycle) | Publish or retire a version with current verified applicability and explicit revision. |
| GET | `/api/v1/student-trainings/{enrollmentId}/assessment-definitions` | [getEnrollmentAssessmentDefinitions](#getenrollmentassessmentdefinitions) | Read the exact assessment definitions and prerequisites pinned to an authorized enrollment. |
| GET | `/api/v1/student-trainings/{enrollmentId}/topics` | [getEnrollmentTopics](#getenrollmenttopics) | Read the topics of the programme version an authorized enrollment follows. |
| POST | `/api/v1/student-trainings` | [startStudentTraining](#startstudenttraining) | Pin a verified published programme to one School-owned enrollment. |
| GET | `/api/v1/student-trainings/{enrollmentId}/progress` | [getStudentProgress](#getstudentprogress) | Get derived current hours, deficits, pending records and verification state. |
| POST | `/api/v1/student-trainings/{enrollmentId}/readiness-evaluations` | [evaluateReadiness](#evaluatereadiness) | Evaluate the selected final assessment's formal pre-assessment prerequisites. |
| POST | `/api/v1/student-trainings/{enrollmentId}/readiness-decisions` | [decideReadiness](#decidereadiness) | Qualified assessor records a separate decision after current prerequisite validation. |
| GET | `/api/v1/student-trainings/{enrollmentId}/readiness-decisions` | [listReadinessDecisions](#listreadinessdecisions) | Read the whole readiness decision history of the enrollment (actor, time, decision, reason, basis, invalidation), newest first. |
| GET | `/api/v1/student-trainings/{enrollmentId}/readiness` | [getReadiness](#getreadiness) | Read current evaluations, decisions and invalidation state. |
| POST | `/api/v1/student-trainings/{enrollmentId}/assessments` | [recordAssessmentResult](#recordassessmentresult) | Record a performed assessment attempt separately from scheduling and readiness. |
| GET | `/api/v1/student-trainings/{enrollmentId}/assessments` | [getAssessmentResults](#getassessmentresults) | Read each attempt's latest result with current historical validity. |
| POST | `/api/v1/assessments/{assessmentId}/versions` | [reviseAssessmentResult](#reviseassessmentresult) | Append an assessment correction, annulment or documented historical review. |
| GET | `/api/v1/assessments/{assessmentId}/versions` | [getAssessmentResultHistory](#getassessmentresulthistory) | Read retained result versions, correction reasons and exact historical review provenance. |
| POST | `/api/v1/student-trainings/{enrollmentId}/evidence-snapshots` | [prepareTrainingEvidence](#preparetrainingevidence) | Prepare immutable journal or completion evidence with explicit missing checklist items. |
| GET | `/api/v1/training-evidence/{snapshotId}` | [getTrainingEvidence](#gettrainingevidence) | Read historical evidence plus its current release eligibility. |
| POST | `/api/v1/student-trainings/{enrollmentId}/reporting-declarations` | [declareManualReporting](#declaremanualreporting) | Record a declaration of manual external reporting; no submission is performed. |
| GET | `/api/v1/student-trainings/{enrollmentId}/reporting-declarations` | [getReportingDeclarations](#getreportingdeclarations) | Read the internal manual-reporting declarations of one enrollment; they are not external acknowledgements. |

## DocumentIntegration

Facts another service reads to build and verify documents.

### getDocumentEvidence

`GET /internal/v1/documents/evidence/{snapshotId}`

Expand exactly one retained enrollment evidence snapshot for document rendering.

| Parameter | In | Required | Type |
|---|---|---|---|
| `snapshotId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `enrollmentId` | query | no | string (uuid) |
| `actorUserId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "kind": "example",
  "dependencyRevision": 1,
  "currentDependencyRevision": 1,
  "status": "example",
  "isCurrent": true,
  "sourcesVerified": true,
  "sourceSnapshotVersion": "1",
  "schemaVersion": "1",
  "preparedAt": "2026-12-01T10:00:00Z",
  "rows": [
    {
      "kind": "example",
      "itemId": "ad7f0b4f-ba91-5ba5-b955-5c26e762ab30",
      "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
      "state": "example",
      "creditedMinutes": 1,
      "actualStart": "2026-12-01T10:00:00Z",
      "actualEnd": "2026-12-01T10:45:00Z",
      "distanceKm": 1.5,
      "topics": [
        "example"
      ],
      "confirmations": [
        "example"
      ],
      "outcome": "example",
      "mark": 1
    }
  ],
  "checks": [
    {
      "code": "EXAMPLE_CODE",
      "field": "example",
      "outcome": "example",
      "explanation": "example"
    }
  ],
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "ruleSources": [
    {
      "code": "EXAMPLE_CODE",
      "sourceUri": "https://localhost:7000/api/v1/example",
      "edition": "example",
      "applicability": "example",
      "verifiedBy": "91fea80a-b003-535e-b69b-c69172bc8560",
      "verifiedAt": "2026-12-01T10:00:00Z"
    }
  ],
  "preparedBy": "917ad323-f240-5abf-8569-20c0b11fab3c",
  "confirmedTheoryMinutes": 1,
  "confirmedPracticalMinutes": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f694c8e4-96bd-5b0f-8ec3-f850472a8d67"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getDocumentEvidenceRevision

`GET /internal/v1/documents/enrollments/{enrollmentId}/revision`

Evaluate the authoritative current dependency revision after source reconciliation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "dependencyRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "43a72ee4-92b2-5fd4-822f-02d0197e7bd5"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### decideDocumentRelease

`POST /internal/v1/documents/decisions/{operationId}`

Commit an idempotent Ready decision under the same local lock as evidence corrections.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "expectedDependencyRevision": 1,
  "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "kind": "example",
  "artifactDigest": "abababababababababababababababababababababababababababababababab",
  "purpose": "example",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "evaluatedRevision": 1,
  "decidedAt": "2026-12-01T10:00:00Z",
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
  "correlationId": "05a8fbd5-bc9a-510a-b9ea-f4e884ff6b32"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getDocumentReleaseDecision

`GET /internal/v1/documents/decisions/{operationId}`

Recover the historical outcome of a decision after a lost response.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `actorUserId` | query | no | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "status": "example",
  "evaluatedRevision": 1,
  "decidedAt": "2026-12-01T10:00:00Z",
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
  "correlationId": "05a8fbd5-bc9a-510a-b9ea-f4e884ff6b32"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Internal

Workload-to-workload operations; require a workload token and are not routed through the Gateway.

### getConfirmedPracticalRecords

`GET /internal/v1/student-trainings/{enrollmentId}/confirmed-practical-records`

Return exact current confirmed practical versions for an authorized document workload.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "snapshotVersion": "1",
  "records": [
    {
      "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
      "revision": 1,
      "actualMinutes": 1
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
  "correlationId": "e1b4774d-7d09-5d6a-899f-92a1bfb426d1"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getCompletionEvidence

`GET /internal/v1/student-trainings/{enrollmentId}/completion-evidence`

Return prepared completion evidence and its current release eligibility.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "kind": "Journal",
  "status": "Ready",
  "dependencyRevision": 1,
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "current": true,
  "checks": [
    {
      "code": "EXAMPLE_CODE",
      "field": "example",
      "scope": "Snapshot",
      "evidenceItemId": "62a6fe28-a51a-5691-8830-fd87bd4fab71",
      "outcome": "Satisfied",
      "explanation": "example"
    }
  ],
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2172c111-37a0-52c0-9456-74434246e9ec"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getLearningPlanningInputs

`POST /internal/v1/scheduling/planning-inputs`

Resolve finite versioned curriculum demands for the exact Scheduling input basis.

Request

```json
{
  "inputs": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
  },
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "version": "1",
  "complete": true,
  "demands": [
    {
      "demandId": "fccf536d-bc0c-5036-b757-f1e8911e9165",
      "kind": "Theory",
      "durationMinutes": 1,
      "count": 1,
      "options": [
        {
          "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
          "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
          "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
          "category": "B",
          "startsAt": "2026-12-01T10:00:00Z",
          "endsAt": "2026-12-01T10:45:00Z"
        }
      ]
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
  "correlationId": "b279771b-7e5a-5ac6-af78-a7bf37f5df4b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getLearningAssessmentEvidence

`POST /internal/v1/scheduling/assessment-evidence`

Verify the exact current assessment applicability and readiness basis.

Request

```json
{
  "request": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
    "readinessEvaluationId": "c0eb9f43-4500-511b-bfaa-7937bae9d257",
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "startsAt": "2026-12-01T10:00:00Z",
    "endsAt": "2026-12-01T10:45:00Z",
    "reason": "Agreed with the learner."
  },
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "readinessEvaluationId": "c0eb9f43-4500-511b-bfaa-7937bae9d257",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "kind": "Theory",
  "category": "B",
  "allowed": true,
  "legalApplicabilityVerified": true,
  "validUntil": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "e451e9d2-9751-52dc-bb00-540edac6c90f"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getLearningTrainingRequirement

`POST /internal/v1/scheduling/training-requirement`

Report whether an additional lesson of the given kind addresses an outstanding requirement of the enrollment (US-010).

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "Theory",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "Theory",
  "outstanding": true,
  "validUntil": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "1d576dd3-bd6f-511e-8e62-4389b652df94"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### checkProgrammeApplicability

`POST /internal/v1/scheduling/programme-applicability`

Verify a prospective School association without circularly requiring the association itself.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285"
}
```

Response 200

```json
{
  "allowed": true,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "validUntil": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "6f1a1967-e297-538b-99b0-f5640bf498ca"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Journal

Practical-training journal entries and reporting declarations of an enrollment.

### getTheoryLessonRoster

`GET /api/v1/lessons/{lessonId}/theory-roster`

Read the exact retained historical roster for a theory lesson.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "membershipVersion": 1,
  "participants": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b"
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
  "correlationId": "f539e2e7-4c58-5c8e-874f-dc5684d9bb97"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listTheoryLessonRecords

`GET /api/v1/lessons/{lessonId}/theory-records`

Discover existing theory records independently of browser state.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
    "revision": 1,
    "factVersion": 1,
    "status": "example",
    "facts": {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
      "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
      "trainingMinutes": 1,
      "attendanceRows": [
        {
          "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
          "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
          "attendance": "Present"
        }
      ]
    },
    "confirmedBy": "f81241bb-e010-5cae-aee5-b9855dddb548",
    "confirmedAt": "2026-12-01T10:00:00Z",
    "sourceCurrent": true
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
  "correlationId": "9b187983-9044-5686-a2d1-776936f3bb2a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listPracticalRecords

`GET /api/v1/student-trainings/{enrollmentId}/practical-records`

List practical records for one currently authorized enrollment.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "revision": 1,
    "factVersion": 1,
    "status": "example",
    "facts": {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
      "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
      "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
      "trainingMinutes": 1,
      "distanceKm": 1.5,
      "topicIds": [
        "c821a626-f655-53cb-92e5-32acb8e6b227"
      ]
    },
    "responses": [
      {
        "role": "Instructor",
        "response": "Confirm",
        "factVersion": 1
      }
    ],
    "creditEligible": true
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
  "correlationId": "f2bb6d57-9814-5f57-8f7c-3c65cd6f2b77"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### verifyLessonSource

`POST /api/v1/lessons/{lessonId}/source-verifications`

Verify one authoritative lesson source and obtain its immutable snapshot identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `lessonId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "lessonRevision": 1,
  "freshness": "Current",
  "physicallyCompleted": true,
  "actualStart": "2026-12-01T10:00:00Z",
  "actualEnd": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "6b843236-f94d-5dc7-978e-93a813412755"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### createPracticalRecord

`POST /api/v1/practical-records`

Create one practical record against a completed physical lesson.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
  "trainingMinutes": 1,
  "distanceKm": 1.5,
  "topicIds": [
    "c821a626-f655-53cb-92e5-32acb8e6b227"
  ],
  "durationExplanation": "example",
  "expectedRevision": 1,
  "correctionReason": "Agreed with the learner."
}
```

Response 201

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "distanceKm": 1.5,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ]
  },
  "responses": [
    {
      "role": "Instructor",
      "response": "Confirm",
      "factVersion": 1
    }
  ],
  "creditEligible": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "da878ec4-f291-5c88-b8ec-fdbb14a47460"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getPracticalRecord

`GET /api/v1/practical-records/{recordId}`

Read the authorized practical version and participant response history.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "distanceKm": 1.5,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ]
  },
  "responses": [
    {
      "role": "Instructor",
      "response": "Confirm",
      "factVersion": 1
    }
  ],
  "creditEligible": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "81d65316-c3a1-5877-91c6-13e87fbf1118"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### revisePracticalRecord

`POST /api/v1/practical-records/{recordId}/versions`

Append corrected facts. Both participants must confirm the new version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
  "trainingMinutes": 1,
  "distanceKm": 1.5,
  "topicIds": [
    "c821a626-f655-53cb-92e5-32acb8e6b227"
  ],
  "durationExplanation": "example",
  "expectedRevision": 1,
  "correctionReason": "Agreed with the learner."
}
```

Response 201

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "distanceKm": 1.5,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ]
  },
  "responses": [
    {
      "role": "Instructor",
      "response": "Confirm",
      "factVersion": 1
    }
  ],
  "creditEligible": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f0f709a3-3dfb-54a5-a3d8-63c4e333dc0a"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### confirmPracticalRecord

`POST /api/v1/practical-records/{recordId}/confirmations`

Assigned instructor or enrolled student confirms the exact current revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "revision": 1
}
```

Response 200

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "distanceKm": 1.5,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ]
  },
  "responses": [
    {
      "role": "Instructor",
      "response": "Confirm",
      "factVersion": 1
    }
  ],
  "creditEligible": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "5e0aa87d-2a05-5ce3-8638-1db23bc13096"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### disputePracticalRecord

`POST /api/v1/practical-records/{recordId}/disputes`

Dispute the current fact version while the caller has not confirmed it, permanently closing its credit.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "revision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "distanceKm": 1.5,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ]
  },
  "responses": [
    {
      "role": "Instructor",
      "response": "Confirm",
      "factVersion": 1
    }
  ],
  "creditEligible": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0e38e61a-9260-530f-8eee-524d7fd3560b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### recordTheoryAttendance

`POST /api/v1/theory-records`

Create a whole-group theory record with a complete frozen roster.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
  "trainingMinutes": 1,
  "attendanceRows": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
      "attendance": "Present"
    }
  ],
  "durationExplanation": "example",
  "expectedRevision": 1,
  "correctionReason": "Agreed with the learner."
}
```

Response 201

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "attendanceRows": [
      {
        "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
        "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
        "attendance": "Present"
      }
    ]
  },
  "confirmedBy": "f81241bb-e010-5cae-aee5-b9855dddb548",
  "confirmedAt": "2026-12-01T10:00:00Z",
  "sourceCurrent": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "32c7ec78-d331-5e89-8dad-c63c590ce54c"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getTheoryRecord

`GET /api/v1/theory-records/{recordId}`

Read the full roster only under assigned-teacher or administrator journal authority.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "attendanceRows": [
      {
        "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
        "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
        "attendance": "Present"
      }
    ]
  },
  "confirmedBy": "f81241bb-e010-5cae-aee5-b9855dddb548",
  "confirmedAt": "2026-12-01T10:00:00Z",
  "sourceCurrent": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "d4ccaf1d-a92c-5e80-92cb-c09d7bf9451e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### reviseTheoryRecord

`POST /api/v1/theory-records/{recordId}/versions`

Append a complete corrected theory version without retaining its former confirmation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
  "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
  "trainingMinutes": 1,
  "attendanceRows": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
      "attendance": "Present"
    }
  ],
  "durationExplanation": "example",
  "expectedRevision": 1,
  "correctionReason": "Agreed with the learner."
}
```

Response 201

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "attendanceRows": [
      {
        "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
        "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
        "attendance": "Present"
      }
    ]
  },
  "confirmedBy": "f81241bb-e010-5cae-aee5-b9855dddb548",
  "confirmedAt": "2026-12-01T10:00:00Z",
  "sourceCurrent": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "e009a56b-3670-5290-bc22-b47f6973a0e6"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### confirmTheoryRecord

`POST /api/v1/theory-records/{recordId}/confirmations`

Teacher explicitly confirms the exact current full-roster theory version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `recordId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "revision": 1
}
```

Response 200

```json
{
  "recordId": "c75a1a26-110c-5898-9a2f-9c3e9686e88c",
  "revision": 1,
  "factVersion": 1,
  "status": "example",
  "facts": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "lessonId": "bc47dd24-95b5-5473-a75b-2d9119b80423",
    "sourceSnapshotId": "12b70fe5-c36f-54a4-b104-e7fbb3b6e688",
    "trainingMinutes": 1,
    "attendanceRows": [
      {
        "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
        "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
        "attendance": "Present"
      }
    ]
  },
  "confirmedBy": "f81241bb-e010-5cae-aee5-b9855dddb548",
  "confirmedAt": "2026-12-01T10:00:00Z",
  "sourceCurrent": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "71fd9104-8069-5f81-b372-74e354d79faf"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## NotificationSource

Facts the Notifications service reads to compose a message for the right recipients.

### getAssessmentNotificationSource

`GET /internal/v1/notifications/assessments/{assessmentId}`

Read the current notification-safe assessment state, including corrections and invalidation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `assessmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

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
  "correlationId": "6cd6a3c6-a7a1-5262-9784-319860e4f1e2"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Programs

Versioned training programs, topics, requirements and assessment definitions of a school.

### createTrainingProgram

`POST /api/v1/training-programs`

Create a school-owned programme identity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "categoryCode": "B",
  "name": "Example"
}
```

Response 201

```json
{
  "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "categoryCode": "B",
  "name": "Example",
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
  "correlationId": "08840c45-425a-53fb-949a-4bf864f41e31"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listTrainingPrograms

`GET /api/v1/training-programs`

List the current administrator's school programmes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "categoryCode": "B",
    "name": "Example",
    "revision": 1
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
  "correlationId": "08840c45-425a-53fb-949a-4bf864f41e31"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listProgramVersions

`GET /api/v1/training-programs/{programId}/versions`

List all retained draft, published and retired versions in the administrator's school.

| Parameter | In | Required | Type |
|---|---|---|---|
| `programId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "version": 1,
    "status": "Draft",
    "revision": 1,
    "curriculum": {
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "expectedRevision": 1,
      "pathwayCode": "EXAMPLE_CODE",
      "requiredTheoryMinutes": 1,
      "requiredPracticalMinutes": 1,
      "theoryMinutesPerUnit": 1,
      "practicalMinutesPerUnit": 1,
      "effectiveFrom": "2026-12-01",
      "effectiveTo": "2026-12-01",
      "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
      "topics": [
        {
          "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
          "key": "example",
          "name": "Example"
        }
      ],
      "assessments": [
        {
          "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
          "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
          "code": "EXAMPLE_CODE",
          "name": "Example",
          "trainingKind": "Theory",
          "stage": "Midterm",
          "minimumMark": 1,
          "maximumMark": 1,
          "passingMark": 1,
          "requiredForCompletion": true,
          "topicIds": [
            "c821a626-f655-53cb-92e5-32acb8e6b227"
          ],
          "requirements": [
            {
              "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
              "code": "EXAMPLE_CODE",
              "kind": "MinimumTheoryMinutes"
            }
          ]
        }
      ],
      "sources": [
        {
          "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
          "ruleCode": "EXAMPLE_CODE",
          "sourceUri": "https://localhost:7000/api/v1/example",
          "edition": "example",
          "applicability": "example",
          "effectiveFrom": "2026-12-01",
          "effectiveTo": "2026-12-01",
          "unitDescription": "Example text.",
          "verified": true
        }
      ],
      "planningPolicies": [
        {
          "kind": "Theory",
          "lessonMinutes": 1,
          "allowShortFinalLesson": true,
          "minimumFinalLessonMinutes": 1
        }
      ]
    }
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
  "correlationId": "9c8a5911-284e-52c0-a923-837d611c71ff"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### createProgramVersion

`POST /api/v1/training-programs/{programId}/versions`

Create an editable curriculum version under optimistic programme revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `programId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "expectedRevision": 1,
  "pathwayCode": "EXAMPLE_CODE",
  "requiredTheoryMinutes": 1,
  "requiredPracticalMinutes": 1,
  "theoryMinutesPerUnit": 1,
  "practicalMinutesPerUnit": 1,
  "effectiveFrom": "2026-12-01",
  "effectiveTo": "2026-12-01",
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "topics": [
    {
      "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
      "key": "example",
      "name": "Example"
    }
  ],
  "assessments": [
    {
      "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
      "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
      "code": "EXAMPLE_CODE",
      "name": "Example",
      "trainingKind": "Theory",
      "stage": "Midterm",
      "minimumMark": 1,
      "maximumMark": 1,
      "passingMark": 1,
      "requiredForCompletion": true,
      "topicIds": [
        "c821a626-f655-53cb-92e5-32acb8e6b227"
      ],
      "requirements": [
        {
          "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
          "code": "EXAMPLE_CODE",
          "kind": "MinimumTheoryMinutes"
        }
      ]
    }
  ],
  "sources": [
    {
      "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
      "ruleCode": "EXAMPLE_CODE",
      "sourceUri": "https://localhost:7000/api/v1/example",
      "edition": "example",
      "applicability": "example",
      "effectiveFrom": "2026-12-01",
      "effectiveTo": "2026-12-01",
      "unitDescription": "Example text.",
      "verified": true
    }
  ],
  "planningPolicies": [
    {
      "kind": "Theory",
      "lessonMinutes": 1,
      "allowShortFinalLesson": true,
      "minimumFinalLessonMinutes": 1
    }
  ]
}
```

Response 201

```json
{
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "version": 1,
  "status": "Draft",
  "revision": 1,
  "curriculum": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "expectedRevision": 1,
    "pathwayCode": "EXAMPLE_CODE",
    "requiredTheoryMinutes": 1,
    "requiredPracticalMinutes": 1,
    "theoryMinutesPerUnit": 1,
    "practicalMinutesPerUnit": 1,
    "effectiveFrom": "2026-12-01",
    "effectiveTo": "2026-12-01",
    "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
    "topics": [
      {
        "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
        "key": "example",
        "name": "Example"
      }
    ],
    "assessments": [
      {
        "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
        "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
        "code": "EXAMPLE_CODE",
        "name": "Example",
        "trainingKind": "Theory",
        "stage": "Midterm",
        "minimumMark": 1,
        "maximumMark": 1,
        "passingMark": 1,
        "requiredForCompletion": true,
        "topicIds": [
          "c821a626-f655-53cb-92e5-32acb8e6b227"
        ],
        "requirements": [
          {
            "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
            "code": "EXAMPLE_CODE",
            "kind": "MinimumTheoryMinutes"
          }
        ]
      }
    ],
    "sources": [
      {
        "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
        "ruleCode": "EXAMPLE_CODE",
        "sourceUri": "https://localhost:7000/api/v1/example",
        "edition": "example",
        "applicability": "example",
        "effectiveFrom": "2026-12-01",
        "effectiveTo": "2026-12-01",
        "unitDescription": "Example text.",
        "verified": true
      }
    ],
    "planningPolicies": [
      {
        "kind": "Theory",
        "lessonMinutes": 1,
        "allowShortFinalLesson": true,
        "minimumFinalLessonMinutes": 1
      }
    ]
  }
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9c8a5911-284e-52c0-a923-837d611c71ff"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### editProgramDraft

`PUT /api/v1/training-programs/{programId}/versions/{versionId}`

Replace draft content; published and retired content is immutable.

| Parameter | In | Required | Type |
|---|---|---|---|
| `programId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "expectedRevision": 1,
  "pathwayCode": "EXAMPLE_CODE",
  "requiredTheoryMinutes": 1,
  "requiredPracticalMinutes": 1,
  "theoryMinutesPerUnit": 1,
  "practicalMinutesPerUnit": 1,
  "effectiveFrom": "2026-12-01",
  "effectiveTo": "2026-12-01",
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "topics": [
    {
      "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
      "key": "example",
      "name": "Example"
    }
  ],
  "assessments": [
    {
      "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
      "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
      "code": "EXAMPLE_CODE",
      "name": "Example",
      "trainingKind": "Theory",
      "stage": "Midterm",
      "minimumMark": 1,
      "maximumMark": 1,
      "passingMark": 1,
      "requiredForCompletion": true,
      "topicIds": [
        "c821a626-f655-53cb-92e5-32acb8e6b227"
      ],
      "requirements": [
        {
          "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
          "code": "EXAMPLE_CODE",
          "kind": "MinimumTheoryMinutes"
        }
      ]
    }
  ],
  "sources": [
    {
      "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
      "ruleCode": "EXAMPLE_CODE",
      "sourceUri": "https://localhost:7000/api/v1/example",
      "edition": "example",
      "applicability": "example",
      "effectiveFrom": "2026-12-01",
      "effectiveTo": "2026-12-01",
      "unitDescription": "Example text.",
      "verified": true
    }
  ],
  "planningPolicies": [
    {
      "kind": "Theory",
      "lessonMinutes": 1,
      "allowShortFinalLesson": true,
      "minimumFinalLessonMinutes": 1
    }
  ]
}
```

Response 200

```json
{
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "version": 1,
  "status": "Draft",
  "revision": 1,
  "curriculum": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "expectedRevision": 1,
    "pathwayCode": "EXAMPLE_CODE",
    "requiredTheoryMinutes": 1,
    "requiredPracticalMinutes": 1,
    "theoryMinutesPerUnit": 1,
    "practicalMinutesPerUnit": 1,
    "effectiveFrom": "2026-12-01",
    "effectiveTo": "2026-12-01",
    "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
    "topics": [
      {
        "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
        "key": "example",
        "name": "Example"
      }
    ],
    "assessments": [
      {
        "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
        "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
        "code": "EXAMPLE_CODE",
        "name": "Example",
        "trainingKind": "Theory",
        "stage": "Midterm",
        "minimumMark": 1,
        "maximumMark": 1,
        "passingMark": 1,
        "requiredForCompletion": true,
        "topicIds": [
          "c821a626-f655-53cb-92e5-32acb8e6b227"
        ],
        "requirements": [
          {
            "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
            "code": "EXAMPLE_CODE",
            "kind": "MinimumTheoryMinutes"
          }
        ]
      }
    ],
    "sources": [
      {
        "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
        "ruleCode": "EXAMPLE_CODE",
        "sourceUri": "https://localhost:7000/api/v1/example",
        "edition": "example",
        "applicability": "example",
        "effectiveFrom": "2026-12-01",
        "effectiveTo": "2026-12-01",
        "unitDescription": "Example text.",
        "verified": true
      }
    ],
    "planningPolicies": [
      {
        "kind": "Theory",
        "lessonMinutes": 1,
        "allowShortFinalLesson": true,
        "minimumFinalLessonMinutes": 1
      }
    ]
  }
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "13d4f68b-d40c-59f0-adfa-796787f14ebc"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getProgramVersion

`GET /api/v1/training-program-versions/{versionId}`

Read the complete exact curriculum version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `versionId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "version": 1,
  "status": "Draft",
  "revision": 1,
  "curriculum": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "expectedRevision": 1,
    "pathwayCode": "EXAMPLE_CODE",
    "requiredTheoryMinutes": 1,
    "requiredPracticalMinutes": 1,
    "theoryMinutesPerUnit": 1,
    "practicalMinutesPerUnit": 1,
    "effectiveFrom": "2026-12-01",
    "effectiveTo": "2026-12-01",
    "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
    "topics": [
      {
        "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
        "key": "example",
        "name": "Example"
      }
    ],
    "assessments": [
      {
        "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
        "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
        "code": "EXAMPLE_CODE",
        "name": "Example",
        "trainingKind": "Theory",
        "stage": "Midterm",
        "minimumMark": 1,
        "maximumMark": 1,
        "passingMark": 1,
        "requiredForCompletion": true,
        "topicIds": [
          "c821a626-f655-53cb-92e5-32acb8e6b227"
        ],
        "requirements": [
          {
            "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
            "code": "EXAMPLE_CODE",
            "kind": "MinimumTheoryMinutes"
          }
        ]
      }
    ],
    "sources": [
      {
        "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
        "ruleCode": "EXAMPLE_CODE",
        "sourceUri": "https://localhost:7000/api/v1/example",
        "edition": "example",
        "applicability": "example",
        "effectiveFrom": "2026-12-01",
        "effectiveTo": "2026-12-01",
        "unitDescription": "Example text.",
        "verified": true
      }
    ],
    "planningPolicies": [
      {
        "kind": "Theory",
        "lessonMinutes": 1,
        "allowShortFinalLesson": true,
        "minimumFinalLessonMinutes": 1
      }
    ]
  }
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "d6170618-bead-5094-965f-2426210138a3"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### changeProgramLifecycle

`POST /api/v1/training-program-versions/{versionId}/{transition}`

Publish or retire a version with current verified applicability and explicit revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `versionId` | path | yes | string (uuid) |
| `transition` | path | yes | string |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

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
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "programId": "76bd6eca-88e4-56f3-a8b5-dd6d89e8c8bf",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "version": 1,
  "status": "Draft",
  "revision": 1,
  "curriculum": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "expectedRevision": 1,
    "pathwayCode": "EXAMPLE_CODE",
    "requiredTheoryMinutes": 1,
    "requiredPracticalMinutes": 1,
    "theoryMinutesPerUnit": 1,
    "practicalMinutesPerUnit": 1,
    "effectiveFrom": "2026-12-01",
    "effectiveTo": "2026-12-01",
    "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
    "topics": [
      {
        "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
        "key": "example",
        "name": "Example"
      }
    ],
    "assessments": [
      {
        "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
        "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
        "code": "EXAMPLE_CODE",
        "name": "Example",
        "trainingKind": "Theory",
        "stage": "Midterm",
        "minimumMark": 1,
        "maximumMark": 1,
        "passingMark": 1,
        "requiredForCompletion": true,
        "topicIds": [
          "c821a626-f655-53cb-92e5-32acb8e6b227"
        ],
        "requirements": [
          {
            "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
            "code": "EXAMPLE_CODE",
            "kind": "MinimumTheoryMinutes"
          }
        ]
      }
    ],
    "sources": [
      {
        "sourceId": "75219865-fc1b-5a52-b800-f3883727c5eb",
        "ruleCode": "EXAMPLE_CODE",
        "sourceUri": "https://localhost:7000/api/v1/example",
        "edition": "example",
        "applicability": "example",
        "effectiveFrom": "2026-12-01",
        "effectiveTo": "2026-12-01",
        "unitDescription": "Example text.",
        "verified": true
      }
    ],
    "planningPolicies": [
      {
        "kind": "Theory",
        "lessonMinutes": 1,
        "allowShortFinalLesson": true,
        "minimumFinalLessonMinutes": 1
      }
    ]
  }
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "56cd760e-734f-5ee2-a3b2-0e06e1b73517"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`


## Training

Practical and theory records, confirmations and disputes, progress, readiness evaluations and assessments of an enrollment.

### getEnrollmentAssessmentDefinitions

`GET /api/v1/student-trainings/{enrollmentId}/assessment-definitions`

Read the exact assessment definitions and prerequisites pinned to an authorized enrollment.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "definitionId": "0db35287-5c2d-5e5b-9086-ea402294637a",
    "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
    "code": "EXAMPLE_CODE",
    "name": "Example",
    "trainingKind": "Theory",
    "stage": "Midterm",
    "minimumMark": 1,
    "maximumMark": 1,
    "passingMark": 1,
    "requiredForCompletion": true,
    "topicIds": [
      "c821a626-f655-53cb-92e5-32acb8e6b227"
    ],
    "requirements": [
      {
        "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
        "code": "EXAMPLE_CODE",
        "kind": "MinimumTheoryMinutes"
      }
    ]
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
  "correlationId": "7506799b-c433-5e01-a0a5-9f00b9b2f972"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getEnrollmentTopics

`GET /api/v1/student-trainings/{enrollmentId}/topics`

Read the topics of the programme version an authorized enrollment follows.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "topicId": "c821a626-f655-53cb-92e5-32acb8e6b227",
    "key": "example",
    "name": "Example"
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
  "correlationId": "b460c0d5-fb88-5a48-a08f-aa8945143f36"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### startStudentTraining

`POST /api/v1/student-trainings`

Pin a verified published programme to one School-owned enrollment.

| Parameter | In | Required | Type |
|---|---|---|---|
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285"
}
```

Response 201

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "dependencyRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "7b2fbf42-90cd-5cef-9234-a5a89c27ba50"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getStudentProgress

`GET /api/v1/student-trainings/{enrollmentId}/progress`

Get derived current hours, deficits, pending records and verification state.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "theoryMinutes": 1,
  "practicalMinutes": 1,
  "percent": 1.5,
  "outstandingRequirements": [
    "example"
  ],
  "pendingRecordCount": 1,
  "disputedRecordCount": 1,
  "theoryDeficitMinutes": 1,
  "practicalDeficitMinutes": 1,
  "dependencyRevision": 1,
  "sourcesVerified": true,
  "state": "example",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "programVersion": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "76f73528-0525-5735-9366-ed62868117c6"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### evaluateReadiness

`POST /api/v1/student-trainings/{enrollmentId}/readiness-evaluations`

Evaluate the selected final assessment's formal pre-assessment prerequisites.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643"
}
```

Response 201

```json
{
  "evaluationId": "e0eb2f2b-cbb2-5ac1-b26f-f765d0722083",
  "readinessId": "e8f16bf3-756d-500f-b5d9-457041def0ba",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "revision": 1,
  "formalStatus": "Incomplete",
  "status": "example",
  "requirements": [
    {
      "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
      "status": "Incomplete",
      "observedMinutes": 1,
      "observedMark": 1,
      "explanation": "example"
    }
  ],
  "decisionId": "929355ea-fc12-55b1-9317-677e5d88a939",
  "decision": "Approved",
  "invalidated": true,
  "decisionInvalidatedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "c479d282-9712-5036-878c-f24d3441598e"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### decideReadiness

`POST /api/v1/student-trainings/{enrollmentId}/readiness-decisions`

Qualified assessor records a separate decision after current prerequisite validation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "evaluationId": "e0eb2f2b-cbb2-5ac1-b26f-f765d0722083",
  "decision": "Approved",
  "reason": "Agreed with the learner.",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "evaluationId": "e0eb2f2b-cbb2-5ac1-b26f-f765d0722083",
  "readinessId": "e8f16bf3-756d-500f-b5d9-457041def0ba",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "revision": 1,
  "formalStatus": "Incomplete",
  "status": "example",
  "requirements": [
    {
      "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
      "status": "Incomplete",
      "observedMinutes": 1,
      "observedMark": 1,
      "explanation": "example"
    }
  ],
  "decisionId": "929355ea-fc12-55b1-9317-677e5d88a939",
  "decision": "Approved",
  "invalidated": true,
  "decisionInvalidatedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "c096cfcd-6e3f-57f6-ba0f-d2c6c5a549af"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### listReadinessDecisions

`GET /api/v1/student-trainings/{enrollmentId}/readiness-decisions`

Read the whole readiness decision history of the enrollment (actor, time, decision, reason, basis, invalidation), newest first.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "decisionId": "929355ea-fc12-55b1-9317-677e5d88a939",
    "readinessId": "e8f16bf3-756d-500f-b5d9-457041def0ba",
    "definitionVersionId": "623c9bb5-d440-57d6-90ce-2ae743cacf38",
    "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
    "evaluationId": "e0eb2f2b-cbb2-5ac1-b26f-f765d0722083",
    "decision": "Approved",
    "reason": "Agreed with the learner.",
    "actorId": "204dde1c-d19c-5fe9-b7b7-c909fe31706d",
    "decidedAt": "2026-12-01T10:00:00Z",
    "authorityBasis": "example",
    "current": true,
    "invalidatedAt": "2026-12-01T10:00:00Z",
    "invalidationReason": "Agreed with the learner."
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
  "correlationId": "c096cfcd-6e3f-57f6-ba0f-d2c6c5a549af"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getReadiness

`GET /api/v1/student-trainings/{enrollmentId}/readiness`

Read current evaluations, decisions and invalidation state.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "evaluationId": "e0eb2f2b-cbb2-5ac1-b26f-f765d0722083",
    "readinessId": "e8f16bf3-756d-500f-b5d9-457041def0ba",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
    "revision": 1,
    "formalStatus": "Incomplete",
    "status": "example",
    "requirements": [
      {
        "requirementId": "18c260f3-872a-5ff5-b810-4625def2405d",
        "status": "Incomplete",
        "observedMinutes": 1,
        "observedMark": 1,
        "explanation": "example"
      }
    ],
    "decisionId": "929355ea-fc12-55b1-9317-677e5d88a939",
    "decision": "Approved",
    "invalidated": true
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
  "correlationId": "88cb9116-9df5-5123-8155-80e23b6df872"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### recordAssessmentResult

`POST /api/v1/student-trainings/{enrollmentId}/assessments`

Record a performed assessment attempt separately from scheduling and readiness.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "mark": 1,
  "assessedAt": "2026-12-01T10:00:00Z",
  "readinessDecisionId": "2f6a11fe-03ed-58b0-ba48-724240658865",
  "appointmentId": "a8df0f06-c3b7-5da9-8d37-477702a0f05f",
  "comment": "Agreed with the learner.",
  "topicMarks": [
    {
      "assessmentTopicId": "1f5dc04b-d2b3-532f-a46a-e18dfcd0576f",
      "mark": 1
    }
  ]
}
```

Response 201

```json
{
  "assessmentId": "4d5c1c75-8edc-57e3-876b-a4e2a717f41b",
  "resultVersionId": "0cbf2e22-b660-559d-9893-f60e48cfb789",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "attemptNumber": 1,
  "revision": 1,
  "version": 1,
  "mark": 1,
  "outcome": "Passed",
  "status": "Recorded",
  "assessedAt": "2026-12-01T10:00:00Z",
  "readinessDecisionId": "2f6a11fe-03ed-58b0-ba48-724240658865",
  "readinessInvalidatedAt": "2026-12-01T10:00:00Z",
  "reviewedInvalidationAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f2a5dd60-4709-5364-b9f7-ddb9e65c141d"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getAssessmentResults

`GET /api/v1/student-trainings/{enrollmentId}/assessments`

Read each attempt's latest result with current historical validity.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "assessmentId": "4d5c1c75-8edc-57e3-876b-a4e2a717f41b",
    "resultVersionId": "0cbf2e22-b660-559d-9893-f60e48cfb789",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
    "attemptNumber": 1,
    "revision": 1,
    "version": 1,
    "mark": 1,
    "outcome": "Passed",
    "status": "Recorded",
    "assessedAt": "2026-12-01T10:00:00Z",
    "readinessDecisionId": "2f6a11fe-03ed-58b0-ba48-724240658865"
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
  "correlationId": "f2a5dd60-4709-5364-b9f7-ddb9e65c141d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### reviseAssessmentResult

`POST /api/v1/assessments/{assessmentId}/versions`

Append an assessment correction, annulment or documented historical review.

| Parameter | In | Required | Type |
|---|---|---|---|
| `assessmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "mark": 1,
  "status": "Recorded",
  "correctionReason": "Agreed with the learner.",
  "reviewedInvalidationAt": "2026-12-01T10:00:00Z",
  "comment": "Agreed with the learner.",
  "topicMarks": [
    {
      "assessmentTopicId": "1f5dc04b-d2b3-532f-a46a-e18dfcd0576f",
      "mark": 1
    }
  ]
}
```

Response 200

```json
{
  "assessmentId": "4d5c1c75-8edc-57e3-876b-a4e2a717f41b",
  "resultVersionId": "0cbf2e22-b660-559d-9893-f60e48cfb789",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "assessmentDefinitionVersionId": "378e92b3-dcef-51f9-a542-309352e19643",
  "attemptNumber": 1,
  "revision": 1,
  "version": 1,
  "mark": 1,
  "outcome": "Passed",
  "status": "Recorded",
  "assessedAt": "2026-12-01T10:00:00Z",
  "readinessDecisionId": "2f6a11fe-03ed-58b0-ba48-724240658865",
  "readinessInvalidatedAt": "2026-12-01T10:00:00Z",
  "reviewedInvalidationAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0bca1eb7-c104-54a0-adee-acf18922ff6c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getAssessmentResultHistory

`GET /api/v1/assessments/{assessmentId}/versions`

Read retained result versions, correction reasons and exact historical review provenance.

| Parameter | In | Required | Type |
|---|---|---|---|
| `assessmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "resultVersionId": "0cbf2e22-b660-559d-9893-f60e48cfb789",
    "version": 1,
    "current": true,
    "mark": 1,
    "outcome": "Passed",
    "storedStatus": "Recorded",
    "currentValidity": "Recorded",
    "assessedAt": "2026-12-01T10:00:00Z",
    "recordedAt": "2026-12-01T10:00:00Z",
    "recordedBy": "2bb3516e-595b-5c7c-9fec-ded2046e325c",
    "correctionReason": "Agreed with the learner.",
    "reviewedInvalidationAt": "2026-12-01T10:00:00Z",
    "topicMarks": [
      {
        "assessmentTopicId": "1f5dc04b-d2b3-532f-a46a-e18dfcd0576f",
        "mark": 1
      }
    ]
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
  "correlationId": "0bca1eb7-c104-54a0-adee-acf18922ff6c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### prepareTrainingEvidence

`POST /api/v1/student-trainings/{enrollmentId}/evidence-snapshots`

Prepare immutable journal or completion evidence with explicit missing checklist items.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "kind": "Journal"
}
```

Response 201

```json
{
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "kind": "Journal",
  "status": "Ready",
  "dependencyRevision": 1,
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "current": true,
  "checks": [
    {
      "code": "EXAMPLE_CODE",
      "field": "example",
      "scope": "Snapshot",
      "evidenceItemId": "62a6fe28-a51a-5691-8830-fd87bd4fab71",
      "outcome": "Satisfied",
      "explanation": "example"
    }
  ],
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "a34a61fa-b0fb-518a-be51-8e7c7e0a380a"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getTrainingEvidence

`GET /api/v1/training-evidence/{snapshotId}`

Read historical evidence plus its current release eligibility.

| Parameter | In | Required | Type |
|---|---|---|---|
| `snapshotId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "kind": "Journal",
  "status": "Ready",
  "dependencyRevision": 1,
  "checklistVersionId": "7cbe6136-3112-509e-b28a-4255921e6912",
  "current": true,
  "checks": [
    {
      "code": "EXAMPLE_CODE",
      "field": "example",
      "scope": "Snapshot",
      "evidenceItemId": "62a6fe28-a51a-5691-8830-fd87bd4fab71",
      "outcome": "Satisfied",
      "explanation": "example"
    }
  ],
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "76a3b905-6e93-5af0-8e9a-c2f5044e9167"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### declareManualReporting

`POST /api/v1/student-trainings/{enrollmentId}/reporting-declarations`

Record a declaration of manual external reporting; no submission is performed.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "statement": "example"
}
```

Response 201

```json
{
  "declarationId": "8ff9414e-d248-54a3-80bc-66a6ca5d4da8",
  "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
  "declaredAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2d215ea5-4a4c-5506-9de8-ef80a4d17507"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `503`

### getReportingDeclarations

`GET /api/v1/student-trainings/{enrollmentId}/reporting-declarations`

Read the internal manual-reporting declarations of one enrollment; they are not external acknowledgements.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
[
  {
    "declarationId": "8ff9414e-d248-54a3-80bc-66a6ca5d4da8",
    "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
    "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
    "declaredAt": "2026-12-01T10:00:00Z",
    "statement": "example"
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
  "correlationId": "2d215ea5-4a4c-5506-9de8-ef80a4d17507"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `503`
