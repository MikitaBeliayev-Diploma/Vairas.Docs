\set ON_ERROR_STOP on
BEGIN;
\ir 001-initial.sql
\ir 002-outbox.sql
\ir 003-lowercase-enum-labels.sql
\ir 004-enums-as-text.sql
COMMIT;
