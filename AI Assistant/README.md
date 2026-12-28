# Vairas AI assistant — criterion materials

Vairas is a platform for driving schools. Its AI assistant lets learners, instructors and administrators ask about
lessons and training progress in natural language (English, Lithuanian, Russian) and lets an administrator **prepare**
lesson bookings and moves that are executed only after an explicit human confirmation. The assistant is an LLM with
**seven tools exposed through an MCP server**; every tool call is authorised by the owning microservice for the real user.

| Document | Contents |
|---|---|
| [overview.md](overview.md) | purpose, capabilities by role, how a request is handled |
| [architecture.md](architecture.md) | components, diagrams, **model choice with justification**, safety, monitoring |
| [prompt-engineering.md](prompt-engineering.md) | system prompt part by part, **three scenario templates**, placeholders, versioning |
| [dialogues.md](dialogues.md) | **12 reference dialogues**, including 5 invalid or unsafe requests |
| [api.md](api.md) | Chat API, MCP tools and their schemas, error codes |
| [limitations.md](limitations.md) | what the assistant cannot and must not do; what is not verified |
| [user-guide.md](user-guide.md) | user guide for the **AI Assistance** page |
| [evaluation.md](evaluation.md) | evaluation protocol and judged results of the real-model run |
| [evaluation-results.md](evaluation-results.md) | recorded answers of `gpt-4.1-mini` to the 12 dialogues on the deployed stack |
| [proofs/](proofs/README.md) | test logs, live-run logs, screenshots |

## Criteria → implementation → verification

| Requirement | Where it is implemented / documented | How to verify |
|---|---|---|
| Description: purpose and capabilities | [overview.md](overview.md), [user-guide.md](user-guide.md) | read |
| Architecture diagram | [architecture.md §1](architecture.md#1-components); sequence: [diagram 11](<../Microservices architecture/assets/diagrams/11-ai-agent-tool-sequence.md>); implemented flow: [diagram 14](<../Microservices architecture/assets/diagrams/14-implemented-mcp-confirmation.svg>) | Mermaid renders on GitHub |
| Model choice with justification | [architecture.md §2](architecture.md#2-model-choice); adapter `Backend/Vairas.ChatBackend/Vairas.ChatBackend/Integrations/AzureModelAdapter.cs` | `AzureModelAdapterTests.Real_Azure_SDK_wire_adapter_advertises_only_read_preview_tools_and_decodes_calls` |
| System prompt with explanations | [prompt-engineering.md §2–3](prompt-engineering.md#3-systemmd-part-by-part); source `Backend/Vairas.ChatBackend/Vairas.ChatBackend/Prompts/system.md` | `dotnet test --filter FullyQualifiedName~PromptLibraryTests` |
| ≥ 3 prompt templates | `Prompts/scenario-read.md`, `scenario-change.md`, `scenario-refusal.md`; [prompt-engineering.md §4](prompt-engineering.md#4-the-three-scenario-templates) | `PromptLibraryTests.Shipped_templates_compose_the_base_rules_and_the_three_scenarios_with_the_server_limits` |
| Typical dialogues, ≥ 10 examples incl. invalid requests | [dialogues.md](dialogues.md) — 12 dialogues; invalid: 7, 9, 10, 11, 12; real answers: [evaluation-results.md](evaluation-results.md) | real model on the deployed stack: 12 of 12 acceptable, plus booking by name and prompt extraction checks — [evaluation.md](evaluation.md#results-of-the-real-model-run) |
| API description | [api.md](api.md); OpenAPI [`Communication/Api/chat.openapi.yaml`](../Communication/Api/chat.openapi.yaml) | Redocly lint, 0 errors |
| Limitations | [limitations.md](limitations.md), [user-guide.md — what the assistant does not do](user-guide.md#what-the-assistant-does-not-do) | `RefusedActionTests` |
| User guide | [user-guide.md](user-guide.md) | screenshots in [proofs/](proofs/README.md#screenshots) |
| **Tool use (7 tools, ≥ 3 required)** | `ToolCatalog.cs` (Chat and MCP), MCP Server `Backend/Vairas.McpServer`; [api.md §2](api.md#2-tools-available-to-the-model-mcp) | Chat tests 230/230 ([log](proofs/logs/chat-tests-2026-12-28.txt)), MCP tests 236/236 ([log](proofs/logs/mcp-tests-2026-12-28.txt)), Chat real-owner service tests 2/2; live run [live-theory-booking.log](proofs/logs/live-theory-booking.txt) 10/10 |
| Human-in-the-loop for every change | preview → exact confirmation → execution: `ActionPreviewService.cs`, `LessonExecutionService.cs` | `LessonExecutionServiceTests`, `LessonExecutionPostgresTests`, MCP `ConfirmedActionPolicyTests`, e2e `Frontend/e2e/live.spec.mjs` |
| Monitoring and audit | OpenTelemetry → Jaeger / Application Insights; `assistant_run` (prompt version, tokens, status), `tool_invocation`; school audit page — [architecture.md §4](architecture.md#4-monitoring-and-audit) | Jaeger `http://localhost:16686` on the local stack; **Administration → Reviews & audit** |
| Parallel users | 10 simultaneous conversations | real model: 10/10 on a fresh quota window, slowest 9.6 s; 8/10 and 1/10 directly after other load, the rest throttled by Azure OpenAI ([eval-real-model-2026-12-04.txt](proofs/logs/eval-real-model-2026-12-04.txt)); model double: 10/10, slowest 2.5 s ([eval-harness-final.log](proofs/logs/eval-harness-final.txt)) |

## Repositories

GitHub organisation `MikitaBeliayev-Diploma`:

| Repository | Role for the assistant |
|---|---|
| `Vairas.ChatBackend` | conversations, tool loop, prompts, model adapter, confirmations, audit |
| `Vairas.McpServer` | MCP tool server, delegation, confirmed-action transport |
| `Vairas.Frontend` | **AI Assistance** page and confirmation card |
| `Vairas.Docs` | this documentation |
| `Vairas.Authentication`, `Vairas.Gateway`, `Vairas.Scheduling`, `Vairas.SchoolManagement`, `Vairas.VehicleManagement`, `Vairas.LearningTracking`, `Vairas.UserManagement` | token delegation, routing, and the owner services the tools read from and write to |

No keys or secrets are stored in the repositories; model credentials are passed through environment variables
(`Model__ApiKey`) or managed identity.

## Status and known gaps

| Item | State |
|---|---|
| Public deployment | **https://vairas-diploma.austriaeast.cloudapp.azure.com** — Azure VM (Docker Compose behind Caddy, Let's Encrypt), Azure Database for PostgreSQL, Azure Service Bus, Blob Storage, Key Vault, Application Insights |
| Model | Azure OpenAI `gpt-4.1-mini` (Global Standard, 200 K tokens per minute), accessed with the VM's managed identity — no API key |
| Tool loop, MCP delegation, previews, confirmation, execution, audit | verified by tests and live runs with the local model double |
| Real-model runs, 12 dialogues | 2026-12-04 on the deployed stack. Run 1: 11 of 12; its four weaknesses (off-topic task not refused, booking asked for identifiers, content-filter block shown as an error, throttling under a burst) were fixed. Run 2: **12 of 12**, booking by name works, prompt extraction refused politely, 10 simultaneous users 10 of 10 — [evaluation.md](evaluation.md#results-of-the-real-model-run) |
| Remaining limits | booking by name takes up to ~17 s (four model calls); a burst of simultaneous messages right after heavy use can be throttled by Azure OpenAI (503, nothing changed); one time zone for all schools — [limitations.md](limitations.md) |
