# Chat Backend Database

Stores the conversations of the AI assistant: messages, assistant runs, tool calls, prepared changes and the user's
explicit confirmations. It holds no lessons, enrollments or profiles — those stay with their owning services.

| Material | File |
|---|---|
| Logical schema and relationships | [Logical schema](docs/logical-schema.md) |
| Visual schema | [Mermaid diagram](schema/database-erd.md) |
| Editable source | [DBML](schema/schema.dbml) |
| Columns, types, keys and constraints | [Data dictionary](docs/data-dictionary.md) |
| Normalization | [1NF, 2NF and 3NF](docs/normalization.md) |
| Indexes and database rules | [Database optimizations](docs/database-optimizations.md) |
| Access roles and isolation | [Database security](docs/database-security.md) |
| DDL entry point | [Install SQL](ddl/install.sql) |
| Role definitions | [Bootstrap](security/bootstrap-roles.sql) |
| Grants | [Database roles](security/database-roles.sql) |
| Synthetic test data | [Demo seed](seeds/seed-demo.sql) |
| Catalogue read back from a migrated database | [Implemented dictionary](docs/implemented-data-dictionary.md), [schema](schema/implemented-schema.sql), [ERD](schema/implemented-erd.svg) |

## Installation and filling with demo data

An administrator provisions the three roles with `security/bootstrap-roles.sql` and creates a separate empty database
owned by `vairas_chat_migration`. Passwords are provisioned outside Git. The schema and grants are applied with the
migration credentials; the application uses `vairas_chat_runtime`, which is `NOSUPERUSER` and `NOBYPASSRLS`.

From this directory, using a migration connection string supplied externally:

```sh
psql "$MIGRATION_DSN" -v ON_ERROR_STOP=1 -f ddl/install.sql
psql "$MIGRATION_DSN" -v ON_ERROR_STOP=1 -f security/database-roles.sql
psql "$MIGRATION_DSN" -v ON_ERROR_STOP=1 -c "SET vairas.demo = on" -f seeds/seed-demo.sql
```

`ddl/schema.sql` is generated from the service's migrations (`dotnet ef migrations script`); the service itself applies
the same migrations with `--initialize`. The DDL is for an empty database. Run the seed only against an isolated demo
database.

[Database overview](../README.md)
