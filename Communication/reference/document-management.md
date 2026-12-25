# Vairas Document Management

Versioned templates, immutable PDF/DOCX artifacts, human-reviewed publication and authenticated file delivery. Completion reports are internal handoff artifacts.

Generated from `Communication/Api/document-management.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 28 operations.

Server: `https://localhost:7700` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/api/v1/enrollments/{enrollmentId}/documents` | [listEnrollmentDocuments](#listenrollmentdocuments) | List documents within one currently authorized enrollment. |
| GET | `/api/v1/documents/{documentId}` | [getTrainingDocument](#gettrainingdocument) | Read visible document versions and the explicit current selection. |
| POST | `/api/v1/documents/{documentId}/versions/{versionId}/review` | [reviewTrainingDocument](#reviewtrainingdocument) | Record administrator review of a Prepared version. |
| POST | `/api/v1/documents/{documentId}/versions/{versionId}/publish` | [publishTrainingDocument](#publishtrainingdocument) | Publish as explicit Review-only or request a durable Learning Ready decision. |
| POST | `/api/v1/documents/{documentId}/versions/{versionId}/withdraw` | [withdrawTrainingDocument](#withdrawtrainingdocument) | Withdraw a version without deleting historical bytes. |
| POST | `/api/v1/documents/{documentId}/versions/{versionId}/select` | [selectTrainingDocument](#selecttrainingdocument) | Select an eligible existing publication after current owner checks. |
| POST | `/api/v1/documents/{documentId}/versions/{versionId}/clear` | [clearTrainingDocument](#cleartrainingdocument) | Clear an explicit current selection without choosing an older fallback. |
| GET | `/api/v1/documents/{documentId}/history` | [getTrainingDocumentHistory](#gettrainingdocumenthistory) | Read scoped document lifecycle history. |
| GET | `/api/v1/enrollments/{enrollmentId}/contracts` | [listEnrollmentContracts](#listenrollmentcontracts) | Read a contract and retained signed-copy metadata. |
| GET | `/api/v1/schools/{schoolId}/contracts/{contractId}` | [getTrainingContract](#gettrainingcontract) | Read a contract and retained signed-copy metadata. |
| POST | `/api/v1/schools/{schoolId}/contracts/{contractId}/signed-copies` | [attachContractSignedCopy](#attachcontractsignedcopy) | Register a Clean external signed PDF, retaining all previous copies. |
| POST | `/api/v1/schools/{schoolId}/contracts/{contractId}/cancel` | [cancelTrainingContract](#canceltrainingcontract) | Cancel a contract with immutable audit and preserved files. |
| GET | `/api/v1/schools/{schoolId}/contracts/{contractId}/history` | [getTrainingContractHistory](#gettrainingcontracthistory) | Read scoped contract lifecycle history. |
| GET | `/api/v1/schools/{schoolId}/document-templates` | [listDocumentTemplates](#listdocumenttemplates) | List school-owned templates and their retained versions. |
| POST | `/api/v1/schools/{schoolId}/document-templates` | [createDocumentTemplate](#createdocumenttemplate) | Create a typed template root without an active version. |
| GET | `/api/v1/schools/{schoolId}/document-templates/{templateId}` | [getDocumentTemplate](#getdocumenttemplate) | Read one school-owned template. |
| PUT | `/api/v1/schools/{schoolId}/document-templates/{templateId}` | [renameDocumentTemplate](#renamedocumenttemplate) | Rename a template under exact parent revision. |
| POST | `/api/v1/schools/{schoolId}/document-templates/{templateId}/versions` | [addDocumentTemplateVersion](#adddocumenttemplateversion) | Add an immutable Draft version from a Clean uploaded DOCX. |
| POST | `/api/v1/schools/{schoolId}/document-templates/{templateId}/versions/{versionId}/activate` | [activateDocumentTemplateVersion](#activatedocumenttemplateversion) | Activate an own Draft and archive the previous active template version atomically. |
| POST | `/api/v1/schools/{schoolId}/document-templates/{templateId}/versions/{versionId}/archive` | [archiveDocumentTemplateVersion](#archivedocumenttemplateversion) | Archive a Draft or Active version without editing its bytes. |
| POST | `/api/v1/schools/{schoolId}/contracts` | [generateTrainingContract](#generatetrainingcontract) | Generate an immutable contract asynchronously from current authorized owner projections. |
| POST | `/api/v1/enrollments/{enrollmentId}/journals` | [generatePracticalJournal](#generatepracticaljournal) | Generate a PracticalJournal Prepared version from exact Learning evidence. |
| POST | `/api/v1/enrollments/{enrollmentId}/completion-reports` | [generateCompletionReport](#generatecompletionreport) | Prepare an internal CompletionReport for explicit human review and publication. |
| GET | `/api/v1/document-jobs/{jobId}` | [getDocumentJob](#getdocumentjob) | Read durable generation progress separately from document readiness. |
| POST | `/api/v1/schools/{schoolId}/document-files` | [uploadDocumentFile](#uploaddocumentfile) | Upload a DOCX Template or PDF SignedCopy; Pending scans cannot be referenced. |
| GET | `/api/v1/schools/{schoolId}/document-files/{fileId}` | [getDocumentFileStatus](#getdocumentfilestatus) | Read an uploaded file's scan receipt without exposing Blob keys. |
| GET | `/api/v1/documents/{documentId}/download` | [getDocumentDownload](#getdocumentdownload) | Issue a 60-second authenticated service URL for current or explicitly historical bytes. |
| GET | `/api/v1/document-downloads/{grantId}` | [downloadDocumentContent](#downloaddocumentcontent) | Reauthorize and verify current evidence before delivering private file bytes. |

## TrainingDocuments

Journals and completion reports - their versions, review, publication, selection, withdrawal and history.

### listEnrollmentDocuments

`GET /api/v1/enrollments/{enrollmentId}/documents`

List documents within one currently authorized enrollment.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "kind": "TrainingContract",
    "revision": 1,
    "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
    "versions": [
      {
        "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
        "versionNo": 1,
        "state": "Prepared",
        "revision": 1,
        "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
        "dependencyRevision": 1,
        "evidenceStatus": "Ready",
        "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
        "reviewed": true
      }
    ]
  }
]
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "70fe4c3f-0c37-5c1d-b9f1-d6a8bec0229f"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getTrainingDocument

`GET /api/v1/documents/{documentId}`

Read visible document versions and the explicit current selection.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "ca52820c-e601-55ba-8a38-395d43db200d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### reviewTrainingDocument

`POST /api/v1/documents/{documentId}/versions/{versionId}/review`

Record administrator review of a Prepared version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "expectedVersionRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "4607080c-447f-5b16-944e-f3b7c2c92cf9"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### publishTrainingDocument

`POST /api/v1/documents/{documentId}/versions/{versionId}/publish`

Publish as explicit Review-only or request a durable Learning Ready decision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "expectedVersionRevision": 1,
  "mode": "example",
  "reason": "Agreed with the learner."
}
```

Response 202

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "50f9d526-18da-5ac8-8e31-2d94ed3f14cd"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### withdrawTrainingDocument

`POST /api/v1/documents/{documentId}/versions/{versionId}/withdraw`

Withdraw a version without deleting historical bytes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "expectedVersionRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "da1b05a3-7e5f-5cd5-88c3-4da01108668d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### selectTrainingDocument

`POST /api/v1/documents/{documentId}/versions/{versionId}/select`

Select an eligible existing publication after current owner checks.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "expectedVersionRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "b64f2055-c377-58c8-997d-317cdc5c2616"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### clearTrainingDocument

`POST /api/v1/documents/{documentId}/versions/{versionId}/clear`

Clear an explicit current selection without choosing an older fallback.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "expectedVersionRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "kind": "TrainingContract",
  "revision": 1,
  "currentVersionId": "9d39704d-7ca2-5de8-9b67-1cc9e876fded",
  "versions": [
    {
      "documentVersionId": "68070077-3a97-5d93-a3d1-ede3ada8cade",
      "versionNo": 1,
      "state": "Prepared",
      "revision": 1,
      "snapshotId": "535bdece-be2d-52df-a66a-af6fc5652c17",
      "dependencyRevision": 1,
      "evidenceStatus": "Ready",
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "reviewed": true
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2bc6757a-895a-59b5-ba08-b0e6f5a2afa0"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getTrainingDocumentHistory

`GET /api/v1/documents/{documentId}/history`

Read scoped document lifecycle history.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "eventId": "b89fca4a-30d7-55fa-b011-0308e4848552",
    "action": "example",
    "sequenceNo": 1,
    "fromState": "example",
    "toState": "example",
    "actorId": "204dde1c-d19c-5fe9-b7b7-c909fe31706d",
    "occurredAt": "2026-12-01T10:00:00Z",
    "reason": "Agreed with the learner."
  }
]
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0e753ba4-a51f-5cec-88a5-5f9b90305ea0"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## TrainingContracts

Generated training contracts, their signed copies, cancellation and history.

### listEnrollmentContracts

`GET /api/v1/enrollments/{enrollmentId}/contracts`

Read a contract and retained signed-copy metadata.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "contractId": "d30215f9-7ddc-52d9-9f0f-d15b38f1fe6d",
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
    "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
    "status": "Generated",
    "revision": 1,
    "replacesContractId": "f5d248dd-fdb5-5bf7-9ea0-f6320ab5f6c9",
    "signedCopies": [
      {
        "signedCopyId": "8a877233-0c37-5d4a-95e6-277145e2a574",
        "copyNo": 1,
        "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
        "isCurrent": true,
        "declaredSignedAt": "2026-12-01T10:00:00Z",
        "recordedAt": "2026-12-01T10:00:00Z",
        "basis": "example"
      }
    ]
  }
]
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "21e76363-9798-5307-9517-cf8265fcf20c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getTrainingContract

`GET /api/v1/schools/{schoolId}/contracts/{contractId}`

Read a contract and retained signed-copy metadata.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `contractId` | path | yes | string (uuid) |

Response 200

```json
{
  "contractId": "d30215f9-7ddc-52d9-9f0f-d15b38f1fe6d",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
  "status": "Generated",
  "revision": 1,
  "replacesContractId": "f5d248dd-fdb5-5bf7-9ea0-f6320ab5f6c9",
  "signedCopies": [
    {
      "signedCopyId": "8a877233-0c37-5d4a-95e6-277145e2a574",
      "copyNo": 1,
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
      "isCurrent": true,
      "declaredSignedAt": "2026-12-01T10:00:00Z",
      "recordedAt": "2026-12-01T10:00:00Z",
      "basis": "example"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "016a1368-c413-5a5d-94a9-878f9b763b51"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### attachContractSignedCopy

`POST /api/v1/schools/{schoolId}/contracts/{contractId}/signed-copies`

Register a Clean external signed PDF, retaining all previous copies.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `contractId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
  "expectedRevision": 1,
  "declaredSignedAt": "2026-12-01T10:00:00Z",
  "basis": "example"
}
```

Response 201

```json
{
  "contractId": "d30215f9-7ddc-52d9-9f0f-d15b38f1fe6d",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
  "status": "Generated",
  "revision": 1,
  "replacesContractId": "f5d248dd-fdb5-5bf7-9ea0-f6320ab5f6c9",
  "signedCopies": [
    {
      "signedCopyId": "8a877233-0c37-5d4a-95e6-277145e2a574",
      "copyNo": 1,
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
      "isCurrent": true,
      "declaredSignedAt": "2026-12-01T10:00:00Z",
      "recordedAt": "2026-12-01T10:00:00Z",
      "basis": "example"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9e17295b-52b9-5ca5-915a-67b37baa2282"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### cancelTrainingContract

`POST /api/v1/schools/{schoolId}/contracts/{contractId}/cancel`

Cancel a contract with immutable audit and preserved files.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `contractId` | path | yes | string (uuid) |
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
  "contractId": "d30215f9-7ddc-52d9-9f0f-d15b38f1fe6d",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
  "status": "Generated",
  "revision": 1,
  "replacesContractId": "f5d248dd-fdb5-5bf7-9ea0-f6320ab5f6c9",
  "signedCopies": [
    {
      "signedCopyId": "8a877233-0c37-5d4a-95e6-277145e2a574",
      "copyNo": 1,
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
      "isCurrent": true,
      "declaredSignedAt": "2026-12-01T10:00:00Z",
      "recordedAt": "2026-12-01T10:00:00Z",
      "basis": "example"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "a0679970-9661-59ac-983a-9ad0c27b661c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getTrainingContractHistory

`GET /api/v1/schools/{schoolId}/contracts/{contractId}/history`

Read scoped contract lifecycle history.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `contractId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "eventId": "b89fca4a-30d7-55fa-b011-0308e4848552",
    "action": "example",
    "sequenceNo": 1,
    "fromState": "example",
    "toState": "example",
    "actorId": "204dde1c-d19c-5fe9-b7b7-c909fe31706d",
    "occurredAt": "2026-12-01T10:00:00Z",
    "reason": "Agreed with the learner."
  }
]
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "bf019db7-5e27-5c9b-a7bd-5b8837197ba5"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## DocumentTemplates

School-owned document templates and their versions - creation, renaming, activation and archiving.

### listDocumentTemplates

`GET /api/v1/schools/{schoolId}/document-templates`

List school-owned templates and their retained versions.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "kind": "TrainingContract",
    "name": "Example",
    "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
    "revision": 1,
    "versions": [
      {
        "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
        "versionNo": 1,
        "status": "Draft",
        "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
      }
    ]
  }
]
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "52838fab-cf63-5d06-a843-d869617b3883"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### createDocumentTemplate

`POST /api/v1/schools/{schoolId}/document-templates`

Create a typed template root without an active version.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "kind": "example",
  "name": "Example"
}
```

Response 201

```json
{
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "52838fab-cf63-5d06-a843-d869617b3883"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getDocumentTemplate

`GET /api/v1/schools/{schoolId}/document-templates/{templateId}`

Read one school-owned template.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |

Response 200

```json
{
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2d12967d-48b0-5182-a08f-cf3bfda0b774"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### renameDocumentTemplate

`PUT /api/v1/schools/{schoolId}/document-templates/{templateId}`

Rename a template under exact parent revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "name": "Example",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2d12967d-48b0-5182-a08f-cf3bfda0b774"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### addDocumentTemplateVersion

`POST /api/v1/schools/{schoolId}/document-templates/{templateId}/versions`

Add an immutable Draft version from a Clean uploaded DOCX.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
  "expectedRevision": 1
}
```

Response 201

```json
{
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0f3d8772-adff-5d8b-8a09-4ead1a67e334"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### activateDocumentTemplateVersion

`POST /api/v1/schools/{schoolId}/document-templates/{templateId}/versions/{versionId}/activate`

Activate an own Draft and archive the previous active template version atomically.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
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
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "295dd3ee-2a73-5575-bdfc-55a21b75f01b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### archiveDocumentTemplateVersion

`POST /api/v1/schools/{schoolId}/document-templates/{templateId}/versions/{versionId}/archive`

Archive a Draft or Active version without editing its bytes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `templateId` | path | yes | string (uuid) |
| `versionId` | path | yes | string (uuid) |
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
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "kind": "TrainingContract",
  "name": "Example",
  "activeVersionId": "e4dda23a-4a09-5bd7-bfe9-3bd95233f03a",
  "revision": 1,
  "versions": [
    {
      "templateVersionId": "19fde718-be96-52a6-b497-9d29cf91e5f5",
      "versionNo": 1,
      "status": "Draft",
      "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4"
    }
  ]
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "51e7655f-34c7-5a11-9f21-e14808161204"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## DocumentGeneration

Requests to generate a contract, a practical journal or a completion report, and the progress of the job.

### generateTrainingContract

`POST /api/v1/schools/{schoolId}/contracts`

Generate an immutable contract asynchronously from current authorized owner projections.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404",
  "replacesContractId": "f5d248dd-fdb5-5bf7-9ea0-f6320ab5f6c9"
}
```

Response 202

```json
{
  "jobId": "67eddfff-5339-5cbc-8b9f-afc625f11573",
  "status": "Pending",
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "ready": true,
  "missingItems": [
    "example"
  ],
  "sourceSnapshotVersion": "1",
  "documentState": "Prepared",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "fdad6b3f-27d0-5e17-93df-95720dc9da8c"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### generatePracticalJournal

`POST /api/v1/enrollments/{enrollmentId}/journals`

Generate a PracticalJournal Prepared version from exact Learning evidence.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "sourceSnapshotVersion": "1",
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404"
}
```

Response 202

```json
{
  "jobId": "67eddfff-5339-5cbc-8b9f-afc625f11573",
  "status": "Pending",
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "ready": true,
  "missingItems": [
    "example"
  ],
  "sourceSnapshotVersion": "1",
  "documentState": "Prepared",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "df42028e-f426-5572-81b2-232180f76c5c"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### generateCompletionReport

`POST /api/v1/enrollments/{enrollmentId}/completion-reports`

Prepare an internal CompletionReport for explicit human review and publication.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "sourceSnapshotVersion": "1",
  "templateId": "88935e36-1b7f-5e9a-8b18-6019b005c404"
}
```

Response 202

```json
{
  "jobId": "67eddfff-5339-5cbc-8b9f-afc625f11573",
  "status": "Pending",
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "ready": true,
  "missingItems": [
    "example"
  ],
  "sourceSnapshotVersion": "1",
  "documentState": "Prepared",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9dfad8eb-3441-5f46-8be2-6409f484e300"
}
```

Statuses: `202`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getDocumentJob

`GET /api/v1/document-jobs/{jobId}`

Read durable generation progress separately from document readiness.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `jobId` | path | yes | string (uuid) |

Response 200

```json
{
  "jobId": "67eddfff-5339-5cbc-8b9f-afc625f11573",
  "status": "Pending",
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "ready": true,
  "missingItems": [
    "example"
  ],
  "sourceSnapshotVersion": "1",
  "documentState": "Prepared",
  "errorCode": "EXAMPLE_CODE"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "75527370-1f32-5beb-851d-08e72c6cecf6"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## DocumentFiles

Upload of a template or a signed copy and the result of its malware scan.

### uploadDocumentFile

`POST /api/v1/schools/{schoolId}/document-files`

Upload a DOCX Template or PDF SignedCopy; Pending scans cannot be referenced.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `purpose` | query | no | string |
| `Idempotency-Key` | header | yes | string (uuid) |

Response 201

```json
{
  "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
  "scanStatus": "Pending",
  "sha256": "example",
  "byteLength": 1
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "fa57b286-3ca7-5d12-a9b1-0a6f672eec46"
}
```

Statuses: `201`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### getDocumentFileStatus

`GET /api/v1/schools/{schoolId}/document-files/{fileId}`

Read an uploaded file's scan receipt without exposing Blob keys.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `fileId` | path | yes | string (uuid) |

Response 200

```json
{
  "fileId": "19ca72f6-0694-5d55-b008-4408d85c61f4",
  "scanStatus": "Pending",
  "sha256": "example",
  "byteLength": 1
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "57bdc6c8-5cce-557e-8cb4-01f2f8267e47"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`


## DocumentDownloads

Short-lived download links and the delivery of the file.

### getDocumentDownload

`GET /api/v1/documents/{documentId}/download`

Issue a 60-second authenticated service URL for current or explicitly historical bytes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `documentId` | path | yes | string (uuid) |
| `versionId` | query | no | string (uuid) |
| `historical` | query | no | boolean |
| `format` | query | no | string |

Response 200

```json
{
  "documentId": "fb52938e-2e49-5336-a66c-0a635ad14c26",
  "downloadUrl": "https://localhost:7000/api/v1/example",
  "expiresAt": "2026-12-01T10:45:00Z"
}
```

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "25a1c5f1-ca80-5ffa-af4c-6a3af5ee68ff"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`

### downloadDocumentContent

`GET /api/v1/document-downloads/{grantId}`

Reauthorize and verify current evidence before delivering private file bytes.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | yes | string (uuid) |
| `grantId` | path | yes | string (uuid) |

Response 409

```json
{
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "d7af58a6-ae5d-5b7a-bfcf-18e598799e09"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `422`, `429`, `503`
