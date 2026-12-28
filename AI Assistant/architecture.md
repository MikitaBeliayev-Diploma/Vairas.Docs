# Vairas assistant — architecture and model choice

## 1. Components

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
```

| Component | Responsibility | Code |
|---|---|---|
| Chat Backend | Conversations, tool loop (≤ 4 tool calls and 1 preview per message), previews, confirmations, execution, audit | `Backend/Vairas.ChatBackend/Vairas.ChatBackend.Business/Services/` (one service per subject) |
| Prompt library | Versioned system prompt: base rules + three scenario templates | `Vairas.ChatBackend/Prompts/*.md`, `Integrations/PromptLibrary.cs` |
| Model adapter | One chat-completions call per step via `Microsoft.Extensions.AI`, 20 s limit, 2048 output tokens; a throttled call (429) is repeated at most twice, a content-filter block becomes a refusal | `Vairas.ChatBackend/Integrations/AzureModelAdapter.cs` |
| Tool catalogue | Seven tools with closed JSON schemas, argument normalisation, school binding | `Vairas.ChatBackend.Business/Services/ToolCatalog.cs` (the same list in `Vairas.McpServer.Business/Services/ToolCatalog.cs`) |
| MCP Server | Executes tools against owner services with delegated tokens; admission before and after every call | `Backend/Vairas.McpServer/Vairas.McpServer.Business/Services/ToolExecutor.cs` |
| Owner services | Authorise every read for the real user; re-check a confirmed change before committing it | Scheduling, School Management, Learning Tracking, User Management |

Detailed sequence of one request (read and preview → confirm → execute): [diagram 11](<../Microservices architecture/assets/diagrams/11-ai-agent-tool-sequence.md>).
Implemented confirmation flow: [diagram 14](<../Microservices architecture/assets/diagrams/14-implemented-mcp-confirmation.svg>).

### Why the tool loop lives in the Chat Backend

An earlier design placed the loop in Microsoft Foundry Agent Service. It was not adopted: keeping the loop in the Chat
Backend lets the service enforce tool limits, bind every tool call to the user's own session and school, persist each run
and tool call for the audit, and gate execution on a confirmation stored in its own database — none of which an
externally hosted agent runtime can guarantee.

### Why MCP

Tools are exposed through a Model Context Protocol server rather than called directly from the Chat Backend. This keeps
one tool contract (`tools/list`, `tools/call`) that any MCP-capable agent could use, isolates owner-service credentials
from the conversation service, and gives a single place that performs per-call admission and token delegation.

## 2. Model choice

| Requirement from the use case | Consequence for the model |
|---|---|
| Seven tools with strict JSON schemas, multi-step calls (enrollments → progress, school resources → booking preview) | native function/tool calling with reliable argument JSON |
| Users write in English, Lithuanian and Russian | strong multilingual quality, including Lithuanian |
| Answer within 10 s (BA NFR), ≤ 4 tool calls per message | low latency per call |
| Short, factual answers over tool results; no long reasoning | a small model is sufficient |
| School data, EU users, GDPR | provider with EU data residency and a data-processing agreement; no training on prompts |
| The platform is deployed to Azure (Service Bus, Key Vault, Application Insights; see `Infrastructure/DEPLOYMENT.md`) | same cloud, same identity (managed identity via `DefaultAzureCredential`) |
| Diploma budget | low price per token |

**Chosen: Azure OpenAI `gpt-4.1-mini`** (version 2025-04-14, Global Standard deployment `gpt-4.1-mini` on resource
`oai-vairas`, Poland Central), chat-completions API with tool calling, content filter `Microsoft.DefaultV2`, capacity 200 K tokens and 200 requests per minute (raised from 50 K on 2026-12-04 after throttling under parallel load).

Reasons:
- supports parallel and sequential tool calling with JSON-schema arguments, which the closed schemas in `ToolCatalog.cs` rely on;
- good multilingual quality at a fraction of the price and latency of the large models;
- Azure OpenAI keeps data in the chosen region, is covered by Microsoft's DPA and does not use prompts for training;
- authentication by Entra ID managed identity — no API key needed in production (`DefaultAzureCredential` in the adapter).

Alternatives considered:

| Alternative | Why not |
|---|---|
| Large GPT-4o / GPT-4.1 | better reasoning is not needed for short tool-grounded answers; several times higher cost and latency |
| Self-hosted open model (Llama, Mistral) | needs GPU hosting; weaker and less predictable tool calling; more operational work than the project can carry |
| Other hosted providers (OpenAI direct, Anthropic, Google) | outside the Azure tenant and its data-processing boundary; a second identity and billing setup |
| Foundry Agent Service as runtime | see "Why the tool loop lives in the Chat Backend" |

**Replaceability.** The model is configuration, not code: `Model:Endpoint`, `Model:Deployment`, `Model:Region` and the
registered deployment row in the Chat database (`--register-model`). The adapter works against the
`Microsoft.Extensions.AI` `IChatClient` abstraction, so another provider would need one new adapter class.

**Testing without a model.** A deterministic local double of the Azure OpenAI wire protocol (`model_fake.py` of the local stack harness, kept outside the service repositories)
is used by the local stack and the end-to-end scenarios. It returns tool calls but does not write natural-language answers;
quality of answers is evaluated separately with a real deployment ([evaluation.md](evaluation.md)).

## 3. Safety and data protection

| Control | Where |
|---|---|
| No write tool offered to the model | `ToolCatalog.cs`; checked by `AzureModelAdapterTests.Real_Azure_SDK_wire_adapter_advertises_only_read_preview_tools_and_decodes_calls` |
| Exact human confirmation before execution (digest, owner, expiry 5 min) | `ActionPreviewService.cs`, `LessonExecutionService.cs`, `action_confirmation` table, guard triggers |
| Delegated token per user, session, school and tool | Authentication token exchange; `ReadPreviewDelegation.cs` in every owner |
| Closed argument schemas, school binding | `ToolCatalog.Normalize` → `INVALID_TOOL_ARGUMENTS`, `MISSING_TOOL_ARGUMENT` |
| Limits per message | `TOOL_LIMIT_EXCEEDED`, `PREVIEW_LIMIT_EXCEEDED`; 20 messages/min per user; 2000 characters per message in the interface, 16 384 bytes accepted by the server (`ChatLimits.MessageBytes`) |
| No real personal data to the model until privacy documents exist | `Model:RealPersonalDataEnabled=true` stops start-up |
| No personal data in the system prompt | `PromptLibrary.cs` placeholders are only date and limits |

## 4. Monitoring and audit

| What | How |
|---|---|
| Traces and metrics | OpenTelemetry (ASP.NET Core + HttpClient) exported over OTLP; Jaeger in the local stack (`http://localhost:16686`), Application Insights in the Azure deployment (through the OpenTelemetry Collector on the VM) — `Configuration/TelemetryConfiguration.cs` |
| Correlation | `correlationId` in every response and problem body, propagated through Gateway, Chat, MCP and owners |
| Per-run record | `assistant_run`: prompt version, model deployment, status, error code, timings, `input_tokens`, `output_tokens` |
| Per-tool record | `tool_invocation`: tool name, effect (read / preview), normalised arguments, action digest, status |
| School audit | `GET /api/v1/schools/{schoolId}/assistant-audit` and the **Reviews & audit** page: who requested, who confirmed, outcome |
