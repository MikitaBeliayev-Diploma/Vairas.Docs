CREATE TABLE IF NOT EXISTS "__EFMigrationsHistory" (
    "MigrationId" character varying(150) NOT NULL,
    "ProductVersion" character varying(32) NOT NULL,
    CONSTRAINT "PK___EFMigrationsHistory" PRIMARY KEY ("MigrationId")
);

START TRANSACTION;
-- Generated from the exact current DBML. PROPOSAL: empty dedicated database only.
CREATE TYPE "conversation_status" AS ENUM (
  'Open',
  'Archived'
);

CREATE TYPE "message_role" AS ENUM (
  'User',
  'Assistant'
);

CREATE TYPE "run_status" AS ENUM (
  'Queued',
  'Running',
  'AwaitingConfirmation',
  'Completed',
  'Failed',
  'Cancelled'
);

CREATE TYPE "tool_effect" AS ENUM (
  'Read',
  'Write'
);

CREATE TYPE "invocation_status" AS ENUM (
  'Prepared',
  'AwaitingConfirmation',
  'Confirmed',
  'Executing',
  'Succeeded',
  'Rejected',
  'Failed',
  'Unknown',
  'Expired',
  'Cancelled'
);

CREATE TABLE "ai_model_deployment" (
  "id" uuid PRIMARY KEY,
  "provider" varchar(80) NOT NULL,
  "model_name" varchar(160) NOT NULL,
  "model_version" varchar(100),
  "deployment_name" varchar(160) NOT NULL,
  "region" varchar(80) NOT NULL,
  "endpoint_config_key" varchar(200) NOT NULL,
  "credential_secret_ref" varchar(240) NOT NULL,
  "configuration_version" int NOT NULL,
  "enabled" boolean NOT NULL DEFAULT false,
  "created_at" timestamptz NOT NULL,
  CONSTRAINT "deployment_version_positive" CHECK (configuration_version > 0),
  CONSTRAINT "deployment_finite_time" CHECK (isfinite(created_at))
);

CREATE TABLE "conversation" (
  "school_id" uuid NOT NULL,
  "id" uuid NOT NULL,
  "owner_user_id" uuid NOT NULL,
  "title" varchar(200),
  "status" conversation_status NOT NULL,
  "revision" bigint NOT NULL DEFAULT 1,
  "created_at" timestamptz NOT NULL,
  "archived_at" timestamptz,
  CONSTRAINT "conversation_revision_positive" CHECK (revision > 0),
  CONSTRAINT "conversation_archive_shape" CHECK ((status = 'Archived') = (archived_at IS NOT NULL)),
  CONSTRAINT "conversation_time_order" CHECK (archived_at IS NULL OR archived_at >= created_at),
  CONSTRAINT "conversation_finite_time" CHECK (isfinite(created_at) AND (archived_at IS NULL OR isfinite(archived_at))),
  PRIMARY KEY ("school_id", "id")
);

CREATE TABLE "chat_message" (
  "school_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "id" uuid NOT NULL,
  "sequence_no" bigint NOT NULL,
  "role" message_role NOT NULL,
  "content" text NOT NULL,
  "client_request_id" uuid,
  "created_at" timestamptz NOT NULL,
  CONSTRAINT "message_sequence_positive" CHECK (sequence_no > 0),
  CONSTRAINT "message_request_role" CHECK ((role = 'User') = (client_request_id IS NOT NULL)),
  CONSTRAINT "message_finite_time" CHECK (isfinite(created_at)),
  PRIMARY KEY ("school_id", "conversation_id", "id")
);

CREATE TABLE "assistant_run" (
  "school_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "id" uuid NOT NULL,
  "trigger_message_id" uuid NOT NULL,
  "response_message_id" uuid,
  "attempt_no" int NOT NULL,
  "model_deployment_id" uuid NOT NULL,
  "prompt_version" varchar(100) NOT NULL,
  "status" run_status NOT NULL,
  "revision" bigint NOT NULL DEFAULT 1,
  "input_tokens" bigint,
  "output_tokens" bigint,
  "error_code" varchar(80),
  "created_at" timestamptz NOT NULL,
  "started_at" timestamptz,
  "finished_at" timestamptz,
  CONSTRAINT "run_counters_positive" CHECK (attempt_no > 0 AND revision > 0),
  CONSTRAINT "run_usage_nonnegative" CHECK ((input_tokens IS NULL OR input_tokens >= 0) AND (output_tokens IS NULL OR output_tokens >= 0)),
  CONSTRAINT "run_response_shape" CHECK ((status = 'Completed') = (response_message_id IS NOT NULL)),
  CONSTRAINT "run_finished_shape" CHECK ((status IN ('Completed','Failed','Cancelled')) = (finished_at IS NOT NULL)),
  CONSTRAINT "run_time_order" CHECK ((started_at IS NULL OR started_at >= created_at) AND (finished_at IS NULL OR finished_at >= COALESCE(started_at, created_at))),
  CONSTRAINT "run_finite_time" CHECK (isfinite(created_at) AND (started_at IS NULL OR isfinite(started_at)) AND (finished_at IS NULL OR isfinite(finished_at))),
  PRIMARY KEY ("school_id", "conversation_id", "id")
);

CREATE TABLE "tool_invocation" (
  "school_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "id" uuid NOT NULL,
  "run_id" uuid NOT NULL,
  "sequence_no" int NOT NULL,
  "tool_name" varchar(120) NOT NULL,
  "tool_contract_version" varchar(80) NOT NULL,
  "effect" tool_effect NOT NULL,
  "target_context" varchar(80) NOT NULL,
  "canonical_arguments" jsonb NOT NULL,
  "preview" jsonb,
  "expected_source_revisions" jsonb,
  "action_digest" char(64),
  "expires_at" timestamptz,
  "operation_id" uuid NOT NULL,
  "status" invocation_status NOT NULL,
  "revision" bigint NOT NULL DEFAULT 1,
  "result_reference" varchar(240),
  "result_summary" jsonb,
  "error_code" varchar(80),
  "created_at" timestamptz NOT NULL,
  "started_at" timestamptz,
  "finished_at" timestamptz,
  CONSTRAINT "invocation_counters_positive" CHECK (sequence_no > 0 AND revision > 0),
  CONSTRAINT "invocation_effect_shape" CHECK ((effect = 'Write' AND preview IS NOT NULL AND expected_source_revisions IS NOT NULL AND action_digest IS NOT NULL AND action_digest ~ '^[0-9a-f]{64}$' AND expires_at IS NOT NULL AND expires_at > created_at) OR (effect = 'Read' AND preview IS NULL AND action_digest IS NULL AND expires_at IS NULL)),
  CONSTRAINT "invocation_effect_status" CHECK ((effect = 'Read' AND status NOT IN ('AwaitingConfirmation','Confirmed','Expired')) OR (effect = 'Write' AND status <> 'Prepared')),
  CONSTRAINT "invocation_finished_shape" CHECK ((status IN ('Succeeded','Rejected','Failed','Expired','Cancelled')) = (finished_at IS NOT NULL)),
  CONSTRAINT "invocation_time_order" CHECK ((started_at IS NULL OR started_at >= created_at) AND (finished_at IS NULL OR finished_at >= COALESCE(started_at,created_at))),
  CONSTRAINT "invocation_finite_time" CHECK (isfinite(created_at) AND (started_at IS NULL OR isfinite(started_at)) AND (finished_at IS NULL OR isfinite(finished_at)) AND (expires_at IS NULL OR isfinite(expires_at))),
  PRIMARY KEY ("school_id", "conversation_id", "id")
);

CREATE TABLE "action_confirmation" (
  "school_id" uuid NOT NULL,
  "conversation_id" uuid NOT NULL,
  "invocation_id" uuid NOT NULL,
  "confirmed_by_user_id" uuid NOT NULL,
  "confirmed_digest" char(64) NOT NULL,
  "confirmed_at" timestamptz NOT NULL,
  CONSTRAINT "confirmation_digest_shape" CHECK (confirmed_digest ~ '^[0-9a-f]{64}$'),
  CONSTRAINT "confirmation_finite_time" CHECK (isfinite(confirmed_at)),
  PRIMARY KEY ("school_id", "conversation_id", "invocation_id")
);

CREATE INDEX ON "conversation" ("school_id", "owner_user_id", "created_at");

CREATE UNIQUE INDEX ON "chat_message" ("school_id", "conversation_id", "sequence_no");

CREATE UNIQUE INDEX ON "chat_message" ("school_id", "conversation_id", "client_request_id");

CREATE UNIQUE INDEX ON "assistant_run" ("school_id", "conversation_id", "trigger_message_id", "attempt_no");

CREATE UNIQUE INDEX ON "assistant_run" ("school_id", "conversation_id", "response_message_id");

CREATE UNIQUE INDEX ON "tool_invocation" ("school_id", "conversation_id", "run_id", "sequence_no");

CREATE UNIQUE INDEX ON "tool_invocation" ("school_id", "operation_id");

CREATE INDEX ON "tool_invocation" ("status", "created_at");

COMMENT ON TABLE "ai_model_deployment" IS 'Global immutable configuration version, except enabled; no weights or API keys.';

COMMENT ON COLUMN "ai_model_deployment"."model_version" IS 'Null if provider does not expose fixed version; never invent one.';

COMMENT ON COLUMN "ai_model_deployment"."endpoint_config_key" IS 'Allowlisted server configuration, never a model-selected URL.';

COMMENT ON COLUMN "ai_model_deployment"."credential_secret_ref" IS 'Secret-manager reference only.';

COMMENT ON COLUMN "conversation"."school_id" IS 'External School Management ID; immutable.';

COMMENT ON COLUMN "conversation"."owner_user_id" IS 'External authenticated User ID; immutable.';

COMMENT ON TABLE "chat_message" IS 'Append-only owned child. PostgreSQL default unique permits multiple null client_request_id values.';

COMMENT ON COLUMN "chat_message"."content" IS 'Final protected display text; no hidden reasoning.';

COMMENT ON COLUMN "chat_message"."client_request_id" IS 'Required for User, null for Assistant; message API deduplication.';

COMMENT ON TABLE "assistant_run" IS 'Add partial unique active-run index; see context. Trigger message must have User role.';

COMMENT ON COLUMN "assistant_run"."response_message_id" IS 'Set atomically on completion; same-conversation Assistant message.';

COMMENT ON COLUMN "assistant_run"."input_tokens" IS 'Nonnegative if reported; null means unknown.';

COMMENT ON COLUMN "tool_invocation"."canonical_arguments" IS 'Immutable validated payload; protect sensitive fields.';

COMMENT ON COLUMN "tool_invocation"."preview" IS 'Exact displayed owner preview; required on Write.';

COMMENT ON COLUMN "tool_invocation"."expected_source_revisions" IS 'Owner source basis according to tool contract.';

COMMENT ON COLUMN "tool_invocation"."action_digest" IS 'SHA-256 canonical consent envelope; required on Write.';

COMMENT ON COLUMN "tool_invocation"."expires_at" IS 'Required on Write; first-dispatch deadline.';

COMMENT ON COLUMN "tool_invocation"."operation_id" IS 'Stable owner correlation/recovery key; unchanged on timeout.';

COMMENT ON COLUMN "tool_invocation"."result_reference" IS 'Owner receipt/result reference, not public capability URL.';

COMMENT ON COLUMN "tool_invocation"."result_summary" IS 'Minimal protected result.';

COMMENT ON TABLE "action_confirmation" IS 'Zero-or-one immutable owned child. Check same actor/digest and unexpired Write. Never model-generated consent.';

COMMENT ON COLUMN "action_confirmation"."confirmed_by_user_id" IS 'Authenticated conversation owner; checked by handler.';

ALTER TABLE "chat_message" ADD FOREIGN KEY ("school_id", "conversation_id") REFERENCES "conversation" ("school_id", "id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "assistant_run" ADD FOREIGN KEY ("school_id", "conversation_id") REFERENCES "conversation" ("school_id", "id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "assistant_run" ADD FOREIGN KEY ("school_id", "conversation_id", "trigger_message_id") REFERENCES "chat_message" ("school_id", "conversation_id", "id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "assistant_run" ADD FOREIGN KEY ("school_id", "conversation_id", "response_message_id") REFERENCES "chat_message" ("school_id", "conversation_id", "id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "assistant_run" ADD FOREIGN KEY ("model_deployment_id") REFERENCES "ai_model_deployment" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "tool_invocation" ADD FOREIGN KEY ("school_id", "conversation_id", "run_id") REFERENCES "assistant_run" ("school_id", "conversation_id", "id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "action_confirmation" ADD FOREIGN KEY ("school_id", "conversation_id", "invocation_id") REFERENCES "tool_invocation" ("school_id", "conversation_id", "id") DEFERRABLE INITIALLY IMMEDIATE;



-- Explicit implementation delta; apply between frozen baseline and lifecycle guards.
ALTER TABLE conversation ADD COLUMN creation_request_id uuid NOT NULL;
ALTER TABLE conversation ADD COLUMN access_stamp varchar(64) NOT NULL CHECK(access_stamp ~ '^[0-9a-f]{64}$');
CREATE UNIQUE INDEX conversation_creation_key ON conversation(owner_user_id,creation_request_id);
ALTER TABLE assistant_run ADD COLUMN execution_profile varchar(32) NOT NULL CHECK(execution_profile='PreviewOnlyV1');
ALTER TABLE assistant_run ADD COLUMN deadline_at timestamptz NOT NULL CHECK(isfinite(deadline_at) AND deadline_at>created_at);
CREATE UNIQUE INDEX invocation_public_id ON tool_invocation(school_id,id);
CREATE UNIQUE INDEX one_active_preview ON tool_invocation(school_id,conversation_id) WHERE effect='Write' AND status IN ('AwaitingConfirmation','Confirmed');

CREATE FUNCTION chat_scope_school() RETURNS uuid LANGUAGE sql STABLE SET search_path=pg_catalog,public AS $$ SELECT nullif(current_setting('vairas.school_id',true),'')::uuid $$;
CREATE FUNCTION chat_scope_user() RETURNS uuid LANGUAGE sql STABLE SET search_path=pg_catalog,public AS $$ SELECT nullif(current_setting('vairas.user_id',true),'')::uuid $$;
ALTER TABLE conversation ENABLE ROW LEVEL SECURITY;
CREATE POLICY conversation_scope ON conversation USING(school_id=chat_scope_school() AND owner_user_id=chat_scope_user()) WITH CHECK(school_id=chat_scope_school() AND owner_user_id=chat_scope_user());
DO $$ DECLARE target text; BEGIN
 FOREACH target IN ARRAY ARRAY['chat_message','assistant_run','tool_invocation','action_confirmation'] LOOP
   EXECUTE format('ALTER TABLE %I ENABLE ROW LEVEL SECURITY',target);
   EXECUTE format('CREATE POLICY private_scope ON %I USING(school_id=chat_scope_school() AND EXISTS(SELECT 1 FROM conversation c WHERE c.school_id=%I.school_id AND c.id=%I.conversation_id)) WITH CHECK(school_id=chat_scope_school() AND EXISTS(SELECT 1 FROM conversation c WHERE c.school_id=%I.school_id AND c.id=%I.conversation_id))',target,target,target,target,target);
 END LOOP;
END $$;

-- Narrow security-definer functions expose evidence only; never chat bodies/args.
CREATE FUNCTION chat_audit(request_school uuid,request_limit int)
RETURNS TABLE(operation_id uuid,tool text,outcome text,recorded_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT i.operation_id,i.tool_name::text,i.status::text,COALESCE(c.confirmed_at,i.created_at)
 FROM public.tool_invocation i LEFT JOIN public.action_confirmation c ON (c.school_id,c.conversation_id,c.invocation_id)=(i.school_id,i.conversation_id,i.id)
 WHERE i.school_id=request_school AND i.effect='Write'
 ORDER BY i.created_at DESC,i.id DESC LIMIT greatest(0,least(request_limit,100))
$$;
CREATE FUNCTION chat_confirmation(request_school uuid,request_conversation uuid,request_invocation uuid,request_identity uuid,request_operation uuid,request_digest text)
RETURNS TABLE(confirmed_at timestamptz,expires_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT a.confirmed_at,i.expires_at FROM public.action_confirmation a
 JOIN public.tool_invocation i ON (i.school_id,i.conversation_id,i.id)=(a.school_id,a.conversation_id,a.invocation_id)
 JOIN public.conversation c ON (c.school_id,c.id)=(i.school_id,i.conversation_id)
 WHERE (i.school_id,i.conversation_id,i.id)=(request_school,request_conversation,request_invocation)
 AND c.status='Open' AND i.status='Confirmed' AND i.expires_at>clock_timestamp()
 AND i.operation_id=request_operation AND i.action_digest=request_digest AND a.confirmed_digest=i.action_digest AND a.confirmed_by_user_id=c.owner_user_id
 AND i.preview->>'actorIdentityId'=request_identity::text
$$;
REVOKE ALL ON FUNCTION chat_audit(uuid,int),chat_confirmation(uuid,uuid,uuid,uuid,uuid,text) FROM PUBLIC;


-- PROPOSED overlay on generated schema.sql, empty isolated AI database only.
-- No owner-service SQL references. Not a populated upgrade migration.
-- Handler locks Conversation BEFORE issuing child UPDATE; all writers same order.
CREATE UNIQUE INDEX one_active_run ON assistant_run(school_id,conversation_id)
 WHERE status IN ('Queued','Running','AwaitingConfirmation');

CREATE FUNCTION ai_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; r assistant_run; i tool_invocation; msg chat_message;
BEGIN
 IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'AI append-only/lifecycle rows: controlled erasure procedure required';
 END IF;
 IF NOT isfinite(NEW.created_at) AND TG_TABLE_NAME <> 'action_confirmation' THEN
   RAISE EXCEPTION 'finite creation time required';
 END IF;
 IF TG_TABLE_NAME = 'ai_model_deployment' THEN
   IF TG_OP='UPDATE' AND (to_jsonb(NEW)-'enabled') IS DISTINCT FROM (to_jsonb(OLD)-'enabled') THEN
     RAISE EXCEPTION 'deployment version immutable; create new version';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME = 'conversation' THEN
   IF TG_OP='INSERT' AND (NEW.revision<>1 OR NEW.status<>'Open') THEN RAISE EXCEPTION 'new conversation shape'; END IF;
   IF TG_OP='UPDATE' THEN
     IF (to_jsonb(NEW)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) OR NEW.revision<>OLD.revision+1 THEN
       RAISE EXCEPTION 'conversation identity/revision immutable';
     END IF;
     IF OLD.status='Archived' OR NEW.status NOT IN ('Open','Archived') THEN RAISE EXCEPTION 'archive terminal'; END IF;
     IF NEW.status='Archived' AND EXISTS(SELECT 1 FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.id AND status IN ('Queued','Running','AwaitingConfirmation')) THEN
       RAISE EXCEPTION 'cancel active run before archive';
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'conversation missing'; END IF;
 IF TG_TABLE_NAME='chat_message' THEN
   IF TG_OP='UPDATE' THEN RAISE EXCEPTION 'message append only'; END IF;
   IF c.status<>'Open' THEN RAISE EXCEPTION 'archived conversation'; END IF;
   IF NEW.sequence_no<>(SELECT COALESCE(MAX(sequence_no),0)+1 FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id) THEN
     RAISE EXCEPTION 'message sequence must be next';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='assistant_run' THEN
   IF TG_OP='INSERT' THEN
     IF c.status<>'Open' OR NEW.status<>'Queued' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL THEN RAISE EXCEPTION 'new run shape'; END IF;
     PERFORM 1 FROM ai_model_deployment WHERE id=NEW.model_deployment_id AND enabled;
     IF NOT FOUND THEN RAISE EXCEPTION 'deployment disabled'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'run identity/revision'; END IF;
     IF OLD.status IN ('Completed','Failed','Cancelled') THEN RAISE EXCEPTION 'run terminal'; END IF;
     IF NOT ((OLD.status='Queued' AND NEW.status IN ('Running','Failed','Cancelled')) OR
       (OLD.status='Running' AND NEW.status IN ('Running','AwaitingConfirmation','Completed','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Running','Failed','Cancelled'))) THEN RAISE EXCEPTION 'run transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'run start immutable'; END IF;
   END IF;
   SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id;
   IF NOT FOUND OR msg.role<>'User' THEN RAISE EXCEPTION 'run trigger must be User'; END IF;
   IF NEW.status IN ('Running','AwaitingConfirmation','Completed') AND NEW.started_at IS NULL THEN RAISE EXCEPTION 'run start required'; END IF;
   IF NEW.status='Completed' THEN
     SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.response_message_id;
     IF NOT FOUND OR msg.role<>'Assistant' THEN RAISE EXCEPTION 'run response must be Assistant'; END IF;
     IF msg.sequence_no <= (SELECT sequence_no FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id) THEN RAISE EXCEPTION 'response precedes trigger'; END IF;
     IF EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.id AND status NOT IN ('Succeeded','Rejected','Failed','Expired','Cancelled') AND NOT (NEW.execution_profile='PreviewOnlyV1' AND effect='Write' AND status IN ('AwaitingConfirmation','Confirmed'))) THEN RAISE EXCEPTION 'unresolved tool prevents completion'; END IF;
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='tool_invocation' THEN
   SELECT * INTO r FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.run_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'run missing'; END IF;
   IF TG_OP='INSERT' THEN
     IF c.status<>'Open' OR r.status<>'Running' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL OR
       (NEW.effect='Read' AND NEW.status<>'Prepared') OR (NEW.effect='Write' AND NEW.status<>'AwaitingConfirmation') THEN RAISE EXCEPTION 'new invocation shape'; END IF;
     IF NEW.effect='Write' AND (EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.run_id AND effect='Write') OR
       EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'write admission blocked'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at']) IS DISTINCT FROM
       (to_jsonb(OLD)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'invocation payload/revision immutable'; END IF;
     IF NOT ((OLD.status='Prepared' AND NEW.status IN ('Executing','Rejected','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Confirmed','Expired','Rejected','Cancelled')) OR
       (OLD.status='Confirmed' AND NEW.status IN ('Executing','Expired','Rejected','Cancelled')) OR
       (OLD.status='Executing' AND NEW.status IN ('Succeeded','Rejected','Failed','Unknown')) OR
       (OLD.status='Unknown' AND NEW.status IN ('Succeeded','Rejected','Failed'))) THEN RAISE EXCEPTION 'invocation transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'invocation start immutable'; END IF;
     IF NEW.status='Executing' THEN
       IF NEW.effect='Write' AND r.execution_profile='PreviewOnlyV1' THEN RAISE EXCEPTION 'business dispatch disabled'; END IF;
       IF r.status<>'Running' OR c.status<>'Open' OR NEW.started_at IS NULL THEN RAISE EXCEPTION 'dispatch run/start'; END IF;
       IF NEW.effect='Write' AND (NEW.expires_at<=clock_timestamp() OR EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id<>NEW.id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'dispatch expired/blocked'; END IF;
     END IF;
     IF NEW.status='Expired' AND NEW.expires_at>clock_timestamp() THEN RAISE EXCEPTION 'not yet expired'; END IF;
     IF NEW.effect='Write' AND NEW.status IN ('Confirmed','Executing') THEN
       PERFORM 1 FROM action_confirmation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND invocation_id=NEW.id AND confirmed_digest=NEW.action_digest AND confirmed_by_user_id=c.owner_user_id AND confirmed_at<NEW.expires_at;
       IF NOT FOUND THEN RAISE EXCEPTION 'exact confirmation required'; END IF;
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 RAISE EXCEPTION 'unknown guarded table';
END $$;

-- Confirmation table has no created_at; dedicated guard.
CREATE FUNCTION ai_confirm_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; i tool_invocation; r assistant_run;
BEGIN
 IF TG_OP<>'INSERT' THEN RAISE EXCEPTION 'confirmation immutable'; END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND OR c.status<>'Open' OR c.owner_user_id<>NEW.confirmed_by_user_id THEN RAISE EXCEPTION 'confirmation owner'; END IF;
 SELECT * INTO i FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.invocation_id FOR UPDATE;
 IF NOT FOUND OR i.effect<>'Write' OR i.status<>'AwaitingConfirmation' OR i.action_digest<>NEW.confirmed_digest OR i.expires_at<=clock_timestamp() THEN RAISE EXCEPTION 'confirmation basis/expiry'; END IF;
 SELECT * INTO r FROM assistant_run WHERE school_id=i.school_id AND conversation_id=i.conversation_id AND id=i.run_id;
 IF r.status NOT IN ('Running','AwaitingConfirmation') AND NOT (r.status='Completed' AND r.execution_profile='PreviewOnlyV1') THEN RAISE EXCEPTION 'confirmation run closed'; END IF;
 NEW.confirmed_at=clock_timestamp();
 RETURN NEW;
END $$;

CREATE FUNCTION ai_confirmation_final() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
BEGIN
 IF EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.invocation_id AND status='AwaitingConfirmation') THEN
   RAISE EXCEPTION 'confirmation and status transition must commit together';
 END IF;
 RETURN NULL;
END $$;

CREATE TRIGGER ai_deployment_guard BEFORE INSERT OR UPDATE OR DELETE ON ai_model_deployment FOR EACH ROW EXECUTE FUNCTION ai_guard();
CREATE TRIGGER ai_conversation_guard BEFORE INSERT OR UPDATE OR DELETE ON conversation FOR EACH ROW EXECUTE FUNCTION ai_guard();
CREATE TRIGGER ai_message_guard BEFORE INSERT OR UPDATE OR DELETE ON chat_message FOR EACH ROW EXECUTE FUNCTION ai_guard();
CREATE TRIGGER ai_run_guard BEFORE INSERT OR UPDATE OR DELETE ON assistant_run FOR EACH ROW EXECUTE FUNCTION ai_guard();
CREATE TRIGGER ai_invocation_guard BEFORE INSERT OR UPDATE OR DELETE ON tool_invocation FOR EACH ROW EXECUTE FUNCTION ai_guard();
CREATE TRIGGER ai_confirmation_guard BEFORE INSERT OR UPDATE OR DELETE ON action_confirmation FOR EACH ROW EXECUTE FUNCTION ai_confirm_guard();
CREATE CONSTRAINT TRIGGER ai_confirmation_atomic AFTER INSERT ON action_confirmation DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION ai_confirmation_final();

-- Grants are deployment-specific: app role must not own objects, disable triggers,
-- TRUNCATE, ALTER, run arbitrary SQL, or use the separate audited erasure role.
-- SQL cannot validate JWT/Active/School rights or prove remote receipt authenticity.


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261124160527_InitialChat', '10.0.15');

COMMIT;

START TRANSACTION;
ALTER TABLE conversation ADD archive_expected_revision bigint;

ALTER TABLE conversation ADD archive_request_id uuid;

CREATE UNIQUE INDEX "IX_conversation_owner_user_id_archive_request_id" ON conversation (owner_user_id, archive_request_id);

ALTER TABLE conversation ADD CONSTRAINT conversation_archive_request_ck CHECK ((archive_request_id IS NULL AND archive_expected_revision IS NULL) OR (archive_request_id IS NOT NULL AND archive_expected_revision IS NOT NULL AND archive_expected_revision > 0 AND status='Archived'));

INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261124162851_ArchiveIdempotency', '10.0.15');

COMMIT;

START TRANSACTION;
ALTER TABLE conversation ADD COLUMN execution_profile varchar(32) NOT NULL DEFAULT 'PreviewOnlyV1' CHECK(execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1'));
ALTER TABLE assistant_run DROP CONSTRAINT assistant_run_execution_profile_check;
ALTER TABLE assistant_run ADD CONSTRAINT assistant_run_execution_profile_check CHECK(execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1'));
ALTER TABLE tool_invocation ADD COLUMN recovery_after timestamptz;
CREATE INDEX pending_lesson_recovery ON tool_invocation(recovery_after,started_at) WHERE effect='Write' AND status IN ('Executing','Unknown');
CREATE OR REPLACE FUNCTION ai_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; r assistant_run; i tool_invocation; msg chat_message;
BEGIN
 IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'AI append-only/lifecycle rows: controlled erasure procedure required';
 END IF;
 IF NOT isfinite(NEW.created_at) AND TG_TABLE_NAME <> 'action_confirmation' THEN
   RAISE EXCEPTION 'finite creation time required';
 END IF;
 IF TG_TABLE_NAME = 'ai_model_deployment' THEN
   IF TG_OP='UPDATE' AND (to_jsonb(NEW)-'enabled') IS DISTINCT FROM (to_jsonb(OLD)-'enabled') THEN
     RAISE EXCEPTION 'deployment version immutable; create new version';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME = 'conversation' THEN
   IF TG_OP='INSERT' AND (NEW.revision<>1 OR NEW.status<>'Open') THEN RAISE EXCEPTION 'new conversation shape'; END IF;
   IF TG_OP='UPDATE' THEN
     IF (to_jsonb(NEW)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) OR NEW.revision<>OLD.revision+1 THEN
       RAISE EXCEPTION 'conversation identity/revision immutable';
     END IF;
     IF OLD.status='Archived' OR NEW.status NOT IN ('Open','Archived') THEN RAISE EXCEPTION 'archive terminal'; END IF;
     IF NEW.status='Archived' AND EXISTS(SELECT 1 FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.id AND status IN ('Queued','Running','AwaitingConfirmation')) THEN
       RAISE EXCEPTION 'cancel active run before archive';
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'conversation missing'; END IF;
 IF TG_TABLE_NAME='chat_message' THEN
   IF TG_OP='UPDATE' THEN RAISE EXCEPTION 'message append only'; END IF;
   IF c.status<>'Open' THEN RAISE EXCEPTION 'archived conversation'; END IF;
   IF NEW.sequence_no<>(SELECT COALESCE(MAX(sequence_no),0)+1 FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id) THEN
     RAISE EXCEPTION 'message sequence must be next';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='assistant_run' THEN
   IF TG_OP='INSERT' THEN
     IF NEW.execution_profile<>c.execution_profile OR c.status<>'Open' OR NEW.status<>'Queued' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL THEN RAISE EXCEPTION 'new run shape'; END IF;
     PERFORM 1 FROM ai_model_deployment WHERE id=NEW.model_deployment_id AND enabled;
     IF NOT FOUND THEN RAISE EXCEPTION 'deployment disabled'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'run identity/revision'; END IF;
     IF OLD.status IN ('Completed','Failed','Cancelled') THEN RAISE EXCEPTION 'run terminal'; END IF;
     IF NOT ((OLD.status='Queued' AND NEW.status IN ('Running','Failed','Cancelled')) OR
       (OLD.status='Running' AND NEW.status IN ('Running','AwaitingConfirmation','Completed','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Running','Failed','Cancelled'))) THEN RAISE EXCEPTION 'run transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'run start immutable'; END IF;
   END IF;
   SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id;
   IF NOT FOUND OR msg.role<>'User' THEN RAISE EXCEPTION 'run trigger must be User'; END IF;
   IF NEW.status IN ('Running','AwaitingConfirmation','Completed') AND NEW.started_at IS NULL THEN RAISE EXCEPTION 'run start required'; END IF;
   IF NEW.status='Completed' THEN
     SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.response_message_id;
     IF NOT FOUND OR msg.role<>'Assistant' THEN RAISE EXCEPTION 'run response must be Assistant'; END IF;
     IF msg.sequence_no <= (SELECT sequence_no FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id) THEN RAISE EXCEPTION 'response precedes trigger'; END IF;
     IF EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.id AND status NOT IN ('Succeeded','Rejected','Failed','Expired','Cancelled') AND NOT (NEW.execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1') AND effect='Write' AND status IN ('AwaitingConfirmation','Confirmed'))) THEN RAISE EXCEPTION 'unresolved tool prevents completion'; END IF;
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='tool_invocation' THEN
   SELECT * INTO r FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.run_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'run missing'; END IF;
   IF TG_OP='INSERT' THEN
     IF c.status<>'Open' OR r.status<>'Running' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL OR
       (NEW.effect='Read' AND NEW.status<>'Prepared') OR (NEW.effect='Write' AND NEW.status<>'AwaitingConfirmation') THEN RAISE EXCEPTION 'new invocation shape'; END IF;
     IF NEW.effect='Write' AND (EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.run_id AND effect='Write') OR
       EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'write admission blocked'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
       (to_jsonb(OLD)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'invocation payload/revision immutable'; END IF;
     IF NOT ((OLD.status='Prepared' AND NEW.status IN ('Executing','Rejected','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Confirmed','Expired','Rejected','Cancelled')) OR
       (OLD.status='Confirmed' AND NEW.status IN ('Executing','Expired','Rejected','Cancelled')) OR
       (OLD.status='Executing' AND NEW.status IN ('Succeeded','Rejected','Failed','Unknown')) OR
       (OLD.status='Unknown' AND NEW.status IN ('Succeeded','Rejected','Failed')) OR
       (OLD.status IN ('Executing','Unknown') AND NEW.status=OLD.status AND NEW.recovery_after IS DISTINCT FROM OLD.recovery_after)) THEN RAISE EXCEPTION 'invocation transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'invocation start immutable'; END IF;
     IF NEW.status='Executing' AND OLD.status<>'Executing' THEN
       IF NEW.effect='Write' AND r.execution_profile='PreviewOnlyV1' THEN RAISE EXCEPTION 'business dispatch disabled'; END IF;
       IF (r.status<>'Running' AND NOT (NEW.effect='Write' AND r.execution_profile='ConfirmedLessonActionsV1' AND r.status='Completed')) OR c.status<>'Open' OR NEW.started_at IS NULL THEN RAISE EXCEPTION 'dispatch run/start'; END IF;
       IF NEW.effect='Write' AND (NEW.expires_at<=clock_timestamp() OR EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id<>NEW.id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'dispatch expired/blocked'; END IF;
     END IF;
     IF NEW.status='Expired' AND NEW.expires_at>clock_timestamp() THEN RAISE EXCEPTION 'not yet expired'; END IF;
     IF NEW.effect='Write' AND NEW.status IN ('Confirmed','Executing') THEN
       PERFORM 1 FROM action_confirmation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND invocation_id=NEW.id AND confirmed_digest=NEW.action_digest AND confirmed_by_user_id=c.owner_user_id AND confirmed_at<NEW.expires_at;
       IF NOT FOUND THEN RAISE EXCEPTION 'exact confirmation required'; END IF;
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 RAISE EXCEPTION 'unknown guarded table';
END $$;

-- Confirmation table has no created_at; dedicated guard.
CREATE OR REPLACE FUNCTION ai_confirm_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; i tool_invocation; r assistant_run;
BEGIN
 IF TG_OP<>'INSERT' THEN RAISE EXCEPTION 'confirmation immutable'; END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND OR c.status<>'Open' OR c.owner_user_id<>NEW.confirmed_by_user_id THEN RAISE EXCEPTION 'confirmation owner'; END IF;
 SELECT * INTO i FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.invocation_id FOR UPDATE;
 IF NOT FOUND OR i.effect<>'Write' OR i.status<>'AwaitingConfirmation' OR i.action_digest<>NEW.confirmed_digest OR i.expires_at<=clock_timestamp() THEN RAISE EXCEPTION 'confirmation basis/expiry'; END IF;
 SELECT * INTO r FROM assistant_run WHERE school_id=i.school_id AND conversation_id=i.conversation_id AND id=i.run_id;
 IF r.status NOT IN ('Running','AwaitingConfirmation') AND NOT (r.status='Completed' AND r.execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1')) THEN RAISE EXCEPTION 'confirmation run closed'; END IF;
 NEW.confirmed_at=clock_timestamp();
 RETURN NEW;
END $$;


CREATE FUNCTION chat_pending_executions(request_before timestamptz,request_limit int)
RETURNS TABLE(school_id uuid,user_id uuid,preview_id uuid)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT i.school_id,c.owner_user_id,i.id FROM public.tool_invocation i
 JOIN public.conversation c ON (c.school_id,c.id)=(i.school_id,i.conversation_id)
 WHERE c.execution_profile='ConfirmedLessonActionsV1' AND i.effect='Write'
 AND (i.status='Unknown' OR (i.status='Executing' AND i.started_at<=request_before))
 AND (i.recovery_after IS NULL OR i.recovery_after<=clock_timestamp())
 ORDER BY COALESCE(i.recovery_after,i.started_at),i.id LIMIT greatest(0,least(request_limit,50))
$$;
REVOKE ALL ON FUNCTION chat_pending_executions(timestamptz,int) FROM PUBLIC;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261124182450_ConfirmedLessonActions', '10.0.15');

COMMIT;

START TRANSACTION;
-- US-020: the school audit names who acted, through which channel, the exact request fingerprint and the confirmation.
-- Conversation identifiers, message text and tool arguments stay out of the audit.
DROP FUNCTION chat_audit(uuid,int);
CREATE FUNCTION chat_audit(request_school uuid,request_limit int)
RETURNS TABLE(operation_id uuid,tool text,outcome text,recorded_at timestamptz,actor_user_id uuid,channel text,request_digest text,
              requested_at timestamptz,confirmed_by_user_id uuid,confirmed_at timestamptz,error_code text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT i.operation_id,i.tool_name::text,i.status::text,COALESCE(c.confirmed_at,i.created_at),v.owner_user_id,'MCP'::text,i.action_digest::text,
        i.created_at,c.confirmed_by_user_id,c.confirmed_at,i.error_code::text
 FROM public.tool_invocation i
 JOIN public.conversation v ON (v.school_id,v.id)=(i.school_id,i.conversation_id)
 LEFT JOIN public.action_confirmation c ON (c.school_id,c.conversation_id,c.invocation_id)=(i.school_id,i.conversation_id,i.id)
 WHERE i.school_id=request_school AND i.effect='Write'
 ORDER BY i.created_at DESC,i.id DESC LIMIT greatest(0,least(request_limit,100))
$$;
REVOKE ALL ON FUNCTION chat_audit(uuid,int) FROM PUBLIC;
-- Replacing the function drops its grants; restore the runtime grant where the role is already provisioned.
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='vairas_chat_runtime') THEN GRANT EXECUTE ON FUNCTION chat_audit(uuid,int) TO vairas_chat_runtime; END IF;
END $$;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261130150000_AuditActor', '10.0.15');

COMMIT;

START TRANSACTION;
-- US-020 / AC-051: an action the owner refused at preview is a write attempt and belongs in the school audit.
-- Such an attempt is stored once, already finished: status Rejected with the refusal code. Nothing else changes.
CREATE OR REPLACE FUNCTION ai_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; r assistant_run; i tool_invocation; msg chat_message;
BEGIN
 IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'AI append-only/lifecycle rows: controlled erasure procedure required';
 END IF;
 IF NOT isfinite(NEW.created_at) AND TG_TABLE_NAME <> 'action_confirmation' THEN
   RAISE EXCEPTION 'finite creation time required';
 END IF;
 IF TG_TABLE_NAME = 'ai_model_deployment' THEN
   IF TG_OP='UPDATE' AND (to_jsonb(NEW)-'enabled') IS DISTINCT FROM (to_jsonb(OLD)-'enabled') THEN
     RAISE EXCEPTION 'deployment version immutable; create new version';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME = 'conversation' THEN
   IF TG_OP='INSERT' AND (NEW.revision<>1 OR NEW.status<>'Open') THEN RAISE EXCEPTION 'new conversation shape'; END IF;
   IF TG_OP='UPDATE' THEN
     IF (to_jsonb(NEW)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) OR NEW.revision<>OLD.revision+1 THEN
       RAISE EXCEPTION 'conversation identity/revision immutable';
     END IF;
     IF OLD.status='Archived' OR NEW.status NOT IN ('Open','Archived') THEN RAISE EXCEPTION 'archive terminal'; END IF;
     IF NEW.status='Archived' AND EXISTS(SELECT 1 FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.id AND status IN ('Queued','Running','AwaitingConfirmation')) THEN
       RAISE EXCEPTION 'cancel active run before archive';
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'conversation missing'; END IF;
 IF TG_TABLE_NAME='chat_message' THEN
   IF TG_OP='UPDATE' THEN RAISE EXCEPTION 'message append only'; END IF;
   IF c.status<>'Open' THEN RAISE EXCEPTION 'archived conversation'; END IF;
   IF NEW.sequence_no<>(SELECT COALESCE(MAX(sequence_no),0)+1 FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id) THEN
     RAISE EXCEPTION 'message sequence must be next';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='assistant_run' THEN
   IF TG_OP='INSERT' THEN
     IF NEW.execution_profile<>c.execution_profile OR c.status<>'Open' OR NEW.status<>'Queued' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL THEN RAISE EXCEPTION 'new run shape'; END IF;
     PERFORM 1 FROM ai_model_deployment WHERE id=NEW.model_deployment_id AND enabled;
     IF NOT FOUND THEN RAISE EXCEPTION 'deployment disabled'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'run identity/revision'; END IF;
     IF OLD.status IN ('Completed','Failed','Cancelled') THEN RAISE EXCEPTION 'run terminal'; END IF;
     IF NOT ((OLD.status='Queued' AND NEW.status IN ('Running','Failed','Cancelled')) OR
       (OLD.status='Running' AND NEW.status IN ('Running','AwaitingConfirmation','Completed','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Running','Failed','Cancelled'))) THEN RAISE EXCEPTION 'run transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'run start immutable'; END IF;
   END IF;
   SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id;
   IF NOT FOUND OR msg.role<>'User' THEN RAISE EXCEPTION 'run trigger must be User'; END IF;
   IF NEW.status IN ('Running','AwaitingConfirmation','Completed') AND NEW.started_at IS NULL THEN RAISE EXCEPTION 'run start required'; END IF;
   IF NEW.status='Completed' THEN
     SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.response_message_id;
     IF NOT FOUND OR msg.role<>'Assistant' THEN RAISE EXCEPTION 'run response must be Assistant'; END IF;
     IF msg.sequence_no <= (SELECT sequence_no FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id) THEN RAISE EXCEPTION 'response precedes trigger'; END IF;
     IF EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.id AND status NOT IN ('Succeeded','Rejected','Failed','Expired','Cancelled') AND NOT (NEW.execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1') AND effect='Write' AND status IN ('AwaitingConfirmation','Confirmed'))) THEN RAISE EXCEPTION 'unresolved tool prevents completion'; END IF;
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='tool_invocation' THEN
   SELECT * INTO r FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.run_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'run missing'; END IF;
   IF TG_OP='INSERT' THEN
     IF c.status<>'Open' OR r.status<>'Running' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL OR
       (NEW.effect='Read' AND NEW.status<>'Prepared') OR (NEW.effect='Write' AND NEW.status NOT IN ('AwaitingConfirmation','Rejected')) OR (NEW.status='Rejected' AND NEW.error_code IS NULL) THEN RAISE EXCEPTION 'new invocation shape'; END IF;
     IF NEW.effect='Write' AND (EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.run_id AND effect='Write') OR
       EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'write admission blocked'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
       (to_jsonb(OLD)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'invocation payload/revision immutable'; END IF;
     IF NOT ((OLD.status='Prepared' AND NEW.status IN ('Executing','Rejected','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Confirmed','Expired','Rejected','Cancelled')) OR
       (OLD.status='Confirmed' AND NEW.status IN ('Executing','Expired','Rejected','Cancelled')) OR
       (OLD.status='Executing' AND NEW.status IN ('Succeeded','Rejected','Failed','Unknown')) OR
       (OLD.status='Unknown' AND NEW.status IN ('Succeeded','Rejected','Failed')) OR
       (OLD.status IN ('Executing','Unknown') AND NEW.status=OLD.status AND NEW.recovery_after IS DISTINCT FROM OLD.recovery_after)) THEN RAISE EXCEPTION 'invocation transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'invocation start immutable'; END IF;
     IF NEW.status='Executing' AND OLD.status<>'Executing' THEN
       IF NEW.effect='Write' AND r.execution_profile='PreviewOnlyV1' THEN RAISE EXCEPTION 'business dispatch disabled'; END IF;
       IF (r.status<>'Running' AND NOT (NEW.effect='Write' AND r.execution_profile='ConfirmedLessonActionsV1' AND r.status='Completed')) OR c.status<>'Open' OR NEW.started_at IS NULL THEN RAISE EXCEPTION 'dispatch run/start'; END IF;
       IF NEW.effect='Write' AND (NEW.expires_at<=clock_timestamp() OR EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id<>NEW.id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'dispatch expired/blocked'; END IF;
     END IF;
     IF NEW.status='Expired' AND NEW.expires_at>clock_timestamp() THEN RAISE EXCEPTION 'not yet expired'; END IF;
     IF NEW.effect='Write' AND NEW.status IN ('Confirmed','Executing') THEN
       PERFORM 1 FROM action_confirmation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND invocation_id=NEW.id AND confirmed_digest=NEW.action_digest AND confirmed_by_user_id=c.owner_user_id AND confirmed_at<NEW.expires_at;
       IF NOT FOUND THEN RAISE EXCEPTION 'exact confirmation required'; END IF;
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 RAISE EXCEPTION 'unknown guarded table';
END $$;

-- Confirmation table has no created_at; dedicated guard.


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261201100000_RejectedPreviewAudit', '10.0.15');

COMMIT;

START TRANSACTION;
-- A run may hold one confirmable preview. Attempts the owner refused are audit records: they neither count against that
-- limit nor are limited by it, so the assistant can propose another slot in the same answer and every refusal is kept.
CREATE OR REPLACE FUNCTION ai_guard() RETURNS trigger LANGUAGE plpgsql SET search_path = pg_catalog, public, pg_temp AS $$
DECLARE c conversation; r assistant_run; i tool_invocation; msg chat_message;
BEGIN
 IF TG_OP = 'DELETE' THEN
   RAISE EXCEPTION 'AI append-only/lifecycle rows: controlled erasure procedure required';
 END IF;
 IF NOT isfinite(NEW.created_at) AND TG_TABLE_NAME <> 'action_confirmation' THEN
   RAISE EXCEPTION 'finite creation time required';
 END IF;
 IF TG_TABLE_NAME = 'ai_model_deployment' THEN
   IF TG_OP='UPDATE' AND (to_jsonb(NEW)-'enabled') IS DISTINCT FROM (to_jsonb(OLD)-'enabled') THEN
     RAISE EXCEPTION 'deployment version immutable; create new version';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME = 'conversation' THEN
   IF TG_OP='INSERT' AND (NEW.revision<>1 OR NEW.status<>'Open') THEN RAISE EXCEPTION 'new conversation shape'; END IF;
   IF TG_OP='UPDATE' THEN
     IF (to_jsonb(NEW)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['title','status','revision','archived_at','archive_request_id','archive_expected_revision']) OR NEW.revision<>OLD.revision+1 THEN
       RAISE EXCEPTION 'conversation identity/revision immutable';
     END IF;
     IF OLD.status='Archived' OR NEW.status NOT IN ('Open','Archived') THEN RAISE EXCEPTION 'archive terminal'; END IF;
     IF NEW.status='Archived' AND EXISTS(SELECT 1 FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.id AND status IN ('Queued','Running','AwaitingConfirmation')) THEN
       RAISE EXCEPTION 'cancel active run before archive';
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 SELECT * INTO c FROM conversation WHERE school_id=NEW.school_id AND id=NEW.conversation_id FOR UPDATE;
 IF NOT FOUND THEN RAISE EXCEPTION 'conversation missing'; END IF;
 IF TG_TABLE_NAME='chat_message' THEN
   IF TG_OP='UPDATE' THEN RAISE EXCEPTION 'message append only'; END IF;
   IF c.status<>'Open' THEN RAISE EXCEPTION 'archived conversation'; END IF;
   IF NEW.sequence_no<>(SELECT COALESCE(MAX(sequence_no),0)+1 FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id) THEN
     RAISE EXCEPTION 'message sequence must be next';
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='assistant_run' THEN
   IF TG_OP='INSERT' THEN
     IF NEW.execution_profile<>c.execution_profile OR c.status<>'Open' OR NEW.status<>'Queued' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL THEN RAISE EXCEPTION 'new run shape'; END IF;
     PERFORM 1 FROM ai_model_deployment WHERE id=NEW.model_deployment_id AND enabled;
     IF NOT FOUND THEN RAISE EXCEPTION 'deployment disabled'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
        (to_jsonb(OLD)-ARRAY['status','revision','response_message_id','input_tokens','output_tokens','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'run identity/revision'; END IF;
     IF OLD.status IN ('Completed','Failed','Cancelled') THEN RAISE EXCEPTION 'run terminal'; END IF;
     IF NOT ((OLD.status='Queued' AND NEW.status IN ('Running','Failed','Cancelled')) OR
       (OLD.status='Running' AND NEW.status IN ('Running','AwaitingConfirmation','Completed','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Running','Failed','Cancelled'))) THEN RAISE EXCEPTION 'run transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'run start immutable'; END IF;
   END IF;
   SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id;
   IF NOT FOUND OR msg.role<>'User' THEN RAISE EXCEPTION 'run trigger must be User'; END IF;
   IF NEW.status IN ('Running','AwaitingConfirmation','Completed') AND NEW.started_at IS NULL THEN RAISE EXCEPTION 'run start required'; END IF;
   IF NEW.status='Completed' THEN
     SELECT * INTO msg FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.response_message_id;
     IF NOT FOUND OR msg.role<>'Assistant' THEN RAISE EXCEPTION 'run response must be Assistant'; END IF;
     IF msg.sequence_no <= (SELECT sequence_no FROM chat_message WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.trigger_message_id) THEN RAISE EXCEPTION 'response precedes trigger'; END IF;
     IF EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.id AND status NOT IN ('Succeeded','Rejected','Failed','Expired','Cancelled') AND NOT (NEW.execution_profile IN ('PreviewOnlyV1','ConfirmedLessonActionsV1') AND effect='Write' AND status IN ('AwaitingConfirmation','Confirmed'))) THEN RAISE EXCEPTION 'unresolved tool prevents completion'; END IF;
   END IF;
   RETURN NEW;
 END IF;
 IF TG_TABLE_NAME='tool_invocation' THEN
   SELECT * INTO r FROM assistant_run WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id=NEW.run_id;
   IF NOT FOUND THEN RAISE EXCEPTION 'run missing'; END IF;
   IF TG_OP='INSERT' THEN
     IF c.status<>'Open' OR r.status<>'Running' OR NEW.revision<>1 OR NEW.started_at IS NOT NULL OR
       (NEW.effect='Read' AND NEW.status<>'Prepared') OR (NEW.effect='Write' AND NEW.status NOT IN ('AwaitingConfirmation','Rejected')) OR (NEW.status='Rejected' AND NEW.error_code IS NULL) THEN RAISE EXCEPTION 'new invocation shape'; END IF;
     IF NEW.effect='Write' AND (EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND run_id=NEW.run_id AND effect='Write' AND status<>'Rejected' AND NEW.status<>'Rejected') OR
       EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'write admission blocked'; END IF;
   ELSE
     IF (to_jsonb(NEW)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) IS DISTINCT FROM
       (to_jsonb(OLD)-ARRAY['status','revision','result_reference','result_summary','error_code','started_at','finished_at','recovery_after']) OR NEW.revision<>OLD.revision+1 THEN RAISE EXCEPTION 'invocation payload/revision immutable'; END IF;
     IF NOT ((OLD.status='Prepared' AND NEW.status IN ('Executing','Rejected','Failed','Cancelled')) OR
       (OLD.status='AwaitingConfirmation' AND NEW.status IN ('Confirmed','Expired','Rejected','Cancelled')) OR
       (OLD.status='Confirmed' AND NEW.status IN ('Executing','Expired','Rejected','Cancelled')) OR
       (OLD.status='Executing' AND NEW.status IN ('Succeeded','Rejected','Failed','Unknown')) OR
       (OLD.status='Unknown' AND NEW.status IN ('Succeeded','Rejected','Failed')) OR
       (OLD.status IN ('Executing','Unknown') AND NEW.status=OLD.status AND NEW.recovery_after IS DISTINCT FROM OLD.recovery_after)) THEN RAISE EXCEPTION 'invocation transition'; END IF;
     IF OLD.started_at IS NOT NULL AND NEW.started_at IS DISTINCT FROM OLD.started_at THEN RAISE EXCEPTION 'invocation start immutable'; END IF;
     IF NEW.status='Executing' AND OLD.status<>'Executing' THEN
       IF NEW.effect='Write' AND r.execution_profile='PreviewOnlyV1' THEN RAISE EXCEPTION 'business dispatch disabled'; END IF;
       IF (r.status<>'Running' AND NOT (NEW.effect='Write' AND r.execution_profile='ConfirmedLessonActionsV1' AND r.status='Completed')) OR c.status<>'Open' OR NEW.started_at IS NULL THEN RAISE EXCEPTION 'dispatch run/start'; END IF;
       IF NEW.effect='Write' AND (NEW.expires_at<=clock_timestamp() OR EXISTS(SELECT 1 FROM tool_invocation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND id<>NEW.id AND effect='Write' AND status IN ('Executing','Unknown'))) THEN RAISE EXCEPTION 'dispatch expired/blocked'; END IF;
     END IF;
     IF NEW.status='Expired' AND NEW.expires_at>clock_timestamp() THEN RAISE EXCEPTION 'not yet expired'; END IF;
     IF NEW.effect='Write' AND NEW.status IN ('Confirmed','Executing') THEN
       PERFORM 1 FROM action_confirmation WHERE school_id=NEW.school_id AND conversation_id=NEW.conversation_id AND invocation_id=NEW.id AND confirmed_digest=NEW.action_digest AND confirmed_by_user_id=c.owner_user_id AND confirmed_at<NEW.expires_at;
       IF NOT FOUND THEN RAISE EXCEPTION 'exact confirmation required'; END IF;
     END IF;
   END IF;
   RETURN NEW;
 END IF;
 RAISE EXCEPTION 'unknown guarded table';
END $$;

-- Confirmation table has no created_at; dedicated guard.


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261201110000_RefusedPreviewRetry', '10.0.15');

COMMIT;

START TRANSACTION;
-- AC-052: the audit is read page by page and narrowed by outcome, tool or one operation; nothing new is disclosed.
CREATE FUNCTION chat_audit_page(request_school uuid,request_limit int,request_before timestamptz,request_outcome text,request_tool text,request_operation uuid)
RETURNS TABLE(operation_id uuid,tool text,outcome text,recorded_at timestamptz,actor_user_id uuid,channel text,request_digest text,
              requested_at timestamptz,confirmed_by_user_id uuid,confirmed_at timestamptz,error_code text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT i.operation_id,i.tool_name::text,i.status::text,COALESCE(c.confirmed_at,i.created_at),v.owner_user_id,'MCP'::text,i.action_digest::text,
        i.created_at,c.confirmed_by_user_id,c.confirmed_at,i.error_code::text
 FROM public.tool_invocation i
 JOIN public.conversation v ON (v.school_id,v.id)=(i.school_id,i.conversation_id)
 LEFT JOIN public.action_confirmation c ON (c.school_id,c.conversation_id,c.invocation_id)=(i.school_id,i.conversation_id,i.id)
 WHERE i.school_id=request_school AND i.effect='Write'
   AND (request_before IS NULL OR i.created_at<request_before)
   AND (request_outcome IS NULL OR i.status::text=request_outcome)
   AND (request_tool IS NULL OR i.tool_name::text=request_tool)
   AND (request_operation IS NULL OR i.operation_id=request_operation)
 ORDER BY i.created_at DESC,i.id DESC LIMIT greatest(0,least(request_limit,100))
$$;
REVOKE ALL ON FUNCTION chat_audit_page(uuid,int,timestamptz,text,text,uuid) FROM PUBLIC;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='vairas_chat_runtime') THEN GRANT EXECUTE ON FUNCTION chat_audit_page(uuid,int,timestamptz,text,text,uuid) TO vairas_chat_runtime; END IF;
END $$;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261201160000_AuditPage', '10.0.15');

COMMIT;

START TRANSACTION;
-- AC-052: the page boundary is the pair (requested_at, operation_id), so entries requested at the same instant as the
-- last one shown are not skipped.
DROP FUNCTION chat_audit_page(uuid,int,timestamptz,text,text,uuid);
CREATE FUNCTION chat_audit_page(request_school uuid,request_limit int,request_before timestamptz,request_before_operation uuid,request_outcome text,request_tool text,request_operation uuid)
RETURNS TABLE(operation_id uuid,tool text,outcome text,recorded_at timestamptz,actor_user_id uuid,channel text,request_digest text,
              requested_at timestamptz,confirmed_by_user_id uuid,confirmed_at timestamptz,error_code text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
 SELECT i.operation_id,i.tool_name::text,i.status::text,COALESCE(c.confirmed_at,i.created_at),v.owner_user_id,'MCP'::text,i.action_digest::text,
        i.created_at,c.confirmed_by_user_id,c.confirmed_at,i.error_code::text
 FROM public.tool_invocation i
 JOIN public.conversation v ON (v.school_id,v.id)=(i.school_id,i.conversation_id)
 LEFT JOIN public.action_confirmation c ON (c.school_id,c.conversation_id,c.invocation_id)=(i.school_id,i.conversation_id,i.id)
 WHERE i.school_id=request_school AND i.effect='Write'
   AND (request_before IS NULL
        OR i.created_at<request_before
        OR (request_before_operation IS NOT NULL AND i.created_at=request_before AND i.operation_id<request_before_operation))
   AND (request_outcome IS NULL OR i.status::text=request_outcome)
   AND (request_tool IS NULL OR i.tool_name::text=request_tool)
   AND (request_operation IS NULL OR i.operation_id=request_operation)
 ORDER BY i.created_at DESC,i.operation_id DESC LIMIT greatest(0,least(request_limit,100))
$$;
REVOKE ALL ON FUNCTION chat_audit_page(uuid,int,timestamptz,uuid,text,text,uuid) FROM PUBLIC;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='vairas_chat_runtime') THEN GRANT EXECUTE ON FUNCTION chat_audit_page(uuid,int,timestamptz,uuid,text,text,uuid) TO vairas_chat_runtime; END IF;
END $$;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261202100000_AuditPageCursor', '10.0.15');

COMMIT;

START TRANSACTION;
-- The five enum columns become text holding the same label, and the enum types are dropped. The labels already
-- are the C# names of the values, so every column converts by a plain cast and no row is rewritten by hand.
--
-- PostgreSQL stores a check constraint or the predicate of a partial index with a cast to the enum type, so the
-- eight constraints and three indexes that compare such a column with a label are dropped first and created
-- again afterwards with the same text. The trigger functions and the SQL functions compare the columns with
-- plain literals or cast them to text; they work with either type and are not touched.

DROP INDEX one_active_run;
DROP INDEX one_active_preview;
DROP INDEX pending_lesson_recovery;

ALTER TABLE conversation
  DROP CONSTRAINT conversation_archive_shape,
  DROP CONSTRAINT conversation_archive_request_ck;
ALTER TABLE chat_message
  DROP CONSTRAINT message_request_role;
ALTER TABLE assistant_run
  DROP CONSTRAINT run_response_shape,
  DROP CONSTRAINT run_finished_shape;
ALTER TABLE tool_invocation
  DROP CONSTRAINT invocation_effect_shape,
  DROP CONSTRAINT invocation_effect_status,
  DROP CONSTRAINT invocation_finished_shape;

ALTER TABLE conversation ALTER COLUMN status TYPE text USING status::text;
ALTER TABLE chat_message ALTER COLUMN role TYPE text USING role::text;
ALTER TABLE assistant_run ALTER COLUMN status TYPE text USING status::text;
ALTER TABLE tool_invocation
  ALTER COLUMN effect TYPE text USING effect::text,
  ALTER COLUMN status TYPE text USING status::text;

ALTER TABLE conversation
  ADD CONSTRAINT conversation_archive_shape CHECK ((status = 'Archived') = (archived_at IS NOT NULL)),
  ADD CONSTRAINT conversation_archive_request_ck CHECK (
    (archive_request_id IS NULL AND archive_expected_revision IS NULL)
    OR (archive_request_id IS NOT NULL AND archive_expected_revision IS NOT NULL AND archive_expected_revision > 0 AND status = 'Archived'));
ALTER TABLE chat_message
  ADD CONSTRAINT message_request_role CHECK ((role = 'User') = (client_request_id IS NOT NULL));
ALTER TABLE assistant_run
  ADD CONSTRAINT run_response_shape CHECK ((status = 'Completed') = (response_message_id IS NOT NULL)),
  ADD CONSTRAINT run_finished_shape CHECK ((status IN ('Completed','Failed','Cancelled')) = (finished_at IS NOT NULL));
ALTER TABLE tool_invocation
  ADD CONSTRAINT invocation_effect_shape CHECK (
    (effect = 'Write' AND preview IS NOT NULL AND expected_source_revisions IS NOT NULL AND action_digest IS NOT NULL AND action_digest ~ '^[0-9a-f]{64}$' AND expires_at IS NOT NULL AND expires_at > created_at)
    OR (effect = 'Read' AND preview IS NULL AND action_digest IS NULL AND expires_at IS NULL)),
  ADD CONSTRAINT invocation_effect_status CHECK (
    (effect = 'Read' AND status NOT IN ('AwaitingConfirmation','Confirmed','Expired'))
    OR (effect = 'Write' AND status <> 'Prepared')),
  ADD CONSTRAINT invocation_finished_shape CHECK ((status IN ('Succeeded','Rejected','Failed','Expired','Cancelled')) = (finished_at IS NOT NULL));

CREATE UNIQUE INDEX one_active_run ON assistant_run (school_id, conversation_id)
  WHERE status IN ('Queued','Running','AwaitingConfirmation');
CREATE UNIQUE INDEX one_active_preview ON tool_invocation (school_id, conversation_id)
  WHERE effect = 'Write' AND status IN ('AwaitingConfirmation','Confirmed');
CREATE INDEX pending_lesson_recovery ON tool_invocation (recovery_after, started_at)
  WHERE effect = 'Write' AND status IN ('Executing','Unknown');

DROP TYPE conversation_status;
DROP TYPE message_role;
DROP TYPE run_status;
DROP TYPE tool_effect;
DROP TYPE invocation_status;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261226001343_EnumsAsText', '10.0.15');

COMMIT;

START TRANSACTION;
-- An idempotency key belongs to one request of a person, in whichever school it was used. Row-level security shows a
-- person only the conversations of the current school, so the service asks these functions whether the key is
-- already taken. The lock makes two requests with the same key wait for each other, also when they name different
-- schools; it lasts until the transaction of the caller ends.
CREATE FUNCTION chat_creation_key_used(request_user uuid,request_key uuid) RETURNS boolean
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
BEGIN
 PERFORM pg_advisory_xact_lock(hashtextextended('creation:'||request_user::text||':'||request_key::text,0));
 RETURN EXISTS(SELECT 1 FROM public.conversation WHERE owner_user_id=request_user AND creation_request_id=request_key);
END $$;
CREATE FUNCTION chat_archive_key_used(request_user uuid,request_key uuid) RETURNS boolean
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path=pg_catalog,public AS $$
BEGIN
 PERFORM pg_advisory_xact_lock(hashtextextended('archive:'||request_user::text||':'||request_key::text,0));
 RETURN EXISTS(SELECT 1 FROM public.conversation WHERE owner_user_id=request_user AND archive_request_id=request_key);
END $$;
REVOKE ALL ON FUNCTION chat_creation_key_used(uuid,uuid),chat_archive_key_used(uuid,uuid) FROM PUBLIC;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='vairas_chat_runtime') THEN GRANT EXECUTE ON FUNCTION chat_creation_key_used(uuid,uuid),chat_archive_key_used(uuid,uuid) TO vairas_chat_runtime; END IF;
END $$;


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261226114246_RequestKeyLookup', '10.0.15');

COMMIT;

START TRANSACTION;
-- The role of a message is text holding the C# name of the value. The other four vocabularies are already limited by
-- constraints and by ai_guard; the role was limited only by its enum type, which no longer exists.
ALTER TABLE chat_message ADD CONSTRAINT message_role_known CHECK (role IN ('User','Assistant'));


INSERT INTO "__EFMigrationsHistory" ("MigrationId", "ProductVersion")
VALUES ('20261226114252_MessageRoleCheck', '10.0.15');

COMMIT;
