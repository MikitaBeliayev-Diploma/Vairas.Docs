# Vairas assistant — API

Two interfaces belong to the assistant: the **Chat API** used by the web application, and the **MCP tool interface**
used by the model through the Chat Backend. Full contracts:

- OpenAPI: [`Communication/Api/chat.openapi.yaml`](../Communication/Api/chat.openapi.yaml) — every operation with request and response examples;
- generated reference: [`Communication/reference/chat.md`](../Communication/reference/chat.md);
- MCP server contract: `Backend/Vairas.McpServer/api/`.

All public routes go through the Gateway (`/api/v1/...`), require the user's JWT and the `schoolId` query parameter;
writes require an `Idempotency-Key` header. Errors are RFC 9457 problem details with a stable `code` (the kind of
refusal), the reason in `title` and a `correlationId`.

## 1. Chat API

| Method | Path | Purpose |
|---|---|---|
| POST | `/api/v1/chat/sessions` | Start a conversation in the selected school |
| GET | `/api/v1/chat/sessions` | List own conversations |
| GET | `/api/v1/chat/sessions/{sessionId}` | Read one conversation |
| GET | `/api/v1/chat/sessions/{sessionId}/messages` | Read message history |
| POST | `/api/v1/chat/sessions/{sessionId}/messages` | Send a message; the assistant answers and may prepare one preview |
| GET | `/api/v1/chat/sessions/{sessionId}/runs/{runId}` | State of one assistant run |
| POST | `/api/v1/chat/sessions/{sessionId}/archive` | Archive a conversation |
| GET | `/api/v1/chat/action-previews/{previewId}` | Read a prepared change exactly as it will be confirmed |
| POST | `/api/v1/chat/action-previews/{previewId}/confirmations` | Record approval of exactly one preview (no execution) |
| POST | `/api/v1/chat/action-previews/{previewId}/executions` | Approve and execute exactly one prepared lesson change |
| GET | `/api/v1/chat/action-previews/{previewId}/execution` | Outcome of an executed change |
| GET | `/api/v1/schools/{schoolId}/assistant-audit` | School audit of assistant-prepared changes (administrators) |
| POST | `/internal/v1/chat/lesson-authorizations/validate` | Internal: owner service asks whether an exact action was confirmed |
| POST | `/internal/v1/chat/confirmations/validate` | Internal: whether one exact preview was confirmed by one identity |

### Example: send a message

```http
POST /api/v1/chat/sessions/{sessionId}/messages?schoolId={schoolId}
Authorization: Bearer <user JWT>
Idempotency-Key: 1b0f4c1e-6a43-4b5e-9a57-0c1a3f2a9d11
Content-Type: application/json

{ "text": "Move tomorrow's 10:00 lesson of learner B-17 to 15:00, the learner asked." }
```

```json
{
  "messageId": "4ad37420-ebb8-5439-8591-38a64fb1b9ce",
  "text": "I prepared a move of the lesson to 15:00–15:45 tomorrow. Nothing has changed yet: please confirm the card within 5 minutes.",
  "previewId": "5d900eef-c5f4-5332-b0da-68bcd4c13554",
  "runId": "0a5acd03-d1b4-558c-b1d8-8d1dfdd2937e"
}
```

### Example: execute the confirmed preview

```http
POST /api/v1/chat/action-previews/{previewId}/executions?schoolId={schoolId}
Idempotency-Key: 6c1d...
{ "operationId": "...", "argumentsFingerprint": "<digest of the exact preview>", "approved": true }
```

```json
{ "operationId": "...", "status": "Committed", "lessonId": "...", "version": 2, "code": "COMMITTED", "httpStatus": 200 }
```

### Typical errors

The `code` of a problem response names the kind of refusal, the same for every reason of that kind. The reason is
the sentence in `title` and has a code of its own (`FailureReasons.cs`), sent as `reason` beside `code`. A client
that acts on one refusal and not on another of the same kind compares `reason`, never the sentence. The same code is
stored with the run (`assistant_run.error_code`) or the tool call (`tool_invocation.error_code`) and shown in the
school audit. A status no service refused (429, an unknown path) has no `reason`.

| Status | `code` | `title` | `reason` (sent and stored) | Meaning |
|---|---|---|---|---|
| 409 | `RESOURCE_CONFLICT` | The previous message is still being answered. | `RUN_IN_PROGRESS` | wait for the answer before the next message |
| 409 | `RESOURCE_CONFLICT` | The schedule changed since the action was prepared; ask for a new preview. | `PREVIEW_STALE` | request a new preview |
| 409 | `RESOURCE_CONFLICT` | The prepared action expired or was cancelled and can no longer be carried out. | `PREVIEW_NOT_EXECUTABLE` | the preview expired (5 min) or was replaced |
| 409 | `RESOURCE_CONFLICT` | The approval does not match the action that was shown. | `CONFIRMATION_MISMATCH` | the approval does not match the exact preview |
| 404 | `NOT_FOUND` | The resource does not exist or is not available to you. | `RESOURCE_NOT_AVAILABLE` | no access or does not exist — deliberately indistinguishable |
| 429 | `RATE_LIMITED` | — | — | more than 20 messages per minute (`Retry-After: 60`) |
| 503 | `DEPENDENCY_UNAVAILABLE` | A service the assistant depends on is unavailable. | `DEPENDENCY_UNAVAILABLE` | an owner service or the MCP server is unavailable; nothing changed |
| 503 | `DEPENDENCY_UNAVAILABLE` | The assistant is switched off. | `MODEL_DISABLED` | the model is disabled by configuration or by the operator |
| 503 | `DEPENDENCY_UNAVAILABLE` | Carrying out assistant actions is switched off. | `LESSON_ACTIONS_DISABLED` | execution of confirmed actions is switched off |
| — (run status `Failed`) | — | — | `MODEL_FAILURE`, `RUN_TIMEOUT` | the model call failed (also after two retries of a throttled call) or the run exceeded 60 s; nothing changed |

A request blocked by the Azure OpenAI content filter (for example a jailbreak attempt) is **not** an error: the run
completes with a fixed polite refusal in the language of the message (English, Lithuanian or Russian — `ContentRefusal.cs`).

## 2. Tools available to the model (MCP)

Defined once in `ToolCatalog.cs` (identical in Chat Backend and MCP Server). All schemas are closed
(`additionalProperties: false`); every `...Id` must be a UUID, `schoolId` must equal the session's school, time windows
are at most 31 days.

| Tool | Effect | Required arguments | Optional |
|---|---|---|---|
| `get_my_enrollments` | read | — | `scope` (`mine` \| `school`) |
| `get_my_lessons` | read | `from`, `to` | `scope` (`school` for administrators) |
| `get_student_training_progress` | read | `enrollmentId` | — |
| `get_school_resources` | read | — | — |
| `find_available_lessons` | read, holds nothing | `branchId`, `teacherId`, `category`, `from`, `to`, `durationMinutes` | `enrollmentId`, `studentId`, `vehicleId`, `schoolId` |
| `preview_lesson_booking` | preview, changes nothing | `branchId`, `teacherId`, `category`, `startsAt`, `endsAt` | practical: `enrollmentId` + `studentId` + `vehicleId`; theory: `groupId` |
| `preview_lesson_rescheduling` | preview, changes nothing | `lessonId`, `expectedVersion`, `startsAt`, `endsAt`, `reason` | practical: `enrollmentId`; theory: `groupId` |

`get_school_resources` lets the model turn names into identifiers ("Jonas", "VRS001", "the evening group"), so the
person is never asked for a UUID. The MCP server reads four owner lists with owner-scoped delegated tokens and returns
a compact projection (at most 40 entries per list):

| Part | Owner route | Fields |
|---|---|---|
| `branches` | School Management `GET /api/v1/schools/{id}/branches` | `branchId`, `name`, `city`, `status` |
| `groups` | School Management `GET /api/v1/schools/{id}/groups` | `groupId`, `branchId`, `name`, `categoryCode` |
| `people` | School Management `GET /api/v1/schools/{id}/people` | `userId`, `firstName`, `lastName`, `roles`, `studentId`, `teacherId` |
| `vehicles` | Vehicle Management `GET /api/v1/schools/{id}/vehicles` | `vehicleId`, `branchId`, `registrationNumber`, `manufacturer`, `model`, `transmission`, `status`, `categories`, `teacherIds` |

Each owner applies its own rules to the real user (people and vehicles are visible to administrators). A part the owner
refuses is returned as `null` and named in `unavailable`; the rest of the answer is still returned. No contact data is
read. The delegation policy admits these four list routes only, only with `GET`, only for the school bound in the token
(`ReadPreviewDelegation.cs`, tests `PolicyTests.School_resources_are_read_only_from_the_bound_school_and_only_as_lists`).

Invalid arguments are returned to the model as `INVALID_TOOL_ARGUMENTS` / `MISSING_TOOL_ARGUMENT` /
`QUERY_WINDOW_EXCEEDED`, so it can ask the user for the missing detail. The write operations
(`create_lesson_booking`, `reschedule_lesson_booking`) exist only on the server side of a confirmed execution and are
never offered to the model.

## 3. Configuration that shapes the API

| Setting | Default | Effect |
|---|---|---|
| `Chat:MaxToolCalls` | 4 | tool calls per message |
| `Chat:PreviewSeconds` | 300 | lifetime of a preview |
| `Chat:ConfirmedLessonActionsEnabled` | false (true in the local stack) | enables `/executions` |
| `Prompt:Version` | `chat-prompt/4` | stored with every run |
| `Chat:TimeZone` | `Europe/Vilnius` | IANA zone of the school's clock; the model reads and writes this clock time and the server converts to and from UTC instants |
| `Model:*` | disabled | model deployment, see [evaluation.md](evaluation.md) |
