# School Management — Database access/security

Migration owner `v_school_management_migration` and runtime login `v_school_management_runtime` are distinct, NOSUPERUSER/NOCREATEDB/NOCREATEROLE/NOBYPASSRLS/NOREPLICATION. Passwords are not in Git; provision externally (the isolated test cluster uses loopback trust with synthetic data).

[Bootstrap roles](../security/bootstrap-roles.sql) before creation; [database grants/policies](../security/database-roles.sql) after schema installation. Runtime owns neither schema nor tables, cannot disable/drop triggers, TRUNCATE, create temp shadow tables, change replication mode or create objects. No DELETE is granted; reviewed retention cleanup is a separate owner procedure. No sequence exists in the UUID-based model; sequence grants are Not Applicable.

## Why row isolation was selected for this context

These tables contain school-owned records and existing database grants alone allow an omitted-filter raw query to read another school. The task explicitly requires testing that failure mode. This context therefore receives a narrowly documented SQL security overlay, without model/ownership changes. Policies cover: `school`, `school_operation`, `branch`, `school_membership`, `membership_permission_grant`, `student_enrollment`, `enrollment_status_history`, `training_group`, `student_group_membership`, `teacher_group_assignment`, `group_roster_revision`, `group_roster_member`, `school_invitation`. A missing school scope denies rows; child tables without school_id derive scope through their existing local FK parent.

Begin a short transaction and `SET LOCAL vairas.school_id = '<owner-authorized SchoolId>'` after fresh authentication/School authorization, before any query. Pooling must rollback/reset scope and never accept this setting from model/client headers. RLS is defense against omitted predicates, not proof against a compromised trusted service that deliberately changes its GUC. API permission/actor/resource checks remain mandatory; end users receive no database credentials.

## Personal data / operations

Classifications are in data-dictionary.md. Use encrypted storage/backups and TLS/mTLS; secret references only; no bearer/API secrets in fixtures/logs. Synthetic demo data is the chosen demonstration masking method; no misleading general-purpose anonymization view was added. Numeric retention, controller/processor roles and erasure exceptions require policy approval. Triggers/append-only rules do not imply permanent retention or legal certification.

RLS/grants supplement the existing application authorization; native database tests cannot validate external session/School APIs. Security overlays are new tested implementation proposals, not retroactive proof of previously deployed services.

## Tables added during implementation

| Table | Isolation |
|---|---|
| `integration_inbox` | No row-level security: global table without a tenant column. |
| `membership_review` | Row-level security enabled; policies: `tenant_scope` (ALL, roles v_school_management_runtime). |
| `school_coordination` | Row-level security enabled; policies: `tenant_scope` (ALL, roles v_school_management_runtime). |
| `school_learning_outbox` | Row-level security enabled; policies: `learning_delivery` (ALL, roles v_school_management_delivery), `tenant_scope` (ALL, roles v_school_management_runtime). |

Columns classified as personal or secret in these tables are listed in the [data dictionary](data-dictionary.md); every other column holds identifiers, instants or codes.
