-- Private QA migration. Apply after underroot_bound_vault and exterior_campaign_progress.
-- No public route or save flag is authorized by this migration.
BEGIN;
CREATE TABLE exterior_qa.briefing_receipts (
 character_id uuid PRIMARY KEY REFERENCES public.player_characters(character_id),
 briefing_id uuid NOT NULL UNIQUE, revoked boolean NOT NULL DEFAULT false
);
CREATE TABLE exterior_qa.transcriptions (
 character_id uuid PRIMARY KEY REFERENCES exterior_qa.predecessor(character_id),
 vault_instance text NOT NULL, briefing_id uuid NOT NULL REFERENCES exterior_qa.briefing_receipts(briefing_id),
 choice text NOT NULL CHECK(choice IN ('preserve','share')),
 recorded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
ALTER TABLE exterior_qa.briefing_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE exterior_qa.transcriptions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON exterior_qa.briefing_receipts,exterior_qa.transcriptions FROM PUBLIC,anon,authenticated,service_role,bellroot_server,travel_worker;
GRANT USAGE ON SCHEMA exterior_qa TO travel_owner;
GRANT SELECT ON exterior_qa.briefing_receipts,exterior_qa.transcriptions,exterior_qa.predecessor TO travel_owner;
GRANT INSERT ON exterior_qa.predecessor,exterior_qa.transcriptions TO travel_owner;
-- Row locks for revocation fencing; no exposed function writes briefing or revocation.
GRANT UPDATE(revoked) ON exterior_qa.briefing_receipts,exterior_qa.predecessor TO travel_owner;
CREATE POLICY briefing_read ON exterior_qa.briefing_receipts FOR SELECT TO travel_owner USING(true);
CREATE POLICY briefing_lock ON exterior_qa.briefing_receipts FOR UPDATE TO travel_owner USING(true) WITH CHECK(false);
CREATE POLICY predecessor_read_bridge ON exterior_qa.predecessor FOR SELECT TO travel_owner USING(true);
CREATE POLICY predecessor_lock_bridge ON exterior_qa.predecessor FOR UPDATE TO travel_owner USING(true) WITH CHECK(false);
CREATE POLICY predecessor_issue_bridge ON exterior_qa.predecessor FOR INSERT TO travel_owner WITH CHECK(NOT revoked);
CREATE POLICY transcription_read ON exterior_qa.transcriptions FOR SELECT TO travel_owner USING(true);
CREATE POLICY transcription_issue ON exterior_qa.transcriptions FOR INSERT TO travel_owner WITH CHECK(true);
-- Revoking the upstream briefing must also revoke the derived exterior proof.
CREATE FUNCTION exterior_qa.revoke_briefing_proof() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
BEGIN
 IF NEW.revoked THEN
  UPDATE exterior_qa.predecessor SET revoked=true WHERE character_id=NEW.character_id
   AND EXISTS(SELECT 1 FROM exterior_qa.transcriptions t WHERE t.character_id=NEW.character_id AND t.briefing_id=NEW.briefing_id);
 END IF;
 RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION exterior_qa.revoke_briefing_proof() FROM PUBLIC,anon,authenticated,service_role,bellroot_server,travel_worker;
CREATE TRIGGER briefing_revoke AFTER UPDATE OF revoked ON exterior_qa.briefing_receipts FOR EACH ROW EXECUTE FUNCTION exterior_qa.revoke_briefing_proof();
CREATE FUNCTION exterior_qa.transcribe(p_account text,p_character text,p_instance text,p_revision bigint,p_choice text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog AS $$
DECLARE s travel_qa.characters%ROWTYPE; r travel_qa.vault_runs%ROWTYPE; m travel_qa.vault_members%ROWTYPE;
 b exterior_qa.briefing_receipts%ROWTYPE; v exterior_qa.predecessor%ROWTYPE; t exterior_qa.transcriptions%ROWTYPE;
BEGIN
 IF p_revision IS NULL OR p_revision<0 OR p_choice IS NULL OR p_choice NOT IN ('preserve','share') OR NOT travel_qa.bound_owner(p_account,p_character) THEN RETURN travel_qa.denied('unauthorized'); END IF;
 SELECT * INTO r FROM travel_qa.vault_runs WHERE instance_id=p_instance FOR UPDATE;
 IF NOT FOUND OR r.stage<>3 OR r.hp<>0 THEN RETURN travel_qa.denied('vault_incomplete'); END IF;
 IF r.expires_at<=clock_timestamp() THEN RETURN travel_qa.denied('vault_expired'); END IF;
 SELECT * INTO s FROM travel_qa.characters WHERE account_id=p_account AND character_id=p_character AND instance_id=p_instance FOR UPDATE;
 IF NOT FOUND OR NOT s.charter OR NOT s.alive OR s.in_combat OR s.region<>'underroot_vault' OR s.memory<>'["boot","accord_ledger","memorial_register","annex_index"]'::jsonb THEN RETURN travel_qa.denied('unavailable'); END IF;
 IF s.revision<>p_revision THEN RETURN travel_qa.denied('stale_revision'); END IF;
 IF NOT EXISTS(SELECT 1 FROM travel_qa.contracts c WHERE c.id=1 AND travel_qa.clear_arrival(c.collision,s.region,s.x,s.z)) THEN RETURN travel_qa.denied('blocked_geometry'); END IF;
 IF NOT (power(s.x-1162,2)+power(s.z-404,2)<=power(1.8,2)) THEN RETURN travel_qa.denied('out_of_range'); END IF;
 SELECT * INTO m FROM travel_qa.vault_members WHERE instance_id=p_instance AND account_id=p_account AND character_id=p_character;
 IF NOT FOUND OR NOT m.consented OR m.contribution<=0 OR m.hp<=0 OR NOT EXISTS(SELECT 1 FROM travel_qa.vault_claims q WHERE q.character_id=p_character AND q.instance_id=p_instance) THEN RETURN travel_qa.denied('claim_required'); END IF;
 SELECT * INTO b FROM exterior_qa.briefing_receipts WHERE character_id=p_character::uuid FOR SHARE;
 IF NOT FOUND OR b.revoked THEN RETURN travel_qa.denied('briefing_required'); END IF;
 SELECT * INTO v FROM exterior_qa.predecessor WHERE character_id=p_character::uuid FOR SHARE;
 IF FOUND THEN
  SELECT * INTO t FROM exterior_qa.transcriptions WHERE character_id=p_character::uuid;
  IF NOT FOUND OR v.revoked OR t.briefing_id<>b.briefing_id OR t.vault_instance<>p_instance OR t.choice<>p_choice THEN RETURN travel_qa.denied('proof_conflict'); END IF;
  RETURN jsonb_build_object('ok',true,'replayed',true,'revision',s.revision);
 END IF;
 INSERT INTO exterior_qa.predecessor(character_id,proof_id) VALUES(p_character::uuid,gen_random_uuid());
 INSERT INTO exterior_qa.transcriptions(character_id,vault_instance,briefing_id,choice) VALUES(p_character::uuid,p_instance,b.briefing_id,p_choice);
 RETURN jsonb_build_object('ok',true,'replayed',false,'revision',s.revision);
END $$;
ALTER FUNCTION exterior_qa.transcribe(text,text,text,bigint,text) OWNER TO travel_owner;
REVOKE ALL ON FUNCTION exterior_qa.transcribe(text,text,text,bigint,text) FROM PUBLIC,anon,authenticated,service_role,bellroot_server,travel_worker;
GRANT USAGE ON SCHEMA exterior_qa TO travel_worker;
GRANT EXECUTE ON FUNCTION exterior_qa.transcribe(text,text,text,bigint,text) TO travel_worker;
COMMIT;
