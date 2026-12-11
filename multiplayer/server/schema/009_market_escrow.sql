-- LW09: staged development escrow. NOT for live migration before recovery approval.
BEGIN;
CREATE TABLE public.market_escrow (
 listing_id UUID PRIMARY KEY,
 seller_id UUID NOT NULL REFERENCES public.player_characters(character_id),
 buyer_id UUID REFERENCES public.player_characters(character_id),
 item_id TEXT NOT NULL CHECK(item_id IN ('root_fibre','iron_bloom')),
 quantity INTEGER NOT NULL CHECK(quantity BETWEEN 1 AND 99),
 unit_price INTEGER NOT NULL CHECK(unit_price BETWEEN 1 AND 10000),
 created_ms BIGINT NOT NULL CHECK(created_ms >= 0),
 expires_ms BIGINT NOT NULL CHECK(expires_ms=created_ms+86400000),
 status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open','sold','return_pending','returned')),
 CHECK((status='sold' AND buyer_id IS NOT NULL AND buyer_id<>seller_id) OR (status<>'sold' AND buyer_id IS NULL))
);
CREATE INDEX market_escrow_seller ON public.market_escrow(seller_id,status);
CREATE INDEX market_escrow_expiry ON public.market_escrow(status,expires_ms);
DO $$
DECLARE r text; p text;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='bellroot_server' AND NOT rolsuper AND NOT rolbypassrls) THEN
  RAISE EXCEPTION 'Expected restricted bellroot_server role is missing';
 END IF;
 ALTER TABLE public.market_escrow ENABLE ROW LEVEL SECURITY;
 REVOKE ALL ON TABLE public.market_escrow FROM PUBLIC;
 FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
  IF EXISTS(SELECT 1 FROM pg_roles WHERE rolname=r) THEN
   EXECUTE format('REVOKE ALL ON TABLE public.market_escrow FROM %I',r);
   FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.market_escrow',p) THEN RAISE EXCEPTION 'Inherited browser grant: % %',r,p; END IF;
   END LOOP;
  END IF;
 END LOOP;
 GRANT SELECT,INSERT,UPDATE ON TABLE public.market_escrow TO bellroot_server;
 CREATE POLICY server_all ON public.market_escrow FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
END $$;
COMMIT;
