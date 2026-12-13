-- Enum labels follow the default Npgsql naming (snake_case of the C# names), so the mapping needs no custom translator.
-- Stored rows, the status default and the um_mcp_write_confirmation check reference a label by its identifier and
-- follow the rename without being rewritten.
ALTER TYPE um_user_status RENAME VALUE 'Active' TO 'active';
ALTER TYPE um_user_status RENAME VALUE 'Inactive' TO 'inactive';
ALTER TYPE um_operation_outcome RENAME VALUE 'Applied' TO 'applied';
ALTER TYPE um_operation_outcome RENAME VALUE 'Rejected' TO 'rejected';
ALTER TYPE um_channel RENAME VALUE 'Web' TO 'web';
ALTER TYPE um_channel RENAME VALUE 'MCP' TO 'mcp';
ALTER TYPE um_channel RENAME VALUE 'Internal' TO 'internal';
