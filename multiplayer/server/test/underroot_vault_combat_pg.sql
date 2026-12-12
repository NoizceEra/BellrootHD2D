-- Disposable deterministic-clock fixture; no production data.
-- Direct placement and clock adjustment isolate runtime strike and geometry
-- contracts. Actual walked journeys are tested by the separate native pair.
DO $$
DECLARE k record; a uuid; b uuid; ca uuid; cb uuid; run text; stage int; i int; hits int; checks int:=0;
 rev bigint; out jsonb; t text; x0 float8; z0 float8; maxhp int; beforehp int; expected int;
BEGIN
 FOR k IN SELECT * FROM (VALUES ('bow',10,7.0),('bellstaff',12,6.0),('hammer',19,2.6),('blades',15,2.5),('windhook',13,4.0)) v(kit,damage,reach)
 LOOP
  a:=gen_random_uuid();b:=gen_random_uuid();ca:=gen_random_uuid();cb:=gen_random_uuid();run:='matrix-'||k.kit;
  INSERT INTO public.player_accounts(account_id) VALUES(a),(b);
  INSERT INTO public.player_characters(character_id,account_id,handle,calling) VALUES(ca,a,'A_'||k.kit,k.kit),(cb,b,'B_'||k.kit,k.kit);
  INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES
   (ca::text,a::text,run,0,'underroot_vault',1138,405,true,'["boot","accord_ledger","memorial_register","annex_index"]'),
   (cb::text,b::text,run,0,'underroot_vault',1138,405,true,'["boot","accord_ledger","memorial_register","annex_index"]');
  INSERT INTO travel_qa.vault_runs(instance_id,expires_at,next_cast_at) VALUES(run,now()+interval '1 hour',now()+interval '1 hour');
  INSERT INTO travel_qa.vault_members(instance_id,account_id,character_id) VALUES(run,a::text,ca::text),(run,b::text,cb::text);
  out:=travel_qa.vault_action(a::text,ca::text,run,0,'consent_a','consent','');
  IF out->>'ok' IS DISTINCT FROM 'true' THEN RAISE EXCEPTION 'consent a %',out; END IF; checks:=checks+1;
  out:=travel_qa.vault_action(a::text,ca::text,run,1,'solo_strike','strike','vault_listener');
  IF out->>'code' IS DISTINCT FROM 'consent_required' THEN RAISE EXCEPTION 'solo attack %',out; END IF; checks:=checks+1;
  out:=travel_qa.vault_action(b::text,cb::text,run,0,'consent_b','consent','');
  IF out->'vault_state'->>'ready' IS DISTINCT FROM 'true' THEN RAISE EXCEPTION 'consent b %',out; END IF; checks:=checks+1;
  UPDATE travel_qa.vault_members SET last_seen_at=NULL WHERE character_id=cb::text;
  rev:=1;
  FOR stage IN 0..2 LOOP
   CASE stage WHEN 0 THEN t:='vault_listener';x0:=1138;z0:=405;maxhp:=48;
    WHEN 1 THEN t:='vault_relay';x0:=1150;z0:=405;maxhp:=60;
    ELSE t:='vault_custodian';x0:=1162;z0:=396;maxhp:=80;END CASE;
   -- Use a reachable point just inside melee range for every calling.
   UPDATE travel_qa.characters SET x=x0,z=z0+1.5 WHERE character_id=ca::text;
   UPDATE travel_qa.vault_runs SET next_cast_at=clock_timestamp()+interval '1 hour',cast_due=NULL,cast_stage=NULL WHERE instance_id=run;
   UPDATE travel_qa.vault_cooldowns SET last_strike_at=clock_timestamp()-interval '2 seconds' WHERE instance_id=run;
   beforehp:=maxhp;hits:=ceil(maxhp::numeric/k.damage)::int;
   FOR i IN 1..hits LOOP
    out:=travel_qa.vault_action(a::text,ca::text,run,rev,'hit_'||stage||'_'||i,'strike',t);
    IF out->>'ok' IS DISTINCT FROM 'true' OR (out->>'revision')::bigint<>rev+1 THEN RAISE EXCEPTION 'runtime strike % % %: %',k.kit,stage,i,out; END IF; checks:=checks+1;rev:=rev+1;
    expected:=greatest(0,beforehp-k.damage);
    IF expected>0 THEN
     IF (out->'vault_state'->>'hp')::int<>expected OR (out->'vault_state'->>'stage')::int<>stage THEN RAISE EXCEPTION 'damage mismatch %',out; END IF;
    ELSE
     IF (out->'vault_state'->>'stage')::int<>stage+1 THEN RAISE EXCEPTION 'advance mismatch %',out; END IF;
    END IF; checks:=checks+1;
    IF ((out->'vault_state'->>'contribution')::int & (1<<stage))=0 THEN RAISE EXCEPTION 'no contribution %',out; END IF;checks:=checks+1;
    IF i<hits THEN
     out:=travel_qa.vault_action(a::text,ca::text,run,rev,'cooldown_'||stage||'_'||i,'strike',t);
     IF out->>'code' IS DISTINCT FROM 'attack_cooldown' THEN RAISE EXCEPTION 'cooldown bypass %',out; END IF;checks:=checks+1;
    END IF;
    UPDATE travel_qa.vault_cooldowns SET last_strike_at=clock_timestamp()-interval '2 seconds' WHERE instance_id=run;
    beforehp:=expected;
   END LOOP;
   RAISE NOTICE 'PASS runtime % stage % in % strikes',k.kit,stage,hits;
  END LOOP;
  out:=travel_qa.vault_action(a::text,ca::text,run,rev,'claim','claim','');
  IF out->'vault_state'->>'claimed' IS DISTINCT FROM 'true' THEN RAISE EXCEPTION 'claim %',out; END IF;checks:=checks+1;rev:=rev+1;
  out:=travel_qa.vault_action(b::text,cb::text,run,1,'idle_claim','claim','');
  IF out->>'code' IS DISTINCT FROM 'ineligible' THEN RAISE EXCEPTION 'idle claim %',out; END IF;checks:=checks+1;
  out:=travel_qa.vault_action(a::text,ca::text,run,rev,'repeat','claim','');
  IF out->>'code' IS DISTINCT FROM 'already_claimed' THEN RAISE EXCEPTION 'repeat claim %',out; END IF;checks:=checks+1;
 END LOOP;
 IF (SELECT count(*) FROM travel_qa.vault_claims)<>5 OR EXISTS(SELECT 1 FROM public.character_inventory) THEN RAISE EXCEPTION 'payout cardinality';END IF;checks:=checks+2;
 RAISE NOTICE 'VAULT_CALLING_PG % checks, 0 failures',checks;
END $$;

DO $$
DECLARE a uuid:=gen_random_uuid();b uuid:=gen_random_uuid();ca uuid:=gen_random_uuid();cb uuid:=gen_random_uuid();
 run text:='hazard-run';out jsonb;checks int:=0;cast0 bigint;
BEGIN
 INSERT INTO public.player_accounts(account_id) VALUES(a),(b);
 INSERT INTO public.player_characters(character_id,account_id,handle,calling) VALUES(ca,a,'HazardA','bow'),(cb,b,'HazardB','bow');
 INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES
  (ca::text,a::text,run,0,'underroot_vault',1138,405,true,'["boot","accord_ledger","memorial_register","annex_index"]'),
  (cb::text,b::text,run,0,'underroot_vault',1138,407.5,true,'["boot","accord_ledger","memorial_register","annex_index"]');
 INSERT INTO travel_qa.vault_runs(instance_id,expires_at) VALUES(run,now()+interval '1 hour');
 INSERT INTO travel_qa.vault_members(instance_id,account_id,character_id) VALUES(run,a::text,ca::text),(run,b::text,cb::text);
 PERFORM travel_qa.vault_action(a::text,ca::text,run,0,'consent_a','consent','');
 PERFORM travel_qa.vault_action(b::text,cb::text,run,0,'consent_b','consent','');
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'state','state','');
 IF out->'vault_hazard'->>'shape' IS DISTINCT FROM 'disc' OR (out->'vault_hazard'->>'remaining_ms')::int NOT BETWEEN 1 AND 1400 THEN RAISE EXCEPTION 'disc tell %',out;END IF;checks:=checks+1;
 cast0:=(out->'vault_hazard'->>'cast')::bigint;
 PERFORM travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 UPDATE travel_qa.vault_runs SET cast_due=clock_timestamp()-interval '1 millisecond' WHERE instance_id=run;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>88 OR out->'vault_hazard'<>'{}'::jsonb THEN RAISE EXCEPTION 'disc hit %',out;END IF;checks:=checks+2;
 out:=travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>100 THEN RAISE EXCEPTION 'safe outside disc %',out;END IF;checks:=checks+1;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>88 THEN RAISE EXCEPTION 'repeat hit %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_members SET hp=12 WHERE character_id=ca::text;
 UPDATE travel_qa.vault_runs SET next_cast_at=clock_timestamp()-interval '1 second' WHERE instance_id=run;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'state','state','');
 IF (out->'vault_hazard'->>'cast')::bigint<=cast0 THEN RAISE EXCEPTION 'cast id monotonic %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_runs SET cast_due=clock_timestamp()-interval '1 millisecond' WHERE instance_id=run;
 out:=travel_qa.vault_step(a::text,ca::text,run,1,0,1,100);
 IF out->>'code' IS DISTINCT FROM 'vault_downed' OR out->'vault_vitals'->>'downed' IS DISTINCT FROM 'true' OR (out->>'revision')::int<>1 THEN RAISE EXCEPTION 'downed movement %',out;END IF;checks:=checks+1;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'downed_strike','strike','vault_listener');
 IF out->>'code' IS DISTINCT FROM 'vault_downed' THEN RAISE EXCEPTION 'downed strike %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_members SET recovery_until=clock_timestamp()-interval '1 millisecond' WHERE character_id=ca::text;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>100 OR out->'vault_vitals'->>'downed' IS DISTINCT FROM 'false' THEN RAISE EXCEPTION 'recovery %',out;END IF;checks:=checks+1;
 out:=travel_qa.vault_step(a::text,ca::text,run,1,0,-1,100);
 IF out->>'ok' IS DISTINCT FROM 'true' OR (out->>'revision')::int<>2 THEN RAISE EXCEPTION 'recovered movement %',out;END IF;checks:=checks+1;
 -- Test frozen line and ring phase at authoritative positions. This is
 -- deliberate fixture stage/clock control, not a played progression.
 UPDATE travel_qa.vault_runs SET stage=2,hp=41,cast_due=NULL,cast_stage=NULL,next_cast_at=clock_timestamp()-interval '1 second' WHERE instance_id=run;
 UPDATE travel_qa.characters SET x=1162,z=396 WHERE character_id=ca::text;
 UPDATE travel_qa.characters SET x=1162,z=398 WHERE character_id=cb::text;
 out:=travel_qa.vault_action(a::text,ca::text,run,2,'state','state','');
 IF out->'vault_hazard'->>'shape' IS DISTINCT FROM 'line' OR out->'vault_hazard'->>'phase_two' IS DISTINCT FROM 'false' THEN RAISE EXCEPTION 'phase I %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_runs SET hp=40 WHERE instance_id=run;
 out:=travel_qa.vault_action(a::text,ca::text,run,2,'state','state','');
 IF out->'vault_hazard'->>'shape' IS DISTINCT FROM 'line' THEN RAISE EXCEPTION 'frozen phase %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_runs SET cast_due=NULL,cast_stage=NULL,next_cast_at=clock_timestamp()-interval '1 second' WHERE instance_id=run;
 out:=travel_qa.vault_action(a::text,ca::text,run,2,'state','state','');
 IF out->'vault_hazard'->>'shape' IS DISTINCT FROM 'ring' OR out->'vault_hazard'->>'phase_two' IS DISTINCT FROM 'true' THEN RAISE EXCEPTION 'phase II %',out;END IF;checks:=checks+1;
 PERFORM travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 UPDATE travel_qa.vault_runs SET cast_due=clock_timestamp()-interval '1 millisecond' WHERE instance_id=run;
 out:=travel_qa.vault_action(a::text,ca::text,run,2,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>100 THEN RAISE EXCEPTION 'ring center %',out;END IF;checks:=checks+1;
 out:=travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>80 THEN RAISE EXCEPTION 'ring band %',out;END IF;checks:=checks+1;
 -- Disconnected pause must not apply a stale hazard.
 UPDATE travel_qa.vault_runs SET next_cast_at=clock_timestamp()-interval '1 second' WHERE instance_id=run;
 PERFORM travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 UPDATE travel_qa.vault_runs SET cast_due=clock_timestamp()-interval '3 seconds' WHERE instance_id=run;
 out:=travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 IF (out->'vault_vitals'->>'hp')::int<>80 THEN RAISE EXCEPTION 'stale disconnected hit %',out;END IF;checks:=checks+1;
 UPDATE travel_qa.vault_runs SET expires_at=clock_timestamp()-interval '1 second' WHERE instance_id=run;
 UPDATE travel_qa.characters SET x=1134,z=400 WHERE character_id=ca::text;
 out:=travel_qa.vault_travel(a::text,ca::text,run,'underroot_travel_v1',jsonb_build_object('type','underroot_travel','target','underroot_annex','revision',2,'requestId','return_expired'));
 IF out->>'ok' IS DISTINCT FROM 'true' OR out->>'region' IS DISTINCT FROM 'underroot_annex' THEN RAISE EXCEPTION 'expired return lockout %',out;END IF;checks:=checks+1;
 IF has_function_privilege('travel_worker','travel_qa.vault_clock(text,text,text)','EXECUTE') OR has_table_privilege('travel_worker','travel_qa.vault_members','UPDATE') OR has_function_privilege('authenticated','travel_qa.vault_step(text,text,text,bigint,float8,float8,integer)','EXECUTE') THEN RAISE EXCEPTION 'unsafe grants';END IF;checks:=checks+3;
 RAISE NOTICE 'VAULT_HAZARD_PG % checks, 0 failures',checks;
END $$;


DO $$
DECLARE a uuid:=gen_random_uuid();b uuid:=gen_random_uuid();ca uuid:=gen_random_uuid();cb uuid:=gen_random_uuid();run text:='pace-run';out jsonb;checks int:=0;
BEGIN
 INSERT INTO public.player_accounts(account_id) VALUES(a),(b);
 INSERT INTO public.player_characters(character_id,account_id,handle,calling) VALUES(ca,a,'PaceA','bow'),(cb,b,'PaceB','bow');
 INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES
 (ca::text,a::text,run,0,'underroot_vault',1138,405,true,'["boot","accord_ledger","memorial_register","annex_index"]'),
 (cb::text,b::text,run,0,'underroot_vault',1138,405,true,'["boot","accord_ledger","memorial_register","annex_index"]');
 INSERT INTO travel_qa.vault_runs(instance_id,expires_at,next_cast_at) VALUES(run,now()+interval '1 hour',now()+interval '1 hour');
 INSERT INTO travel_qa.vault_members(instance_id,account_id,character_id) VALUES(run,a::text,ca::text),(run,b::text,cb::text);
 PERFORM travel_qa.vault_action(a::text,ca::text,run,0,'consent_a','consent','');
 PERFORM travel_qa.vault_action(b::text,cb::text,run,0,'consent_b','consent','');
 PERFORM travel_qa.vault_action(b::text,cb::text,run,1,'state','state','');
 UPDATE travel_qa.vault_runs SET hp=10,first_strike_at=clock_timestamp()-interval '2 seconds' WHERE instance_id=run;
 UPDATE travel_qa.vault_members SET contribution=1 WHERE character_id=ca::text;
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'early_finish','strike','vault_listener');
 IF out->>'code' IS DISTINCT FROM 'await_party' THEN RAISE EXCEPTION 'missing bounded party protection %',out;END IF;checks:=checks+1;
 IF (SELECT hp FROM travel_qa.vault_runs WHERE instance_id=run)<>10 OR (SELECT revision FROM travel_qa.characters WHERE character_id=ca::text)<>1 THEN RAISE EXCEPTION 'denial mutated health/revision';END IF;checks:=checks+2;
 out:=travel_qa.vault_action(b::text,cb::text,run,1,'partner_finishes','strike','vault_listener');
 IF out->'vault_state'->>'stage' IS DISTINCT FROM '1' OR out->'vault_state'->>'contribution' IS DISTINCT FROM '1' THEN RAISE EXCEPTION 'partner cannot finish %',out;END IF;checks:=checks+2;
 IF (SELECT first_strike_at FROM travel_qa.vault_runs WHERE instance_id=run) IS NOT NULL THEN RAISE EXCEPTION 'grace not reset';END IF;checks:=checks+1;
 UPDATE travel_qa.characters SET x=1150,z=405 WHERE instance_id=run;
 UPDATE travel_qa.vault_runs SET hp=10,first_strike_at=clock_timestamp()-interval '9 seconds',next_cast_at=clock_timestamp()+interval '1 hour' WHERE instance_id=run;
 UPDATE travel_qa.vault_members SET contribution=3 WHERE character_id=ca::text;
 PERFORM travel_qa.vault_action(b::text,cb::text,run,2,'state','state','');
 out:=travel_qa.vault_action(a::text,ca::text,run,1,'finish_after_grace','strike','vault_relay');
 IF out->'vault_state'->>'stage' IS DISTINCT FROM '2' THEN RAISE EXCEPTION 'idle partner grief lockout %',out;END IF;checks:=checks+1;
 RAISE NOTICE 'VAULT_PACING_PG % checks, 0 failures',checks;
END $$;
