-- LB12 candidate: durable boss reward obligations, payable via existing idempotent reward receipts.
-- Apply only after backup/restore and restricted-role verification.
BEGIN;
CREATE TABLE public.boss_reward_claims (
 event_id TEXT NOT NULL CHECK(length(event_id) BETWEEN 20 AND 80),
 character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 account_id UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','paid')),
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 paid_at TIMESTAMPTZ,
 PRIMARY KEY(event_id,character_id),
 CHECK((status='paid' AND paid_at IS NOT NULL) OR (status='pending' AND paid_at IS NULL))
);
CREATE INDEX boss_pending_owner ON public.boss_reward_claims(account_id,character_id,status);
DO $$
DECLARE r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 ALTER TABLE public.boss_reward_claims ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.boss_reward_claims FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.boss_reward_claims FROM %I',r);
   FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.boss_reward_claims',privilege) THEN
     RAISE EXCEPTION 'Inherited browser grant: % %',r,privilege;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT,INSERT,UPDATE ON TABLE public.boss_reward_claims TO bellroot_server;
 CREATE POLICY server_all ON public.boss_reward_claims FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
END $$;
COMMIT;
