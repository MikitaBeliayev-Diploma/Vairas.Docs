# Evidence

Most evidence below was produced on the local stack or by automated tests, where **the model is the deterministic
local double of the Azure OpenAI wire protocol** (`Backend/local/model_fake.py`): it proves the tool path, delegation,
previews, confirmation, execution and audit, not the wording of a real model's answers. Identifiers there are synthetic.
The real-model run on the deployed stack is [`logs/eval-real-model-2026-12-04.txt`](logs/eval-real-model-2026-12-04.txt)
with the full answers in [evaluation-results.md](../evaluation-results.md).

## Logs

| File | What it shows |
|---|---|
| [`logs/chat-unit-tests-2026-12-03.txt`](logs/chat-unit-tests-2026-12-03.txt) | 52 of 52 Chat Backend tests passed: `PromptTests` (templates, placeholders, versioning, start-up validation), `AdapterTests` (only read/preview tools advertised to the model, Azure SDK wire decoding, no personal-data or provider fallback), `RefusedActionTests` (refusals are explained, audited, and a new slot can be offered), `BusinessTests` (tool loop, idempotency, fresh facts, single approval winner) |
| [`logs/mcp-tests-2026-12-03.txt`](logs/mcp-tests-2026-12-03.txt) | 90 of 90 MCP Server tests passed: protocol, tool catalogue, delegation policy, confirmed-action policy |
| [`logs/live-theory-booking.txt`](logs/live-theory-booking.txt) | Live stack, 10 of 10: assistant prepares a theory booking preview → explicit approval creates the lesson → assistant prepares a move → approval moves it; a learner cannot prepare a booking; a theory lesson cannot be moved as a practical one |
| [`logs/eval-real-model-2026-12-04.txt`](logs/eval-real-model-2026-12-04.txt) | **Real model** (`gpt-4.1-mini`) on the deployed stack: 12 of 12 reference dialogues, booking by name (preview with the right learner, instructor and vehicle), polite refusal of a prompt-extraction attempt, 10 simultaneous users 10/10 on a fresh quota window; the 429 cause of failed bursts |
| [`logs/eval-harness-2026-11-30.txt`](logs/eval-harness-2026-11-30.txt), [`logs/eval-harness-final.txt`](logs/eval-harness-final.txt) | Evaluation harness (`scripts/eval-dialogues.py --harness-check`): 12 of 12 reference dialogues through the Gateway with HTTP 200 in ≈ 2.2 s; 10 parallel conversations 10/10, slowest 2.5 s |

## Screenshots

The **AI Assistance** page for each role, desktop and phone width.

| Role | Desktop | Phone |
|---|---|---|
| Administrator | [desktop](screenshots/administrator-desktop_assistant.png) | [phone](screenshots/administrator-phone_assistant.png) |
| Teacher | [desktop](screenshots/teacher-desktop_assistant.png) | [phone](screenshots/teacher-phone_assistant.png) |
| Learner | [desktop](screenshots/student-desktop_assistant.png) | [phone](screenshots/student-phone_assistant.png) |

## How to reproduce

```powershell
# unit and service tests
cd Backend/Vairas.ChatBackend; dotnet test Vairas.ChatBackend.slnx
cd Backend/Vairas.McpServer;   dotnet test Vairas.McpServer.slnx

# live stack with the model double, then the end-to-end scenarios (includes US-018/019/020)
Backend/local/Start.ps1
Backend/local/Run-Scenarios.ps1

# dialogue harness
cd Backend/Vairas.ChatBackend
py -3 scripts/eval-dialogues.py --state ../local/.state --harness-check
```

The browser end-to-end test "administrator books a lesson through the assistant after explicit confirmation" is in
`Frontend/e2e/` (`npm run test:e2e` against the running stack).
