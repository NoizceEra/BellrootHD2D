#!/usr/bin/env bash
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/../multiplayer/server" && pwd)"
work="$(cd "$(dirname "$0")" && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch=$(mktemp -d /tmp/bellroot-vault-bridge.XXXXXXXX)
trap '"$bin/pg_ctl" -D "$scratch/data" -m fast -w stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"' EXIT
unset PGHOSTADDR PGSERVICE PGSERVICEFILE PGUSER PGPASSWORD PGOPTIONS
export PGHOST="$scratch" PGPORT=55441 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/data" --auth-local=trust --auth-host=reject --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/data" -l "$scratch/log" -o "-h '' -k $scratch -p $PGPORT" -w start >/dev/null
psql=("$bin/psql" -X -qAt -v ON_ERROR_STOP=1)
"${psql[@]}" -f "$root/schema/001_world_foundation.sql"
"${psql[@]}" -f "$root/candidates/underroot_travel.sql"
"${psql[@]}" -f "$root/candidates/underroot_presence.sql"
"${psql[@]}" -f "$root/candidates/underroot_bound.sql"
"${psql[@]}" -f "$root/candidates/underroot_bound_vault.sql"
"${psql[@]}" -c 'CREATE ROLE bellroot_server NOLOGIN NOSUPERUSER NOBYPASSRLS; CREATE ROLE service_role NOLOGIN;'
"${psql[@]}" -f "$root/candidates/exterior_campaign_progress.sql"
"${psql[@]}" -f "$root/candidates/exterior_vault_bridge.sql"
"${psql[@]}" -v graph="$(cat "$root/content/underroot_routes_candidate.json")" -v collision="$(cat "$root/content/underroot_collision_candidate.json")" <<'SQL'
INSERT INTO travel_qa.contracts VALUES(1,:'graph'::jsonb,:'collision'::jsonb);
SQL
"${psql[@]}" -f "$work/pvp_vault_bridge_test.sql"
