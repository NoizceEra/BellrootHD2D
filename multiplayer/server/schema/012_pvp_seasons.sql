-- Candidate migration. Apply only after verified backup, restore and role checks.
BEGIN;
CREATE TABLE public.pvp_season_ratings (
 season TEXT NOT NULL CHECK(length(season)=7),
 character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 rating INTEGER NOT NULL DEFAULT 1000 CHECK(rating BETWEEN 0 AND 100000),
 wins INTEGER NOT NULL DEFAULT 0 CHECK(wins>=0),
 losses INTEGER NOT NULL DEFAULT 0 CHECK(losses>=0),
 updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 PRIMARY KEY(season,character_id)
);
CREATE TABLE public.pvp_ranked_receipts (
 match_id UUID PRIMARY KEY,
 season TEXT NOT NULL CHECK(length(season)=7),
 winner_character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 loser_character_id UUID NOT NULL REFERENCES public.player_characters(character_id) ON DELETE CASCADE,
 pair_a UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 pair_b UUID NOT NULL REFERENCES public.player_accounts(account_id) ON DELETE CASCADE,
 match_day DATE NOT NULL,
 rated BOOLEAN NOT NULL,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 CHECK(winner_character_id<>loser_character_id),
 CHECK(pair_a<>pair_b)
);
CREATE INDEX pvp_season_leaders ON public.pvp_season_ratings(season,rating DESC,wins DESC);
CREATE INDEX pvp_pair_day ON public.pvp_ranked_receipts(pair_a,pair_b,match_day,rated);
DO $$
DECLARE t TEXT; r TEXT; privilege TEXT;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 FOREACH t IN ARRAY ARRAY['pvp_season_ratings','pvp_ranked_receipts'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('REVOKE ALL ON TABLE public.%I FROM PUBLIC',t);
  FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
   IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
    EXECUTE format('REVOKE ALL ON TABLE public.%I FROM %I',t,r);
    FOREACH privilege IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
     IF has_table_privilege(r,'public.'||t,privilege) THEN
      RAISE EXCEPTION 'Unexpected inherited grant: % % %',r,t,privilege;
     END IF;
    END LOOP;
   END IF;
  END LOOP;
  EXECUTE format('GRANT SELECT,INSERT ON TABLE public.%I TO bellroot_server',t);
  EXECUTE format('CREATE POLICY server_all ON public.%I FOR ALL TO bellroot_server USING (true) WITH CHECK (true)',t);
 END LOOP;
 GRANT UPDATE ON TABLE public.pvp_season_ratings TO bellroot_server;
END $$;
COMMIT;
