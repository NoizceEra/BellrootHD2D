#!/usr/bin/env bash
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-ur24.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55521 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_travel.sql"
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_presence.sql"
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -v graph="$(cat "$root/multiplayer/server/content/underroot_routes_candidate.json")" -v collision="$(cat "$root/multiplayer/server/content/underroot_collision_candidate.json")" <<'SQL'
INSERT INTO travel_qa.contracts VALUES(1,:'graph'::jsonb,:'collision'::jsonb);
SQL
export UR_QA_SOCKET="$scratch/socket" UR_QA_USER="$(id -un)"
export WSLENV="${WSLENV:+$WSLENV:}UR_QA_SOCKET:UR_QA_USER"
# Windows Node uses a bounded, fixed-query WSL psql test bridge over the private socket.
"/mnt/c/Program Files/nodejs/node.exe" --test "$(wslpath -w "$root/multiplayer/server/test/underroot_pg_presence.test.js")"
