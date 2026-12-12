-- Private account-bound Refuge exchange. One expedition revision for movement and
-- barter; no normal inventory, XP, Chimes, client-authored balances or live migration.
CREATE TABLE travel_qa.supplies(
 character_id text PRIMARY KEY REFERENCES travel_qa.characters(character_id) ON DELETE CASCADE,
 pearl integer NOT NULL DEFAULT 0 CHECK(pearl BETWEEN 0 AND 1000),
 resin integer NOT NULL DEFAULT 0 CHECK(resin BETWEEN 0 AND 1000),
 rootglass integer NOT NULL DEFAULT 0 CHECK(rootglass BETWEEN 0 AND 1000),
 fibre integer NOT NULL DEFAULT 0 CHECK(fibre BETWEEN 0 AND 1000),
 traded_resin boolean NOT NULL DEFAULT false,traded_fibre boolean NOT NULL DEFAULT false
);
CREATE TABLE travel_qa.exchange_receipts(
 character_id text REFERENCES travel_qa.characters(character_id) ON DELETE CASCADE,
 request_id text, offer text NOT NULL CHECK(offer IN ('resin','fibre')),
 expected_revision bigint NOT NULL, committed_revision bigint NOT NULL,
 PRIMARY KEY(character_id,request_id),UNIQUE(character_id,offer)
);
ALTER TABLE travel_qa.supplies OWNER TO travel_owner;
ALTER TABLE travel_qa.exchange_receipts OWNER TO travel_owner;
ALTER TABLE travel_qa.supplies ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.exchange_receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON travel_qa.supplies,travel_qa.exchange_receipts FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.with_supplies(p_character text,p_result jsonb)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
 SELECT CASE WHEN p_result->>'ok'='true' THEN p_result||jsonb_build_object('supplies',
 coalesce((SELECT jsonb_build_object('silt_pearl',pearl,'lantern_resin',resin,'rootglass',rootglass,'reed_fibre',fibre,'traded_resin',traded_resin,'traded_fibre',traded_fibre)
 FROM travel_qa.supplies WHERE character_id=p_character),'{"silt_pearl":0,"lantern_resin":0,"rootglass":0,"reed_fibre":0,"traded_resin":false,"traded_fibre":false}'::jsonb))
 ELSE p_result END
$$;
ALTER FUNCTION travel_qa.with_supplies(text,jsonb) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.with_supplies(text,jsonb) FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.exchange(p_account text,p_character text,p_instance text,p_revision bigint,p_request text,p_offer text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE s travel_qa.characters%ROWTYPE; b travel_qa.supplies%ROWTYPE; prior travel_qa.exchange_receipts%ROWTYPE; snap jsonb;
BEGIN
 IF p_revision IS NULL OR p_revision NOT BETWEEN 0 AND 9007199254740990 OR p_request IS NULL OR p_request !~ '^[A-Za-z0-9_-]{1,64}$' OR p_offer IS NULL OR p_offer NOT IN ('resin','fibre') THEN RETURN travel_qa.denied('invalid_request'); END IF;
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 snap:=travel_qa.snapshot_inner(p_account,p_character);
 IF NOT coalesce((snap->>'ok')::boolean,false) THEN RETURN travel_qa.denied('unavailable'); END IF;
 -- Private shared Refuge holds the existing provisioner at the authored day spot.
 IF s.region<>'underroot_refuge' OR power(s.x-750.0,2)+power(s.z-296.7,2)>4.0 THEN RETURN travel_qa.denied('out_of_range'); END IF;
 SELECT * INTO prior FROM travel_qa.exchange_receipts WHERE character_id=p_character AND request_id=p_request;
 IF FOUND THEN
  IF prior.offer<>p_offer OR prior.expected_revision<>p_revision THEN RETURN travel_qa.denied('request_id_conflict'); END IF;
  IF prior.committed_revision<>s.revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
  RETURN travel_qa.with_supplies(p_character,snap)||'{"replayed":true}'::jsonb;
 END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 SELECT * INTO b FROM travel_qa.supplies WHERE character_id=p_character FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unavailable'); END IF;
 IF p_offer='resin' THEN
  IF b.traded_resin OR b.pearl<1 OR b.resin>=1000 THEN RETURN travel_qa.denied('unavailable'); END IF;
  UPDATE travel_qa.supplies SET pearl=pearl-1,resin=resin+1,traded_resin=true WHERE character_id=p_character;
 ELSE
  IF b.traded_fibre OR b.rootglass<1 OR b.fibre>=1000 THEN RETURN travel_qa.denied('unavailable'); END IF;
  UPDATE travel_qa.supplies SET rootglass=rootglass-1,fibre=fibre+1,traded_fibre=true WHERE character_id=p_character;
 END IF;
 UPDATE travel_qa.characters SET revision=revision+1 WHERE character_id=p_character;
 INSERT INTO travel_qa.exchange_receipts VALUES(p_character,p_request,p_offer,p_revision,p_revision+1);
 RETURN travel_qa.with_supplies(p_character,travel_qa.snapshot_inner(p_account,p_character));
END $$;
ALTER FUNCTION travel_qa.exchange(text,text,text,bigint,text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.exchange(text,text,text,bigint,text,text) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION travel_qa.exchange(text,text,text,bigint,text,text) TO travel_worker;
-- Keep all replies on one authoritative revision, including moves and travel.
CREATE OR REPLACE FUNCTION travel_qa.snapshot(p_account text,p_character text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.with_supplies(p_character,travel_qa.snapshot_inner(p_account,p_character));
END $$;
CREATE OR REPLACE FUNCTION travel_qa.travel(p_account text,p_character text,p_instance text,p_protocol text,p_request jsonb)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.with_supplies(p_character,travel_qa.travel_inner(p_account,p_character,p_instance,p_protocol,p_request));
END $$;
CREATE OR REPLACE FUNCTION travel_qa.step(p_account text,p_character text,p_instance text,p_revision bigint,p_dx float8,p_dz float8,p_ms integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 RETURN travel_qa.with_supplies(p_character,travel_qa.step_inner(p_account,p_character,p_instance,p_revision,p_dx,p_dz,p_ms));
END $$;
