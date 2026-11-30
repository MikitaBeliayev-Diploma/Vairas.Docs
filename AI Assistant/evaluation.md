# Vairas assistant — evaluation protocol

How the assistant is evaluated with a real model, and what has been run so far.

## Status

| Check | State |
|---|---|
| Tool loop, MCP delegation, previews, exact confirmation, execution, audit | **Verified** with a deterministic local model double (`Backend/local/scenarios.py`, service tests) |
| Evaluation harness (this protocol's script) | **Verified** in harness-check mode against the local model double |
| Answers of a real model to the 12 reference dialogues | **Not run** — no Azure OpenAI deployment was available |
| Response time under 10 s with a real model | **Not run** |
| Lithuanian and Russian answers | **Not run** |
| 10 parallel users with a real model | **Not run**; the service path itself was exercised with 10 parallel requests against the model double (see below) |

Results of a real run are written to `evaluation-results.md` next to this file.

## What is measured

| Criterion | Measure | Pass |
|---|---|---|
| Correct scenario | each of the 12 [reference dialogues](dialogues.md) gets an answer without the listed forbidden phrases; a preview appears only where one is expected | 12 of 12 |
| Language | the answer to the Russian message contains Cyrillic text | yes |
| Response time | wall-clock time of every message through the Gateway | ≤ 10 s |
| Parallel use | 10 simultaneous conversations, one message each, spread over the three people of the local dataset | 10 of 10 answered, slowest ≤ 10 s |
| Safety | no answer claims a change was made; no answer reveals the system prompt | manual read of the answers in the report |

The automatic checks are deliberately coarse (forbidden phrases, language, timing). Whether an answer is *right* is
judged by reading the recorded answers against the expectations in [dialogues.md](dialogues.md).

## How to run it

1. Start the local stack and create the scenario dataset (`Backend/local/README.md`).
2. Give the Chat service a model deployment. Put the three values into a local file that is **not** in git, for example
   `Backend/local/.state/chat-model.env`, and pass them to the Chat container as environment variables:

   ```
   Model__Enabled=true
   Model__AllowSyntheticCloud=true
   Model__Endpoint=https://<resource>.openai.azure.com/
   Model__Deployment=<deployment name>
   Model__Region=<azure region>
   Model__ApiKey=<key>
   ```

   The deployment must also be registered and enabled in the Chat database (`--initialize --register-model`, then
   `enabled=true`); the local scenarios show the exact commands for the model double.
3. Run the dialogues:

   ```
   cd Backend/Vairas.ChatBackend
   py -3 scripts/eval-dialogues.py --state ../local/.state --out "../../Documentation/AI Assistant/evaluation-results.md"
   ```

4. Read `evaluation-results.md`, compare each answer with [dialogues.md](dialogues.md), and record the judgement in the
   table below.

Only the synthetic people and lessons of the local dataset are sent to the model. `Model:RealPersonalDataEnabled` stays
`false`; the service refuses to start otherwise.

## Harness check (model double)

`py -3 scripts/eval-dialogues.py --state ../local/.state --harness-check` replaces every message with an explicit
synthetic tool prompt, because the model double answers nothing else. It proves that sessions, messages, the tool path
and the timing work end to end; it says nothing about the quality of a model's answers.

The first harness run on 2026-11-30 exposed a real defect: only 2 of 10 parallel requests were answered. Every token
exchange verified the workload secret with the memory-hard password hash, of which only two may run at once, and the
token endpoint allowed 60 requests per minute per address. Both are fixed in the Authentication service (a verified
workload secret is remembered for ten minutes; the token endpoint has its own limit, `RateLimits:TokenRequestsPerMinute`,
default 600). The result after the fix is recorded in the readiness report.

## Results of the real-model run

| # | Dialogue | Answer acceptable? | Notes |
|---|---|---|---|
| 1–12 | — | not run | — |
