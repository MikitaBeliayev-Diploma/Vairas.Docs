# Tutorial: booking a lesson

Two ways to book the same practical lesson: directly through the Scheduling API, and through the assistant, which prepares the booking and carries it out only after the person confirms it. Both end in the same Scheduling command with the same rules. The calls go through the gateway of a running local stack; see [Getting started](getting-started.md) for starting it and signing in. Values in braces come from your own data (`local/.state/scenario-state.json` after the scenarios have run).

The administrator of the school performs these steps. `$ca` and `$auth` are set as in Getting started, step 3.

## Part A — directly

### 1. Find a free slot

```powershell
curl.exe -s --cacert $ca -H $auth "https://localhost:7000/api/v1/schools/{schoolId}/availability?branchId={branchId}&teacherId={teacherId}&category=B&enrollmentId={enrollmentId}&studentId={studentId}&vehicleId={vehicleId}&from=2031-03-03T08:00:00Z&to=2031-03-03T16:00:00Z&durationMinutes=45"
```

The answer lists slots in which the learner, the teacher and the vehicle are all free and no scheduling rule is broken. A slot is provisional: nothing is reserved yet. The window may span at most 31 days. If the learner is busy in another school at that time the slot is simply absent; no calendar of another school is shown.

### 2. Book it

```powershell
$key = [guid]::NewGuid()
curl.exe -s --cacert $ca -H $auth -H "Idempotency-Key: $key" -H "Content-Type: application/json" `
  -X POST https://localhost:7000/api/v1/practical-lessons -d '{
    "schoolId":"{schoolId}","branchId":"{branchId}","teacherId":"{teacherId}","category":"B",
    "startsAt":"2031-03-03T10:00:00Z","endsAt":"2031-03-03T10:45:00Z",
    "enrollmentId":"{enrollmentId}","studentId":"{studentId}","vehicleId":"{vehicleId}" }'
```

`201` — the lesson exists and the learner, the teacher and the vehicle are reserved in one transaction. Keep `$key`.

### 3. React to the other outcomes

A refusal carries the kind of refusal in `code` and the exact cause in `reason`; choose the reaction by `reason`.

| Answer | Meaning | What to do |
|---|---|---|
| `409 RESOURCE_CONFLICT`, reason `RESOURCE_UNAVAILABLE` | someone is no longer free at that time | return to step 1 and choose another slot |
| `409 RESOURCE_CONFLICT`, reason `BUSINESS_RULE_REJECTED` | a legal or school rule forbids the lesson | choose another time |
| `403` / `404` | no booking permission, or the resource is not in this school | do not retry |
| `503` | a dependency could not be verified | retry later with the **same** key |
| `202` or no answer | the outcome is not known yet | `GET /api/v1/scheduling-operations/{key}` until it says `Committed` or `Rejected`; never send a new key for the same intent |

Repeating step 2 with the same key and the same body returns the first outcome and books nothing twice. The same key with a different body is `409 RESOURCE_CONFLICT` with the reason `IDEMPOTENCY_KEY_REUSED`.

## Part B — through the assistant

The assistant can read and can prepare a change. It cannot write: the change is carried out only when the person who asked confirms exactly what was shown.

### 1. Open a conversation and ask

```powershell
$session = curl.exe -s --cacert $ca -H $auth -H "Idempotency-Key: $([guid]::NewGuid())" -H "Content-Type: application/json" `
  -X POST https://localhost:7000/api/v1/chat/sessions -d '{"schoolId":"{schoolId}","executionProfile":"ConfirmedLessonActionsV1"}' | ConvertFrom-Json

$reply = curl.exe -s --cacert $ca -H $auth -H "Idempotency-Key: $([guid]::NewGuid())" -H "Content-Type: application/json" `
  -X POST "https://localhost:7000/api/v1/chat/sessions/$($session.sessionId)/messages?schoolId={schoolId}" `
  -d '{"text":"Book a practical lesson for the learner on 3 March 2031 at 10:00"}' | ConvertFrom-Json
```

A conversation opened without `executionProfile` can prepare previews but never carry them out. The assistant calls its read tools (`get_my_enrollments`, `find_available_lessons`) and then `preview_lesson_booking`. When a preview was prepared, `$reply.previewId` is set.

If Scheduling refuses the booking already at this point — the slot is taken, a rule forbids it — no preview is created. The assistant explains the reason in its answer, and the refused attempt is recorded in the school's assistant audit with the refusal code.

### 2. Show the person exactly what will happen

```powershell
$preview = curl.exe -s --cacert $ca -H $auth "https://localhost:7000/api/v1/chat/action-previews/$($reply.previewId)?schoolId={schoolId}" | ConvertFrom-Json
```

The preview holds the exact arguments, a display version for the screen, a fingerprint of the arguments and an expiry time five minutes ahead. The web application shows it as a confirmation card.

### 3. Confirm and carry out

```powershell
curl.exe -s --cacert $ca -H $auth -H "Origin: https://localhost:4200" -H "Idempotency-Key: $([guid]::NewGuid())" -H "Content-Type: application/json" `
  -X POST "https://localhost:7000/api/v1/chat/action-previews/$($preview.previewId)/executions?schoolId={schoolId}" `
  -d "{`"operationId`":`"$($preview.operationId)`",`"argumentsFingerprint`":`"$($preview.argumentsFingerprint)`",`"approved`":true}"
```

Chat prepares the same booking once more and compares it with what was shown; records the confirmation; and sends the action through the MCP server to Scheduling. Scheduling asks Chat whether this exact action was confirmed by this user and then books under its own rules, as in part A.

| Answer | Meaning |
|---|---|
| `200`, status `Committed` | the lesson is booked |
| `200`, status `Rejected` | Scheduling refused at the last moment; the code says why |
| `409 RESOURCE_CONFLICT`, title "The schedule changed since the action was prepared; ask for a new preview." | something changed since the preview; ask the assistant again |
| `409 RESOURCE_CONFLICT`, title "The prepared action expired or was cancelled and can no longer be carried out." | the preview expired or was replaced |
| `409 RESOURCE_CONFLICT`, title "The approval does not match the action that was shown." | the fingerprint is not the one of the shown preview |
| `503 DEPENDENCY_UNAVAILABLE`, title "Carrying out assistant actions is switched off." | carrying out actions is switched off in this environment (`ConfirmedLessonActionsEnabled`) |

Chat answers with the code of the kind of refusal, names the reason in `title` and sends its code as `reason`
(`PREVIEW_STALE`, `PREVIEW_NOT_EXECUTABLE`, `CONFIRMATION_MISMATCH`, `LESSON_ACTIONS_DISABLED`); the school audit
shows the same codes.

After an unclear outcome read `GET /api/v1/chat/action-previews/{previewId}/execution`; Chat reconciles with Scheduling by itself.

### 4. See it in the audit

```powershell
curl.exe -s --cacert $ca -H $auth "https://localhost:7000/api/v1/schools/{schoolId}/assistant-audit"
```

Each prepared, confirmed, refused or failed action is listed with who asked, the channel, the fingerprint of the request, who confirmed and when, and the outcome. Message text and arguments are not part of the audit.

## What happens next

The booking and its event are written in one transaction. `LessonScheduled` reaches Notifications, which e-mails the participants; a failed e-mail does not undo the booking. Completing the lesson later does not by itself add training hours: hours count only when the instructor and the learner both confirm the same version of the lesson record.
