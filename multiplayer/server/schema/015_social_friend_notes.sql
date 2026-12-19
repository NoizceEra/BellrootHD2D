-- Private per-friend notes (friend_notes_v1): a note only its owner ever
-- sees, attached to an accepted friend (e.g. "healer, runs Fen on
-- Fridays"). The friend is never notified and never receives it.
-- Until this is applied, the server probes for the table and notes stay
-- in a bounded in-memory map (a restart clears them), the same
-- probe-and-degrade pattern as schema 012 (mutes), 013 (mail) and 014
-- (guild MOTD). Bounds mirror world_social_repository.js: at most 120
-- characters, no links (enforced server-side), accepted friends only,
-- deleted when the friendship is removed or either side blocks.
BEGIN;
CREATE TABLE public.social_friend_notes (
 owner UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 friend UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 note TEXT NOT NULL CHECK(char_length(note) BETWEEN 1 AND 120),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(owner,friend), CHECK(owner<>friend)
);
DO $$
DECLARE r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 ALTER TABLE public.social_friend_notes ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.social_friend_notes FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.social_friend_notes FROM %I',r);
   FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.social_friend_notes',privilege) THEN
     RAISE EXCEPTION 'Inherited browser grant: % %',r,privilege;
    END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT,INSERT,UPDATE,DELETE ON TABLE public.social_friend_notes TO bellroot_server;
 CREATE POLICY server_all ON public.social_friend_notes FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
END $$;
COMMIT;
