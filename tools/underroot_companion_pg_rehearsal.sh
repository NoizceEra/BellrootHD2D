#!/usr/bin/env bash
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-companion.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55527 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
psql(){ "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 "$@"; }
for f in underroot_travel underroot_presence; do
 psql -f "$root/multiplayer/server/candidates/$f.sql"
done
psql -v graph="$(cat "$root/multiplayer/server/content/underroot_routes_candidate.json")" -v collision="$(cat "$root/multiplayer/server/content/underroot_collision_candidate.json")" <<'SQL'
INSERT INTO travel_qa.contracts VALUES(1,:'graph'::jsonb,:'collision'::jsonb);
SQL
psql -f "$root/multiplayer/server/schema/001_world_foundation.sql"
psql -f "$root/multiplayer/server/candidates/underroot_bound.sql"
psql -f "$root/multiplayer/server/candidates/underroot_bound_companions.sql"
psql -f "$root/multiplayer/server/test/underroot_companion_pg.sql"
# Concurrent, independent restricted database sessions compete for one note.
for rid in race_a race_b; do
 (psql <<SQL
SET ROLE travel_worker;
SELECT travel_qa.companion_action('00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000012','survey-a',0,'$rid','observe','shell_imprint');
SQL
 ) >"$scratch/$rid.json" &
done
wait
python3 - "$scratch" <<'PY'
import json,sys,pathlib
p=pathlib.Path(sys.argv[1])
r=[json.loads((p/(name+".json")).read_text()) for name in ("race_a","race_b")]
assert sum(x.get("ok") is True for x in r)==1,r
assert sum(x.get("code")=="stale_revision" for x in r)==1,r
print("PASS concurrent receipt compare-and-swap")
PY
race="$(psql -c "SELECT revision||':'||(SELECT count(*) FROM travel_qa.field_observations WHERE character_id='00000000-0000-0000-0000-000000000012')||':'||(SELECT count(*) FROM travel_qa.companion_receipts WHERE character_id='00000000-0000-0000-0000-000000000012') FROM travel_qa.characters WHERE character_id='00000000-0000-0000-0000-000000000012'")"
test "$race" = '1:1:1'
echo 'PASS concurrent mutation creates exactly one revision, observation and receipt'
"$bin/pg_ctl" -D "$scratch/db" -m fast -w stop >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
result="$(psql <<'SQL'
SET ROLE travel_worker;
SELECT travel_qa.companion_action('00000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000011','survey-a',12,'after_restart','state','')->'companion_state'->'owned';
SQL
)"
test "$result" = '["chorling:gleamcoil", "chorling:wayroot"]'
echo 'PASS restart retains two authenticated character ownership receipts'
