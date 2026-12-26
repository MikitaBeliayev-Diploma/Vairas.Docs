# Chat Backend — Logical Schema

Authority: [schema.dbml](../schema/schema.dbml). Diagram: [database-erd.md](../schema/database-erd.md). Physical
counts: 6 tables, 80 columns, 5 text columns with a fixed vocabulary, 3 guard triggers on every table, 2 row-level-security policies.

A conversation belongs to one user in one school. Each user message starts a run; a run makes tool calls; a tool call
that would change something is only a preview until the conversation owner confirms exactly that preview.

## Relationships and optionality

| Parent key | Child FK | Required? | Cardinality / integrity |
|---|---|---|---|
| conversation (school_id, id) | chat_message (school_id, conversation_id) | yes | 1 : 0..n, RESTRICT; messages are numbered 1..n without gaps |
| conversation (school_id, id) | assistant_run (school_id, conversation_id) | yes | 1 : 0..n, RESTRICT; at most one active run per conversation |
| chat_message (school_id, conversation_id, id) | assistant_run.trigger_message_id | yes | 1 : 0..n; the message must have role `User` |
| chat_message (school_id, conversation_id, id) | assistant_run.response_message_id | no | 1 : 0..1; set exactly when the run is `Completed`; role `Assistant`, later than the trigger |
| ai_model_deployment (id) | assistant_run.model_deployment_id | yes | 1 : 0..n, RESTRICT; the deployment must be enabled when the run starts |
| assistant_run (school_id, conversation_id, id) | tool_invocation (school_id, conversation_id, run_id) | yes | 1 : 0..n, RESTRICT; numbered per run; at most one write per run |
| tool_invocation (school_id, conversation_id, id) | action_confirmation (school_id, conversation_id, invocation_id) | yes | 1 : 0..1, RESTRICT; only for an invocation with effect `Write` |

Every tenant table carries `school_id` as the leading key column, so a child can never point into another school.

## Deployment/transaction source

The schema is created by the EF Core migrations of `Vairas.ChatBackend.Persistence`, which execute the SQL files under
`Migrations/Sql`. Each request runs in one transaction that first sets `vairas.school_id` and `vairas.user_id` for
row-level security.

## Executable database rules beyond DBML

- conversation.conversation_archive_shape: `CHECK ((status = 'Archived') = (archived_at IS NOT NULL))`
- chat_message.message_request_role: `CHECK ((role = 'User') = (client_request_id IS NOT NULL))`
- chat_message.message_role_known: `CHECK (role IN ('User', 'Assistant'))`
- assistant_run.run_response_shape: `CHECK ((status = 'Completed') = (response_message_id IS NOT NULL))`
- assistant_run.one_active_run: unique partial index on (school_id, conversation_id) while `Queued`, `Running` or `AwaitingConfirmation`
- tool_invocation.invocation_effect_shape: a `Write` carries preview, source revisions, a 64-hex digest and an expiry; a `Read` carries none
- tool_invocation.one_active_preview: unique partial index per conversation while `AwaitingConfirmation` or `Confirmed`
- trigger `ai_guard` (all tables): append-only messages, immutable identities, monotonically increasing revisions, legal status transitions, no deletes
- trigger `ai_confirm_guard` (action_confirmation): owner only, matching digest, before expiry, database clock
- constraint trigger `ai_confirmation_atomic` (deferred): a confirmation and the invocation's `Confirmed` status commit together
- function `chat_audit(school, limit)`: school audit of write attempts — actor, channel, request digest, confirmation, outcome — without conversation identifiers, text or arguments
- function `chat_confirmation(...)`: evidence that one exact preview was confirmed by one identity
- function `chat_pending_executions(before, limit)`: executions whose outcome is uncertain, for the recovery worker
- functions `chat_creation_key_used(user, key)` and `chat_archive_key_used(user, key)`: whether the person has already used the idempotency key to open or to archive a conversation in any school; two requests with the same key wait for each other on an advisory lock, so the service refuses the reuse before it writes and never meets the unique index
