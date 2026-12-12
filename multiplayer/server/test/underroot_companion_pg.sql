-- Runs only against a disposable PostgreSQL fixture.
INSERT INTO public.player_accounts(account_id) VALUES
 ('00000000-0000-0000-0000-000000000001'),('00000000-0000-0000-0000-000000000002');
INSERT INTO public.player_characters(character_id,account_id,handle,calling) VALUES
 ('00000000-0000-0000-0000-000000000011','00000000-0000-0000-0000-000000000001','SurveyOne','bow'),
 ('00000000-0000-0000-0000-000000000012','00000000-0000-0000-0000-000000000001','SurveyAlt','bow'),
 ('00000000-0000-0000-0000-000000000021','00000000-0000-0000-0000-000000000002','SurveyOther','bow');
INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter)
 SELECT character_id::text,account_id::text,'survey-a',0,'underroot_lumenwater',755,409,true FROM public.player_characters;
CREATE FUNCTION travel_qa.test_companion_rollback() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
 IF NEW.request_id='force_rollback' THEN RAISE EXCEPTION 'fixture receipt rollback'; END IF;
 RETURN NEW;
END $$;
CREATE TRIGGER test_companion_rollback BEFORE INSERT ON travel_qa.companion_receipts FOR EACH ROW EXECUTE FUNCTION travel_qa.test_companion_rollback();
DO $$
DECLARE a text:='00000000-0000-0000-0000-000000000001'; b text:='00000000-0000-0000-0000-000000000002';
 c text:='00000000-0000-0000-0000-000000000011'; alt text:='00000000-0000-0000-0000-000000000012'; other text:='00000000-0000-0000-0000-000000000021';
 r jsonb; n record; rev bigint:=0; checks int:=0;
BEGIN
 IF has_table_privilege('travel_worker','travel_qa.companion_ownership','INSERT') OR has_table_privilege('authenticated','travel_qa.field_observations','INSERT') OR has_function_privilege('authenticated','travel_qa.companion_action(text,text,text,bigint,text,text,text)','EXECUTE') OR has_function_privilege('travel_worker','travel_qa.companion_view(text,jsonb)','EXECUTE') THEN RAISE EXCEPTION 'unsafe grants'; END IF; checks:=checks+4;
 r:=travel_qa.companion_action(a,c,'survey-a',0,'first','state','');
 IF r->'companion_state' IS DISTINCT FROM '{"scope":"verified_character","observations":[],"owned":[]}'::jsonb THEN RAISE EXCEPTION 'empty state %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',0,'claim1','befriend','chorling:gleamcoil');
 IF r->>'code' IS DISTINCT FROM 'notes_required' THEN RAISE EXCEPTION 'unearned ownership %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',0,'fake','observe','not_real');
 IF r->>'code' IS DISTINCT FROM 'invalid_target' THEN RAISE EXCEPTION 'unknown note %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',0,'remote','observe','spring');
 IF r->>'code' IS DISTINCT FROM 'out_of_range' THEN RAISE EXCEPTION 'remote note %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(b,c,'survey-a',0,'cross','state','');
 IF r->>'code' IS DISTINCT FROM 'unauthorized' THEN RAISE EXCEPTION 'cross account %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-b',0,'crossinst','state','');
 IF r->>'code' IS DISTINCT FROM 'unauthorized' THEN RAISE EXCEPTION 'cross instance %',r; END IF; checks:=checks+1;
 FOR n IN SELECT * FROM (VALUES
  ('spring',750.,396.),('waterline',744.,404.),('shell_imprint',755.,409.),('root_span',762.,397.5),('survey_post',738.,395.),('weathered_mark',745.,392.),('fungal_bank',738.,405.),('stone_vista',764.,407.),('reed_notch',735.,409.),('silt_measure',756.,393.)) v(note,x,z)
 LOOP
  -- Test fixture places characters at authored points; action itself has no position input.
  UPDATE travel_qa.characters SET x=n.x,z=n.z WHERE character_id=c;
  r:=travel_qa.companion_action(a,c,'survey-a',rev,'note_'||rev,'observe',n.note);
  IF r->>'ok' IS DISTINCT FROM 'true' OR (r->>'revision')::int<>rev+1 OR NOT (r->'companion_state'->'observations' ? n.note) THEN RAISE EXCEPTION 'observe %: %',n.note,r; END IF; checks:=checks+1;
  r:=travel_qa.companion_action(a,c,'survey-a',rev,'note_'||rev,'observe',n.note);
  IF r->>'replayed' IS DISTINCT FROM 'true' OR (r->>'revision')::int<>rev+1 THEN RAISE EXCEPTION 'replay %',r; END IF; checks:=checks+1;
  r:=travel_qa.companion_action(a,c,'survey-a',rev+1,'duplicate_'||rev,'observe',n.note);
  IF r->>'code' IS DISTINCT FROM 'already_recorded' THEN RAISE EXCEPTION 'duplicate %',r; END IF; checks:=checks+1;
  rev:=rev+1;
 END LOOP;
 UPDATE travel_qa.characters SET x=755,z=409 WHERE character_id=c;
 r:=travel_qa.companion_action(a,c,'survey-a',10,'befriend_g','befriend','chorling:gleamcoil');
 IF r->>'ok' IS DISTINCT FROM 'true' OR NOT (r->'companion_state'->'owned' ? 'chorling:gleamcoil') OR (r->>'revision')::int<>11 THEN RAISE EXCEPTION 'gleamcoil %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',10,'befriend_g','befriend','chorling:gleamcoil');
 IF r->>'replayed' IS DISTINCT FROM 'true' OR (r->>'revision')::int<>11 THEN RAISE EXCEPTION 'claim replay %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',11,'other_request','befriend','chorling:gleamcoil');
 IF r->>'code' IS DISTINCT FROM 'already_recorded' THEN RAISE EXCEPTION 'claim duplicate %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',11,'befriend_g','befriend','chorling:gleamcoil');
 IF r->>'code' IS DISTINCT FROM 'request_id_conflict' THEN RAISE EXCEPTION 'receipt conflict %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,c,'survey-a',10,'stale_request','befriend','chorling:gleamcoil');
 IF r->>'code' IS DISTINCT FROM 'stale_revision' THEN RAISE EXCEPTION 'stale claim %',r; END IF; checks:=checks+1;
 UPDATE travel_qa.characters SET x=745,z=392 WHERE character_id=c;
 r:=travel_qa.companion_action(a,c,'survey-a',11,'befriend_w','befriend','chorling:wayroot');
 IF r->>'ok' IS DISTINCT FROM 'true' OR jsonb_array_length(r->'companion_state'->'owned')<>2 OR (r->>'revision')::int<>12 THEN RAISE EXCEPTION 'wayroot %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(a,alt,'survey-a',0,'alt','state','');
 IF r->'companion_state'->'owned' IS DISTINCT FROM '[]'::jsonb OR r->'companion_state'->'observations' IS DISTINCT FROM '[]'::jsonb THEN RAISE EXCEPTION 'same account character leakage %',r; END IF; checks:=checks+1;
 r:=travel_qa.companion_action(b,other,'survey-a',0,'other','state','');
 IF r->'companion_state'->'owned' IS DISTINCT FROM '[]'::jsonb THEN RAISE EXCEPTION 'other leakage %',r; END IF; checks:=checks+1;
 UPDATE public.player_accounts SET status='suspended' WHERE account_id=a::uuid;
 r:=travel_qa.companion_action(a,c,'survey-a',12,'suspended','state','');
 IF r->>'code' IS DISTINCT FROM 'unauthorized' THEN RAISE EXCEPTION 'suspended %',r; END IF; checks:=checks+1;
 UPDATE public.player_accounts SET status='active' WHERE account_id=a::uuid;
 IF (SELECT count(*) FROM travel_qa.companion_ownership)<>2 OR (SELECT count(*) FROM travel_qa.field_observations)<>10 OR (SELECT count(*) FROM travel_qa.companion_receipts)<>12 OR EXISTS(SELECT 1 FROM public.character_inventory) OR EXISTS(SELECT 1 FROM public.character_quests) THEN RAISE EXCEPTION 'ledger cardinality or mainland mutation'; END IF; checks:=checks+5;
 BEGIN
  PERFORM travel_qa.companion_action(a,alt,'survey-a',0,'force_rollback','observe','shell_imprint');
  RAISE EXCEPTION 'expected forced receipt rollback';
 EXCEPTION WHEN OTHERS THEN
  IF SQLERRM IS DISTINCT FROM 'fixture receipt rollback' THEN RAISE; END IF;
 END;
 IF EXISTS(SELECT 1 FROM travel_qa.field_observations WHERE character_id=alt) OR (SELECT revision FROM travel_qa.characters WHERE character_id=alt)<>0 OR EXISTS(SELECT 1 FROM travel_qa.companion_receipts WHERE character_id=alt) THEN RAISE EXCEPTION 'partial rollback'; END IF; checks:=checks+3;
 RAISE NOTICE 'COMPANION_PG % checks, 0 failures',checks;
END $$;
DROP TRIGGER test_companion_rollback ON travel_qa.companion_receipts;
DROP FUNCTION travel_qa.test_companion_rollback();
SET ROLE travel_worker;
SELECT travel_qa.companion_action('00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000011','survey-a',12,'verified','state','')->'companion_state'->'owned';
RESET ROLE;
