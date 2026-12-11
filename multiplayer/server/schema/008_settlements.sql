-- LW01: shared garden progression. Administrator-only, after recovery approval.
BEGIN;
CREATE TABLE public.settlement_projects (
 project_id TEXT PRIMARY KEY CHECK(project_id='chimecross_resting_garden'),
 points INTEGER NOT NULL DEFAULT 0 CHECK(points BETWEEN 0 AND 60),
 revision INTEGER NOT NULL DEFAULT 0 CHECK(revision BETWEEN 0 AND 60),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
INSERT INTO public.settlement_projects(project_id) VALUES ('chimecross_resting_garden');
CREATE TABLE public.settlement_daily (
 project_id TEXT NOT NULL REFERENCES public.settlement_projects(project_id),
 account_id UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 utc_day DATE NOT NULL,
 points INTEGER NOT NULL CHECK(points BETWEEN 1 AND 10),
 PRIMARY KEY(project_id,account_id,utc_day)
);
DO $$
DECLARE t text; r text; p text;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 FOREACH t IN ARRAY ARRAY['settlement_projects','settlement_daily'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC',t);
  FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
   IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM %I',t,r);
    FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
     IF has_table_privilege(r,'public.'||t,p) THEN RAISE EXCEPTION 'Inherited browser grant: % % %',r,t,p; END IF;
    END LOOP;
   END IF;
  END LOOP;
  EXECUTE format('GRANT SELECT,INSERT,UPDATE ON TABLE public.%I TO bellroot_server',t);
  EXECUTE format('CREATE POLICY server_all ON public.%I FOR ALL TO bellroot_server USING (true) WITH CHECK (true)',t);
 END LOOP;
END $$;
COMMIT;
