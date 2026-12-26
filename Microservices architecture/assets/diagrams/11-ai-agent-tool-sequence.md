# AI Assistant Tool Sequence

One assistant request from message to outcome. Reading returns facts at once. A change is only prepared; it is executed after the person approves exactly the shown preview, and the owning service checks everything again at that moment.

## Diagram

```mermaid
sequenceDiagram
    actor User
    participant Web as Angular SPA
    participant Chat as Chat Backend
    participant LLM as Azure OpenAI deployment
    participant MCP as MCP Server
    participant Owner as Scheduling (owning service)

    User->>Web: Message
    Web->>Chat: POST chat/sessions/{id}/messages (via Gateway)
    Chat->>Chat: Store message, start run (prompt version recorded)
    Chat->>LLM: System prompt + recent user messages + 7 tools
    LLM-->>Chat: Tool call

    alt Read tool (lessons, enrollments, progress, free slots)
        Chat->>MCP: tools/call with delegated token
        MCP->>Owner: REST through Gateway, owner authorizes the real user
        Owner-->>MCP: Facts
        MCP-->>Chat: Schema-validated result
        Chat->>LLM: Tool result
        LLM-->>Chat: Answer text
        Chat-->>Web: Answer
    else Preview tool (booking or move, practical or theory)
        Chat->>MCP: tools/call preview
        MCP->>Owner: Preview request
        Owner-->>MCP: Advisory preview + source revisions, nothing reserved
        MCP-->>Chat: Preview
        Chat->>Chat: Store invocation AwaitingConfirmation, digest, expiry (5 min)
        Chat-->>Web: Answer + confirmation card
        User->>Web: Tick the box and confirm
        Web->>Chat: POST action-previews/{id}/executions (operationId, fingerprint, approved)
        Chat->>MCP: Repeat the preview with the stored arguments
        MCP-->>Chat: Fresh preview
        Chat->>Chat: Same result? otherwise 409 PREVIEW_STALE. Record confirmation: owner, same digest, before expiry
        Chat->>MCP: Confirmed action (execution-scoped token)
        MCP->>Owner: Confirmed booking or rescheduling
        Owner->>Chat: Was this exact action confirmed by this user?
        Chat-->>Owner: Yes, with confirmation time
        Owner->>Owner: Re-check the preview basis, rules and resources, reserve atomically
        Owner-->>Chat: Committed / Rejected (PREVIEW_STALE, RESOURCE_UNAVAILABLE ...)
        Chat-->>Web: Outcome shown on the card
    end

    opt Preview cannot be executed
        Web->>Chat: Execution after expiry, or with another fingerprint
        Chat-->>Web: 409 RESOURCE_CONFLICT, the reason in the title (expired, or another fingerprint), no call to the owner
    end

    Note over Chat: Every prepared change is in the school audit — requester, channel, digest, confirmer, outcome
```

Execution of confirmed actions is switched by `ConfirmedLessonActionsEnabled` in Authentication, Chat, MCP and Scheduling (default on; Authentication also needs `Delegation:Enabled`, default off). Chat's switch answers 503 `LESSON_ACTIONS_DISABLED`; a switch turned off further down makes the execution fail there, and Chat records the outcome as `Unknown` for recovery. After an ambiguous outcome Chat asks Scheduling for the result of the operation through the server-side tool `resolve_lesson_action`.

Code: `MessageService.cs` and `AssistantRunProcessor.cs` (run and tool loop), `ActionPreviewService.cs` (preview and approval), `LessonExecutionService.cs` (execution and recovery), `ChatOwners.cs` (owner calls). The same flow is checked end to end by the local scenarios (US-018, US-019, US-020).

[Back to architecture overview](../../README.md)
