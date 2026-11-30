# Vairas Vehicle Management API

Tenant-authorized fleet resources and durable planned state changes. Maintenance is reserved. Scheduling gate is an external dependency; disabled coordination returns 503 before effects.

Generated from `Communication/Api/vehicle-management.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 11 operations.

Server: `https://localhost:7400` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| GET | `/internal/v1/vehicles/{vehicleId}/scheduling-eligibility` | [getSchedulingVehicleEligibility](#getschedulingvehicleeligibility) | Return an exact resource snapshot and explicit durable gate capability to Scheduling. |
| GET | `/internal/v1/vehicles/{vehicleId}/ownership` | [getSchedulingVehicleOwnership](#getschedulingvehicleownership) | Verify tenant ownership before acquiring a durable Scheduling block. |
| GET | `/internal/v1/vehicles/{vehicleId}/eligibility` | [getVehicleEligibility](#getvehicleeligibility) | Check current status, category, exact teacher authority and branch; this is not a booking. |
| POST | `/api/v1/vehicles/{vehicleId}/state-change-operations` | [requestVehicleStateChange](#requestvehiclestatechange) | Persist a planned deactivation or activation Saga; accepted does not mean completed. |
| GET | `/api/v1/vehicles/{vehicleId}/state-change-operations/{operationId}` | [getVehicleStateChangeOperation](#getvehiclestatechangeoperation) | Read the authoritative persisted state after acceptance or an uncertain client timeout. |
| GET | `/api/v1/schools/{schoolId}/vehicles` | [listVehicles](#listvehicles) | List vehicles in the administrator's current school scope. |
| POST | `/api/v1/schools/{schoolId}/vehicles` | [createVehicle](#createvehicle) | Create an inactive vehicle and its nonempty supported category collection atomically. |
| GET | `/api/v1/schools/{schoolId}/vehicles/{vehicleId}` | [getVehicle](#getvehicle) | Read one vehicle under current school administrator authority. |
| PATCH | `/api/v1/schools/{schoolId}/vehicles/{vehicleId}` | [updateVehicle](#updatevehicle) | Replace the descriptive fields with an explicit expected revision. |
| PUT | `/api/v1/schools/{schoolId}/vehicles/{vehicleId}/categories` | [replaceVehicleCategories](#replacevehiclecategories) | Replace categories before first activation or after confirmed Scheduling blocking. |
| PUT | `/api/v1/schools/{schoolId}/vehicles/{vehicleId}/teacher-assignments` | [replaceVehicleTeacherAssignments](#replacevehicleteacherassignments) | Replace teacher assignments, binding each teacher to the exact current school membership. |

## InternalVehicles

Vehicle eligibility for a lesson, read by Scheduling and other services.

### getSchedulingVehicleEligibility

`GET /internal/v1/vehicles/{vehicleId}/scheduling-eligibility`

Return an exact resource snapshot and explicit durable gate capability to Scheduling.

| Parameter | In | Required | Type |
|---|---|---|---|
| `vehicleId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `branchId` | query | yes | string (uuid) |
| `teacherId` | query | yes | string (uuid) |
| `category` | query | yes | string |

Response 200

```json
{
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "category": "B",
  "revision": 1,
  "eligible": true,
  "gateSupported": true,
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
  "correlationId": "0250c17e-6646-5df6-822d-fd4e8913cd95"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### getSchedulingVehicleOwnership

`GET /internal/v1/vehicles/{vehicleId}/ownership`

Verify tenant ownership before acquiring a durable Scheduling block.

| Parameter | In | Required | Type |
|---|---|---|---|
| `vehicleId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "revision": 1,
  "gateSupported": true,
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
  "correlationId": "44416258-ef7f-5f99-94ae-7651f64691fc"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### getVehicleEligibility

`GET /internal/v1/vehicles/{vehicleId}/eligibility`

Check current status, category, exact teacher authority and branch; this is not a booking.

| Parameter | In | Required | Type |
|---|---|---|---|
| `vehicleId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `branchId` | query | yes | string (uuid) |
| `teacherId` | query | yes | string (uuid) |
| `category` | query | yes | string |

Response 200

```json
{
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "eligible": true,
  "vehicleStatus": "Active",
  "vehicleVersion": 1,
  "reasons": [
    "Agreed with the learner."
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
  "correlationId": "ee47e005-2c9c-523d-9334-ae6285f2376a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`


## VehicleOperations

Deactivation and reactivation of a vehicle as a durable operation coordinated with Scheduling.

### requestVehicleStateChange

`POST /api/v1/vehicles/{vehicleId}/state-change-operations`

Persist a planned deactivation or activation Saga; accepted does not mean completed.

| Parameter | In | Required | Type |
|---|---|---|---|
| `vehicleId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string |

Request

```json
{
  "operationType": "Deactivate",
  "expectedVehicleRevision": 1,
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "operationType": "Deactivate",
  "status": "Pending",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "resultVehicleStatus": "Active",
  "errorCode": "EXAMPLE_CODE",
  "createdAt": "2026-12-01T10:00:00Z",
  "updatedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "24b5cb48-2604-5180-ab97-8d737825ae03"
}
```

Statuses: `200`, `202`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### getVehicleStateChangeOperation

`GET /api/v1/vehicles/{vehicleId}/state-change-operations/{operationId}`

Read the authoritative persisted state after acceptance or an uncertain client timeout.

| Parameter | In | Required | Type |
|---|---|---|---|
| `vehicleId` | path | yes | string (uuid) |
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | yes | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "operationType": "Deactivate",
  "status": "Pending",
  "blockId": "d5f7a085-a781-5556-a226-2ef473e5d4ec",
  "resultVehicleStatus": "Active",
  "errorCode": "EXAMPLE_CODE",
  "createdAt": "2026-12-01T10:00:00Z",
  "updatedAt": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "4c972b74-6ee1-5c05-9429-2082139622af"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`


## Vehicles

Training vehicles of a school, their licence categories and assigned instructors.

### listVehicles

`GET /api/v1/schools/{schoolId}/vehicles`

List vehicles in the administrator's current school scope.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `after` | query | no | string (uuid) |
| `limit` | query | no | integer/string (int32) |

Response 200

```json
{
  "items": [
    {
      "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
      "registrationCountryCode": "LT",
      "registrationNumber": "ABC123",
      "manufacturer": "Toyota",
      "model": "Corolla",
      "manufactureYear": 1,
      "transmission": "Manual",
      "status": "Active",
      "revision": 1,
      "categories": [
        "example"
      ],
      "teacherAssignments": [
        {
          "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
          "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
          "assignedAt": "2026-12-01T10:00:00Z"
        }
      ]
    }
  ],
  "nextCursor": "4a2200e9-7792-51b1-95ff-1b5d53370f54"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "760ed183-75b3-5bd3-a9ae-f1280abfac59"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### createVehicle

`POST /api/v1/schools/{schoolId}/vehicles`

Create an inactive vehicle and its nonempty supported category collection atomically.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string |

Request

```json
{
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "registrationCountryCode": "LT",
  "registrationNumber": "ABC123",
  "manufacturer": "Toyota",
  "model": "Corolla",
  "manufactureYear": 1,
  "transmission": "Manual",
  "categories": [
    "example"
  ]
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "registrationCountryCode": "LT",
    "registrationNumber": "ABC123",
    "manufacturer": "Toyota",
    "model": "Corolla",
    "manufactureYear": 1,
    "transmission": "Manual",
    "status": "Active",
    "revision": 1,
    "categories": [
      "example"
    ],
    "teacherAssignments": [
      {
        "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
        "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
        "assignedAt": "2026-12-01T10:00:00Z"
      }
    ]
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
  "correlationId": "760ed183-75b3-5bd3-a9ae-f1280abfac59"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### getVehicle

`GET /api/v1/schools/{schoolId}/vehicles/{vehicleId}`

Read one vehicle under current school administrator authority.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `vehicleId` | path | yes | string (uuid) |

Response 200

```json
{
  "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "registrationCountryCode": "LT",
  "registrationNumber": "ABC123",
  "manufacturer": "Toyota",
  "model": "Corolla",
  "manufactureYear": 1,
  "transmission": "Manual",
  "status": "Active",
  "revision": 1,
  "categories": [
    "example"
  ],
  "teacherAssignments": [
    {
      "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
      "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
      "assignedAt": "2026-12-01T10:00:00Z"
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
  "correlationId": "a2ef1f23-a372-586c-a964-01bfb42075fc"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### updateVehicle

`PATCH /api/v1/schools/{schoolId}/vehicles/{vehicleId}`

Replace the descriptive fields with an explicit expected revision.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `vehicleId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string |

Request

```json
{
  "expectedRevision": 1,
  "registrationCountryCode": "LT",
  "registrationNumber": "ABC123",
  "manufacturer": "Toyota",
  "model": "Corolla",
  "manufactureYear": 1,
  "transmission": "Manual"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "registrationCountryCode": "LT",
    "registrationNumber": "ABC123",
    "manufacturer": "Toyota",
    "model": "Corolla",
    "manufactureYear": 1,
    "transmission": "Manual",
    "status": "Active",
    "revision": 1,
    "categories": [
      "example"
    ],
    "teacherAssignments": [
      {
        "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
        "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
        "assignedAt": "2026-12-01T10:00:00Z"
      }
    ]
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
  "correlationId": "a2ef1f23-a372-586c-a964-01bfb42075fc"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### replaceVehicleCategories

`PUT /api/v1/schools/{schoolId}/vehicles/{vehicleId}/categories`

Replace categories before first activation or after confirmed Scheduling blocking.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `vehicleId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string |

Request

```json
{
  "expectedRevision": 1,
  "categories": [
    "example"
  ]
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "registrationCountryCode": "LT",
    "registrationNumber": "ABC123",
    "manufacturer": "Toyota",
    "model": "Corolla",
    "manufactureYear": 1,
    "transmission": "Manual",
    "status": "Active",
    "revision": 1,
    "categories": [
      "example"
    ],
    "teacherAssignments": [
      {
        "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
        "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
        "assignedAt": "2026-12-01T10:00:00Z"
      }
    ]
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
  "correlationId": "7d637178-7ab8-5bb2-aff3-6dcb96511b76"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`

### replaceVehicleTeacherAssignments

`PUT /api/v1/schools/{schoolId}/vehicles/{vehicleId}/teacher-assignments`

Replace teacher assignments, binding each teacher to the exact current school membership.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `vehicleId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string |

Request

```json
{
  "expectedRevision": 1,
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ]
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "vehicleId": "61a4e744-0093-5bd9-87d7-d1e18b9592f0",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "registrationCountryCode": "LT",
    "registrationNumber": "ABC123",
    "manufacturer": "Toyota",
    "model": "Corolla",
    "manufactureYear": 1,
    "transmission": "Manual",
    "status": "Active",
    "revision": 1,
    "categories": [
      "example"
    ],
    "teacherAssignments": [
      {
        "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
        "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
        "assignedAt": "2026-12-01T10:00:00Z"
      }
    ]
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
  "correlationId": "ddd380f4-e857-5293-91ec-c346ba4b7932"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `415`, `422`, `500`, `503`
