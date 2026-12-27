# Chat Backend — Database Security

Three login roles, all `NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOREPLICATION NOINHERIT`:

| Role | Used by | Rights |
|---|---|---|
| `vairas_chat_migration` | schema installation (`--initialize`) | owns the schema; creates tables, triggers, functions and policies |
| `vairas_chat_runtime` | the Chat service | SELECT and INSERT on the five conversation tables; UPDATE only on the lifecycle columns (status, revision, results, timestamps); EXECUTE on the audit, confirmation and recovery functions; **no DELETE, no TRUNCATE, no DDL** |
| `vairas_chat_operator` | a person enabling or disabling a model deployment | SELECT on `ai_model_deployment` and UPDATE of its `enabled` column only; cannot read any conversation |

The service refuses to initialize when it is connected as a superuser or as a role that does not own the database
(`Startup/DatabaseProvisioning.cs`).

## Why row isolation was selected for this context

A conversation is private to one person. Isolation by school alone is not enough: an administrator of the same school
must not read a learner's chat. Every transaction therefore sets two values, `vairas.school_id` and `vairas.user_id`,
and row-level security checks both:

- `conversation_scope` on `conversation`: `school_id = chat_scope_school() AND owner_user_id = chat_scope_user()`, for reads and writes;
- `private_scope` on `chat_message`, `assistant_run`, `tool_invocation` and `action_confirmation`: the row's school equals the scope **and** its conversation is visible to the caller — which, through `conversation_scope`, means owned by the caller.

When neither value is set, no row is visible. `ai_model_deployment` is shared configuration without personal data and
has no policy.

The school audit needs facts across conversations. It does not weaken the policies: `chat_audit` is a
`SECURITY DEFINER` function with a pinned `search_path` that returns only operation id, tool name, outcome, times, the
requesting and confirming user ids, the channel and the request digest — never text, arguments or a conversation id.
The service calls it only after School Management confirmed that the caller may audit that school.

## Personal data / operations

- Message text and tool arguments may contain personal data typed by the user or returned by an owner service. They are
  readable only by the conversation owner.
- Nothing is deleted by the application: history is append-only and guarded by triggers. Erasure on request is an
  administrative procedure outside the runtime role and is not implemented in this release.
- No secret is stored: `ai_model_deployment` keeps the *names* of the configuration key and the secret reference.
- Real personal data may not be sent to a model in this release (`Model:RealPersonalDataEnabled` must be `false`).
