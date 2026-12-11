#!/usr/bin/env bash
set -euo pipefail
# Disposable, password-protected loopback-only PostgreSQL cluster. No production.
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-lw01-qa.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55513 PGDATABASE=postgres
openssl rand -hex 24 > "$scratch/password"
"$bin/initdb" -D "$scratch/db" -A scram-sha-256 --auth-local=trust --auth-host=scram-sha-256 --pwfile="$scratch/password" --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/postgres.log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=127.0.0.1" -w start >/dev/null
"$bin/psql" -X -v ON_ERROR_STOP=1 -q <<'SQL'
CREATE ROLE bellroot_server NOLOGIN NOSUPERUSER NOBYPASSRLS;
CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon,authenticated;
SQL
export LW01_QA_USER="$(whoami)" LW01_QA_PASSWORD="$(cat "$scratch/password")"
export WSLENV="${WSLENV:+$WSLENV:}LW01_QA_USER:LW01_QA_PASSWORD"
# WSL loopback forwarding can lag briefly after the ephemeral server starts.
for i in $(seq 1 15); do
 if node.exe -e 'const s=require("node:net").connect(55513,"127.0.0.1");s.on("connect",()=>{s.end();process.exit(0)});s.on("error",()=>process.exit(1));setTimeout(()=>process.exit(1),500)' >/dev/null 2>&1; then break; fi
 sleep 1
done
node.exe "$(wslpath -w "$root/tools/lw01_postgres_journey.js")"
