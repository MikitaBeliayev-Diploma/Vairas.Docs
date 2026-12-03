# Vairas School Management API

School-local organization, target-bound invitations and retained roster evidence. Eligibility activation uses optional durable Scheduling coordination; disabled or missing providers fail closed. No learning hours or credentials are owned here.

Generated from `Communication/Api/school-management.openapi.yaml` by `tools/publish_openapi.py`; do not edit by hand. 53 operations.

Server: `https://localhost:7200` — Local stack started by Backend/local/stack.py; replace with the deployed origin.

## Operations

| Method | Path | Operation | Summary |
|---|---|---|---|
| POST | `/internal/v1/assistant/access` | [getAssistantAccess](#getassistantaccess) | Read the current membership epoch without chat contents or membership listings. |
| POST | `/internal/v1/documents/authority` | [getDocumentAuthority](#getdocumentauthority) | Read exact current school/enrollment authority and minimal rendering metadata. |
| POST | `/internal/v1/vehicle-authority/validate` | [validateVehicleAuthority](#validatevehicleauthority) | Validate exact current school/branch/administrator/teacher authority for Vehicle Management. |
| POST | `/internal/v1/profile-provisioning/validate` | [validateProfileProvisioning](#validateprofileprovisioning) | Local-only read-only invitation/bootstrap validation for User Management; never calls UM back. |
| GET | `/internal/v1/enrollments/{enrollmentId}/eligibility` | [checkEnrollmentEligibility](#checkenrollmenteligibility) | Validate current school/enrollment/actor/teacher scope using authoritative global bindings. |
| GET | `/internal/v1/groups/{groupId}/participants` | [getGroupParticipants](#getgroupparticipants) | Return the exact retained roster revision for a full lesson interval; never substitute current roster. |
| GET | `/api/v1/schools/{schoolId}/invitations` | [listSchoolInvitations](#listschoolinvitations) | List invitation metadata for the current school administrator; secrets are never returned. |
| POST | `/api/v1/schools/{schoolId}/invitations` | [issueInvitation](#issueinvitation) | Issue a 24-hour invitation to an exact UserId, with no membership activation. |
| GET | `/api/v1/schools/{schoolId}/invitations/{invitationId}` | [getInvitation](#getinvitation) | Read an invitation as its target or a currently authorized issuer. |
| POST | `/api/v1/schools/{schoolId}/invitations/{invitationId}/accept` | [acceptInvitation](#acceptinvitation) | Accept as the exact target; new effective membership/enrollment returns 503 before effects until Scheduling gate exists. |
| POST | `/api/v1/schools/{schoolId}/invitations/{invitationId}/revoke` | [revokeInvitation](#revokeinvitation) | Revoke Pending invitation atomically; accepted membership is never compensated here. |
| POST | `/internal/v1/learning/authority` | [getLearningAuthority](#getlearningauthority) | Current scoped Learning authority or read-only integration metadata; no membership is created. |
| POST | `/internal/v1/learning/planning-resources` | [getLearningPlanningResources](#getlearningplanningresources) | Finite School-owned resources for Learning curriculum demand construction. |
| GET | `/api/v1/schools/{schoolId}/membership-reviews` | [listMembershipReviews](#listmembershipreviews) | List memberships and enrollments an administrator must review because the user's account was deactivated. |
| POST | `/api/v1/schools/{schoolId}/enrollments/{enrollmentId}/identity-holds` | [raiseEnrollmentIdentityHold](#raiseenrollmentidentityhold) | Put an enrollment on hold because the identity of its learner is unverified, ambiguous or a suspected duplicate.
Planning and booking for the enrollment are refused until the hold is resolved. |
| POST | `/api/v1/schools/{schoolId}/membership-reviews/{reviewId}/resolution` | [resolveMembershipReview](#resolvemembershipreview) | Record the administrator's decision once; end the membership or enrollment through its own coordinated command first. |
| GET | `/api/v1/users/me/schools` | [getMySchools](#getmyschools) | Discover active schools and current local roles of this user. |
| GET | `/api/v1/users/me/invitations` | [getMyInvitations](#getmyinvitations) | List only invitations addressed to the authenticated global UserId. |
| GET | `/api/v1/users/me/enrollments` | [getMyEnrollments](#getmyenrollments) | Read the caller's own enrollments; with scope "school" and a schoolId, the enrollments of that school the caller may
see under the current school relationships (an administrator all, a teacher those of the assigned groups). |
| POST | `/internal/v1/notifications/recipients` | [resolveNotificationRecipients](#resolvenotificationrecipients) | Resolve current permitted recipients for a trusted lesson or assessment source. |
| POST | `/internal/v1/scheduling/snapshots` | [readSchedulingSnapshot](#readschedulingsnapshot) | Current School authorization, exact interval and roster for Scheduling. |
| GET | `/internal/v1/scheduling/access` | [readSchedulingAccess](#readschedulingaccess) | Current school membership and explicit special permission evidence. |
| POST | `/internal/v1/scheduling/rule-scope` | [authorizeRuleScope](#authorizerulescope) | Authorize the exact School rule resource scope. |
| POST | `/internal/v1/scheduling/planning-references` | [authorizePlanningReferences](#authorizeplanningreferences) | Confirm that every resource named by a scheduling draft belongs to the administrator's school. |
| GET | `/internal/v1/scheduling/coordination/{operationId}` | [getCoordinationDecision](#getcoordinationdecision) | Return the durable local decision for Scheduling finalize/abort reconciliation. |
| POST | `/api/v1/schools/{schoolId}/memberships/{membershipId}/permissions` | [grantMembershipPermission](#grantmembershippermission) | Platform operator grants SchoolRuleOwner to an Administrator or Assessor to a Teacher. |
| POST | `/api/v1/schools/{schoolId}/permission-grants/{grantId}/revocation` | [revokePermissionGrant](#revokepermissiongrant) | Revoke an exact permission grant with an accountable reason. |
| GET | `/api/v1/schools/{schoolId}/activation-operations/{operationId}` | [getActivationOperation](#getactivationoperation) | Read only the caller's coordination outcome or a configured operator's scope. |
| POST | `/api/v1/schools/{schoolId}/activation-operations/{operationId}/abort` | [abortActivationOperation](#abortactivationoperation) | Platform operator aborts only an intent with no local School commit; unknown Scheduling outcomes retain protection. |
| POST | `/api/v1/schools/{schoolId}/enrollments/{enrollmentId}/group-removal` | [removeEnrollmentFromGroup](#removeenrollmentfromgroup) | Remove one group association through the same durable reservation protocol. |
| GET | `/api/v1/schools/{schoolId}/teachers` | [listSchoolTeachers](#listschoolteachers) | List current teacher role identifiers for administrator resource selection. |
| GET | `/api/v1/schools/{schoolId}/enrollments` | [listVisibleEnrollments](#listvisibleenrollments) | List only enrollments visible under the caller's current school relationships. |
| POST | `/api/v1/schools/{schoolId}/enrollments` | [createEnrollment](#createenrollment) | Create enrollment. Uses durable Scheduling eligibility coordination. |
| GET | `/api/v1/schools/{schoolId}` | [getSchool](#getschool) | Read school metadata under current membership or configured operator authority. |
| PATCH | `/api/v1/schools/{schoolId}/name` | [renameSchool](#renameschool) | Rename a school without changing eligibility. |
| GET | `/api/v1/schools/{schoolId}/branches` | [listBranches](#listbranches) | List branches in the authorized school. |
| POST | `/api/v1/schools/{schoolId}/branches` | [createBranch](#createbranch) | Create a branch; this grants no membership or scheduling rights. |
| GET | `/api/v1/schools/{schoolId}/branches/{branchId}` | [getBranch](#getbranch) | Read one same-school branch. |
| PUT | `/api/v1/schools/{schoolId}/branches/{branchId}` | [updateBranch](#updatebranch) | Update branch display/address metadata with optimistic concurrency. |
| GET | `/api/v1/schools/{schoolId}/groups` | [listGroups](#listgroups) | List only groups visible through the caller's school relationships. |
| POST | `/api/v1/schools/{schoolId}/groups` | [createGroup](#creategroup) | Create an empty group and its initial immutable empty roster. |
| GET | `/api/v1/schools/{schoolId}/groups/{groupId}` | [getGroup](#getgroup) | Read one authorized group. |
| PATCH | `/api/v1/schools/{schoolId}/groups/{groupId}/name` | [renameGroup](#renamegroup) | Rename a group; branch, category and periods remain outside this command. |
| GET | `/api/v1/schools/{schoolId}/memberships` | [getMemberships](#getmemberships) | Read school-local roles; global profiles do not imply these roles. |
| GET | `/api/v1/schools/{schoolId}/people` | [listSchoolPeople](#listschoolpeople) | Read the names and role identifiers of the people of the school; current school administrator only. No contacts. |
| GET | `/api/v1/schools/{schoolId}/enrollments/{enrollmentId}` | [getEnrollment](#getenrollment) | Read a specific enrollment under self, school administrator or assigned-teacher authority. |
| GET | `/api/v1/schools/{schoolId}/planning-inputs` | [getPlanningInputs](#getplanninginputs) | Check actual missing school planning dependencies; absent providers never produce complete=true. |
| PUT | `/api/v1/schools/{schoolId}/enrollments/{enrollmentId}/group-assignment` | [assignEnrollmentGroup](#assignenrollmentgroup) | Assign group/programme. Requires Scheduling coordination and verified Learning programme applicability; missing integration is absent. |
| POST | `/api/v1/schools/{schoolId}/enrollments/{enrollmentId}/termination` | [endEnrollment](#endenrollment) | End enrollment. No lifecycle activation without Scheduling and completion evidence where required. |
| POST | `/api/v1/schools/{schoolId}/memberships/{membershipId}/termination` | [endMembership](#endmembership) | End membership through durable Scheduling coordination and Learning authority invalidation. |
| POST | `/api/v1/schools/{schoolId}/groups/{groupId}/teacher-assignments` | [assignTeacher](#assignteacher) | Assign a teacher to a group. Activation is unavailable without Scheduling coordination. |
| POST | `/api/v1/schools/{schoolId}/status` | [changeSchoolStatus](#changeschoolstatus) | Change school status through durable Scheduling coordination and Learning authority invalidation. |
| POST | `/api/v1/schools/{schoolId}/branches/{branchId}/status` | [changeBranchStatus](#changebranchstatus) | Change branch status through durable Scheduling coordination and Learning authority invalidation. |

## AssistantAccess

Current school authorization of a person, read by the assistant services.

### getAssistantAccess

`POST /internal/v1/assistant/access`

Read the current membership epoch without chat contents or membership listings.

Required scope: school.assistant.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "allowed": true,
  "canAudit": true,
  "accessStamp": "abababababababababababababababababababababababababababababababab",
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
  "correlationId": "b4a9f7a4-36fb-5892-9668-6276a143069e"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## DocumentIntegration

Facts another service reads to build and verify documents.

### getDocumentAuthority

`POST /internal/v1/documents/authority`

Read exact current school/enrollment authority and minimal rendering metadata.

Required scope: school.participants.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "schoolName": "Example",
  "category": "B",
  "enrollmentStatus": "example",
  "schoolRevision": 1,
  "enrollmentRevision": 1,
  "administrator": true,
  "self": true,
  "assignedTeacher": true,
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
  "correlationId": "553980b3-df54-59e1-9005-9fef4035ff41"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## InternalSchool

Workload operations on school state that are not exposed to people.

### validateVehicleAuthority

`POST /internal/v1/vehicle-authority/validate`

Validate exact current school/branch/administrator/teacher authority for Vehicle Management.

Required scope: school.vehicle-authority.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f"
}
```

Response 200

```json
{
  "allowed": true,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "schoolMembershipId": "3fe82063-943b-5ea1-97d8-53aa4662950f",
  "teacherUserId": "5769e129-a4c8-5835-81f4-87f8a3e4a7a6",
  "schoolRevision": 1,
  "branchRevision": 1,
  "membershipRevision": 1,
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
  "correlationId": "59c136c9-3339-5d5b-a60a-805f59f9e5c5"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### validateProfileProvisioning

`POST /internal/v1/profile-provisioning/validate`

Local-only read-only invitation/bootstrap validation for User Management; never calls UM back.

Required scope: school.profile-provisioning. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "role": "Student",
  "bootstrap": true
}
```

Response 200

```json
{
  "allowed": true,
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "role": "Student",
  "bootstrap": true,
  "authorityBasis": "example",
  "validUntil": "2026-12-01T10:45:00Z",
  "issuerUserId": "14315a79-0d2d-5378-9d31-6973c55bd182"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "715037ed-d74d-52b0-8240-4b557a704031"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### checkEnrollmentEligibility

`GET /internal/v1/enrollments/{enrollmentId}/eligibility`

Validate current school/enrollment/actor/teacher scope using authoritative global bindings.

Required scope: school.eligibility.read. Both signed scope and local workload-client allowlist are mandatory.

| Parameter | In | Required | Type |
|---|---|---|---|
| `enrollmentId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `actingUserId` | query | no | string (uuid) |
| `teacherId` | query | no | string (uuid) |

Response 200

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "active": true,
  "category": "B",
  "version": 1,
  "teacherAllowed": true
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "de7c42aa-0880-50f2-b77e-350bcc9880b6"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getGroupParticipants

`GET /internal/v1/groups/{groupId}/participants`

Return the exact retained roster revision for a full lesson interval; never substitute current roster.

Required scope: school.participants.read. Both signed scope and local workload-client allowlist are mandatory.

| Parameter | In | Required | Type |
|---|---|---|---|
| `groupId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |
| `membershipRevision` | query | no | integer/string (int64) |
| `from` | query | no | string (date-time) |
| `to` | query | no | string (date-time) |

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
  "correlationId": "3f744e7b-80a7-5ffd-9086-726033c45e2a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## Invitations

Inviting a person to a school role and accepting or revoking the invitation.

### listSchoolInvitations

`GET /api/v1/schools/{schoolId}/invitations`

List invitation metadata for the current school administrator; secrets are never returned.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `limit` | query | no | integer/string (int32) |
| `cursor` | query | no | string |

Response 200

```json
{
  "items": [
    {
      "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
      "role": "Student",
      "categoryCode": "B",
      "revision": 1,
      "createdAt": "2026-12-01T10:00:00Z",
      "expiresAt": "2026-12-01T10:45:00Z",
      "status": "Pending",
      "effectiveStatus": "example",
      "acceptanceState": "example",
      "acceptedAt": "2026-12-01T10:00:00Z",
      "revokedAt": "2026-12-01T10:00:00Z",
      "acceptedOperationId": "204768f2-feac-5f78-b7cf-ceb855be7a47",
      "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
      "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
    }
  ],
  "nextCursor": "example",
  "serverTime": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "967198cc-9380-5b75-ad73-d3fdd36103b2"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### issueInvitation

`POST /api/v1/schools/{schoolId}/invitations`

Issue a 24-hour invitation to an exact UserId, with no membership activation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
  "role": "Student",
  "categoryCode": "B"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
    "role": "Student",
    "categoryCode": "B",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "expiresAt": "2026-12-01T10:45:00Z",
    "status": "Pending",
    "effectiveStatus": "example",
    "acceptanceState": "example",
    "acceptedAt": "2026-12-01T10:00:00Z",
    "revokedAt": "2026-12-01T10:00:00Z",
    "acceptedOperationId": "204768f2-feac-5f78-b7cf-ceb855be7a47",
    "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
    "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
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
  "correlationId": "967198cc-9380-5b75-ad73-d3fdd36103b2"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getInvitation

`GET /api/v1/schools/{schoolId}/invitations/{invitationId}`

Read an invitation as its target or a currently authorized issuer.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `invitationId` | path | yes | string (uuid) |

Response 200

```json
{
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
  "role": "Student",
  "categoryCode": "B",
  "revision": 1,
  "createdAt": "2026-12-01T10:00:00Z",
  "expiresAt": "2026-12-01T10:45:00Z",
  "status": "Pending",
  "effectiveStatus": "example",
  "acceptanceState": "example",
  "acceptedAt": "2026-12-01T10:00:00Z",
  "revokedAt": "2026-12-01T10:00:00Z",
  "acceptedOperationId": "204768f2-feac-5f78-b7cf-ceb855be7a47",
  "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
  "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "26da566d-de92-57d0-8492-f718072d0e6d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### acceptInvitation

`POST /api/v1/schools/{schoolId}/invitations/{invitationId}/accept`

Accept as the exact target; new effective membership/enrollment returns 503 before effects until Scheduling gate exists.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `invitationId` | path | yes | string (uuid) |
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
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
  "invitationRevision": 1,
  "operationStatus": "Pending",
  "outcome": "example",
  "localApplied": true,
  "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
  "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "c54b1978-a499-5a13-af41-eb7e33dbd8ed"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### revokeInvitation

`POST /api/v1/schools/{schoolId}/invitations/{invitationId}/revoke`

Revoke Pending invitation atomically; accepted membership is never compensated here.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `invitationId` | path | yes | string (uuid) |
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
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
    "role": "Student",
    "categoryCode": "B",
    "revision": 1,
    "createdAt": "2026-12-01T10:00:00Z",
    "expiresAt": "2026-12-01T10:45:00Z",
    "status": "Pending",
    "effectiveStatus": "example",
    "acceptanceState": "example",
    "acceptedAt": "2026-12-01T10:00:00Z",
    "revokedAt": "2026-12-01T10:00:00Z",
    "acceptedOperationId": "204768f2-feac-5f78-b7cf-ceb855be7a47",
    "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
    "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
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
  "correlationId": "80f183dc-ba13-5981-8b86-562c33aa0a4d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## LearningIntegration

Facts Learning Tracking reads to keep training records consistent.

### getLearningAuthority

`POST /internal/v1/learning/authority`

Current scoped Learning authority or read-only integration metadata; no membership is created.

Required scope: school.participants.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "evidenceRevalidation": true,
  "lessonInstructor": true
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "category": "B",
  "enrollmentStatus": "example",
  "schoolRevision": 1,
  "enrollmentRevision": 1,
  "allowed": true,
  "administrator": true,
  "teacher": true,
  "assessor": true,
  "self": true,
  "assignedTeacher": true,
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "validUntil": "2026-12-01T10:45:00Z",
  "authorityBasis": "example",
  "revisionEffectiveAt": "2026-12-01T10:00:00Z",
  "revisionEffectScope": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "e1c6657b-f80c-5793-8081-9a217ef48eaa"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getLearningPlanningResources

`POST /internal/v1/learning/planning-resources`

Finite School-owned resources for Learning curriculum demand construction.

Required scope: school.participants.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "category": "B",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ],
  "participants": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b"
    }
  ],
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
  "correlationId": "cb21345e-f822-50fb-af39-3e9d5275ee13"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## MembershipReviews

Reviews raised when a member's account is deactivated, and their resolution.

### listMembershipReviews

`GET /api/v1/schools/{schoolId}/membership-reviews`

List memberships and enrollments an administrator must review because the user's account was deactivated.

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
  "correlationId": "e25820ec-500f-5a73-be64-4bbbc4f15dea"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### raiseEnrollmentIdentityHold

`POST /api/v1/schools/{schoolId}/enrollments/{enrollmentId}/identity-holds`

Put an enrollment on hold because the identity of its learner is unverified, ambiguous or a suspected duplicate.
Planning and booking for the enrollment are refused until the hold is resolved.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "reason": "Agreed with the learner."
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
  "correlationId": "57e61e2e-f1e1-509b-8869-74df05873eb5"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### resolveMembershipReview

`POST /api/v1/schools/{schoolId}/membership-reviews/{reviewId}/resolution`

Record the administrator's decision once; end the membership or enrollment through its own coordinated command first.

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
  "correlationId": "4a0ca478-40c0-5cf8-badf-d1bdd0dc2597"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## MySchool

The signed-in person's own memberships, enrollments and invitations.

### getMySchools

`GET /api/v1/users/me/schools`

Discover active schools and current local roles of this user.

Response 200

```json
[
  {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "name": "Example",
    "roles": [
      "example"
    ],
    "permissions": [
      "example"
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
  "correlationId": "da50b586-2b6a-5049-8191-90a1320f6119"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getMyInvitations

`GET /api/v1/users/me/invitations`

List only invitations addressed to the authenticated global UserId.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `limit` | query | no | integer/string (int32) |
| `cursor` | query | no | string |

Response 200

```json
{
  "items": [
    {
      "invitationId": "5ad12489-f1a9-5554-82b3-76107fab9663",
      "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
      "targetUserId": "f1ab6c93-3041-5a3d-9a80-4f0f65007014",
      "role": "Student",
      "categoryCode": "B",
      "revision": 1,
      "createdAt": "2026-12-01T10:00:00Z",
      "expiresAt": "2026-12-01T10:45:00Z",
      "status": "Pending",
      "effectiveStatus": "example",
      "acceptanceState": "example",
      "acceptedAt": "2026-12-01T10:00:00Z",
      "revokedAt": "2026-12-01T10:00:00Z",
      "acceptedOperationId": "204768f2-feac-5f78-b7cf-ceb855be7a47",
      "resultMembershipId": "8ecd916c-889f-5837-bf2e-17669b8a01e9",
      "resultEnrollmentId": "70f08ce2-8681-531e-9f12-fb9183c1b0a1"
    }
  ],
  "nextCursor": "example",
  "serverTime": "2026-12-01T10:00:00Z"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "69838370-ac37-5d12-8893-4c6f0df108ec"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getMyEnrollments

`GET /api/v1/users/me/enrollments`

Read the caller's own enrollments; with scope "school" and a schoolId, the enrollments of that school the caller may
see under the current school relationships (an administrator all, a teacher those of the assigned groups).

| Parameter | In | Required | Type |
|---|---|---|---|
| `scope` | query | no | string |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
[
  {
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
    "licenseCategory": "B",
    "status": "Active",
    "version": 1,
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z"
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
  "correlationId": "89718140-5e34-5dbf-a846-a4dc40fc78d6"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## NotificationRecipients

Recipients of a school event, read by the Notifications service.

### resolveNotificationRecipients

`POST /internal/v1/notifications/recipients`

Resolve current permitted recipients for a trusted lesson or assessment source.

Required scope: school.participants.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "kind": "example"
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "schoolName": "Example",
  "schoolRevision": 1,
  "userIds": [
    "edc978de-7662-5375-8a62-3b7df78c7a53"
  ],
  "validUntil": "2026-12-01T10:45:00Z",
  "teacherUserIds": [
    "5769e129-a4c8-5835-81f4-87f8a3e4a7a6"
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
  "correlationId": "e5b88a95-c8b5-5366-b0a2-5945c3c5ba25"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## SchedulingIntegration

Authorization snapshots and coordination decisions read by Scheduling.

### readSchedulingSnapshot

`POST /internal/v1/scheduling/snapshots`

Current School authorization, exact interval and roster for Scheduling.

Required scope: school.scheduling.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "request": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
    "category": "B",
    "startsAt": "2026-12-01T10:00:00Z",
    "endsAt": "2026-12-01T10:45:00Z"
  },
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "allocating": true
}
```

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "schoolRevision": 1,
  "actingUserId": "bb07c785-1e9a-5e67-813d-5bfe68d18e36",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "allowed": true,
  "administrator": true,
  "ruleOwner": true,
  "canCorrect": true,
  "teacherAssessor": true,
  "teacherMember": true,
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "membershipRevision": 1,
  "category": "B",
  "participants": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b"
    }
  ],
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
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
  "correlationId": "620abfd2-b061-54cb-aa21-696304025027"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### readSchedulingAccess

`GET /internal/v1/scheduling/access`

Current school membership and explicit special permission evidence.

Required scope: school.scheduling.read. Both signed scope and local workload-client allowlist are mandatory.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | query | no | string (uuid) |
| `actorUserId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "schoolRevision": 1,
  "actingUserId": "bb07c785-1e9a-5e67-813d-5bfe68d18e36",
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "allowed": true,
  "administrator": true,
  "ruleOwner": true,
  "canCorrect": true,
  "teacherAssessor": true,
  "teacherMember": true,
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "membershipRevision": 1,
  "category": "B",
  "participants": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b"
    }
  ],
  "startsAt": "2026-12-01T10:00:00Z",
  "endsAt": "2026-12-01T10:45:00Z",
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
  "correlationId": "58daf864-8abe-5443-9eab-4e333dbbf937"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### authorizeRuleScope

`POST /internal/v1/scheduling/rule-scope`

Authorize the exact School rule resource scope.

Required scope: school.scheduling.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "scopeKind": "example",
  "scopeResourceId": "c69638a2-03d3-5628-89e7-cb7cb4e7dbc5"
}
```

Response 200

```json
{
  "allowed": true,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "scopeKind": "example",
  "scopeResourceId": "c69638a2-03d3-5628-89e7-cb7cb4e7dbc5"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "216e912f-f566-59e1-844e-5f3a780b5dd9"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### authorizePlanningReferences

`POST /internal/v1/scheduling/planning-references`

Confirm that every resource named by a scheduling draft belongs to the administrator's school.

Required scope: school.scheduling.read. Both signed scope and local workload-client allowlist are mandatory.

Request

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "enrollmentIds": [
    "2cc78201-af41-5d29-baaf-1963161de06a"
  ],
  "groupIds": [
    "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9"
  ],
  "teacherIds": [
    "1fd1965c-8346-5e8a-9267-4d5aa2176800"
  ]
}
```

Response 200

```json
{
  "allowed": true,
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "actorUserId": "d32b8f93-0037-5958-add7-d8b6cd80b572",
  "ineligibleTeacherIds": [
    "f9e26557-9245-5a21-ab3b-d7fd38885d47"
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
  "correlationId": "d812c6c9-01b1-5549-8543-3db9904d89b9"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getCoordinationDecision

`GET /internal/v1/scheduling/coordination/{operationId}`

Return the durable local decision for Scheduling finalize/abort reconciliation.

Required scope: school.coordination.read. Both signed scope and local workload-client allowlist are mandatory.

| Parameter | In | Required | Type |
|---|---|---|---|
| `operationId` | path | yes | string (uuid) |
| `schoolId` | query | no | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "beforeRevision": 1,
  "afterRevision": 1,
  "payloadHash": "abababababababababababababababababababababababababababababababab",
  "localApplied": true,
  "state": "example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "60864f26-7686-5c74-abff-ae5c94b7cbb0"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## SchoolPermissions

Special permissions (assessor, rule owner) granted to a membership and their revocation.

### grantMembershipPermission

`POST /api/v1/schools/{schoolId}/memberships/{membershipId}/permissions`

Platform operator grants SchoolRuleOwner to an Administrator or Assessor to a Teacher.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `membershipId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "permission": "example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "fadc4e40-eefc-5af3-94fd-86bcf72e8fbf"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### revokePermissionGrant

`POST /api/v1/schools/{schoolId}/permission-grants/{grantId}/revocation`

Revoke an exact permission grant with an accountable reason.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `grantId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "0c52e030-f042-5736-a759-e4324c2c9d1d"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getActivationOperation

`GET /api/v1/schools/{schoolId}/activation-operations/{operationId}`

Read only the caller's coordination outcome or a configured operator's scope.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `operationId` | path | yes | string (uuid) |

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9a605709-27e8-59a2-8e30-3cfc13b69ed8"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### abortActivationOperation

`POST /api/v1/schools/{schoolId}/activation-operations/{operationId}/abort`

Platform operator aborts only an intent with no local School commit; unknown Scheduling outcomes retain protection.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `operationId` | path | yes | string (uuid) |

Request

```json
{
  "reason": "Agreed with the learner."
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "d8e1e5b7-cbf2-577e-82be-6432c00b87d2"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### removeEnrollmentFromGroup

`POST /api/v1/schools/{schoolId}/enrollments/{enrollmentId}/group-removal`

Remove one group association through the same durable reservation protocol.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "f29a4583-d556-5568-9d2a-834a47854519"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`


## Schools

Schools, branches, training groups, enrollments, memberships and planning inputs of one school.

### listSchoolTeachers

`GET /api/v1/schools/{schoolId}/teachers`

List current teacher role identifiers for administrator resource selection.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
    "userId": "edc978de-7662-5375-8a62-3b7df78c7a53"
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
  "correlationId": "56f3732e-0486-5dab-9dd8-19e574a75b99"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### listVisibleEnrollments

`GET /api/v1/schools/{schoolId}/enrollments`

List only enrollments visible under the caller's current school relationships.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
    "licenseCategory": "B",
    "status": "Active",
    "version": 1,
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z"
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
  "correlationId": "063570f6-67d9-59f3-9443-fd72beaad61a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### createEnrollment

`POST /api/v1/schools/{schoolId}/enrollments`

Create enrollment. Uses durable Scheduling eligibility coordination.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "licenseCategory": "B"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "063570f6-67d9-59f3-9443-fd72beaad61a"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getSchool

`GET /api/v1/schools/{schoolId}`

Read school metadata under current membership or configured operator authority.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "name": "Example",
  "status": "Active",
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
  "correlationId": "6a3e9f3c-8ad0-5aa7-830b-948df91e2328"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### renameSchool

`PATCH /api/v1/schools/{schoolId}/name`

Rename a school without changing eligibility.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "name": "Example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "name": "Example",
    "status": "Active",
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
  "correlationId": "3b12c6e1-c7f1-5d21-8bde-a431dfabd7ad"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### listBranches

`GET /api/v1/schools/{schoolId}/branches`

List branches in the authorized school.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "name": "Example",
    "addressLine": "Gedimino pr. 1",
    "city": "Vilnius",
    "postalCode": "EXAMPLE_CODE",
    "countryCode": "LT",
    "status": "Active",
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
  "correlationId": "eb44fa9d-dec5-50a7-bf3e-4d060521ca6c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### createBranch

`POST /api/v1/schools/{schoolId}/branches`

Create a branch; this grants no membership or scheduling rights.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "name": "Example",
  "addressLine": "Gedimino pr. 1",
  "city": "Vilnius",
  "postalCode": "EXAMPLE_CODE",
  "countryCode": "LT"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "name": "Example",
    "addressLine": "Gedimino pr. 1",
    "city": "Vilnius",
    "postalCode": "EXAMPLE_CODE",
    "countryCode": "LT",
    "status": "Active",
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
  "correlationId": "eb44fa9d-dec5-50a7-bf3e-4d060521ca6c"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getBranch

`GET /api/v1/schools/{schoolId}/branches/{branchId}`

Read one same-school branch.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `branchId` | path | yes | string (uuid) |

Response 200

```json
{
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "name": "Example",
  "addressLine": "Gedimino pr. 1",
  "city": "Vilnius",
  "postalCode": "EXAMPLE_CODE",
  "countryCode": "LT",
  "status": "Active",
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
  "correlationId": "a76ef1a5-b76b-5aab-bb49-f8b34ee58973"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### updateBranch

`PUT /api/v1/schools/{schoolId}/branches/{branchId}`

Update branch display/address metadata with optimistic concurrency.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `branchId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "name": "Example",
  "addressLine": "Gedimino pr. 1",
  "city": "Vilnius",
  "postalCode": "EXAMPLE_CODE",
  "countryCode": "LT"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "name": "Example",
    "addressLine": "Gedimino pr. 1",
    "city": "Vilnius",
    "postalCode": "EXAMPLE_CODE",
    "countryCode": "LT",
    "status": "Active",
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
  "correlationId": "a76ef1a5-b76b-5aab-bb49-f8b34ee58973"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### listGroups

`GET /api/v1/schools/{schoolId}/groups`

List only groups visible through the caller's school relationships.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "name": "Example",
    "categoryCode": "B",
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z",
    "revision": 1,
    "membershipVersion": 1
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
  "correlationId": "78b86584-51b0-5da0-9107-b9289806a56c"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### createGroup

`POST /api/v1/schools/{schoolId}/groups`

Create an empty group and its initial immutable empty roster.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "name": "Example",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "categoryCode": "B"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "name": "Example",
    "categoryCode": "B",
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z",
    "revision": 1,
    "membershipVersion": 1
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
  "correlationId": "78b86584-51b0-5da0-9107-b9289806a56c"
}
```

Statuses: `200`, `201`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getGroup

`GET /api/v1/schools/{schoolId}/groups/{groupId}`

Read one authorized group.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `groupId` | path | yes | string (uuid) |

Response 200

```json
{
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
  "name": "Example",
  "categoryCode": "B",
  "startedAt": "2026-12-01T10:00:00Z",
  "endedAt": "2026-12-01T10:45:00Z",
  "revision": 1,
  "membershipVersion": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "2d0bdfe4-c6f2-5af7-aeae-ff9545f6259b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### renameGroup

`PATCH /api/v1/schools/{schoolId}/groups/{groupId}/name`

Rename a group; branch, category and periods remain outside this command.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `groupId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "name": "Example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "resource": {
    "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
    "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
    "branchId": "0a692b5f-9910-5cba-961c-b30241b023e8",
    "name": "Example",
    "categoryCode": "B",
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z",
    "revision": 1,
    "membershipVersion": 1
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
  "correlationId": "608645f1-b1b9-5249-86fd-8d89b8b0b983"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getMemberships

`GET /api/v1/schools/{schoolId}/memberships`

Read school-local roles; global profiles do not imply these roles.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "membershipId": "e59df5b2-1c21-56a1-8c6a-809b1f42480b",
    "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
    "role": "Student",
    "startedAt": "2026-12-01T10:00:00Z",
    "endedAt": "2026-12-01T10:45:00Z",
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
  "correlationId": "a4aa4ca3-e107-5581-a9ab-45360d9dc943"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### listSchoolPeople

`GET /api/v1/schools/{schoolId}/people`

Read the names and role identifiers of the people of the school; current school administrator only. No contacts.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
[
  {
    "userId": "edc978de-7662-5375-8a62-3b7df78c7a53",
    "firstName": "Jonas",
    "lastName": "Jonaitis",
    "roles": [
      "example"
    ],
    "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
    "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800"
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
  "correlationId": "b5312108-4885-524d-ad52-dbe7f8f7339b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getEnrollment

`GET /api/v1/schools/{schoolId}/enrollments/{enrollmentId}`

Read a specific enrollment under self, school administrator or assigned-teacher authority.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |

Response 200

```json
{
  "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "studentId": "0b18ee3c-1103-5a02-8b44-8e50072e4f2b",
  "licenseCategory": "B",
  "status": "Active",
  "version": 1,
  "startedAt": "2026-12-01T10:00:00Z",
  "endedAt": "2026-12-01T10:45:00Z",
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "studentName": "Example"
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "9dd11007-0c51-5c57-a2fa-4775d439cfd7"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### getPlanningInputs

`GET /api/v1/schools/{schoolId}/planning-inputs`

Check actual missing school planning dependencies; absent providers never produce complete=true.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |

Response 200

```json
{
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "complete": true,
  "missingItems": [
    "example"
  ],
  "enrollments": [
    {
      "enrollmentId": "2cc78201-af41-5d29-baaf-1963161de06a",
      "missingItems": [
        "example"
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
  "correlationId": "5a06a66a-a42d-5449-8cea-39a3495cbe11"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### assignEnrollmentGroup

`PUT /api/v1/schools/{schoolId}/enrollments/{enrollmentId}/group-assignment`

Assign group/programme. Requires Scheduling coordination and verified Learning programme applicability; missing integration is absent.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "groupId": "4b2a9b4f-9bf0-524e-8bd4-ca015fb0a2b9",
  "programVersionId": "801a0ab9-f04f-5bef-bed6-91c7a2763285",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "313dbd9f-285a-5931-87ec-ee6037cabce6"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### endEnrollment

`POST /api/v1/schools/{schoolId}/enrollments/{enrollmentId}/termination`

End enrollment. No lifecycle activation without Scheduling and completion evidence where required.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `enrollmentId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "status": "example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "1bcb2e02-53f8-5bb1-a0aa-0e23f69444bb"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### endMembership

`POST /api/v1/schools/{schoolId}/memberships/{membershipId}/termination`

End membership through durable Scheduling coordination and Learning authority invalidation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `membershipId` | path | yes | string (uuid) |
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
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "e96dc7ea-ddb0-5c7e-b91a-cf51380c132b"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### assignTeacher

`POST /api/v1/schools/{schoolId}/groups/{groupId}/teacher-assignments`

Assign a teacher to a group. Activation is unavailable without Scheduling coordination.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `groupId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "teacherId": "1fd1965c-8346-5e8a-9267-4d5aa2176800",
  "expectedRevision": 1
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "ea11264d-1580-55d8-86df-2e0c0d4859a7"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### changeSchoolStatus

`POST /api/v1/schools/{schoolId}/status`

Change school status through durable Scheduling coordination and Learning authority invalidation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "status": "example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "aecfc60a-233e-5d78-ba43-eeabfcf5b751"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`

### changeBranchStatus

`POST /api/v1/schools/{schoolId}/branches/{branchId}/status`

Change branch status through durable Scheduling coordination and Learning authority invalidation.

| Parameter | In | Required | Type |
|---|---|---|---|
| `schoolId` | path | yes | string (uuid) |
| `branchId` | path | yes | string (uuid) |
| `Idempotency-Key` | header | yes | string (uuid) |

Request

```json
{
  "expectedRevision": 1,
  "status": "example"
}
```

Response 200

```json
{
  "operationId": "18118013-b684-5539-8c48-36a3f33aba57",
  "schoolId": "1f441068-6e79-5914-ab05-3401f0fe865e",
  "state": "example",
  "resultId": "e949d2e3-c71f-5b9a-8243-f04427ca3dd2",
  "schoolRevision": 1
}
```

Response 409

```json
{
  "type": "about:blank",
  "title": "The operation conflicts with the current state.",
  "status": 409,
  "code": "REVISION_CONFLICT",
  "correlationId": "93b32001-e2d7-5c03-b134-61d7b42ac881"
}
```

Statuses: `200`, `400`, `401`, `403`, `404`, `409`, `410`, `415`, `422`, `500`, `503`
