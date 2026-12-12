-- Disposable, account-bound companion discovery receipt contract.
-- No production companion registry, normal quests, saves or inventory writes.
CREATE TABLE travel_qa.field_observations(
 character_id text REFERENCES travel_qa.characters ON DELETE CASCADE,
 note text NOT NULL CHECK(note IN ('spring','fungal_bank','root_span','waterline','stone_vista','survey_post','reed_notch','shell_imprint','silt_measure','weathered_mark')),
 PRIMARY KEY(character_id,note)
);
CREATE TABLE travel_qa.companion_ownership(
 character_id text REFERENCES travel_qa.characters ON DELETE CASCADE,
 companion text NOT NULL CHECK(companion IN ('chorling:gleamcoil','chorling:wayroot')),
 PRIMARY KEY(character_id,companion)
);
CREATE TABLE travel_qa.companion_receipts(
 character_id text REFERENCES travel_qa.characters ON DELETE CASCADE,
 request_id text NOT NULL, instance_id text NOT NULL, operation text NOT NULL, target text NOT NULL,
 expected_revision bigint NOT NULL, committed_revision bigint NOT NULL,
 PRIMARY KEY(character_id,request_id)
);
ALTER TABLE travel_qa.field_observations OWNER TO travel_owner;
ALTER TABLE travel_qa.companion_ownership OWNER TO travel_owner;
ALTER TABLE travel_qa.companion_receipts OWNER TO travel_owner;
ALTER TABLE travel_qa.field_observations ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.companion_ownership ENABLE ROW LEVEL SECURITY;
ALTER TABLE travel_qa.companion_receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON travel_qa.field_observations,travel_qa.companion_ownership,travel_qa.companion_receipts FROM PUBLIC,anon,authenticated,travel_worker;
-- Authoritative quest-receipt ownership shape; never trusts a local journal.
CREATE FUNCTION travel_qa.companion_view(p_character text,p_snap jsonb)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
 SELECT p_snap||jsonb_build_object('companion_state',jsonb_build_object(
 'scope','verified_character',
 'observations',coalesce((SELECT jsonb_agg(note ORDER BY note) FROM travel_qa.field_observations WHERE character_id=p_character),'[]'::jsonb),
 'owned',coalesce((SELECT jsonb_agg(companion ORDER BY companion) FROM travel_qa.companion_ownership WHERE character_id=p_character),'[]'::jsonb)))
$$;
ALTER FUNCTION travel_qa.companion_view(text,jsonb) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.companion_view(text,jsonb) FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.companion_action(p_account text,p_character text,p_instance text,p_revision bigint,p_request text,p_operation text,p_target text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE s travel_qa.characters%ROWTYPE; prior travel_qa.companion_receipts%ROWTYPE; snap jsonb; px float8; pz float8; need text[]; changed integer;
BEGIN
 IF p_revision IS NULL OR p_revision NOT BETWEEN 0 AND 9007199254740990 OR p_request IS NULL OR p_request !~ '^[A-Za-z0-9_-]{1,64}$' OR p_operation IS NULL OR p_operation NOT IN ('state','observe','befriend') OR p_target IS NULL THEN RETURN travel_qa.denied('invalid_request'); END IF;
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 snap:=travel_qa.snapshot(p_account,p_character);
 IF snap->>'ok' IS DISTINCT FROM 'true' THEN RETURN travel_qa.denied('unavailable'); END IF;
 IF p_operation='state' THEN
  IF p_target<>'' THEN RETURN travel_qa.denied('invalid_request'); END IF;
  IF p_revision<>s.revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
  RETURN travel_qa.companion_view(p_character,snap);
 END IF;
 IF s.region<>'underroot_lumenwater' THEN RETURN travel_qa.denied('wrong_region'); END IF;
 IF p_operation='observe' THEN
  SELECT x,z INTO px,pz FROM (VALUES
   ('spring',750.,396.),('fungal_bank',738.,405.),('root_span',762.,397.5),('waterline',744.,404.),('stone_vista',764.,407.),
   ('survey_post',738.,395.),('reed_notch',735.,409.),('shell_imprint',755.,409.),('silt_measure',756.,393.),('weathered_mark',745.,392.)) v(note,x,z)
  WHERE note=p_target;
  IF NOT FOUND THEN RETURN travel_qa.denied('invalid_target'); END IF;
 ELSE
  CASE p_target
   WHEN 'chorling:gleamcoil' THEN px:=755; pz:=409; need:=ARRAY['spring','waterline','shell_imprint'];
   WHEN 'chorling:wayroot' THEN px:=745; pz:=392; need:=ARRAY['root_span','survey_post','weathered_mark'];
   ELSE RETURN travel_qa.denied('invalid_target');
  END CASE;
 END IF;
 IF power(s.x-px,2)+power(s.z-pz,2)>2.56 THEN RETURN travel_qa.denied('out_of_range'); END IF;
 SELECT * INTO prior FROM travel_qa.companion_receipts WHERE character_id=p_character AND request_id=p_request;
 IF FOUND THEN
  IF prior.instance_id<>p_instance OR prior.operation<>p_operation OR prior.target<>p_target OR prior.expected_revision<>p_revision THEN RETURN travel_qa.denied('request_id_conflict'); END IF;
  IF prior.committed_revision<>s.revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
  RETURN travel_qa.companion_view(p_character,snap)||'{"replayed":true}'::jsonb;
 END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 IF p_operation='observe' THEN
  INSERT INTO travel_qa.field_observations VALUES(p_character,p_target) ON CONFLICT DO NOTHING;
 ELSE
  IF EXISTS(SELECT 1 FROM unnest(need) n WHERE NOT EXISTS(SELECT 1 FROM travel_qa.field_observations f WHERE f.character_id=p_character AND f.note=n)) THEN RETURN travel_qa.denied('notes_required'); END IF;
  INSERT INTO travel_qa.companion_ownership VALUES(p_character,p_target) ON CONFLICT DO NOTHING;
 END IF;
 GET DIAGNOSTICS changed=ROW_COUNT;
 IF changed<>1 THEN RETURN travel_qa.denied('already_recorded'); END IF;
 UPDATE travel_qa.characters SET revision=revision+1 WHERE character_id=p_character;
 INSERT INTO travel_qa.companion_receipts VALUES(p_character,p_request,p_instance,p_operation,p_target,p_revision,p_revision+1);
 RETURN travel_qa.companion_view(p_character,travel_qa.snapshot(p_account,p_character));
END $$;
ALTER FUNCTION travel_qa.companion_action(text,text,text,bigint,text,text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.companion_action(text,text,text,bigint,text,text,text) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION travel_qa.companion_action(text,text,text,bigint,text,text,text) TO travel_worker;
