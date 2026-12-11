#!/usr/bin/env bash
# Disposable synthetic rehearsal only. No production credentials or endpoints.
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin="${PG_TEST_BIN:-/usr/lib/postgresql/16/bin}"
for cmd in initdb pg_ctl psql createdb pg_dump pg_restore; do test -x "$bin/$cmd"; done
scratch="$(mktemp -d /tmp/bellroot-ren-recovery.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket" "$scratch/gpg"
export GNUPGHOME="$scratch/gpg"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55497 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/postgres.log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
psql(){ "$bin/psql" -X -v ON_ERROR_STOP=1 "$@"; }
psql -q <<'SQL'
CREATE ROLE bellroot_server NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE service_role NOLOGIN BYPASSRLS;
SQL
"$bin/createdb" src
"$bin/createdb" restored
psql -d src -q <<'SQL'
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon,authenticated,service_role;
SQL
for file in 001_world_foundation.sql 002_character_saves.sql; do
 psql -d src -q -f "$root/multiplayer/server/schema/$file"
done
psql -d src -q <<'SQL'
ALTER TABLE character_saves ENABLE ROW LEVEL SECURITY;
CREATE POLICY server_all ON character_saves FOR ALL TO bellroot_server USING (true) WITH CHECK (true);
GRANT SELECT,INSERT,UPDATE,DELETE ON character_saves TO bellroot_server;
INSERT INTO player_accounts(account_id) VALUES ('11111111-1111-4111-8111-111111111111');
INSERT INTO player_characters(character_id,account_id,handle,calling,coins,xp,level)
 VALUES ('22222222-2222-4222-8222-222222222222','11111111-1111-4111-8111-111111111111','SyntheticQA','hammer',77,5,2);
INSERT INTO character_saves(character_id,data) VALUES ('22222222-2222-4222-8222-222222222222','{"synthetic":true}');
INSERT INTO character_inventory(character_id,item_id,quantity) VALUES ('22222222-2222-4222-8222-222222222222','driftglass',3);
INSERT INTO character_quests(character_id,quest_id,stage) VALUES ('22222222-2222-4222-8222-222222222222','grove_vigil',3);
-- Stub auth table tests archive contents, NOT Supabase Auth behavior.
CREATE SCHEMA auth;
CREATE TABLE auth.users(id uuid PRIMARY KEY);
INSERT INTO auth.users VALUES ('11111111-1111-4111-8111-111111111111');
SQL
# Rehearse recovery BEFORE migrating.
openssl rand -hex 32 > "$scratch/key"
"$bin/pg_dump" -Fc -d src | gpg --batch --pinentry-mode loopback --passphrase-file "$scratch/key" --symmetric --cipher-algo AES256 --output "$scratch/backup.gpg"
gpg --batch --pinentry-mode loopback --passphrase-file "$scratch/key" --decrypt "$scratch/backup.gpg" | "$bin/pg_restore" --exit-on-error -d restored
gpg --batch --pinentry-mode loopback --passphrase-file "$scratch/key" --decrypt "$scratch/backup.gpg" | "$bin/pg_restore" --list > "$scratch/toc"
for t in 'public player_characters' 'public character_saves' 'auth users'; do grep -q "TABLE DATA $t " "$scratch/toc"; done
q="SELECT concat(c.coins,':',c.level,':',i.quantity,':',q.stage,':',s.data,':',(SELECT count(*) FROM auth.users)) FROM player_characters c JOIN character_inventory i USING(character_id) JOIN character_quests q USING(character_id) JOIN character_saves s USING(character_id)"
before="$(psql -At -d src -c "$q")"
after="$(psql -At -d restored -c "$q")"
test "$before" = "$after"
test "$before" = '77:2:3:3:{"synthetic":true}:1'
echo SYNTHETIC_ENCRYPTED_RESTORE_PASS
for file in 003_social_guilds.sql 004_economy.sql 005_housing.sql 006_server_access.sql; do
 psql -d restored -q -f "$root/multiplayer/server/schema/$file"
done
# Fail closed on unexpected existing policy; rollback must preserve original grants.
psql -d restored -q -c 'CREATE POLICY unexpected_browser ON character_saves FOR SELECT TO anon USING (true)'
if psql -d restored -q -f "$root/multiplayer/server/schema/007_character_save_access.sql" >"$scratch/007-policy-denial.log" 2>&1; then echo UNEXPECTED_POLICY_ACCEPTED; exit 1; fi
grep -q 'Unexpected character_saves policy' "$scratch/007-policy-denial.log"
test "$(psql -At -d restored -c "SELECT has_table_privilege('anon','public.character_saves','TRUNCATE')")" = t
psql -d restored -q -c 'DROP POLICY unexpected_browser ON character_saves'
# Fail closed on schema drift, too.
psql -d restored -q -c 'ALTER TABLE character_saves ADD COLUMN unexpected integer'
if psql -d restored -q -f "$root/multiplayer/server/schema/007_character_save_access.sql" >"$scratch/007-shape-denial.log" 2>&1; then echo UNEXPECTED_SHAPE_ACCEPTED; exit 1; fi
grep -q 'shape differs from migration 002' "$scratch/007-shape-denial.log"
psql -d restored -q -c 'ALTER TABLE character_saves DROP COLUMN unexpected'
psql -d restored -q -f "$root/multiplayer/server/schema/007_character_save_access.sql"
test "$(psql -At -d restored -c "$q")" = "$before"
psql -q -d restored <<'SQL'
DO $$
DECLARE t text; r text; p text; n int;
BEGIN
 FOREACH t IN ARRAY ARRAY['social_preferences','social_friends','social_blocks','social_guilds','social_guild_members','social_guild_invites','social_guild_receipts','social_guild_activity','economy_equipment','economy_stock','character_homes','character_saves'] LOOP
  IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid=('public.'||t)::regclass) THEN RAISE EXCEPTION 'RLS missing on %',t; END IF;
  FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE'] LOOP
   IF NOT has_table_privilege('bellroot_server','public.'||t,p) THEN RAISE EXCEPTION 'Server grant missing: % %',t,p; END IF;
  END LOOP;
  FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
   FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.'||t,p) THEN RAISE EXCEPTION 'Browser privilege: % % %',r,t,p; END IF;
   END LOOP;
  END LOOP;
  SELECT count(*) INTO n FROM pg_policies WHERE schemaname='public' AND tablename=t AND policyname='server_all' AND roles=ARRAY['bellroot_server']::name[] AND cmd='ALL';
  IF n<>1 THEN RAISE EXCEPTION 'Server policy missing on %',t; END IF;
 END LOOP;
END $$;
SET ROLE bellroot_server;
UPDATE character_saves SET revision=revision+1;
INSERT INTO character_homes(character_id) VALUES ('22222222-2222-4222-8222-222222222222');
UPDATE character_homes SET privacy='friends',layout='{"lantern":1}',revision=1;
INSERT INTO economy_stock(item_id,remaining,restock_at) VALUES ('root_fibre',90,now()+interval '1 hour');
INSERT INTO social_guilds(guild_id,name,name_key,renown) VALUES ('33333333-3333-4333-8333-333333333333','Synthetic Guild','synthetic guild',25);
INSERT INTO social_guild_members(account_id,guild_id,role) VALUES ('11111111-1111-4111-8111-111111111111','33333333-3333-4333-8333-333333333333','owner');
RESET ROLE;
SQL
test "$(psql -At -d restored -c "SET ROLE bellroot_server; SELECT concat(privacy,':',revision) FROM character_homes" | tail -1)" = 'friends:1'
if psql -q -d restored -c 'SET ROLE anon; SELECT * FROM character_homes' >/dev/null 2>&1; then echo BROWSER_DENIAL_FAILED; exit 1; fi
if psql -q -d restored -c 'SET ROLE authenticated; UPDATE character_homes SET revision=999' >/dev/null 2>&1; then echo BROWSER_DENIAL_FAILED; exit 1; fi
test "$(psql -At -d restored -c "SET ROLE bellroot_server; SELECT revision FROM character_saves" | tail -1)" = '2'
if psql -q -d restored -c 'SET ROLE anon; TRUNCATE character_saves' >/dev/null 2>&1; then echo BROWSER_TRUNCATE_DENIAL_FAILED; exit 1; fi
if psql -q -d restored -c 'SET ROLE authenticated; SELECT * FROM character_saves' >/dev/null 2>&1; then echo BROWSER_SAVE_DENIAL_FAILED; exit 1; fi
echo MIGRATIONS_003_007_REHEARSAL_PASS_12_TABLES
echo PRODUCTION_UNCHANGED_SYNTHETIC_ONLY
