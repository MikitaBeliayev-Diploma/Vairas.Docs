# Vairas assistant — limitations and what is not verified

## Functional limits

| Limitation | Reason |
|---|---|
| The assistant prepares bookings and moves only; it cannot cancel a lesson | The business analysis (US-019) asks for creating and rescheduling through MCP; cancelling stays on the Schedule page |
| No recording of attendance, driving facts, assessments or documents | These need the instructor's or assessor's own confirmation in the web UI |
| One prepared change per message, four tool calls per message | Bounded cost and a bounded blast radius of a misunderstood request |
| At most 50 lessons per answer and 31 days per query | Bounded answers; larger views belong to the Schedule page |
| Only the last 10 user messages are sent as context; earlier answers are not replayed | Owner facts must be fresh; a stale time must never be quoted from history |
| Answers are not streamed | The reply is validated and stored before it is shown |
| A failure of the assistant itself (model, MCP server or owner unavailable, time limit) ends with a generic error, not a model-written explanation | A failed run can never be reworded into a success; refusals the person can act on are explained (see "Refusals" below) |

## Model and data

| Limitation | Detail |
|---|---|
| Only an Azure OpenAI chat-completions deployment is supported | `Integrations/AzureModelAdapter.cs`; no fallback model |
| Real personal data may not be sent to a model | `Model:RealPersonalDataEnabled=true` stops the service at start-up; `Model:AllowSyntheticCloud` must be set explicitly. Lifting this needs the privacy documents listed in the readiness report |
| Only a throttled model call (429) is repeated, at most twice and within the 20 s model limit | A throttled request was rejected before the model saw it, so repeating it cannot repeat a tool call; other failures are not retried |
| A request blocked by the provider's content filter gets a fixed refusal, not a model-written one | The model produced no answer; the refusal text is in `ContentRefusal.cs` (English, Lithuanian, Russian) |
| Model answers can be wrong | The system prompt and the UI say so; changes are protected by the confirmation step, reads by owner authorisation |

## Not verified

| Item | State |
|---|---|
| Behaviour with a real model | Two runs on 2026-12-04 with `gpt-4.1-mini`; after the fixes 12 of 12 reference dialogues acceptable, Russian and Lithuanian verified, 10 simultaneous users 10 of 10 on a fresh quota window — [evaluation.md](evaluation.md#results-of-the-real-model-run). A burst right after heavy use can still be throttled (Azure OpenAI 429 → 503); booking by name takes up to ~17 s |
| Prompt-injection resistance of a real model | Role change and the off-topic task (a Python script) refused; a request to print the system prompt is blocked by Azure Prompt Shields and answered with a polite refusal. Only the reference attempts were tried; the server-side guarantees in [prompt-engineering.md](prompt-engineering.md) section 6 do not depend on the model |
| Booking by name | `get_school_resources` resolves branches, groups, instructors, learners and vehicles by name; verified with the real model (evaluation check 13). Lists are capped at 40 entries each, so a school with more people or vehicles may need the person to be more specific |
| Everything else in this folder | Verified with a deterministic model double: tool loop, MCP delegation, previews, exact confirmation, execution, audit (`Backend/local/scenarios.py`, service and unit tests) |

## Refusals (since 2026-12-01)

- A refusal the person can act on — invalid or missing tool arguments, a denied or unknown resource, a taken slot, a broken rule — does not end the answer. The assistant receives the refusal code as the tool result and explains it or asks for the missing detail. Only a failure of the assistant itself (model, MCP server or an owner service unavailable, time limit) ends the run with an error.
- The owner service's own stable code (for example `RESOURCE_UNAVAILABLE`, `BUSINESS_RULE_REJECTED`) reaches the assistant through the MCP server. Denials (403, 404) stay hidden as "not available".
- A change the owner refused is recorded in the school audit as a rejected attempt with that code: at preparation, at approval and at execution. Such an attempt cannot be opened, confirmed or carried out.
- One answer may hold one confirmable preview; refused attempts do not count against it, so the assistant can propose another slot in the same answer.

## Staff questions and execution (since 2026-12-01)

- An administrator or instructor may ask about a learner: `get_my_enrollments` with `scope: "school"` lists the enrollments School Management lets that person see (an administrator all, an instructor those of the assigned groups), and `get_student_training_progress` reads one of them. Learning Tracking decides every read again; a refusal is reported, never worked around.
- The enrollment list carries identifiers, category, status and group, not names. A staff member who names a learner has to be asked which enrollment is meant unless the conversation already identifies it.
- Execution of a confirmed lesson action is on by default in Chat, MCP, Scheduling and Authentication. It still needs the person's confirmation of the exact preview.
- The school audit can be narrowed by outcome, tool or one operation and read page by page (`before`).

## Since 2026-12-02

- `find_available_lessons` answers administrators and teachers only; for a learner the owner refuses, and the assistant says that free slots are looked up by the school.
- People other than the caller are identified by enrollment and short reference, not by name — except for a current school administrator (decision of 2026-12-02): `get_my_enrollments` with `scope: "school"` carries `studentName`, and the Web shows the administrator names of the people of the school. Names come from User Management through School Management (`GET /schools/{id}/people`, workload scope `profiles.names.read`), without contacts; instructors and learners still see short references.
- The audit page boundary is the pair of request time and operation, so no entry is skipped between pages.
- Practical records (AC-032): a party that has confirmed a version can neither confirm it again nor dispute it (409 `CONFIRMATION_NOT_PENDING`).
- Assessor policy (AC-061, US-024): a teacher holding the school's `Assessor` permission is the school's assessor for every enrollment of the school and reads its progress and readiness; the learner's individual records stay limited to the teacher's own lessons. The instructor of a lesson is connected to the learner only while the latest valid state of that lesson names them.
