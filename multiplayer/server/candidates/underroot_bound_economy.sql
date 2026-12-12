-- Private shared economy contract, exported verbatim from existing Godot content.
-- No production migration, normal inventory, or client-supplied resource quantities.
CREATE TABLE travel_qa.economy_contract(id int PRIMARY KEY CHECK(id=1), spec jsonb NOT NULL);
ALTER TABLE travel_qa.economy_contract OWNER TO travel_owner;
ALTER TABLE travel_qa.economy_contract ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON travel_qa.economy_contract FROM PUBLIC,anon,authenticated,travel_worker;
ALTER TABLE travel_qa.supplies ADD COLUMN extra jsonb NOT NULL DEFAULT '{}',
 ADD COLUMN collected jsonb NOT NULL DEFAULT '[]', ADD COLUMN done jsonb NOT NULL DEFAULT '[]',
 ADD COLUMN crafted jsonb NOT NULL DEFAULT '[]', ADD COLUMN equipped jsonb NOT NULL DEFAULT '{}';
CREATE TABLE travel_qa.economy_receipts(
 character_id text REFERENCES travel_qa.characters ON DELETE CASCADE,
 request_id text, action text NOT NULL, target text NOT NULL,
 expected_revision bigint NOT NULL, committed_revision bigint NOT NULL,
 PRIMARY KEY(character_id,request_id)
);
ALTER TABLE travel_qa.economy_receipts OWNER TO travel_owner;
ALTER TABLE travel_qa.economy_receipts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON travel_qa.economy_receipts FROM PUBLIC,anon,authenticated,travel_worker;
CREATE OR REPLACE FUNCTION travel_qa.with_supplies(p_character text,p_result jsonb)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
 SELECT CASE WHEN p_result->>'ok'='true' THEN p_result||jsonb_build_object('supplies',
 coalesce((SELECT extra||jsonb_build_object('silt_pearl',pearl,'lantern_resin',resin,'rootglass',rootglass,'reed_fibre',fibre,'traded_resin',traded_resin,'traded_fibre',traded_fibre)
 FROM travel_qa.supplies WHERE character_id=p_character),'{"silt_pearl":0,"lantern_resin":0,"rootglass":0,"reed_fibre":0,"traded_resin":false,"traded_fibre":false}'::jsonb),
 'economy',coalesce((SELECT jsonb_build_object('collected',collected,'done',done,'crafted',crafted,'equipped',equipped) FROM travel_qa.supplies WHERE character_id=p_character),'{"collected":[],"done":[],"crafted":[],"equipped":{}}'::jsonb))
 ELSE p_result END
$$;
-- Serialize the snapshot with all writes to the same expedition row, so
-- supplies never describe a different revision than the position.
CREATE OR REPLACE FUNCTION travel_qa.snapshot(p_account text,p_character text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
BEGIN
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 PERFORM 1 FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account FOR SHARE;
 RETURN travel_qa.with_supplies(p_character,travel_qa.snapshot_inner(p_account,p_character));
END $$;
CREATE FUNCTION travel_qa.pay_recipe(bag jsonb,recipe jsonb,item text)
RETURNS jsonb LANGUAGE plpgsql IMMUTABLE SET search_path=pg_catalog AS $$
DECLARE r record;
BEGIN
 IF recipe IS NULL OR coalesce((bag->>item)::int,0)>0 THEN RETURN NULL; END IF;
 FOR r IN SELECT * FROM jsonb_each_text(recipe) LOOP
  IF coalesce((bag->>r.key)::int,0)<r.value::int THEN RETURN NULL; END IF;
 END LOOP;
 FOR r IN SELECT * FROM jsonb_each_text(recipe) LOOP
  bag:=jsonb_set(bag,ARRAY[r.key],to_jsonb((bag->>r.key)::int-r.value::int),true);
 END LOOP;
 RETURN jsonb_set(bag,ARRAY[item],'1'::jsonb,true);
END $$;
ALTER FUNCTION travel_qa.pay_recipe(jsonb,jsonb,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.pay_recipe(jsonb,jsonb,text) FROM PUBLIC,anon,authenticated,travel_worker;
CREATE FUNCTION travel_qa.economy_action(p_account text,p_character text,p_instance text,p_revision bigint,p_request text,p_action text,p_target text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,travel_qa AS $$
DECLARE s travel_qa.characters%ROWTYPE; b travel_qa.supplies%ROWTYPE; prior travel_qa.economy_receipts%ROWTYPE;
 snap jsonb; c jsonb; site jsonb; bag jsonb; paid jsonb; q jsonb; r record; gear jsonb; kit text; changed boolean:=false;
BEGIN
 IF p_revision IS NULL OR p_revision NOT BETWEEN 0 AND 9007199254740990 OR p_request IS NULL OR p_request !~ '^[A-Za-z0-9_-]{1,64}$' OR p_target IS NULL OR p_target !~ '^[a-z_]{1,64}$' OR p_action IS NULL OR p_action NOT IN ('visit','craft','equip','unequip') THEN RETURN travel_qa.denied('invalid_request'); END IF;
 IF NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE character_id=p_character AND account_id=p_account AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND THEN RETURN travel_qa.denied('unauthorized'); END IF;
 snap:=travel_qa.snapshot_inner(p_account,p_character);
 IF NOT coalesce((snap->>'ok')::boolean,false) THEN RETURN travel_qa.denied('unavailable'); END IF;
 SELECT spec INTO c FROM travel_qa.economy_contract WHERE id=1;
 IF NOT FOUND THEN RETURN travel_qa.denied('contract_unavailable'); END IF;
 site:=c->'sites'->s.region->(CASE WHEN p_action='visit' THEN p_target ELSE 'forge' END);
 IF site IS NULL OR power(s.x-(site->>0)::float8,2)+power(s.z-(site->>1)::float8,2)>power((c->>'radius')::float8,2) THEN RETURN travel_qa.denied('out_of_range'); END IF;
 SELECT * INTO prior FROM travel_qa.economy_receipts WHERE character_id=p_character AND request_id=p_request;
 IF FOUND THEN
  IF prior.action<>p_action OR prior.target<>p_target OR prior.expected_revision<>p_revision THEN RETURN travel_qa.denied('request_id_conflict'); END IF;
  IF prior.committed_revision<>s.revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
  RETURN travel_qa.with_supplies(p_character,snap)||'{"replayed":true}'::jsonb;
 END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 INSERT INTO travel_qa.supplies(character_id) VALUES(p_character) ON CONFLICT DO NOTHING;
 SELECT * INTO b FROM travel_qa.supplies WHERE character_id=p_character FOR UPDATE;
 bag:=b.extra||jsonb_build_object('silt_pearl',b.pearl,'lantern_resin',b.resin,'rootglass',b.rootglass,'reed_fibre',b.fibre);
 IF p_action='visit' THEN
  IF c->'gather' ? p_target AND NOT b.collected ? p_target THEN
   FOR r IN SELECT * FROM jsonb_each_text(c->'gather'->p_target) LOOP
    bag:=jsonb_set(bag,ARRAY[r.key],to_jsonb(coalesce((bag->>r.key)::int,0)+r.value::int),true);
   END LOOP;
   b.collected:=b.collected||to_jsonb(p_target);changed:=true;
  END IF;
  FOR q IN SELECT v FROM jsonb_array_elements(c->'quests') v LOOP
   IF q->>'region'<>s.region OR q->>'site'<>p_target OR b.done ? (q->>'id') OR EXISTS(SELECT 1 FROM jsonb_array_elements_text(q->'requires') x WHERE NOT b.done ? x) THEN CONTINUE; END IF;
   IF q ? 'craft' AND coalesce((bag->>(q->>'craft'))::int,0)<1 THEN
    paid:=travel_qa.pay_recipe(bag,c->'recipes'->(q->>'craft'),q->>'craft');
    IF paid IS NULL THEN EXIT; END IF;
    bag:=paid;b.crafted:=b.crafted||to_jsonb(q->>'craft');
   END IF;
   b.done:=b.done||to_jsonb(q->>'id');changed:=true;EXIT;
  END LOOP;
 ELSE
  IF NOT b.done ? 'lantern_craft' THEN RETURN travel_qa.denied('quest_required'); END IF;
  IF p_action='craft' THEN
   paid:=travel_qa.pay_recipe(bag,c->'recipes'->p_target,p_target);
   IF paid IS NULL THEN RETURN travel_qa.denied('unavailable'); END IF;
   bag:=paid;b.crafted:=b.crafted||to_jsonb(p_target);changed:=true;
  ELSIF p_action='equip' THEN
   SELECT calling INTO kit FROM public.player_characters WHERE character_id::text=p_character;
   gear:=c->'gear'->p_target;
   IF gear IS NULL OR coalesce((bag->>p_target)::int,0)<>1 OR (gear->>'kit'<>'' AND gear->>'kit'<>kit) THEN RETURN travel_qa.denied('unavailable'); END IF;
   IF b.equipped->>(gear->>'slot') IS DISTINCT FROM p_target THEN b.equipped:=jsonb_set(b.equipped,ARRAY[gear->>'slot'],to_jsonb(p_target),true);changed:=true;END IF;
  ELSE
   IF b.equipped ? p_target THEN b.equipped:=b.equipped-p_target;changed:=true;END IF;
  END IF;
 END IF;
 IF NOT changed THEN RETURN travel_qa.denied('unavailable'); END IF;
 UPDATE travel_qa.supplies SET pearl=(bag->>'silt_pearl')::int,resin=(bag->>'lantern_resin')::int,rootglass=(bag->>'rootglass')::int,fibre=(bag->>'reed_fibre')::int,
 extra=bag-ARRAY['silt_pearl','lantern_resin','rootglass','reed_fibre'],collected=b.collected,done=b.done,crafted=b.crafted,equipped=b.equipped WHERE character_id=p_character;
 UPDATE travel_qa.characters SET revision=revision+1 WHERE character_id=p_character;
 INSERT INTO travel_qa.economy_receipts VALUES(p_character,p_request,p_action,p_target,p_revision,p_revision+1);
 -- Equip/unequip may repeat, unlike finite gathers and crafts; bound stale receipts.
 DELETE FROM travel_qa.economy_receipts WHERE character_id=p_character AND expected_revision<=p_revision-32;
 RETURN travel_qa.with_supplies(p_character,travel_qa.snapshot_inner(p_account,p_character));
END $$;
ALTER FUNCTION travel_qa.economy_action(text,text,text,bigint,text,text,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION travel_qa.economy_action(text,text,text,bigint,text,text,text) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION travel_qa.economy_action(text,text,text,bigint,text,text,text) TO travel_worker;
