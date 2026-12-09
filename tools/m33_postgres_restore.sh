#!/usr/bin/env bash
# Synthetic backup/restore rehearsal on a disposable localhost cluster only.
set -euo pipefail
export PGHOST=127.0.0.1 PGPORT=55483 PGDATABASE=postgres
# Do not run against any other database service.
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
location="$("$bin/psql" -X -At -c 'SHOW data_directory')"
case "$location" in /tmp/bellroot-m33-pg.*) ;; *) echo "Not the disposable M33 PostgreSQL cluster" >&2; exit 1;; esac
src="m33_restore_src_$(date +%s)_$$"
dst="m33_restore_dst_$(date +%s)_$$"
tmp="$(mktemp -d /tmp/bellroot-m33-restore.XXXXXX)"
cleanup() {
 "$bin/dropdb" --if-exists "$dst" >/dev/null 2>&1 || true
 "$bin/dropdb" --if-exists "$src" >/dev/null 2>&1 || true
 rm -f "$tmp/synthetic.dump"
 rmdir "$tmp"
}
trap cleanup EXIT
"$bin/createdb" "$src"
"$bin/createdb" "$dst"
for file in 001_world_foundation.sql 002_character_saves.sql 003_social_guilds.sql 004_economy.sql; do
 "$bin/psql" -X -v ON_ERROR_STOP=1 -d "$src" -f "$root/multiplayer/server/schema/$file" >/dev/null
done
"$bin/psql" -X -v ON_ERROR_STOP=1 -d "$src" >/dev/null <<'SQL'
INSERT INTO player_accounts(account_id) VALUES ('11111111-1111-4111-8111-111111111111');
INSERT INTO player_characters(character_id,account_id,handle,calling,coins,xp,level)
 VALUES ('22222222-2222-4222-8222-222222222222','11111111-1111-4111-8111-111111111111','SyntheticQA','hammer',77,5,2);
INSERT INTO character_inventory(character_id,item_id,quantity) VALUES
 ('22222222-2222-4222-8222-222222222222','w_hammer2',1),
 ('22222222-2222-4222-8222-222222222222','driftglass',3);
INSERT INTO economy_equipment(character_id,slot,item_id)
 VALUES ('22222222-2222-4222-8222-222222222222','weapon','w_hammer2');
INSERT INTO economy_stock(item_id,remaining,restock_at) VALUES ('root_fibre',90,now()+interval '1 hour');
INSERT INTO social_guilds(guild_id,name,name_key,renown) VALUES ('33333333-3333-4333-8333-333333333333','Synthetic Guild','synthetic guild',12);
INSERT INTO social_guild_members(account_id,guild_id,role) VALUES ('11111111-1111-4111-8111-111111111111','33333333-3333-4333-8333-333333333333','owner');
INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result)
 VALUES ('44444444-4444-4444-8444-444444444444','22222222-2222-4222-8222-222222222222','economy',1,'{"action":"buy","coins":77}');
SQL
"$bin/pg_dump" -Fc -d "$src" -f "$tmp/synthetic.dump"
"$bin/pg_restore" --exit-on-error -d "$dst" "$tmp/synthetic.dump"
# Use explicit concat to avoid JSON operator precedence.
query="SELECT concat(c.coins,':',c.level,':',e.item_id,':',i.quantity,':',s.remaining,':',g.renown,':',r.result->>'action') FROM player_characters c JOIN economy_equipment e USING(character_id) JOIN character_inventory i USING(character_id) CROSS JOIN economy_stock s JOIN social_guild_members m ON m.account_id=c.account_id JOIN social_guilds g USING(guild_id) JOIN mutation_receipts r USING(character_id) WHERE i.item_id='driftglass'"
source="$("$bin/psql" -X -At -d "$src" -c "$query")"
restored="$("$bin/psql" -X -At -d "$dst" -c "$query")"
test "$source" = '77:2:w_hammer2:3:90:12:buy'
test "$restored" = "$source"
secured="$("$bin/psql" -X -At -d "$dst" -c "SELECT count(*) FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relkind='r' AND (c.relname LIKE 'social_%' OR c.relname LIKE 'economy_%') AND c.relrowsecurity")"
test "$secured" = 10
echo M33_SYNTHETIC_BACKUP_RESTORE_PASS
