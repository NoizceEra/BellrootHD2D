-- Disposable account-bound Underroot Vault authority overlay. Never apply as a live migration.
-- Apply after underroot_travel.sql and underroot_bound.sql in the private travel_qa fixture database.

CREATE TABLE travel_qa.vault_runs (
 instance_id text PRIMARY KEY,
 expires_at timestamptz NOT NULL,
 stage integer NOT NULL DEFAULT 0 CHECK (stage BETWEEN 0 AND 3),
 hp integer NOT NULL DEFAULT 48 CHECK (hp BETWEEN 0 AND 80),
 CHECK ((stage=0 AND hp<=48) OR (stage=1 AND hp<=60) OR (stage=2 AND hp<=80) OR (stage=3 AND hp=0))
);

-- The fixture must insert exactly two different authenticated account/character pairs per run.
CREATE TABLE travel_qa.vault_members (
 instance_id text NOT NULL REFERENCES travel_qa.vault_runs(instance_id) ON DELETE CASCADE,
 account_id text NOT NULL,
 character_id text NOT NULL,
 consented boolean NOT NULL DEFAULT false,
 contribution integer NOT NULL DEFAULT 0 CHECK (contribution BETWEEN 0 AND 7),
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
  )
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
  RETURN travel_qa.vault_snapshot(p_account,p_character,p_instance,r.stage,r.hp,r.expires_at<=now_at);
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
  UPDATE travel_qa.vault_members SET contribution=contribution|(1<<r.stage) WHERE instance_id=p_instance AND character_id=p_character;
  INSERT INTO travel_qa.vault_cooldowns VALUES(p_instance,p_character,now_at) ON CONFLICT(instance_id,character_id) DO UPDATE SET last_strike_at=EXCLUDED.last_strike_at;
  IF next_hp=0 THEN
   next_stage:=r.stage+1;
   UPDATE travel_qa.vault_runs SET stage=next_stage,hp=CASE next_stage WHEN 1 THEN 60 WHEN 2 THEN 80 ELSE 0 END WHERE instance_id=p_instance;
  ELSE UPDATE travel_qa.vault_runs SET hp=next_hp WHERE instance_id=p_instance; END IF;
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

ALTER TABLE travel_qa.vault_runs OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_members OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_cooldowns OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_claims OWNER TO travel_owner;
ALTER TABLE travel_qa.vault_receipts OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_snapshot(text,text,text,integer,integer,boolean) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.vault_action(text,text,text,bigint,text,text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.vault_snapshot(text,text,text,integer,integer,boolean),travel_qa.vault_action(text,text,text,bigint,text,text,text) FROM PUBLIC,anon,authenticated,travel_worker;
GRANT EXECUTE ON FUNCTION travel_qa.vault_action(text,text,text,bigint,text,text,text) TO travel_worker;
