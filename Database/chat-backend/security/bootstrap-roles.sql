-- Run once by a database administrator. Passwords are provisioned outside Git.
CREATE ROLE vairas_chat_migration LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOREPLICATION NOINHERIT;
CREATE ROLE vairas_chat_runtime LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOREPLICATION NOINHERIT;
CREATE ROLE vairas_chat_operator LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOREPLICATION NOINHERIT;
-- Then, as administrator, in the dedicated empty database:
--   ALTER SCHEMA public OWNER TO vairas_chat_migration;
--   REVOKE ALL ON SCHEMA public FROM PUBLIC;
--   GRANT USAGE, CREATE ON SCHEMA public TO vairas_chat_migration;
