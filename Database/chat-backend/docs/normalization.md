# Chat Backend — Normalization

**1NF.** Every column holds one value. The three `jsonb` columns of `tool_invocation` (`canonical_arguments`, `preview`,
`expected_source_revisions`) and `result_summary` are opaque documents: the database never filters or joins on their
members, their shape belongs to the tool contract (`chat-tools/1`) and to the owning service, and they are stored whole
because the digest is computed over them.

**2NF.** Tenant tables have composite keys starting with `school_id`. No non-key column depends on only part of a key:
for example a message's text depends on (school_id, conversation_id, id), never on the conversation alone.

**3NF.** Non-key columns depend on the key only. Facts owned by other services — lesson times, names, enrollment
status — are not copied into relational columns; they appear only inside the stored preview that the user confirmed,
which is evidence of what was shown, not a source of truth.

## Retained model choices

- `conversation.owner_user_id` is repeated by value in `action_confirmation.confirmed_by_user_id`. The dependency
  `(school_id, conversation_id) → confirmed_by_user_id` is intentional redundancy: the confirmation is immutable
  evidence, and the guard trigger proves it equals the owner at insert.
- `assistant_run.execution_profile` copies `conversation.execution_profile`. A run must keep the profile it started
  under; the trigger checks equality at insert and both are immutable.
- `tool_invocation.action_digest` is derivable from kind, arguments and source revisions. It is stored because it is the
  value the user's confirmation is compared with, and it must not change if the hashing code changes later.
- `tool_invocation.operation_id` is unique per school rather than per conversation: it is the idempotency key the
  owning service receives, and owners deduplicate per school.
- `ai_model_deployment` has no `school_id`: `∅ → deployment configuration`. It is shared reference data, read-only for
  the runtime role.
- Status columns are text holding the name of the value instead of lookup tables: the vocabularies are fixed by the
  code that drives the transitions and are compared by the check constraints and the guard trigger.
