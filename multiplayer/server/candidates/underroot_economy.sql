-- Isolated candidate only. Not a production migration or a login service.
CREATE ROLE underroot_worker NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA underroot_qa;
REVOKE ALL ON SCHEMA underroot_qa FROM PUBLIC;
GRANT USAGE ON SCHEMA underroot_qa TO underroot_worker;
CREATE TABLE underroot_qa.satchels(
 character_id text PRIMARY KEY, account_id text NOT NULL,
 revision bigint NOT NULL DEFAULT 0 CHECK(revision>=0),
 pearl integer NOT NULL CHECK(pearl>=0), resin integer NOT NULL CHECK(resin>=0),
 rootglass integer NOT NULL CHECK(rootglass>=0), fibre integer NOT NULL CHECK(fibre>=0),
 traded_resin boolean NOT NULL DEFAULT false, traded_fibre boolean NOT NULL DEFAULT false
);
CREATE TABLE underroot_qa.receipts(
 character_id text NOT NULL REFERENCES underroot_qa.satchels(character_id),
 request_id text NOT NULL, expected_revision bigint NOT NULL,
 action text NOT NULL, revision bigint NOT NULL, PRIMARY KEY(character_id,request_id)
);
ALTER TABLE underroot_qa.satchels ENABLE ROW LEVEL SECURITY;
ALTER TABLE underroot_qa.receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ALL TABLES IN SCHEMA underroot_qa FROM PUBLIC,anon,authenticated,underroot_worker;
-- The calling trusted worker must bind identity from verified session; no direct browser access.
CREATE FUNCTION underroot_qa.exchange(p_account text,p_character text,p_request text,p_revision bigint,p_action text)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,underroot_qa AS $$
DECLARE s underroot_qa.satchels%ROWTYPE; r underroot_qa.receipts%ROWTYPE;
BEGIN
 IF p_account IS NULL OR p_character IS NULL OR p_request IS NULL OR length(p_request) NOT BETWEEN 1 AND 64 OR p_revision IS NULL OR p_revision<0 OR p_action IS NULL OR p_action NOT IN ('resin','fibre') THEN RETURN 'invalid'; END IF;
 SELECT * INTO s FROM underroot_qa.satchels WHERE character_id=p_character AND account_id=p_account FOR UPDATE;
 IF NOT FOUND THEN RETURN 'identity_denied'; END IF;
 SELECT * INTO r FROM underroot_qa.receipts WHERE character_id=p_character AND request_id=p_request;
 IF FOUND THEN
  IF r.action<>p_action OR r.expected_revision<>p_revision THEN RETURN 'request_conflict'; END IF;
  IF r.revision<>s.revision THEN RETURN 'stale_revision'; END IF;
  RETURN 'replayed:'||r.revision;
 END IF;
 IF s.revision<>p_revision THEN RETURN 'stale_revision'; END IF;
 IF p_action='resin' THEN
  IF s.traded_resin OR s.pearl<1 THEN RETURN 'unavailable'; END IF;
  UPDATE underroot_qa.satchels SET pearl=pearl-1,resin=resin+1,traded_resin=true,revision=revision+1 WHERE character_id=p_character;
 ELSE
  IF s.traded_fibre OR s.rootglass<1 THEN RETURN 'unavailable'; END IF;
  UPDATE underroot_qa.satchels SET rootglass=rootglass-1,fibre=fibre+1,traded_fibre=true,revision=revision+1 WHERE character_id=p_character;
 END IF;
 INSERT INTO underroot_qa.receipts VALUES(p_character,p_request,p_revision,p_action,p_revision+1);
 RETURN 'applied:'||(p_revision+1);
END $$;
REVOKE ALL ON FUNCTION underroot_qa.exchange(text,text,text,bigint,text) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION underroot_qa.exchange(text,text,text,bigint,text) TO underroot_worker;
