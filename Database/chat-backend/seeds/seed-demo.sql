-- Synthetic demonstration data for an isolated demo database only.
--   psql "$MIGRATION_DSN" -v ON_ERROR_STOP=1 -c "SET vairas.demo = on" -f seeds/seed-demo.sql
-- One learner asks a question (a read), one administrator prepares a lesson move and confirms it.
-- Rows go through the same guarded life cycle as in the service: the triggers accept only legal steps.
DO $demo$
DECLARE
  school uuid := '11111111-1111-4111-8111-111111111111';
  learner uuid := '22222222-2222-4222-8222-222222222201';
  administrator uuid := '22222222-2222-4222-8222-222222222202';
  deployment uuid := '33333333-3333-4333-8333-333333333301';
  talk uuid := '44444444-4444-4444-8444-444444444401';
  change uuid := '44444444-4444-4444-8444-444444444402';
  digest text := repeat('ab', 32);
  t timestamptz := '2026-11-30T09:00:00Z';
BEGIN
  IF coalesce(current_setting('vairas.demo', true), '') <> 'on' THEN
    RAISE EXCEPTION 'Demo seed refused: run it only in an isolated demo database with SET vairas.demo = on';
  END IF;
  IF EXISTS (SELECT 1 FROM conversation WHERE school_id = school AND id = talk) THEN
    RAISE NOTICE 'Demo seed already applied'; RETURN;
  END IF;

  INSERT INTO ai_model_deployment(id, provider, model_name, model_version, deployment_name, region, endpoint_config_key, credential_secret_ref, configuration_version, enabled, created_at)
  VALUES (deployment, 'AzureOpenAI', 'synthetic-demo-model', '1', 'synthetic-demo', 'demo', 'Model:Endpoint', 'Model:Credential', 1, true, t);

  -- 1. A learner reads the schedule: one user message, one run, one read tool call, one answer.
  INSERT INTO conversation(school_id, id, owner_user_id, title, status, revision, created_at, creation_request_id, access_stamp, execution_profile)
  VALUES (school, talk, learner, 'My lessons', 'Open', 1, t, '55555555-5555-4555-8555-555555555501', repeat('0', 64), 'PreviewOnlyV1');
  INSERT INTO chat_message(school_id, conversation_id, id, sequence_no, role, content, client_request_id, created_at)
  VALUES (school, talk, '66666666-6666-4666-8666-666666666601', 1, 'User', 'What lessons do I have this week?', '55555555-5555-4555-8555-555555555511', t + interval '1 second');
  INSERT INTO assistant_run(school_id, conversation_id, id, trigger_message_id, attempt_no, model_deployment_id, prompt_version, status, revision, created_at, execution_profile, deadline_at)
  VALUES (school, talk, '77777777-7777-4777-8777-777777777701', '66666666-6666-4666-8666-666666666601', 1, deployment, 'chat-prompt/2', 'Queued', 1, t + interval '1 second', 'PreviewOnlyV1', t + interval '61 seconds');
  UPDATE assistant_run SET status = 'Running', started_at = t + interval '1 second', revision = 2 WHERE id = '77777777-7777-4777-8777-777777777701';
  INSERT INTO tool_invocation(school_id, conversation_id, id, run_id, sequence_no, tool_name, tool_contract_version, effect, target_context, canonical_arguments, operation_id, status, revision, created_at)
  VALUES (school, talk, '88888888-8888-4888-8888-888888888801', '77777777-7777-4777-8777-777777777701', 1, 'get_my_lessons', 'chat-tools/1', 'Read', 'scheduling',
          '{"from":"2026-11-30T00:00:00.0000000+00:00","to":"2026-12-07T00:00:00.0000000+00:00"}', '99999999-9999-4999-8999-999999999901', 'Prepared', 1, t + interval '2 seconds');
  UPDATE tool_invocation SET status = 'Executing', started_at = t + interval '2 seconds', revision = 2 WHERE id = '88888888-8888-4888-8888-888888888801';
  UPDATE tool_invocation SET status = 'Succeeded', finished_at = t + interval '3 seconds', revision = 3 WHERE id = '88888888-8888-4888-8888-888888888801';
  INSERT INTO chat_message(school_id, conversation_id, id, sequence_no, role, content, created_at)
  VALUES (school, talk, '66666666-6666-4666-8666-666666666602', 2, 'Assistant', 'You have one practical lesson on 3 December, 13:00–13:45 UTC, status Scheduled. I looked at the next 7 days.', t + interval '4 seconds');
  UPDATE assistant_run SET status = 'Completed', response_message_id = '66666666-6666-4666-8666-666666666602', finished_at = t + interval '4 seconds', input_tokens = 812, output_tokens = 41, revision = 3
  WHERE id = '77777777-7777-4777-8777-777777777701';

  -- 2. An administrator prepares a move and confirms exactly that preview.
  INSERT INTO conversation(school_id, id, owner_user_id, title, status, revision, created_at, creation_request_id, access_stamp, execution_profile)
  VALUES (school, change, administrator, 'Move a lesson', 'Open', 1, t + interval '1 minute', '55555555-5555-4555-8555-555555555502', repeat('0', 64), 'PreviewOnlyV1');
  INSERT INTO chat_message(school_id, conversation_id, id, sequence_no, role, content, client_request_id, created_at)
  VALUES (school, change, '66666666-6666-4666-8666-666666666611', 1, 'User', 'Move the lesson on 3 December to 15:00, the learner asked for a later time.', '55555555-5555-4555-8555-555555555512', t + interval '61 seconds');
  INSERT INTO assistant_run(school_id, conversation_id, id, trigger_message_id, attempt_no, model_deployment_id, prompt_version, status, revision, created_at, execution_profile, deadline_at)
  VALUES (school, change, '77777777-7777-4777-8777-777777777711', '66666666-6666-4666-8666-666666666611', 1, deployment, 'chat-prompt/2', 'Queued', 1, t + interval '61 seconds', 'PreviewOnlyV1', t + interval '121 seconds');
  UPDATE assistant_run SET status = 'Running', started_at = t + interval '61 seconds', revision = 2 WHERE id = '77777777-7777-4777-8777-777777777711';
  INSERT INTO tool_invocation(school_id, conversation_id, id, run_id, sequence_no, tool_name, tool_contract_version, effect, target_context, canonical_arguments, preview, expected_source_revisions,
                              action_digest, expires_at, operation_id, status, revision, created_at)
  VALUES (school, change, '88888888-8888-4888-8888-888888888811', '77777777-7777-4777-8777-777777777711', 1, 'preview_lesson_rescheduling', 'chat-tools/1', 'Write', 'scheduling',
          '{"lessonId":"aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa01","enrollmentId":"bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb01","expectedVersion":1,"startsAt":"2026-12-03T15:00:00.0000000+00:00","endsAt":"2026-12-03T15:45:00.0000000+00:00","reason":"The learner asked for a later time."}',
          '{"startsAt":"2026-12-03T15:00:00Z","endsAt":"2026-12-03T15:45:00Z","notice":"Advisory preview; no reservation or business change."}',
          '{"schoolRevision":7,"lessonRevision":1}', digest, clock_timestamp() + interval '5 minutes', '99999999-9999-4999-8999-999999999911', 'AwaitingConfirmation', 1, t + interval '62 seconds');
  INSERT INTO chat_message(school_id, conversation_id, id, sequence_no, role, content, created_at)
  VALUES (school, change, '66666666-6666-4666-8666-666666666612', 2, 'Assistant', 'I prepared a move to 15:00–15:45 UTC. Nothing has changed yet — please check the confirmation card.', t + interval '63 seconds');
  UPDATE assistant_run SET status = 'Completed', response_message_id = '66666666-6666-4666-8666-666666666612', finished_at = t + interval '63 seconds', input_tokens = 955, output_tokens = 38, revision = 3
  WHERE id = '77777777-7777-4777-8777-777777777711';
  -- The confirmation and the status change commit together (deferred constraint trigger).
  INSERT INTO action_confirmation(school_id, conversation_id, invocation_id, confirmed_by_user_id, confirmed_digest, confirmed_at)
  VALUES (school, change, '88888888-8888-4888-8888-888888888811', administrator, digest, clock_timestamp());
  UPDATE tool_invocation SET status = 'Confirmed', revision = 2 WHERE id = '88888888-8888-4888-8888-888888888811';
END $demo$;
