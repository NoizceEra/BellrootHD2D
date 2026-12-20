-- Account-keyed durable chat mutes (recipient-side moderation).
-- Until this is applied, the server probes for the table and mutes stay
-- session-only; applying it needs backup/restore + restricted-role checks.
BEGIN;
CREATE TABLE public.social_mutes (
 muter UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 muted UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(muter,muted), CHECK(muter<>muted)
);
DO $$
DECLARE r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 ALTER TABLE public.social_mutes ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.social_mutes FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.social_mutes FROM %I',r);
   FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.social_mutes',privilege) THEN
     RAISE EXCEPTION 'Inherited browser grant: % %',r,privilege;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT,INSERT,DELETE ON TABLE public.social_mutes TO bellroot_server;
 CREATE POLICY server_all ON public.social_mutes FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
END $$;
COMMIT;
