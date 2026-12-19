-- Durable offline mail (mail_v1 follow-up from the bounded in-memory store).
-- Until this is applied, the server probes for the table and mail stays
-- in-memory (restart loses undelivered letters); applying it needs
-- backup/restore + restricted-role checks, same as schema 012.
-- Bounds mirror world_mail.js: at most 20 letters per recipient (enforced
-- in the repository transaction), 280-character bodies, 14-day expiry
-- (pruned on access). Account ids are server-only and never serialized.
BEGIN;
CREATE TABLE public.social_mail (
 mail_id UUID PRIMARY KEY,
 recipient UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 sender UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 from_handle TEXT NOT NULL CHECK(char_length(from_handle) BETWEEN 2 AND 20),
 body TEXT NOT NULL CHECK(char_length(body) BETWEEN 1 AND 280),
 is_read BOOLEAN NOT NULL DEFAULT false,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 CHECK(recipient<>sender)
);
CREATE INDEX social_mail_inbox ON public.social_mail(recipient,created_at,mail_id);
DO $$
DECLARE r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 ALTER TABLE public.social_mail ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.social_mail FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.social_mail FROM %I',r);
   FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.social_mail',privilege) THEN
     RAISE EXCEPTION 'Inherited browser grant: % %',r,privilege;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT,INSERT,UPDATE,DELETE ON TABLE public.social_mail TO bellroot_server;
 CREATE POLICY server_all ON public.social_mail FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
END $$;
COMMIT;
