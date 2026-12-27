# AI Assistant and MCP Architecture

The Chat Backend runs the assistant: it sends the recent user messages of the conversation (up to 10, at most 16 KiB) and seven read/preview tools to an Azure OpenAI chat-completions deployment and executes the tool calls the model asks for through the MCP Server. The MCP Server sends business calls to the owning services through the Gateway with a token delegated for exactly that user, session, school and tool; its admission checks (session validation in Authentication, assistant access in School Management, the caller's active profile in User Management through the Gateway) and the recovery lookup in Scheduling are direct service-to-service calls. The Chat Backend checks assistant access in School Management directly as well. The model never receives a write tool: a change is prepared as a preview and executed only after the person confirms exactly that preview.

## Diagram

```mermaid
flowchart LR
    U["Angular SPA<br/>Assistant page + confirmation card"]
    GW["YARP Gateway<br/>Authentication, routing, rate limits"]
    CHAT["Chat Backend<br/>Tool loop, previews, confirmations, audit"]
    CDB[("Chat database<br/>conversations, runs, tool calls, confirmations")]
    PROMPT["Prompt templates<br/>Prompts/*.md, versioned"]
    LLM["Azure OpenAI deployment<br/>chat completions"]
    AUTH["Authentication<br/>Delegated token exchange"]
    MCP["Vairas MCP Server<br/>Tool catalogue, two admissions per call"]
    subgraph API["Owning services"]
        SM["School Management"]
        SC["Scheduling"]
        LT["Learning Tracking"]
        UM["User Management"]
    end
    U -->|HTTPS + user JWT| GW
    GW -->|/api/v1/chat| CHAT
    CHAT --- CDB
    PROMPT -.->|system message| CHAT
    CHAT -->|messages + 7 read/preview tools| LLM
    LLM -->|text or tool call| CHAT
    CHAT -->|token exchange: user, session, school| AUTH
    CHAT -->|MCP tools/call, delegated token| MCP
    MCP -->|token exchange per owner and tool| AUTH
    MCP -->|business REST with delegated token| GW
    GW -->|/api routing, delegation policy| SM & SC & LT & UM
    SC -->|was this exact action confirmed?| CHAT
    NOTE["The model has no write tool and no database access.<br/>Owners authorize every call for the real user.<br/>A change needs an exact human confirmation."]
    NOTE -.-> CHAT
```

## Components

| Component | Responsibility | Code |
|---|---|---|
| Chat Backend | Conversations, the tool loop (at most four tool calls and one preview per message), previews, confirmations, audit | `Vairas.ChatBackend.Business/Services/` |
| Prompt templates | Versioned system prompt: base rules and three scenario templates | `Vairas.ChatBackend/Prompts/*.md`, `Integrations/PromptLibrary.cs` |
| Model adapter | One chat-completions call per step, 20 s limit; a throttled call is repeated at most twice; a content-filter block becomes a refusal | `Integrations/AzureModelAdapter.cs` |
| MCP Server | Tool catalogue identical to Chat's, fresh admission before and after every call, delegated tokens per owner | `Vairas.McpServer.Business/Services/ToolExecutor.cs`, `Vairas.McpServer/Integrations/McpOwners.cs` |
| Confirmed actions | Execution of an approved booking or move, bound to the exact preview | `Vairas.McpServer/Integrations/ConfirmedLessonTransport.cs`, `Vairas.Scheduling.Business/Services/ConfirmedLessonService.cs` |
| Delegation policy | Which route a delegated token may call, for which school | `ReadPreviewDelegation.cs` (identical copies in Authentication, Gateway, MCP Server, Scheduling, School Management, User Management, Learning Tracking) and `LessonActions.cs` (the same services and Chat) |

**Considered alternative.** An earlier design placed the tool loop in Microsoft Foundry Agent Service, with the agent calling the MCP Server through a protected `/mcp` route of the Gateway. It was not adopted: keeping the loop in the Chat Backend lets the service enforce the tool limits, bind every tool call to the user's own session and school, persist each run and tool call for the audit, and gate execution on a confirmation stored in its own database — none of which an externally hosted agent runtime can guarantee. The MCP Server is therefore reachable only from the Chat Backend and is not routed through the Gateway.

Prompt, dialogues and limits: [AI Assistant documentation](../../../AI%20Assistant/prompt-engineering.md).

[Back to architecture overview](../../README.md)
