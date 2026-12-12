-- Disposable cooperative Vault authority candidate. Never apply as a live migration.
CREATE ROLE vault_owner NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE vault_worker NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA vault_qa;
REVOKE ALL ON SCHEMA vault_qa FROM PUBLIC;
GRANT USAGE ON SCHEMA vault_qa TO vault_worker;
CREATE TABLE vault_qa.runs(id text PRIMARY KEY, expires_at timestamptz NOT NULL, stage int NOT NULL DEFAULT 0 CHECK(stage BETWEEN 0 AND 3));
CREATE TABLE vault_qa.members(run_id text REFERENCES vault_qa.runs(id), character_id text NOT NULL, account_id text NOT NULL, consent boolean NOT NULL DEFAULT false, contribution int NOT NULL DEFAULT 0 CHECK(contribution BETWEEN 0 AND 7), PRIMARY KEY(run_id,character_id));
CREATE TABLE vault_qa.payouts(character_id text PRIMARY KEY, run_id text NOT NULL REFERENCES vault_qa.runs(id), material text NOT NULL CHECK(material='brass_fragment'), quantity int NOT NULL CHECK(quantity=1));
ALTER TABLE vault_qa.runs ENABLE ROW LEVEL SECURITY;
ALTER TABLE vault_qa.members ENABLE ROW LEVEL SECURITY;
ALTER TABLE vault_qa.payouts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ALL TABLES IN SCHEMA vault_qa FROM PUBLIC,anon,authenticated,vault_worker;
-- Trusted worker binds identity and supplies server-observed encounter progress;
-- no client message may directly invoke contribution or stage advancement.
CREATE FUNCTION vault_qa.action(p_run text,p_account text,p_character text,p_action text,p_stage int)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,vault_qa AS $$
DECLARE r vault_qa.runs%ROWTYPE; m vault_qa.members%ROWTYPE; inserted int;
BEGIN
 IF p_action IS NULL OR p_action NOT IN ('consent','contribute','advance','claim','resume') OR p_stage IS NULL OR p_stage NOT BETWEEN 0 AND 3 THEN RETURN 'invalid'; END IF;
 SELECT * INTO r FROM vault_qa.runs WHERE id=p_run FOR UPDATE;
 IF NOT FOUND THEN RETURN 'denied'; END IF;
 SELECT * INTO m FROM vault_qa.members WHERE run_id=p_run AND character_id=p_character AND account_id=p_account;
 IF NOT FOUND THEN RETURN 'denied'; END IF;
 IF r.expires_at<=clock_timestamp() THEN RETURN 'expired'; END IF;
 IF p_action='resume' THEN RETURN 'stage:'||r.stage; END IF;
 IF p_action='consent' THEN
  IF r.stage<>0 THEN RETURN 'started'; END IF;
  UPDATE vault_qa.members SET consent=true WHERE run_id=p_run AND character_id=p_character;
  RETURN 'consented';
 END IF;
 IF (SELECT count(*) FROM vault_qa.members WHERE run_id=p_run AND consent)<>2 OR (SELECT count(*) FROM vault_qa.members WHERE run_id=p_run)<>2 THEN RETURN 'consent_required'; END IF;
 IF p_stage<>r.stage THEN RETURN 'stale'; END IF;
 IF p_action='contribute' THEN
  IF r.stage>=3 THEN RETURN 'finished'; END IF;
  IF m.contribution & (1<<r.stage) <> 0 THEN RETURN 'already_contributed'; END IF;
  -- Each bit represents one confirmed encounter. Bound the mask to three bits.
  UPDATE vault_qa.members SET contribution=contribution | (1<<r.stage) WHERE run_id=p_run AND character_id=p_character;
  RETURN 'contributed';
 END IF;
 IF p_action='advance' THEN
  IF r.stage>=3 THEN RETURN 'finished'; END IF;
  IF NOT EXISTS (SELECT 1 FROM vault_qa.members WHERE run_id=p_run AND contribution & (1<<r.stage) <> 0) THEN RETURN 'no_contribution'; END IF;
  UPDATE vault_qa.runs SET stage=stage+1 WHERE id=p_run;
  RETURN 'stage:'||(r.stage+1);
 END IF;
 IF r.stage<>3 OR m.contribution=0 THEN RETURN 'ineligible'; END IF;
 INSERT INTO vault_qa.payouts VALUES(p_character,p_run,'brass_fragment',1) ON CONFLICT DO NOTHING;
 GET DIAGNOSTICS inserted=ROW_COUNT;
 RETURN CASE WHEN inserted=1 THEN 'claimed' ELSE 'already_claimed' END;
END $$;
ALTER SCHEMA vault_qa OWNER TO vault_owner;
ALTER TABLE vault_qa.runs OWNER TO vault_owner;
ALTER TABLE vault_qa.members OWNER TO vault_owner;
ALTER TABLE vault_qa.payouts OWNER TO vault_owner;
ALTER FUNCTION vault_qa.action(text,text,text,text,int) OWNER TO vault_owner;
REVOKE ALL ON FUNCTION vault_qa.action(text,text,text,text,int) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION vault_qa.action(text,text,text,text,int) TO vault_worker;
