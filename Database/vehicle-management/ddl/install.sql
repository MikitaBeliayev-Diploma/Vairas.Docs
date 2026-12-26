\set ON_ERROR_STOP on
BEGIN;
\ir 001-initial.sql
\ir vehicle-management-postgresql-constraints.sql
\ir 002-enums-as-text.sql
COMMIT;
