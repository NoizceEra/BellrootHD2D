-- Existing cloud-save table: reconcile access after schema 002.
-- No data changes. Run only as reviewed administrator after verified backup.
BEGIN;
DO $$
DECLARE r text; p text;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 -- 002 used IF NOT EXISTS. Refuse to reconcile a different historical table.
 IF (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND table_name='character_saves')<>4
    OR (SELECT count(*) FROM information_schema.columns WHERE table_schema='public' AND table_name='character_saves' AND is_nullable='NO' AND (
      (column_name='character_id' AND data_type='uuid' AND column_default IS NULL) OR
      (column_name='data' AND data_type='text' AND column_default IS NULL) OR
      (column_name='revision' AND data_type='bigint' AND column_default='1') OR
      (column_name='updated_at' AND data_type='timestamp with time zone' AND column_default='now()')
    ))<>4 THEN
  RAISE EXCEPTION 'character_saves shape differs from migration 002; review before migration';
 END IF;
 IF (SELECT array_agg(pg_get_constraintdef(oid) ORDER BY pg_get_constraintdef(oid)) FROM pg_constraint WHERE conrelid='public.character_saves'::regclass)
    IS DISTINCT FROM ARRAY['CHECK ((length(data) <= 200000))','CHECK ((revision >= 1))','FOREIGN KEY (character_id) REFERENCES player_characters(character_id) ON DELETE CASCADE','PRIMARY KEY (character_id)']::text[] THEN
  RAISE EXCEPTION 'character_saves constraints differ from migration 002; review before migration';
 END IF;
 ALTER TABLE public.character_saves ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.character_saves FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.character_saves FROM %I',r);
   FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.character_saves',p) THEN
     RAISE EXCEPTION 'Inherited browser privilege on character_saves: % %',r,p;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 -- Recreate only the reviewed server_all policy, or stop on unexpected policies.
 IF EXISTS(SELECT 1 FROM pg_policies WHERE schemaname='public' AND tablename='character_saves' AND NOT (policyname='server_all' AND roles=ARRAY['bellroot_server']::name[] AND cmd='ALL' AND qual='true' AND with_check='true')) THEN
  RAISE EXCEPTION 'Unexpected character_saves policy; review before migration';
 END IF;
 DROP POLICY IF EXISTS server_all ON public.character_saves;
 CREATE POLICY server_all ON public.character_saves FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
 GRANT SELECT,INSERT,UPDATE,DELETE ON TABLE public.character_saves TO bellroot_server;
END $$;
COMMIT;
