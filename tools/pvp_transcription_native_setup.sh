#!/usr/bin/env bash
# Run only in a disposable local cluster; the runner creates and tears it down.
set -euo pipefail
mode=$1
dir=$2
port=$3
schema=$4
host=${5:-127.0.0.1}
gateway=${6:-127.0.0.1}
bin=/usr/lib/postgresql/16/bin
case "$dir" in /tmp/bellroot-pvp-qa.*) ;; *) echo "unsafe QA directory" >&2; exit 2;; esac
export PGHOST="$dir" PGPORT="$port" PGDATABASE=bellroot_pvp_qa
if [[ "$mode" == setup ]]; then
 "$bin/initdb" -D "$dir/data" --auth-local=trust --auth-host=scram-sha-256 --no-locale >/dev/null
 # For WSL host-only QA, bind only the isolated VM address and admit only its host gateway.
 if [[ "$host" != 127.0.0.1 ]]; then
  [[ "$host" =~ ^192\.168\.[0-9]{1,3}\.[0-9]{1,3}$ && "$gateway" =~ ^192\.168\.[0-9]{1,3}\.[0-9]{1,3}$ ]]
  printf 'host bellroot_pvp_qa bellroot_server %s/32 scram-sha-256\n' "$gateway" >> "$dir/data/pg_hba.conf"
 fi
 "$bin/pg_ctl" -D "$dir/data" -l "$dir/pg.log" -o "-h $host -p $port -k $dir" -w start >/dev/null
 "$bin/createdb" --maintenance-db=postgres bellroot_pvp_qa
 "$bin/psql" -X -v ON_ERROR_STOP=1 -f "$schema/../candidates/underroot_travel.sql" >/dev/null
 "$bin/psql" -X -v ON_ERROR_STOP=1 -f "$schema/001_world_foundation.sql" >/dev/null
 # Ephemeral password supplied through stdin by the local QA runner.
 read -r password
 password=${password%$'\r'}
 [[ "$password" =~ ^[0-9a-f]{32}$ ]]
 "$bin/psql" -X -v ON_ERROR_STOP=1 -v pw="$password" <<'SQL'
CREATE ROLE bellroot_server LOGIN NOSUPERUSER NOBYPASSRLS PASSWORD :'pw';
CREATE ROLE service_role NOLOGIN;
GRANT USAGE ON SCHEMA public TO bellroot_server;
GRANT SELECT,INSERT,UPDATE,DELETE ON player_accounts,auth_identities,player_characters,character_inventory,character_quests,world_objects,mutation_receipts TO bellroot_server;
INSERT INTO player_accounts(account_id) VALUES ('00000000-0000-4000-8000-000000000001'),('00000000-0000-4000-8000-000000000002');
INSERT INTO player_characters(character_id,account_id,handle,calling) VALUES ('00000000-0000-4000-8000-000000000011','00000000-0000-4000-8000-000000000001','Moss','bow'),('00000000-0000-4000-8000-000000000012','00000000-0000-4000-8000-000000000002','Fern','hammer');
SQL
 for n in 002 003 004 005 006 007 008 009 010 011 012; do
  f=("$schema"/"${n}"_*.sql)
  [[ ${#f[@]} -eq 1 ]]
  "$bin/psql" -X -v ON_ERROR_STOP=1 -f "${f[0]}" >/dev/null
 done
 echo "SIGNED_RANKED_SCHEMA PASS"
fi
