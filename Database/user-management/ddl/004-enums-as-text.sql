-- The user status, the operation outcome and the channel are stored as text holding the C# name of the value
-- (Active, Applied, MCP); the three enum types are dropped. The labels are renamed to the C# names first, so the
-- columns convert by a plain cast and no row is rewritten by hand.
ALTER TABLE profile_operation DROP CONSTRAINT um_mcp_write_confirmation;
ALTER TABLE user_profile ALTER COLUMN status DROP DEFAULT;

ALTER TYPE um_user_status RENAME VALUE 'active' TO 'Active';
ALTER TYPE um_user_status RENAME VALUE 'inactive' TO 'Inactive';
ALTER TYPE um_operation_outcome RENAME VALUE 'applied' TO 'Applied';
ALTER TYPE um_operation_outcome RENAME VALUE 'rejected' TO 'Rejected';
ALTER TYPE um_channel RENAME VALUE 'web' TO 'Web';
ALTER TYPE um_channel RENAME VALUE 'mcp' TO 'MCP';
ALTER TYPE um_channel RENAME VALUE 'internal' TO 'Internal';

ALTER TABLE user_profile ALTER COLUMN status TYPE text USING status::text;
ALTER TABLE profile_operation
    ALTER COLUMN outcome TYPE text USING outcome::text,
    ALTER COLUMN channel TYPE text USING channel::text;

ALTER TABLE user_profile ALTER COLUMN status SET DEFAULT 'Active';
ALTER TABLE profile_operation ADD CONSTRAINT um_mcp_write_confirmation
    CHECK (channel <> 'MCP' OR outcome <> 'Applied' OR confirmation_id IS NOT NULL);

DROP TYPE um_user_status;
DROP TYPE um_operation_outcome;
DROP TYPE um_channel;
