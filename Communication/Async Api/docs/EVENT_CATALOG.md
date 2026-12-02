# Vairas - Integration Event Catalog

This catalog defines integration event payloads, channels, producers and consumers.

**Source of truth:** each service owns and emits its own committed facts. The specifications in `Communication/Async Api/` are the provider/consumer-specific AsyncAPI 3.0.0 views. Producer and consumer payloads and JSON envelope examples must remain consistent when a contract changes.

[Implementation coverage](../../README.md#implementation-coverage) is tracked centrally, separately from the contract definitions below.

| Event | Publisher | Subscribers | Logical address | Service Bus topic | Meaning |
|---|---|---|---|---|---|
| `UserDeactivated` | User Management | School Management, Scheduling | `vairas.user.deactivated.v1` | `vairas.user.deactivated.v1` | User account business status deactivated globally |
| `StudentEnrollmentStarted` | School Management | Learning Tracking, Document Management | `vairas.school.enrollment-started.v1` | `vairas.school.events.v1` | Enrollment is created and active; Learning Tracking initializes the training record |
| `StudentEnrollmentCompleted` | School Management | Learning Tracking, Document Management | `vairas.school.enrollment-completed.v1` | `vairas.school.events.v1` | An enrollment has reached Completed, which differs from an early/exceptional end |
| `StudentEnrollmentEnded` | School Management | Learning Tracking, Document Management | `vairas.school.enrollment-ended.v1` | `vairas.school.events.v1` | An enrollment has ended as withdrawn/transferred/cancelled; affected future lessons require review, not silent deletion |
| `StudentAssignedToGroup` | School Management | none (published fact, no subscriber) | `vairas.school.student-assigned-to-group.v1` | `vairas.school.events.v1` | An enrollment joined a group |
| `StudentRemovedFromGroup` | School Management | none (published fact, no subscriber) | `vairas.school.student-removed-from-group.v1` | `vairas.school.events.v1` | An enrollment ceased to belong to a group; consumers must not infer past attendance from current membership |
| `TeacherAssignedToGroup` | School Management | none (published fact, no subscriber) | `vairas.school.teacher-assigned-to-group.v1` | `vairas.school.events.v1` | A teacher was assigned to a training group; not proof of real-time permission at booking confirmation |
| `SchoolMembershipEnded` | School Management | none (published fact, no subscriber) | `vairas.school.membership-ended.v1` | `vairas.school.events.v1` | User lost school membership |
| `SchoolLearningAuthorityChanged` | School Management | Learning Tracking | `vairas.school.learning-authority-changed.v1` | `vairas.school.events.v1` | A coordinated School change that affects who may act on learning data took effect (membership ended, permission granted or revoked, school or branch status, teacher or group assignment) |
| `LessonScheduled` | Scheduling | Notifications | `vairas.scheduling.lesson-scheduled.v1` | `vairas.scheduling.events.v1` | Scheduled lesson persisted |
| `LessonRescheduled` | Scheduling | Notifications | `vairas.scheduling.lesson-rescheduled.v1` | `vairas.scheduling.events.v1` | A lesson has a new time slot |
| `LessonCancelled` | Scheduling | Notifications | `vairas.scheduling.lesson-cancelled.v1` | `vairas.scheduling.events.v1` | Lesson cancelled |
| `LessonCompleted` | Scheduling | Learning Tracking, Notifications | `vairas.scheduling.lesson-completed.v1` | `vairas.scheduling.events.v1` | Scheduling lesson lifecycle completed |
| `LessonParticipantsChanged` | Scheduling | Learning Tracking, Notifications | `vairas.scheduling.lesson-participants-changed.v1` | `vairas.scheduling.events.v1` | New committed roster revision of a theory lesson; consumers reconcile the exact source revision |
| `VehicleActivated` | Vehicle Management | none (published fact, no subscriber) | `vairas.vehicle.activated.v1` | `vairas-vehicle` | Vehicle operational state is Active, but Scheduling must not release its booking gate merely because this event was received |
| `VehicleDeactivated` | Vehicle Management | none (published fact, no subscriber) | `vairas.vehicle.deactivated.v1` | `vairas-vehicle` | Vehicle became operationally Inactive |
| `AssessmentPassed` | Learning Tracking | Notifications | `vairas.learning.assessment-passed.v1` | `vairas.learning.events.v1` | Result recorded with Passed outcome |
| `AssessmentFailed` | Learning Tracking | Notifications | `vairas.learning.assessment-failed.v1` | `vairas.learning.events.v1` | Result recorded with Failed outcome |
| `AssessmentResultRevised` | Learning Tracking | Notifications | `vairas.learning.assessment-result-revised.v1` | `vairas.learning.events.v1` | A recorded assessment result was revised: corrected, sent to review or annulled |
| `TrainingEvidenceInvalidated` | Learning Tracking | Document Management | `vairas.learning.training-evidence-invalidated.v1` | `vairas.learning.events.v1` | The training evidence of an enrollment changed, so anything derived from the older state (prepared documents, readiness approvals) is stale |
| `PracticalRecordConfirmed` | Learning Tracking | Document Management | `vairas.learning.practical-record-confirmed.v1` | `vairas.learning.events.v1` | Current revision was confirmed by both instructor and student; confirmed credit computed by Learning in the same local transaction |
| `PracticalRecordRevised` | Learning Tracking | Document Management | `vairas.learning.practical-record-revised.v1` | `vairas.learning.events.v1` | Confirmed or pending record facts changed |

The table is the code: publishers are the outbox writers of each service, subscribers are the accepted-event lists of each consumer. Every publishing service uses one topic; the logical address names the event and is carried as the `eventType` application property that subscriptions filter on. `LessonNoShow` is accepted by the Notifications message policy but reserved: nothing publishes it.

School and Vehicle admission, status changes and booking gates use synchronous owner APIs. Vehicle state events remain published audit facts; Scheduling does not subscribe to them. School publishes enrollment lifecycle and learning authority events for Learning Tracking and Document Management.


## Notes

- **UserDeactivated envelope:** Wire format differs from the other publishers: User Management sends the headers and the payload together in the message body as {"headers": {...}, "payload": {...}}; only eventType, eventVersion and traceparent are application properties, and eventId is the message id.
- **Producer/consumer semantics:** `send` = service publishes, `receive` = service consumes. Topic ACLs, retention and routing policies govern production message delivery.
- **School scope:** almost all events include `schoolId` in payload. `UserDeactivated` is global and intentionally has no schoolId; distribute only to trusted, narrowly authorized consumers.
- **Identity:** `EnrollmentId` distinguishes enrollment histories for a student across schools. Do not use `StudentId` as a substitute for enrollment on training credit or journal queries.
- **Schema version:** `.v1` logical address plus header `eventVersion: 1`. The producer's `aggregateVersion` increases for the same `aggregateId`. An eventId identifies one immutable event and remains stable across redeliveries; it is not a business entity ID or a fresh ID for each delivery attempt.
- **Schema evolution:** breaking field changes or semantics require `.v2` event/topic, side-by-side delivery during migration; consumers must not read arbitrary fields from other tenants.
- **Credit safety:** `LessonCompleted` only records lesson lifecycle. Learning Tracking derives practical credit from a current Valid fact version, verified current source and instructor/student confirmations of that same version, with no dispute of it (a party that has confirmed can no longer dispute the version; a correction creates a new version). `PracticalRecordConfirmed` notifies downstream consumers; receiving or publishing it is not the credit authority. Theory requires a verified source, the complete immutable as-of roster and assigned-teacher confirmation of the current Valid version: Present receives full minutes, Absent zero. Corrections require new fact versions and fresh required confirmations.
- **Saga safety:** `VehicleDeactivated` and `VehicleActivated` are post-commit facts, never a substitute for the synchronous booking-block step of the vehicle deactivation Saga (ADR-007).
- **Document history:** `PracticalRecordRevised` invalidates operational readiness of old generated artifacts but must not overwrite historical files.

Logical event addresses are not physical broker topic names. See the [delivery and recovery rules](../../guides/errors-and-reliability.md) and [implementation coverage](../../README.md#implementation-coverage).
