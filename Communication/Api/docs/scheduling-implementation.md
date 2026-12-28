# Scheduling implementation contract amendments

The archived YAML under `api/source` preserves the reviewed proposed input. The generated `api/scheduling.openapi.json` is the implemented HTTP contract. These amendments are explicit additions to D-044, not retroactive changes to its adoption record.

- Theory uses the same resource input shape as practical with `branchId`, `category` and `groupId`; practical-only identifiers are null. `classroomId` is removed as agreed; classrooms are outside this version.
- Interval timestamps use UTC and PostgreSQL microsecond precision; finer input precision is rejected before writes to preserve exact same-revision source facts.
- Reads/action routes require `schoolId`. Theory read/reschedule/cancel and appointment read/cancel complete the proposed action surface. Lesson JSON adds tenant/resource identity and physical intervals.
- School rule publication accepts stable optional `ruleId`, `scopeResourceId`, `severity`, `effectiveTo`, source and reason. Creation uses expectedRevision=0; updates append an immutable version. Only the four adopted numeric School codes are accepted.
- Draft inputs include typed recurrence selections. Unparsed preference text is retained as informational draft content; only implemented typed rule versions influence evaluation.
- Reliability migration adds command fingerprint/result, draft/source basis, appointment readiness identity/revision and soft active flags on retained theory participants. Six new reliability tables are technical/workflow storage, not six new business bounded contexts.
- Vehicle gate commands add explicit `schoolId`. Block/release/outcome routes preserve immutable operation binding and stable rejected outcomes. Availability evidence must declare the compatible gate protocol; a provisional GET alone cannot authorize commitment.
- School publishes `internal/v1/scheduling/access`, `snapshots`, `rule-scope` and exact `coordination/{operationId}` decisions. Scheduling exposes prepare/finalize/abort/outcome and scoped lesson-impact routes. Their DTOs and generated OpenAPI define the exact wire shape.
- Learning's expected planning-input and assessment-evidence interfaces are POST `internal/v1/scheduling/planning-inputs` and `assessment-evidence`. They must echo school/programme or assessment/readiness identity and current validity. Planning returns immutable programme version and finite required demands/options. Absent/mismatched evidence returns 503; no amount, duration, eligibility or readiness is guessed.
- A roster revision emits `LessonParticipantsChanged` on `vairas.scheduling.lesson-participants-changed.v1`, with the common event headers and payload schoolId/lessonId/lessonKind/teacherId/groupId/groupMembershipRevision. This is a new contract addition. Completion corrections continue to emit `LessonCompleted` at the new aggregateVersion.
- AsyncAPI payload is the message body; common IntegrationHeaders are Service Bus application properties. MessageId=eventId, Subject=eventType. Planned startsAt/endsAt in completion events never supply actual teaching facts.
- The assistant channel has no separate routes: read and preview tools call `/api/v1` with a delegated token, and a confirmed booking or rescheduling is executed through `POST /api/v1/lessons/confirmed-bookings` and `confirmed-reschedulings`. The former `/internal/v1/delegated` routes were removed on 2026-11-30.

The shared Documentation update explicitly records these amendments and migration 003, preserving the frozen initial/G-01 SQL. Local exports and this record identify the implemented surface independently of deployment.

## Decisions recorded on 2026-11-30

- **Validation of a School rule (BA US-025, AC-069).** A School rule version stores its source (`sourceReference`), applicability (`scopeKind`, `scopeResourceId`, effective period) and the validation decision (`verificationStatus`, `decidedAt`, `decidedByUserId`, `decisionReason`). Only an administrator who holds the `SchoolRuleOwner` permission may publish a rule, and that permission is granted by the platform operator. Publication by the rule owner *is* the validation decision, so a published version is `Verified` at once; there is no separate review step and no `Pending` School rule. A rule that names a resource (learner, group, instructor, vehicle, branch) is accepted only after its owner confirms it belongs to the school: School Management, or Vehicle Management for a vehicle.
- **Mandatory (legal) rules** are not typed in by a school. The schema owner imports a versioned catalogue with `scheduling_import_legal_rules`; see `Backend/Vairas.Scheduling/database/legal-rules/README.md`.
- **Soft preferences (US-007, AC-017)** are School rules with severity `Preference`. A draft has no free-text preference field; a proposal reports the preferences it could not meet in `unmetPreferences`.
- **Assistant previews and confirmed actions** accept a practical lesson (learner, vehicle) or a theory lesson (group) on the same routes: `/api/v1/lessons/booking-previews`, `/api/v1/lessons/{lessonId}/rescheduling-previews`, `/api/v1/lessons/confirmed-bookings` and `/api/v1/lessons/confirmed-reschedulings`.
- **Correlation.** Every event written to the outbox carries the correlation ID of the request or message that caused it and its W3C trace context; subscribers receive both as message properties.

## Decisions recorded on 2026-12-01

- **Draft references (AC-010).** Saving or revising a draft confirms with School Management that every named enrollment, group and teacher belongs to the school (`POST /internal/v1/scheduling/planning-references`), with Vehicle Management that every vehicle does, and locally that every rule version is the school's or a mandatory one. A foreign or unknown identifier is denied without saying which it was. The programme version is verified by Learning Tracking at submission.
- **Invalid drafts (AC-009, AC-084).** A draft with a wrong time window or a reversed period is saved; `missingItems` names `InvalidTimeWindow` or `PlanningPeriod`, and such a draft cannot be submitted.
- **Request states (AC-088).** Generation and confirmation answer `REQUEST_NOT_SUBMITTED`, `REQUEST_STALE`, `PROPOSAL_ALREADY_GENERATED` or `REQUEST_CONFIRMED`.
- **Refusals of owning services.** A business refusal (400, 409, 422) from School Management, Learning Tracking or Vehicle Management keeps its code and status class instead of becoming `503 DEPENDENCY_UNAVAILABLE`; only an outage is reported as unavailable.
- **Lost race (AC-083, AC-089).** A booking that loses a concurrent race for a slot answers 409 with the reason `RESOURCE_UNAVAILABLE`, the same as a slot that was already taken.
- **Clock.** A release or a resolution is never recorded earlier than the claim or review it closes.

## Decisions recorded on 2026-12-01, second round

- **Lesson not disclosed (AC-045).** Reading a lesson the caller takes no part in answers `404 NOT_FOUND`, the same as a lesson that does not exist.
- **Lesson history (AC-021).** `GET /api/v1/lessons/{lessonId}/changes` returns what the lesson was before each move, cancellation, completion or correction, to whoever may read the lesson.
- **Additional theory lesson (AC-024).** A theory lesson may state a reason. It is linked to the enrollments of its participants, and at least one of them must still owe theory training; otherwise the answer is `422 REQUIREMENT_NOT_APPLICABLE`.
- **Draft problems named at save (AC-007, AC-009).** A draft that has every input is checked against Learning Tracking the way a submission would be. A refusal is kept with the draft in `missingItems` as `Planning:<CODE>` (`CATEGORY_MISMATCH`, `ENROLLMENT_PROGRAMME_MISMATCH`, `NO_ELIGIBLE_PARTICIPANTS`, `IDENTITY_UNRESOLVED`, `PROGRAMME_OR_TRAINING_NOT_FOUND`, `CHECK_UNAVAILABLE`). The draft is saved either way; a submission asks the owners again and does not rely on the stored answer.
- **Infeasible proposal (US-005).** Besides `HARD_CONSTRAINTS_UNSATISFIED`, generation names why in categories that disclose nothing about another school or person: `TOO_FEW_TIME_OPTIONS`, `TIME_OPTIONS_UNAVAILABLE`, `RULE_LIMIT_REACHED`, `LESSONS_CANNOT_BE_COMBINED`. The categories are returned by the generation call; a later read of the proposal returns the general code only.
- **Identity hold (AC-087).** School Management refuses booking, availability and planning for an enrollment whose learner identity is on hold or whose learner profile is bound to no active account: `409 IDENTITY_UNRESOLVED`. Scheduling and Learning Tracking pass the code through.
- **Confirmed assistant actions (AC-049)** are enabled by default (`Scheduling:ConfirmedLessonActionsEnabled`, and the same switch in Chat, MCP and Authentication); set it to `false` to switch the capability off.

## Decisions recorded on 2026-12-02

- **Availability is a staff function (AC-090).** `GET /api/v1/schools/{schoolId}/availability` first verifies that the caller is an administrator or a teacher of the school; a learner is denied before any learner, instructor or vehicle is evaluated.
- **Identity hold and existing lessons (AC-087).** Scheduling tells School Management whether it is making a new allocation. A hold refuses bookings, reschedulings, previews, planning and availability; reading or completing an existing lesson is not affected. Only an administrator is told `IDENTITY_UNRESOLVED`; anyone else is denied without a reason.
- **Infeasibility reasons are kept.** A later read of an infeasible proposal returns the reasons established when it was generated.
- **Draft problems are advice.** Items `Planning:<CODE>` in `missingItems` do not block submission and are not shown for a submitted request; the owners are asked again on submission.

## Decisions recorded on 2026-12-03

- **Reservation authority outage (AC-096).** Any failure to read the cross-school reservation authority (connection, credentials, permissions) is a non-disclosing 503 `RESERVATION_AUTHORITY_UNAVAILABLE`; the caller's transaction is rolled back and nothing is allocated. A command whose transaction cannot be opened at all, because the database does not answer or another writer holds the lock longer than three seconds, is refused with 503 as well.
- **Vehicles in a draft (AC-009).** When a draft is saved, every vehicle/instructor/branch/category combination the plan would use is checked with Vehicle Management; an ineligible one is kept with the draft as `Planning:VEHICLE_NOT_ELIGIBLE`. As with other draft problems this is advice: the submission asks again.
- **Unverified programme version (AC-054).** Learning Tracking answers 422 `PROGRAMME_VERSION_UNVERIFIED` when the draft's programme version is not legally verified, not in effect or lacks its journal checklist; the draft keeps it as `Planning:PROGRAMME_VERSION_UNVERIFIED`. 503 remains for sources that could not be read.
- **Group and programme association (AC-006).** School Management checks that the caller administers the school before it asks any owner about the referenced student, teacher, group or programme; anyone else receives the same 404.
- **Partial drafts from the Web (AC-084).** "Save incomplete draft" sends what was entered, including a reversed window or period and learners on different programme versions; the server stores the draft with its named problems. "Save draft" (for submission) still stops these in the form.
- **Own but ineligible draft inputs (AC-009, AC-084).** School Management reports a teacher who belonged to the school but cannot be planned now (membership ended or user inactive) as `IneligibleTeacherIds`; the draft keeps `Planning:TEACHER_NOT_CURRENT`. A teacher who never belonged to the school is still a plain denial. An owner refusing an already confirmed same-school enrollment is kept as `Planning:ENROLLMENT_NOT_ELIGIBLE`. A planning period beyond `MaximumPlanningDays` is kept as `Planning:PLANNING_HORIZON_EXCEEDED`, and submission refuses it with the same code.
- **Foreign group in an association (AC-006).** School Management looks up the group locally before Learning Tracking is asked; a group of another school, or a programme Learning Tracking does not know, is a plain 404.
