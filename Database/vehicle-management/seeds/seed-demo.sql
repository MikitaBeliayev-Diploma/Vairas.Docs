-- Command names are the ones the service writes: CreateVehicle, ReplaceTeacherAssignments, Reactivate.
-- No maintenance rows: fleet maintenance is outside the product scope and the table is reserved.
DO $demo$
DECLARE t int; s uuid; b uuid; v uuid; teacher uuid; actor uuid; membership uuid;
        suffix text;
BEGIN
 IF current_setting('vairas.demo',true) IS DISTINCT FROM 'on' THEN
   RAISE EXCEPTION 'Demo seed requires SET vairas.demo = on';
 END IF;
 FOR t IN 1..2 LOOP
  suffix := lpad(t::text,12,'0');
  s := ('10000000-0000-0000-0000-'||suffix)::uuid;
  b := ('60000000-0000-0000-0000-'||suffix)::uuid;
  v := ('80000000-0000-0000-0000-'||suffix)::uuid;
  teacher := ('70000000-0000-0000-0000-'||suffix)::uuid;
  actor := ('30000000-0000-0000-0000-'||suffix)::uuid;
  membership := ('82000000-0000-0000-0000-'||suffix)::uuid;
   
  IF EXISTS (SELECT 1 FROM vehicle WHERE vehicle_id=v) THEN CONTINUE; END IF;
  INSERT INTO vehicle(vehicle_id,school_id,branch_id,registration_country_code,
   registration_number,manufacturer,model,manufacture_year,transmission,status,
   revision,created_at,updated_at)
  VALUES(v,s,b,'LT','DEMO-'||t,'Synthetic','Training vehicle '||t,2025,'Manual',
   'Inactive',1,'2029-01-01 08:00Z','2029-01-01 08:00Z');
  INSERT INTO vehicle_supported_category VALUES(v,s,'B');
  INSERT INTO vehicle_operation(operation_id,school_id,vehicle_id,actor_user_id,
   channel,command_name,request_fingerprint,resulting_vehicle_revision,recorded_at)
  VALUES(('8a000000-0000-0000-0000-'||suffix)::uuid,s,v,actor,'Web','CreateVehicle',
   repeat('a',64),1,'2029-01-01 08:00Z');
  INSERT INTO vehicle_teacher_assignment VALUES(v,s,teacher,membership,'2029-01-01 08:01Z');
  UPDATE vehicle SET revision=2,updated_at='2029-01-01 08:01Z' WHERE vehicle_id=v;
  INSERT INTO vehicle_operation(operation_id,school_id,vehicle_id,actor_user_id,
   channel,command_name,request_fingerprint,expected_vehicle_revision,
   resulting_vehicle_revision,recorded_at)
  VALUES(('8b000000-0000-0000-0000-'||suffix)::uuid,s,v,actor,'Web','ReplaceTeacherAssignments',
   repeat('b',64),1,2,'2029-01-01 08:01Z');
  UPDATE vehicle SET status='Active',revision=3,updated_at='2029-01-01 08:02Z' WHERE vehicle_id=v;
  INSERT INTO vehicle_operation(operation_id,school_id,vehicle_id,actor_user_id,
   channel,command_name,request_fingerprint,expected_vehicle_revision,
   resulting_vehicle_revision,recorded_at)
  VALUES(('8c000000-0000-0000-0000-'||suffix)::uuid,s,v,actor,'Web','Reactivate',
   repeat('c',64),2,3,'2029-01-01 08:02Z');
 END LOOP;
END $demo$;
