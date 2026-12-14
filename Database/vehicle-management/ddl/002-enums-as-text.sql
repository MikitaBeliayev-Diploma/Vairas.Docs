-- The vehicle status, the transmission, the maintenance type and status and the channel are stored as text holding
-- the C# name of the value (Active, Manual, Service, InProgress, MCP); the five enum types are dropped. The labels
-- of the types already are the C# names, so the columns convert by a plain cast and no row is rewritten by hand.
-- Defaults, check constraints and the partial index that compare a column with an enum label are removed first
-- and created again afterwards: PostgreSQL keeps them with a cast to the enum type.
DROP INDEX vm_one_inprogress_per_vehicle;
ALTER TABLE maintenance DROP CONSTRAINT vm_maintenance_lifecycle_shape;
ALTER TABLE vehicle_operation
    DROP CONSTRAINT vm_operation_actor,
    DROP CONSTRAINT vm_mcp_confirmation;
ALTER TABLE vehicle ALTER COLUMN status DROP DEFAULT;
ALTER TABLE maintenance ALTER COLUMN status DROP DEFAULT;

ALTER TABLE vehicle
    ALTER COLUMN status TYPE text USING status::text,
    ALTER COLUMN transmission TYPE text USING transmission::text;
ALTER TABLE maintenance
    ALTER COLUMN type TYPE text USING type::text,
    ALTER COLUMN status TYPE text USING status::text;
ALTER TABLE vehicle_operation ALTER COLUMN channel TYPE text USING channel::text;
-- The state change table is created by the service migration, not by 001-initial.sql; where it exists, its
-- result status is converted too.
ALTER TABLE IF EXISTS vehicle_state_change_operation
    ALTER COLUMN result_vehicle_status TYPE text USING result_vehicle_status::text;

ALTER TABLE vehicle ALTER COLUMN status SET DEFAULT 'Inactive';
ALTER TABLE maintenance ALTER COLUMN status SET DEFAULT 'Scheduled';
ALTER TABLE maintenance ADD CONSTRAINT vm_maintenance_lifecycle_shape CHECK (
    (status = 'Scheduled' AND started_at IS NULL AND completed_at IS NULL AND cancelled_at IS NULL)
    OR (status = 'InProgress' AND started_at IS NOT NULL AND completed_at IS NULL AND cancelled_at IS NULL)
    OR (status = 'Completed' AND started_at IS NOT NULL AND completed_at IS NOT NULL AND cancelled_at IS NULL)
    OR (status = 'Cancelled' AND started_at IS NULL AND completed_at IS NULL AND cancelled_at IS NOT NULL));
ALTER TABLE vehicle_operation
    ADD CONSTRAINT vm_operation_actor CHECK (
        (actor_user_id IS NOT NULL AND actor_service IS NULL)
        OR (actor_user_id IS NULL AND actor_service IS NOT NULL AND length(trim(actor_service)) > 0
            AND channel = 'Internal')),
    ADD CONSTRAINT vm_mcp_confirmation CHECK (channel <> 'MCP' OR confirmation_id IS NOT NULL);
CREATE UNIQUE INDEX vm_one_inprogress_per_vehicle ON maintenance (vehicle_id, school_id)
    WHERE status = 'InProgress';

DROP TYPE vm_vehicle_status;
DROP TYPE vm_transmission;
DROP TYPE vm_maintenance_type;
DROP TYPE vm_maintenance_status;
DROP TYPE vm_channel;
