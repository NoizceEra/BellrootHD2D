#!/usr/bin/env bash
# Isolated upgrade from the observed 001/002 core schema; never accepts a DSN.
set -euo pipefail
dir=$1
schema=$2
case "$dir" in /tmp/bellroot-pvp-upgrade.*) ;; *) exit 2;; esac
bin=/usr/lib/postgresql/16/bin
export PGHOST="$dir" PGPORT=55439 PGDATABASE=bellroot_upgrade_qa
unset PGHOSTADDR PGSERVICE PGUSER PGPASSWORD PGOPTIONS
cleanup() { "$bin/pg_ctl" -D "$dir/data" -m fast -w stop >/dev/null 2>&1 || true; }
trap cleanup EXIT
"$bin/initdb" -D "$dir/data" --auth-local=trust --auth-host=reject --no-locale >/dev/null
"$bin/pg_ctl" -D "$dir/data" -l "$dir/pg.log" -o "-h '' -p $PGPORT -k $dir" -w start >/dev/null
"$bin/createdb" --maintenance-db=postgres "$PGDATABASE"
psql=("$bin/psql" -X -v ON_ERROR_STOP=1)
"${psql[@]}" -f "$schema/001_world_foundation.sql" >/dev/null
"${psql[@]}" -f "$schema/002_character_saves.sql" >/dev/null
"${psql[@]}" <<'SQL'
CREATE ROLE bellroot_server NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE service_role NOLOGIN;
INSERT INTO player_accounts(account_id) VALUES ('00000000-0000-4000-8000-000000000001');
INSERT INTO player_characters(character_id,account_id,handle,calling,coins) VALUES ('00000000-0000-4000-8000-000000000011','00000000-0000-4000-8000-000000000001','Moss','bow',123);
INSERT INTO character_saves(character_id,data) VALUES ('00000000-0000-4000-8000-000000000011','{"fixture":true}');
SQL
"$bin/pg_dump" -Fc -f "$dir/before.dump"
for n in 003 004 005 006 007 008 009 010 011 012; do
 f=("$schema"/"${n}"_*.sql)
 [[ ${#f[@]} -eq 1 ]]
 "${psql[@]}" -f "${f[0]}" >/dev/null
 echo "UPGRADE $n PASS"
done
"${psql[@]}" <<'SQL'
DO $$ DECLARE t text; r text; p text; BEGIN
 IF (SELECT coins FROM player_characters WHERE handle='Moss')<>123 OR (SELECT data FROM character_saves LIMIT 1)<>'{"fixture":true}' THEN RAISE EXCEPTION 'core data changed'; END IF;
 FOREACH t IN ARRAY ARRAY['social_preferences','social_friends','social_blocks','social_guilds','social_guild_members','social_guild_invites','social_guild_receipts','social_guild_activity','economy_equipment','economy_stock','character_homes','character_saves','settlement_projects','settlement_daily','market_escrow','festival_progress','character_discoveries','boss_reward_claims','pvp_season_ratings','pvp_ranked_receipts'] LOOP
  IF NOT EXISTS(SELECT 1 FROM pg_class WHERE oid=('public.'||t)::regclass AND relrowsecurity) OR NOT has_table_privilege('bellroot_server','public.'||t,'SELECT') THEN RAISE EXCEPTION 'role/RLS: %',t; END IF;
  FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
   FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
    IF has_table_privilege(r,'public.'||t,p) THEN RAISE EXCEPTION 'browser grant: % % %',r,t,p; END IF;
   END LOOP;
  END LOOP;
 END LOOP;
END $$;
SQL
echo "UPGRADE CORE DATA AND ROLE CHECK PASS"
"$bin/pg_dump" -Fc -f "$dir/after.dump"
"$bin/createdb" --maintenance-db=postgres bellroot_upgrade_restore
"$bin/pg_restore" --exit-on-error -d bellroot_upgrade_restore "$dir/after.dump"
"${psql[@]}" -d bellroot_upgrade_restore -c "DO \$\$ BEGIN IF (SELECT coins FROM player_characters WHERE handle='Moss')<>123 OR to_regclass('public.pvp_ranked_receipts') IS NULL THEN RAISE EXCEPTION 'restore mismatch'; END IF; END \$\$;"
echo "UPGRADE RESTORE PASS"
