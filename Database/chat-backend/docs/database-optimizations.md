# Chat Backend — Database Optimizations

| Feature | Necessary? | Business/technical reason |
|---|---|---|
| Indexes | Yes | Listing a user's conversations, reading a conversation in order, idempotent replays, finding the one active run or preview, and the recovery scan |
| Partial unique indexes | Yes | "One active run per conversation" and "one active preview per conversation" are invariants; a partial unique index makes a second one impossible under concurrency |
| Views | No | Reads are by key within one conversation; the two cross-conversation reads are functions with fixed projections |
| Triggers | Yes | Append-only history, legal status transitions and the confirmation rules must hold whatever the application does; they are the last line of defence for NFR-MCP-01 |
| Functions | Yes | `chat_audit`, `chat_audit_page` (the same projection, narrowed by outcome, tool or operation and read page by page), `chat_confirmation` and `chat_pending_executions` are `SECURITY DEFINER` with a pinned `search_path`: they expose a narrow, fixed projection across conversations that row-level security otherwise hides. `chat_creation_key_used` and `chat_archive_key_used` answer only yes or no: whether the person already used an idempotency key in any school |
| Personal data masking | By design | The school audit function returns no text, no arguments and no conversation identifier |

## Query/index inventory

- conversation: PK (school_id, id); UNIQUE (owner_user_id, creation_request_id) — idempotent create; UNIQUE (owner_user_id, archive_request_id) — idempotent archive; INDEX (school_id, owner_user_id, created_at) — "my conversations", newest first
- chat_message: PK (school_id, conversation_id, id); UNIQUE (school_id, conversation_id, sequence_no) — ordered history and gap-free numbering; UNIQUE (school_id, conversation_id, client_request_id) — exact replay of a user message
- assistant_run: PK (school_id, conversation_id, id); partial UNIQUE one_active_run
- tool_invocation: PK (school_id, conversation_id, id); UNIQUE (school_id, id) — preview looked up by its public id; UNIQUE (school_id, operation_id) — idempotency towards owners; UNIQUE (school_id, conversation_id, run_id, sequence_no); partial UNIQUE one_active_preview; partial INDEX pending_lesson_recovery (recovery_after, started_at) — recovery worker; INDEX (status, created_at) — expiry sweep and audit
- action_confirmation: PK (school_id, conversation_id, invocation_id)
- ai_model_deployment: PK (id)

## Measurement boundaries

No load test was run against this database. The indexes above cover every query the service issues
(the repositories in `Vairas.ChatBackend.Persistence/Repositories` and the services in `Vairas.ChatBackend.Business/Services`); none of them scans a table without a leading key. Row counts in the local dataset
are in the hundreds, so no plan was tuned from measurements.
