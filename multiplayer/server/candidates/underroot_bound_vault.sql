-- Disposable account-bound Underroot Vault authority overlay. Never apply as a live migration.
-- Apply after underroot_travel.sql and underroot_bound.sql in the private travel_qa fixture database.

CREATE TABLE travel_qa.vault_runs (
 instance_id text PRIMARY KEY,
 expires_at timestamptz NOT NULL,
 stage integer NOT NULL DEFAULT 0 CHECK (stage BETWEEN 0 AND 3),
 hp integer NOT NULL DEFAULT 48 CHECK (hp BETWEEN 0 AND 80),
 first_strike_at timestamptz,
 cast_id bigint NOT NULL DEFAULT 0 CHECK(cast_id BETWEEN 0 AND 9007199254740990),
 cast_stage integer CHECK(cast_stage BETWEEN 0 AND 2),
 cast_phase_two boolean NOT NULL DEFAULT false,
 cast_due timestamptz,
 next_cast_at timestamptz NOT NULL DEFAULT clock_timestamp(),
 axis_x float8 NOT NULL DEFAULT 0,
 axis_z float8 NOT NULL DEFAULT 1,
 CHECK ((stage=0 AND hp<=48) OR (stage=1 AND hp<=60) OR (stage=2 AND hp<=80) OR (stage=3 AND hp=0))
);

-- The fixture must insert exactly two different authenticated account/character pairs per run.
CREATE TABLE travel_qa.vault_members (
 instance_id text NOT NULL REFERENCES travel_qa.vault_runs(instance_id) ON DELETE CASCADE,
 account_id text NOT NULL,
 character_id text NOT NULL,
 consented boolean NOT NULL DEFAULT false,
 contribution integer NOT NULL DEFAULT 0 CHECK (contribution BETWEEN 0 AND 7),
 hp integer NOT NULL DEFAULT 100 CHECK(hp BETWEEN 0 AND 100),
 recovery_until timestamptz,
 last_seen_at timestamptz,
 CHECK((hp=0)=(recovery_until IS NOT NULL)),
 PRIMARY KEY(instance_id,character_id),
 UNIQUE(instance_id,account_id),
 UNIQUE(instance_id,account_id,character_id)
);

CREATE TABLE travel_qa.vault_cooldowns (
 instance_id text NOT NULL,
 character_id text NOT NULL,
 last_strike_at timestamptz NOT NULL,
 PRIMARY KEY(instance_id,character_id),
 FOREIGN KEY(instance_id,character_id)
  REFERENCES travel_qa.vault_members(instance_id,character_id) ON DELETE CASCADE
);

CREATE TABLE travel_qa.vault_claims (
 character_id text PRIMARY KEY,
 instance_id text NOT NULL REFERENCES travel_qa.vault_runs(instance_id),
 material text NOT NULL DEFAULT 'brass_fragment' CHECK (material='brass_fragment'),
 quantity integer NOT NULL DEFAULT 1 CHECK (quantity=1),
 claimed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE travel_qa.vault_receipts (
 account_id text NOT NULL,
 request_id text NOT NULL,
 character_id text NOT NULL,
 instance_id text NOT NULL,
 expected_revision bigint NOT NULL,
 operation text NOT NULL,
 target text NOT NULL,
 result jsonb NOT NULL,
 PRIMARY KEY(account_id,request_id)
);

ALTER TABLE travel_qa.vault_runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.vault_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.vault_cooldowns ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.vault_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.vault_receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON travel_qa.vault_runs,travel_qa.vault_members,travel_qa.vault_cooldowns,travel_qa.vault_claims,travel_qa.vault_receipts FROM PUBLIC,anon,authenticated,travel_worker;

-- The private worker calls this only with an authenticated request. Run row
-- serialization orders clock ticks, movement, strikes and payout commits.
-- No wall-clock catch-up: a stale cast is cancelled after a disconnected pause.
CREATE FUNCTION travel_qa.vault_clock(p_instance text,p_account text,p_character text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE r travel_qa.vault_runs%ROWTYPE; v record; now_at timestamptz;
 bx float8; bz float8; dx float8; dz float8; reach float8; n int;
 length_h float8; width_h float8; inner_r float8; outer_r float8; damage int;
 delay_ms int; cd_ms int; phase_two boolean; hit boolean; clear_path boolean;
 collision jsonb; target_x float8; target_z float8; axis_len float8;
BEGIN
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN; END IF;
 now_at:=clock_timestamp();
 UPDATE travel_qa.vault_members SET hp=100,recovery_until=NULL
 WHERE instance_id=p_instance AND recovery_until<=now_at;
 IF r.stage=3 OR r.expires_at<=now_at THEN
  UPDATE travel_qa.vault_runs SET cast_due=NULL,cast_stage=NULL WHERE instance_id=p_instance AND cast_due IS NOT NULL;
  RETURN;
 END IF;
 CASE r.stage WHEN 0 THEN bx:=1138;bz:=405; WHEN 1 THEN bx:=1150;bz:=405; ELSE bx:=1162;bz:=396; END CASE;
 SELECT c.collision INTO collision FROM travel_qa.contracts c WHERE c.id=1;
 IF collision IS NULL THEN RETURN; END IF;
 IF r.cast_due IS NOT NULL AND r.cast_due<=now_at THEN
  IF r.cast_stage=r.stage AND now_at-r.cast_due<=interval '2 seconds' THEN
   -- Geometry is frozen when the warning begins, including the phase and axis.
   IF r.stage=0 THEN outer_r:=2;damage:=12;
   ELSIF r.stage=1 THEN length_h:=2.8;width_h:=.55;damage:=14;
   ELSIF r.cast_phase_two THEN inner_r:=1.15;outer_r:=3.8;damage:=20;
   ELSE length_h:=3;width_h:=1.05;damage:=18;
   END IF;
   FOR v IN SELECT m.character_id,c.x,c.z FROM travel_qa.vault_members m
    JOIN travel_qa.characters c ON c.character_id=m.character_id AND c.account_id=m.account_id AND c.instance_id=m.instance_id
    JOIN public.player_accounts a ON a.account_id::text=m.account_id AND a.status='active'
    WHERE m.instance_id=p_instance AND m.consented AND m.hp>0 AND m.last_seen_at>=now_at-interval '4 seconds' AND c.region='underroot_vault' AND c.alive AND NOT c.in_combat
   LOOP
    dx:=v.x-bx;dz:=v.z-bz;reach:=sqrt(dx*dx+dz*dz);
    IF length_h IS NOT NULL THEN hit:=abs(dx*r.axis_x+dz*r.axis_z)<=length_h AND abs(-dx*r.axis_z+dz*r.axis_x)<=width_h;
    ELSE hit:=reach<=outer_r AND reach>=coalesce(inner_r,0); END IF;
    IF hit THEN
     n:=greatest(1,ceil(reach/.25)::int);
     SELECT bool_and(travel_qa.clear_arrival(collision,'underroot_vault',bx+dx*i/n,bz+dz*i/n)) INTO clear_path FROM generate_series(0,n) i;
     IF coalesce(clear_path,false) THEN
      UPDATE travel_qa.vault_members SET hp=greatest(0,hp-damage),recovery_until=CASE WHEN hp<=damage THEN now_at+interval '20 seconds' ELSE NULL END WHERE instance_id=p_instance AND character_id=v.character_id;
     END IF;
    END IF;
   END LOOP;
  END IF;
  UPDATE travel_qa.vault_runs SET cast_due=NULL,cast_stage=NULL WHERE instance_id=p_instance;
  r.cast_due:=NULL;
 END IF;
 -- Only this authenticated caller refreshes its heartbeat; disconnected members
 -- cannot attract new attacks. A caller returning after a pause is not hit by
 -- an expired cast before its heartbeat is refreshed.
 UPDATE travel_qa.vault_members SET last_seen_at=now_at WHERE instance_id=p_instance AND account_id=p_account AND character_id=p_character;
 IF r.cast_due IS NOT NULL OR r.next_cast_at>now_at OR (SELECT count(*)=2 AND bool_and(consented) FROM travel_qa.vault_members WHERE instance_id=p_instance) IS NOT TRUE THEN RETURN; END IF;
 SELECT c.x,c.z INTO target_x,target_z FROM travel_qa.vault_members m
 JOIN travel_qa.characters c ON c.character_id=m.character_id AND c.account_id=m.account_id AND c.instance_id=m.instance_id
 JOIN public.player_accounts a ON a.account_id::text=m.account_id AND a.status='active'
 WHERE m.instance_id=p_instance AND m.consented AND m.hp>0 AND m.last_seen_at>=now_at-interval '4 seconds'
 AND c.region='underroot_vault' AND c.alive AND NOT c.in_combat AND power(c.x-bx,2)+power(c.z-bz,2)<=36
 ORDER BY power(c.x-bx,2)+power(c.z-bz,2),m.character_id LIMIT 1;
 IF NOT FOUND THEN RETURN; END IF;
 dx:=target_x-bx;dz:=target_z-bz;axis_len:=sqrt(dx*dx+dz*dz);
 IF axis_len<.001 THEN dx:=0;dz:=1;ELSE dx:=dx/axis_len;dz:=dz/axis_len;END IF;
 phase_two:=r.stage=2 AND r.hp<=40;
 IF r.stage=0 THEN delay_ms:=1400;cd_ms:=5800;
 ELSIF r.stage=1 THEN delay_ms:=1500;cd_ms:=5500;
 ELSIF phase_two THEN delay_ms:=1400;cd_ms:=4200;
 ELSE delay_ms:=1500;cd_ms:=5500;END IF;
 UPDATE travel_qa.vault_runs SET cast_id=cast_id+1,cast_stage=stage,cast_phase_two=phase_two,
  cast_due=now_at+delay_ms*interval '1 millisecond',next_cast_at=now_at+cd_ms*interval '1 millisecond',axis_x=dx,axis_z=dz
 WHERE instance_id=p_instance;
END $$;

CREATE FUNCTION travel_qa.vault_snapshot(
 p_account text,p_character text,p_instance text,p_stage integer,p_hp integer,p_expired boolean
) RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
 SELECT travel_qa.snapshot(p_account,p_character) || jsonb_build_object(
  'vault_state',jsonb_build_object(
   'stage',p_stage,
   'hp',p_hp,
   'max_hp',CASE p_stage WHEN 0 THEN 48 WHEN 1 THEN 60 WHEN 2 THEN 80 ELSE 0 END,
   'consented',coalesce((SELECT m.consented FROM travel_qa.vault_members m WHERE m.instance_id=p_instance AND m.account_id=p_account AND m.character_id=p_character),false),
   'ready',coalesce((SELECT count(*)=2 AND bool_and(m.consented) FROM travel_qa.vault_members m WHERE m.instance_id=p_instance),false) AND NOT p_expired,
   'contribution',coalesce((SELECT m.contribution FROM travel_qa.vault_members m WHERE m.instance_id=p_instance AND m.account_id=p_account AND m.character_id=p_character),0),
   'claimed',EXISTS(SELECT 1 FROM travel_qa.vault_claims q WHERE q.character_id=p_character),
   'expired',p_expired
  ),
  'vault_vitals',coalesce((SELECT jsonb_build_object('hp',m.hp,'max_hp',100,'downed',m.hp=0,
   'recovery_ms',CASE WHEN m.hp=0 THEN greatest(0,least(20000,ceil(extract(epoch FROM m.recovery_until-clock_timestamp())*1000))) ELSE 0 END)
   FROM travel_qa.vault_members m WHERE m.instance_id=p_instance AND m.account_id=p_account AND m.character_id=p_character),'{}'::jsonb),
  'vault_hazard',coalesce((SELECT jsonb_build_object('cast',r.cast_id,'stage',r.cast_stage,
   'shape',CASE WHEN r.cast_stage=0 THEN 'disc' WHEN r.cast_phase_two THEN 'ring' ELSE 'line' END,
   'phase_two',r.cast_phase_two,
   'origin',jsonb_build_object('x',CASE r.cast_stage WHEN 0 THEN 1138 WHEN 1 THEN 1150 ELSE 1162 END,'z',CASE r.cast_stage WHEN 0 THEN 405 WHEN 1 THEN 405 ELSE 396 END),
   'axis',jsonb_build_object('x',r.axis_x,'z',r.axis_z),
   'remaining_ms',greatest(0,least(1500,ceil(extract(epoch FROM r.cast_due-clock_timestamp())*1000))))
   FROM travel_qa.vault_runs r WHERE r.instance_id=p_instance AND r.cast_due IS NOT NULL AND NOT p_expired AND r.stage<3),'{}'::jsonb)
 )
$$;

-- The trusted worker supplies identity from its authenticated session. Request IDs are receipts,
-- not action grants: damage, range, LOS, stage progression, cooldowns, and rewards are computed here.
CREATE FUNCTION travel_qa.vault_action(
 p_account text,p_character text,p_instance text,p_revision bigint,p_request text,p_operation text,p_target text
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE
 s travel_qa.characters%ROWTYPE; r travel_qa.vault_runs%ROWTYPE; m travel_qa.vault_members%ROWTYPE;
 prior travel_qa.vault_receipts%ROWTYPE; collision jsonb; result jsonb; now_at timestamptz;
 tx float8; tz float8; reach float8; distance float8; damage int; cooldown int; next_hp int; next_stage int;
 kit text; last_at timestamptz; expected_target text; sample_clear bool; inserted int;
BEGIN
 IF p_revision IS NULL OR p_revision NOT BETWEEN 0 AND 9007199254740990 OR p_request IS NULL OR p_request !~ '^[A-Za-z0-9_-]{1,64}$' OR p_operation IS NULL OR p_operation NOT IN ('state','consent','strike','claim') OR p_target IS NULL OR (p_operation<>'strike' AND p_target<>'') OR (p_operation='strike' AND p_target NOT IN ('vault_listener','vault_relay','vault_custodian')) THEN RETURN travel_qa.denied('invalid_request'); END IF;
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unavailable'); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND account_id=p_account AND character_id=p_character;
 IF NOT FOUND OR (SELECT count(*) FROM travel_qa.vault_members WHERE instance_id=p_instance)<>2 THEN RETURN travel_qa.denied('unauthorized'); END IF;
 result:=travel_qa.snapshot(p_account,p_character);
 IF result->>'ok' IS DISTINCT FROM 'true' THEN RETURN travel_qa.denied('unavailable'); END IF;
 now_at:=clock_timestamp();
 IF p_operation='state' THEN
  IF p_revision<>s.revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
  IF s.region='underroot_vault' THEN PERFORM travel_qa.vault_clock(p_instance,p_account,p_character); END IF;
  SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance;
  RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=clock_timestamp());
 END IF;
 IF r.expires_at<=now_at THEN RETURN travel_qa.denied('expired'); END IF;
 IF s.region<>'underroot_vault' THEN RETURN travel_qa.denied('wrong_region'); END IF;
 SELECT * INTO prior FROM travel_qa.vault_receipts WHERE account_id=p_account AND request_id=p_request;
 IF FOUND THEN
  IF prior.character_id<>p_character OR prior.instance_id<>p_instance OR prior.expected_revision<>p_revision OR prior.operation<>p_operation OR prior.target<>p_target THEN RETURN travel_qa.denied('request_id_conflict'); END IF;
  IF s.revision<>prior.expected_revision+1 THEN RETURN travel_qa.denied('stale_revision'); END IF;
  RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,false)||'{"replayed":true}'::jsonb;
 END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 PERFORM travel_qa.vault_clock(p_instance,p_account,p_character);
 SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND character_id=p_character;
 IF m.hp=0 THEN RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,false)||'{"ok":false,"code":"vault_downed"}'::jsonb; END IF;
 IF p_operation='consent' THEN
  IF r.stage<>0 THEN RETURN travel_qa.denied('started'); END IF;
  IF m.consented THEN RETURN travel_qa.denied('already_consented'); END IF;
  UPDATE travel_qa.vault_members SET consented=true WHERE instance_id=p_instance AND character_id=p_character;
 ELSIF p_operation='strike' THEN
  IF r.stage>=3 THEN RETURN travel_qa.denied('finished'); END IF;
  IF (SELECT count(*)=2 AND bool_and(consented) FROM travel_qa.vault_members WHERE instance_id=p_instance) IS NOT TRUE THEN RETURN travel_qa.denied('consent_required'); END IF;
  IF (SELECT count(*) FROM travel_qa.vault_members vm JOIN public.player_accounts a ON a.account_id::text=vm.account_id JOIN public.player_characters c ON c.character_id::text=vm.character_id AND c.account_id=a.account_id WHERE vm.instance_id=p_instance AND a.status='active')<>2 THEN RETURN travel_qa.denied('party_unavailable'); END IF;
  CASE r.stage
   WHEN 0 THEN expected_target:='vault_listener';tx:=1138;tz:=405;
   WHEN 1 THEN expected_target:='vault_relay';tx:=1150;tz:=405;
   WHEN 2 THEN expected_target:='vault_custodian';tx:=1162;tz:=396;
  END CASE;
  IF p_target<>expected_target THEN RETURN travel_qa.denied('invalid_target'); END IF;
  SELECT c.calling INTO kit FROM public.player_characters c WHERE c.account_id::text=p_account AND c.character_id::text=p_character;
  CASE kit
   WHEN 'bow' THEN reach:=7;damage:=10;cooldown:=650;
   WHEN 'bellstaff' THEN reach:=6;damage:=12;cooldown:=700;
   WHEN 'hammer' THEN reach:=2.6;damage:=19;cooldown:=900;
   WHEN 'blades' THEN reach:=2.5;damage:=15;cooldown:=500;
   WHEN 'windhook' THEN reach:=4;damage:=13;cooldown:=650;
   ELSE RETURN travel_qa.denied('invalid_calling');
  END CASE;
  distance:=sqrt(power(s.x-tx,2)+power(s.z-tz,2));
  IF distance>reach THEN RETURN travel_qa.denied('out_of_range'); END IF;
  SELECT c.collision INTO collision FROM travel_qa.contracts c WHERE c.id=1;
  IF collision IS NULL THEN RETURN travel_qa.denied('contract_unavailable'); END IF;
  SELECT bool_and(travel_qa.clear_arrival(collision,'underroot_vault',s.x+(tx-s.x)*q.n/q.steps,s.z+(tz-s.z)*q.n/q.steps)) INTO sample_clear
  FROM (SELECT n,steps FROM (SELECT greatest(1,ceil(distance/.25)::int) steps) k,LATERAL generate_series(0,k.steps) n) q;
  IF NOT coalesce(sample_clear,false) THEN RETURN travel_qa.denied('blocked_geometry'); END IF;
  SELECT cd.last_strike_at INTO last_at FROM travel_qa.vault_cooldowns cd WHERE cd.instance_id=p_instance AND cd.character_id=p_character;
  IF last_at IS NOT NULL AND now_at-last_at<cooldown*interval '1 millisecond' THEN RETURN travel_qa.denied('attack_cooldown'); END IF;
  IF r.hp<=0 THEN RETURN travel_qa.denied('invalid_state'); END IF;
  next_hp:=greatest(0,r.hp-damage);
  -- Give an actively present partner a bounded window to participate.
  -- No hard ready barrier: an absent or deliberately idle partner cannot
  -- permanently prevent completion. Only the potential finishing hit waits.
  IF next_hp=0 AND coalesce(r.first_strike_at,now_at)>now_at-interval '8 seconds'
   AND EXISTS(SELECT 1 FROM travel_qa.vault_members vm
    JOIN travel_qa.characters c ON c.character_id=vm.character_id AND c.account_id=vm.account_id AND c.instance_id=vm.instance_id
    JOIN public.player_accounts a ON a.account_id::text=vm.account_id AND a.status='active'
    WHERE vm.instance_id=p_instance AND vm.character_id<>p_character AND vm.consented AND vm.hp>0
     AND vm.last_seen_at>=now_at-interval '4 seconds' AND c.region='underroot_vault' AND c.alive
     AND (vm.contribution & (1<<r.stage))=0)
   THEN RETURN travel_qa.denied('await_party'); END IF;
  UPDATE travel_qa.vault_members SET contribution=contribution|(1<<r.stage) WHERE instance_id=p_instance AND character_id=p_character;
  INSERT INTO travel_qa.vault_cooldowns VALUES(p_instance,p_character,now_at) ON CONFLICT(instance_id,character_id) DO UPDATE SET last_strike_at=EXCLUDED.last_strike_at;
  IF next_hp=0 THEN
   next_stage:=r.stage+1;
   UPDATE travel_qa.vault_runs SET stage=next_stage,hp=CASE next_stage WHEN 1 THEN 60 WHEN 2 THEN 80 ELSE 0 END,cast_due=NULL,cast_stage=NULL,first_strike_at=NULL,next_cast_at=clock_timestamp()+interval '1 second' WHERE instance_id=p_instance;
  ELSE UPDATE travel_qa.vault_runs SET hp=next_hp,first_strike_at=coalesce(first_strike_at,now_at) WHERE instance_id=p_instance; END IF;
 ELSE
  IF r.stage<>3 OR m.contribution=0 OR NOT m.consented THEN RETURN travel_qa.denied('ineligible'); END IF;
  INSERT INTO travel_qa.vault_claims(character_id,instance_id) VALUES(p_character,p_instance) ON CONFLICT(character_id) DO NOTHING;
  GET DIAGNOSTICS inserted=ROW_COUNT;
  IF inserted<>1 THEN RETURN travel_qa.denied('already_claimed'); END IF;
 END IF;
 UPDATE travel_qa.characters SET revision=revision+1 WHERE character_id=p_character;
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance;
 result:=travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,false);
 INSERT INTO travel_qa.vault_receipts VALUES(p_account,p_request,p_character,p_instance,p_revision,p_operation,p_target,result);
 DELETE FROM travel_qa.vault_receipts vr WHERE vr.account_id=p_account AND vr.character_id=p_character AND vr.expected_revision<p_revision-64;
 RETURN result;
END $$;

-- The opt-in adapter uses these wrappers for movement/travel. Resolve a due
-- warning against the last committed position before applying another step.
CREATE FUNCTION travel_qa.vault_step(p_account text,p_character text,p_instance text,p_revision bigint,p_dx float8,p_dz float8,p_ms integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE r travel_qa.vault_runs%ROWTYPE; s travel_qa.characters%ROWTYPE; m travel_qa.vault_members%ROWTYPE; out jsonb;
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.step(p_account,p_character,p_instance,p_revision,p_dx,p_dz,p_ms); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 IF s.region<>'underroot_vault' THEN RETURN travel_qa.step(p_account,p_character,p_instance,p_revision,p_dx,p_dz,p_ms); END IF;
 SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND character_id=p_character AND account_id=p_account;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 PERFORM travel_qa.vault_clock(p_instance,p_account,p_character);
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance;
 SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND character_id=p_character;
 IF m.hp=0 THEN RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=clock_timestamp())||'{"ok":false,"code":"vault_downed"}'::jsonb; END IF;
 out:=travel_qa.step(p_account,p_character,p_instance,p_revision,p_dx,p_dz,p_ms);
 IF out->>'ok' IS DISTINCT FROM 'true' THEN RETURN out; END IF;
 RETURN out||travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=clock_timestamp());
END $$;
CREATE FUNCTION travel_qa.vault_travel(p_account text,p_character text,p_instance text,p_protocol text,p_request jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE r travel_qa.vault_runs%ROWTYPE; s travel_qa.characters%ROWTYPE; m travel_qa.vault_members%ROWTYPE; out jsonb;
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.travel(p_account,p_character,p_instance,p_protocol,p_request); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 IF s.region='underroot_vault' OR p_request->>'target'='underroot_vault' THEN
  SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND character_id=p_character AND account_id=p_account;
  IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
  IF s.region='underroot_vault' THEN
   PERFORM travel_qa.vault_clock(p_instance,p_account,p_character);
   SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance;
   SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND character_id=p_character;
   IF m.hp=0 THEN RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=clock_timestamp())||'{"ok":false,"code":"vault_downed"}'::jsonb; END IF;
  END IF;
 END IF;
 out:=travel_qa.travel(p_account,p_character,p_instance,p_protocol,p_request);
 IF out->>'ok'='true' AND out->>'region'='underroot_vault' THEN
  PERFORM travel_qa.vault_clock(p_instance,p_account,p_character);
  SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance;
  RETURN out||travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=clock_timestamp());
 END IF;
 RETURN out;
END $$;

ALTER TABLE travel_qa.vault_runs OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_members OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_cooldowns OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_claims OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_receipts OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_snapshot(text,text,text,integer,integer,boolean) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_action(text,text,text,bigint,text,text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.vault_snapshot(text,text,text,integer,integer,boolean),travel_qa.vault_action(text,text,text,bigint,text,text,text) FROM PUBLIC,anon,authenticated,travel_worker;
GRANT EXECUTE ON FUNCTION travel_qa.vault_action(text,text,text,bigint,text,text,text) TO travel_worker;

ALTER FUNCTION travel_qa.vault_clock(text,text,text) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_step(text,text,text,bigint,float8,float8,integer) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_travel(text,text,text,text,jsonb) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.vault_clock(text,text,text),travel_qa.vault_step(text,text,text,bigint,float8,float8,integer),travel_qa.vault_travel(text,text,text,text,jsonb) FROM PUBLIC,anon,authenticated,travel_worker;
GRANT EXECUTE ON FUNCTION travel_qa.vault_step(text,text,text,bigint,float8,float8,integer),travel_qa.vault_travel(text,text,text,text,jsonb) TO travel_worker;
