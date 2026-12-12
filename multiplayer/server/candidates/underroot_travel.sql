-- Disposable Underroot route authority candidate. Not a live migration.
CREATE ROLE travel_owner NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE travel_worker NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE SCHEMA travel_qa AUTHORIZATION travel_owner;
REVOKE ALL ON SCHEMA travel_qa FROM PUBLIC;
GRANT USAGE ON SCHEMA travel_qa TO travel_worker;
CREATE TABLE travel_qa.contracts(id integer PRIMARY KEY CHECK(id=1), graph jsonb NOT NULL, collision jsonb NOT NULL);
CREATE TABLE travel_qa.characters(character_id text PRIMARY KEY, account_id text NOT NULL, instance_id text NOT NULL, revision bigint NOT NULL CHECK(revision BETWEEN 0 AND 9007199254740991), region text NOT NULL, x double precision NOT NULL, z double precision NOT NULL, charter boolean NOT NULL DEFAULT false, memory jsonb NOT NULL DEFAULT '[]', alive boolean NOT NULL DEFAULT true, in_combat boolean NOT NULL DEFAULT false);
CREATE TABLE travel_qa.receipts(character_id text REFERENCES travel_qa.characters ON DELETE CASCADE, request_id text, instance_id text NOT NULL, target text NOT NULL, expected_revision bigint NOT NULL, result jsonb NOT NULL, PRIMARY KEY(character_id,request_id));
ALTER TABLE travel_qa.contracts ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.characters ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ALL TABLES IN SCHEMA travel_qa FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.denied(code text) RETURNS jsonb LANGUAGE sql IMMUTABLE SET search_path=pg_catalog AS $$ SELECT jsonb_build_object('ok',false,'code',code) $$;
CREATE FUNCTION travel_qa.allowed(g jsonb,r text,has_charter boolean,m jsonb) RETURNS boolean LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog AS $$
DECLARE awake boolean:=false;
BEGIN
 IF NOT has_charter OR r IS NULL OR NOT (g->'centers' ? r) THEN RETURN false; END IF;
 IF jsonb_typeof(m)='array' THEN
  awake:=jsonb_array_length(m) BETWEEN 1 AND 4 AND m->>0='boot'
   AND NOT EXISTS(SELECT 1 FROM jsonb_array_elements(m) v WHERE v NOT IN ('"boot"'::jsonb,'"accord_ledger"'::jsonb,'"memorial_register"'::jsonb,'"annex_index"'::jsonb))
   AND (SELECT count(DISTINCT v) FROM jsonb_array_elements(m) v)=jsonb_array_length(m);
 END IF;
 IF r='underroot_annex' THEN RETURN coalesce(awake,false); END IF;
 IF r='underroot_vault' THEN
  IF NOT coalesce(awake,false) THEN RETURN false; END IF;
  RETURN jsonb_array_length(m)=4;
 END IF;
 RETURN true;
END $$;
CREATE FUNCTION travel_qa.clear_arrival(c jsonb,r text,px double precision,pz double precision) RETURNS boolean LANGUAGE sql IMMUTABLE SET search_path=pg_catalog AS $$
 WITH b AS (SELECT v FROM jsonb_array_elements(coalesce(c->'regions'->r->'boxes','[]'::jsonb)) v),
 caps AS (SELECT (c->'capsule'->>'radius')::float8 rad,(c->'capsule'->>'center_y')::float8 cy,(c->'capsule'->>'height')::float8 h)
 SELECT px > '-Infinity'::float8 AND px < 'Infinity'::float8 AND pz > '-Infinity'::float8 AND pz < 'Infinity'::float8
 AND EXISTS(SELECT 1 FROM b,caps WHERE abs((v->'max'->>1)::float8)<.01 AND px-rad >= (v->'min'->>0)::float8 AND px+rad <= (v->'max'->>0)::float8 AND pz-rad >= (v->'min'->>2)::float8 AND pz+rad <= (v->'max'->>2)::float8)
 AND NOT EXISTS(SELECT 1 FROM b,caps WHERE (v->'max'->>1)::float8>cy-h/2 AND (v->'min'->>1)::float8<cy+h/2 AND px+rad>(v->'min'->>0)::float8 AND px-rad<(v->'max'->>0)::float8 AND pz+rad>(v->'min'->>2)::float8 AND pz-rad<(v->'max'->>2)::float8)
$$;
-- Trusted worker only. Identity is supplied by a verified server session, never a client packet.
CREATE FUNCTION travel_qa.travel(p_account text,p_character text,p_instance text,p_protocol text,p_request jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE s travel_qa.characters%ROWTYPE; prior travel_qa.receipts%ROWTYPE; g jsonb;c jsonb; target text; rid text; rev bigint; side text; back text; sx float8; sz float8; tx float8; tz float8; result jsonb;
BEGIN
 IF p_account IS NULL OR p_character IS NULL OR p_instance IS NULL OR p_protocol IS DISTINCT FROM 'underroot_travel_v1' THEN RETURN travel_qa.denied('unauthorized'); END IF;
 IF jsonb_typeof(p_request) IS DISTINCT FROM 'object' THEN RETURN travel_qa.denied('invalid_request'); END IF;
 IF (SELECT count(*) FROM jsonb_object_keys(p_request))<>4 OR p_request->>'type' IS DISTINCT FROM 'underroot_travel' OR jsonb_typeof(p_request->'target') IS DISTINCT FROM 'string' OR jsonb_typeof(p_request->'requestId') IS DISTINCT FROM 'string' OR jsonb_typeof(p_request->'revision') IS DISTINCT FROM 'number' THEN RETURN travel_qa.denied('invalid_request'); END IF;
 target:=p_request->>'target';rid:=p_request->>'requestId';
 IF target !~ '^[A-Za-z0-9_-]{1,64}$' OR rid !~ '^[A-Za-z0-9_-]{1,64}$' OR (p_request->>'revision')::numeric NOT BETWEEN 0 AND 9007199254740991 OR trunc((p_request->>'revision')::numeric)<>(p_request->>'revision')::numeric THEN RETURN travel_qa.denied('invalid_request'); END IF;
 rev:=(p_request->>'revision')::numeric::bigint;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO prior FROM travel_qa.receipts WHERE character_id=p_character AND request_id=rid;
 IF FOUND THEN
  IF prior.instance_id<>p_instance OR prior.target<>target OR prior.expected_revision<>rev THEN RETURN travel_qa.denied('request_id_conflict'); END IF;
  IF (prior.result->>'revision')::bigint<>s.revision OR prior.result->>'region'<>s.region OR prior.result->>'instanceId'<>s.instance_id THEN RETURN travel_qa.denied('stale_revision'); END IF;
  SELECT graph,collision INTO g,c FROM travel_qa.contracts WHERE id=1;
  IF NOT FOUND THEN RETURN travel_qa.denied('contract_unavailable'); END IF;
  IF NOT s.alive OR s.in_combat THEN RETURN travel_qa.denied('unavailable'); END IF;
  IF NOT travel_qa.allowed(g,s.region,s.charter,s.memory) THEN RETURN travel_qa.denied('locked_destination'); END IF;
  IF NOT travel_qa.clear_arrival(c,s.region,s.x,s.z) THEN RETURN travel_qa.denied('blocked_geometry'); END IF;
  RETURN prior.result||'{"replayed":true}'::jsonb;
 END IF;
 IF rev<>s.revision OR rev>=9007199254740991 THEN RETURN travel_qa.denied('stale_revision'); END IF;
 IF NOT s.alive OR s.in_combat OR NOT (s.x>'-Infinity'::float8 AND s.x<'Infinity'::float8 AND s.z>'-Infinity'::float8 AND s.z<'Infinity'::float8) THEN RETURN travel_qa.denied('unavailable'); END IF;
 SELECT graph,collision INTO g,c FROM travel_qa.contracts WHERE id=1;
 IF NOT FOUND THEN RETURN travel_qa.denied('contract_unavailable'); END IF;
 IF NOT travel_qa.allowed(g,s.region,s.charter,s.memory) OR NOT travel_qa.allowed(g,target,s.charter,s.memory) THEN RETURN travel_qa.denied('locked_destination'); END IF;
 SELECT key INTO side FROM jsonb_each_text(g->'links'->s.region) WHERE value=target;
 IF NOT FOUND THEN RETURN travel_qa.denied('not_adjacent'); END IF;
 sx:=(g->'centers'->s.region->>0)::float8+(g->'ports'->side->>0)::float8;
 sz:=(g->'centers'->s.region->>1)::float8+(g->'ports'->side->>1)::float8;
 IF abs(s.x-sx)>(g->>'radius')::float8 OR abs(s.z-sz)>(g->>'radius')::float8 THEN RETURN travel_qa.denied('out_of_range'); END IF;
 IF power(s.x-sx,2)+power(s.z-sz,2)>power((g->>'radius')::float8,2) THEN RETURN travel_qa.denied('out_of_range'); END IF;
 SELECT key INTO back FROM jsonb_each_text(g->'links'->target) WHERE value=s.region;
 IF NOT FOUND THEN RETURN travel_qa.denied('missing_return'); END IF;
 tx:=(g->'centers'->target->>0)::float8+(g->'ports'->back->>0)::float8;
 tz:=(g->'centers'->target->>1)::float8+(g->'ports'->back->>1)::float8;
 IF NOT travel_qa.clear_arrival(c,s.region,s.x,s.z) OR NOT travel_qa.clear_arrival(c,target,tx,tz) THEN RETURN travel_qa.denied('blocked_geometry'); END IF;
 result:=jsonb_build_object('ok',true,'region',target,'position',jsonb_build_object('x',tx,'z',tz),'revision',rev+1,'instanceId',p_instance,'characterId',p_character);
 UPDATE travel_qa.characters SET revision=rev+1,region=target,x=tx,z=tz WHERE character_id=p_character;
 INSERT INTO travel_qa.receipts VALUES(p_character,rid,p_instance,target,rev,result);
 DELETE FROM travel_qa.receipts WHERE character_id=p_character AND expected_revision<=rev-32;
 RETURN result;
END $$;
ALTER TABLE travel_qa.contracts OWNER TO travel_owner;
ALTER TABLE travel_qa.characters OWNER TO travel_owner;
ALTER TABLE travel_qa.receipts OWNER TO travel_owner;
ALTER FUNCTION travel_qa.denied(text) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.allowed(jsonb,text,boolean,jsonb) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.clear_arrival(jsonb,text,float8,float8) OWNER TO travel_owner;
ALTER FUNCTION travel_qa.travel(text,text,text,text,jsonb) OWNER TO travel_owner;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA travel_qa FROM PUBLIC,anon,authenticated,travel_worker;
GRANT EXECUTE ON FUNCTION travel_qa.travel(text,text,text,text,jsonb) TO travel_worker;
