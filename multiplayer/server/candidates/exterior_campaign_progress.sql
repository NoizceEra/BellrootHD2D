-- Isolated candidate schema only; never apply to production.
-- Trusted predecessor issuer owns proof rows. Runtime cannot insert or update proof.
BEGIN;
CREATE SCHEMA exterior_qa;
REVOKE ALL ON SCHEMA exterior_qa FROM PUBLIC;
GRANT USAGE ON SCHEMA exterior_qa TO bellroot_server;
CREATE TABLE exterior_qa.predecessor (
 character_id uuid PRIMARY KEY REFERENCES public.player_characters(character_id),
 proof_id uuid NOT NULL UNIQUE, revoked boolean NOT NULL DEFAULT false
);
CREATE TABLE exterior_qa.progress (
 character_id uuid PRIMARY KEY REFERENCES exterior_qa.predecessor(character_id),
 account_id uuid NOT NULL REFERENCES public.player_accounts(account_id),
 instance_id text NOT NULL CHECK(length(instance_id) BETWEEN 1 AND 80),
 revision bigint NOT NULL CHECK(revision BETWEEN 0 AND 9007199254740991),
 region text NOT NULL, x float8 NOT NULL, z float8 NOT NULL,
 alive boolean NOT NULL DEFAULT true, in_combat boolean NOT NULL DEFAULT false,
 story jsonb NOT NULL DEFAULT '[]' CHECK(jsonb_typeof(story)='array' AND jsonb_array_length(story)<=7),
 records jsonb NOT NULL DEFAULT '{}' CHECK(jsonb_typeof(records)='object')
);
ALTER TABLE exterior_qa.predecessor ENABLE ROW LEVEL SECURITY;
ALTER TABLE exterior_qa.progress ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON ALL TABLES IN SCHEMA exterior_qa FROM PUBLIC,anon,authenticated,service_role;
GRANT SELECT ON exterior_qa.predecessor,exterior_qa.progress TO bellroot_server;
GRANT UPDATE(revision,story,records) ON exterior_qa.progress TO bellroot_server;
CREATE POLICY proof_read ON exterior_qa.predecessor FOR SELECT TO bellroot_server USING(true);
CREATE POLICY progress_read ON exterior_qa.progress FOR SELECT TO bellroot_server USING(true);
CREATE POLICY progress_write ON exterior_qa.progress FOR UPDATE TO bellroot_server USING(true) WITH CHECK(true);
COMMIT;
