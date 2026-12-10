-- Release access parity for the restricted production application role.
-- Apply with a migration administrator only after verified recovery.
-- Never grant browser roles access to server-owned state.
BEGIN;
DO $$
DECLARE t text;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 FOREACH t IN ARRAY ARRAY['social_preferences','social_friends','social_blocks','social_guilds','social_guild_members','social_guild_invites','social_guild_receipts','social_guild_activity','economy_equipment','economy_stock','character_homes'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC',t);
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='anon') THEN
   EXECUTE format('REVOKE ALL ON TABLE public.%I FROM anon',t);
  END IF;
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname='authenticated') THEN
   EXECUTE format('REVOKE ALL ON TABLE public.%I FROM authenticated',t);
  END IF;
  EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.%I TO bellroot_server',t);
  IF EXISTS(SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename=t AND policyname='server_all') THEN
   RAISE EXCEPTION 'Unexpected existing server_all policy on %; review before migration',t;
  END IF;
  EXECUTE format('CREATE POLICY server_all ON public.%I FOR ALL TO bellroot_server USING (true) WITH CHECK (true)',t);
 END LOOP;
END $$;
COMMIT;
