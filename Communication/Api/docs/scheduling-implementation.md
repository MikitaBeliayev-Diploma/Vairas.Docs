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
- **Lost race (AC-083, AC-089).** A booking that loses a concurrent race for a slot answers `409 RESOURCE_UNAVAILABLE`, the same as a slot that was already taken.
- **Clock.** A release or a resolution is never recorded earlier than the claim or review it closes.
