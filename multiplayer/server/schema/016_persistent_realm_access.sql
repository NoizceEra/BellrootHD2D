-- Staged persistent-realm readiness access; apply only as migration administrator
-- after verified backup and separate production approval. No player-data mutation.
BEGIN;
DO $$
DECLARE t text; r text; p text; allowed text;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='bellroot_server'
   AND NOT rolsuper AND NOT rolbypassrls AND NOT rolcreaterole AND NOT rolcreatedb) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 IF has_schema_privilege('bellroot_server','public','CREATE') THEN
  RAISE EXCEPTION 'bellroot_server must not create objects in public';
 END IF;
 FOREACH t IN ARRAY ARRAY['player_accounts','auth_identities','player_characters','character_inventory','character_quests','world_objects','mutation_receipts'] LOOP
  IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename=t
    AND NOT (policyname='server_all' AND roles=ARRAY['bellroot_server']::name[] AND cmd='ALL'
      AND qual='true' AND with_check='true')) THEN
   RAISE EXCEPTION 'Unexpected foundation policy on %; review before migration',t;
  END IF;
  IF EXISTS(SELECT 1 FROM pg_class c JOIN pg_namespace n ON c.relnamespace=n.oid
    WHERE n.nspname='public' AND c.relname=t AND pg_has_role('bellroot_server',c.relowner,'MEMBER')) THEN
   RAISE EXCEPTION 'bellroot_server must not own foundation table %',t;
  END IF;
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC,bellroot_server',t);
  FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
   IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM %I',t,r);
    FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
     IF has_table_privilege(r,'public.'||t,p) OR (p IN ('SELECT','INSERT','UPDATE','REFERENCES') AND has_any_column_privilege(r,'public.'||t,p)) THEN
      RAISE EXCEPTION 'Inherited browser privilege on foundation: % % %',r,t,p;
     END IF;
    END LOOP;
   END IF;
  END LOOP;
  allowed := CASE t
   WHEN 'player_accounts' THEN 'SELECT,INSERT'
   WHEN 'auth_identities' THEN 'SELECT,INSERT'
   WHEN 'player_characters' THEN 'SELECT,INSERT,UPDATE'
   WHEN 'character_inventory' THEN 'SELECT,INSERT,UPDATE,DELETE'
   WHEN 'character_quests' THEN 'SELECT,INSERT,UPDATE,DELETE'
   WHEN 'world_objects' THEN 'SELECT'
   WHEN 'mutation_receipts' THEN 'SELECT,INSERT' END;
  EXECUTE format('GRANT %s ON TABLE public.%I TO bellroot_server',allowed,t);
  EXECUTE format('DROP POLICY IF EXISTS server_all ON public.%I',t);
  EXECUTE format('CREATE POLICY server_all ON public.%I FOR ALL TO bellroot_server USING (true) WITH CHECK (true)',t);
 END LOOP;
 -- Ledger contains only deployment metadata. Grant exact two columns, never
 -- ledger writes, ownership, timestamps, or browser access.
 IF EXISTS (SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='bellroot_schema_migrations') THEN
  RAISE EXCEPTION 'Unexpected migration ledger policy; review before migration';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_class c JOIN pg_namespace n ON c.relnamespace=n.oid
    WHERE n.nspname='public' AND c.relname='bellroot_schema_migrations' AND pg_has_role('bellroot_server',c.relowner,'MEMBER')) THEN
  RAISE EXCEPTION 'bellroot_server must not own migration ledger';
 END IF;
 ALTER TABLE public.bellroot_schema_migrations ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.bellroot_schema_migrations FROM PUBLIC,bellroot_server;
 REVOKE ALL (name,sha256,applied_at) ON public.bellroot_schema_migrations FROM PUBLIC,bellroot_server;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.bellroot_schema_migrations FROM %I',r);
   EXECUTE format('REVOKE ALL (name,sha256,applied_at) ON public.bellroot_schema_migrations FROM %I',r);
   FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.bellroot_schema_migrations',p) OR (p IN ('SELECT','INSERT','UPDATE','REFERENCES') AND has_any_column_privilege(r,'public.bellroot_schema_migrations',p)) THEN
     RAISE EXCEPTION 'Inherited browser ledger privilege: % %',r,p;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT(name,sha256) ON public.bellroot_schema_migrations TO bellroot_server;
 CREATE POLICY ledger_readiness ON public.bellroot_schema_migrations FOR SELECT TO bellroot_server USING (true);
 IF has_column_privilege('bellroot_server','public.bellroot_schema_migrations','applied_at','SELECT')
  OR has_table_privilege('bellroot_server','public.bellroot_schema_migrations','SELECT') THEN
  RAISE EXCEPTION 'Unexpected inherited migration ledger read';
 END IF;
 FOREACH p IN ARRAY ARRAY['INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
  IF has_table_privilege('bellroot_server','public.bellroot_schema_migrations',p) OR (p IN ('INSERT','UPDATE','REFERENCES') AND has_any_column_privilege('bellroot_server','public.bellroot_schema_migrations',p)) THEN
   RAISE EXCEPTION 'Unexpected inherited migration ledger privilege: %',p;
  END IF;
 END LOOP;
END $$;
COMMIT;
