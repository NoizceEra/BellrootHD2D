-- LB10/LB13: candidate only. Apply AFTER production backup and restricted-role audit.
-- No retroactive inferred discoveries; new acquisitions only, server-owned.
BEGIN;
CREATE TABLE public.festival_progress (
 festival_id TEXT NOT NULL CHECK(length(festival_id) BETWEEN 10 AND 80),
 account_id UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 stage SMALLINT NOT NULL DEFAULT 0 CHECK(stage BETWEEN 0 AND 3),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(festival_id,account_id)
);
CREATE INDEX festival_progress_owner ON public.festival_progress(character_id,updated_at);
CREATE TABLE public.character_discoveries (
 character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 item_id TEXT NOT NULL CHECK(length(item_id) BETWEEN 1 AND 80),
 first_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(character_id,item_id)
);
DO $$
DECLARE t TEXT; r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 FOREACH t IN ARRAY ARRAY['festival_progress','character_discoveries'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC',t);
  FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
   IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM %I',t,r);
    FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
     IF has_table_privilege(r,'public.'||t,privilege) THEN
      RAISE EXCEPTION 'Inherited browser grant: % % %',r,t,privilege;
     END IF;
    END LOOP;
   END IF;
  END LOOP;
  EXECUTE format('GRANT SELECT,INSERT,UPDATE ON TABLE public.%I TO bellroot_server',t);
  EXECUTE format('CREATE POLICY server_all ON public.%I FOR ALL TO bellroot_server USING (true) WITH CHECK (true)',t);
 END LOOP;
END $$;
COMMIT;
