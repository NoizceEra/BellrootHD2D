#!/usr/bin/env bash
# Isolated QA only: creates/reuses one named disposable local PostgreSQL 16 cluster.
set -euo pipefail
umask 077
fixture="$HOME/bellroot-wave17-realpg-authority-20261228"
bin=/usr/lib/postgresql/16/bin
port=55496
db=wave17_realpg_authority
marker=wave17_realpg_authority_55496
root="$(cd "$(dirname "$0")/../.." && pwd)"
require_owned() {
  test -d "$fixture" && test "$(cat "$fixture/OWNER_MARKER")" = "$marker" &&
  test "$(realpath "$fixture")" = "$fixture" && test "$(cat "$fixture/data/PG_VERSION")" = "16"
}
start() {
  if [[ -e "$fixture" ]]; then
    echo "Fixture already exists; use resume after verifying marker." >&2; exit 1
  fi
  if ss -H -ltn "sport = :$port" | grep -q .; then echo "Port already occupied" >&2; exit 1; fi
  mkdir -m 700 "$fixture"
  mkdir -m 700 "$fixture/socket"
  printf '%s\n' "$marker" > "$fixture/OWNER_MARKER"
  openssl rand -hex 20 > "$fixture/admin.pw"
  openssl rand -hex 20 > "$fixture/server.pw"
  "$bin/initdb" -D "$fixture/data" --username=wave17_admin --auth-local=trust --auth-host=scram-sha-256 --pwfile="$fixture/admin.pw" --no-locale --encoding=UTF8 > "$fixture/initdb.log"
  "$bin/pg_ctl" -D "$fixture/data" -o "-h 127.0.0.1 -p $port -k $fixture/socket" -l "$fixture/postgres.log" start
  sp="$(cat "$fixture/server.pw")"
  printf "CREATE ROLE bellroot_server LOGIN PASSWORD '%s' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;\nCREATE ROLE anon NOLOGIN;\nCREATE ROLE authenticated NOLOGIN;\nCREATE DATABASE $db OWNER wave17_admin;\n" "$sp" |
    "$bin/psql" -h "$fixture/socket" -p "$port" -U wave17_admin -d postgres -v ON_ERROR_STOP=1 -q
  "$bin/psql" -h "$fixture/socket" -p "$port" -U wave17_admin -d "$db" -v ON_ERROR_STOP=1 -q -c "REVOKE CREATE ON SCHEMA public FROM PUBLIC"
  echo "Disposable QA fixture initialized (loopback:$port only)."
}
case "${1:-}" in
 start) start ;;
 resume)
  require_owned
  if ! "$bin/pg_ctl" -D "$fixture/data" status >/dev/null; then
    if ss -H -ltn "sport = :$port" | grep -q .; then echo "Port already occupied" >&2; exit 1; fi
    "$bin/pg_ctl" -D "$fixture/data" -o "-h 127.0.0.1 -p $port -k $fixture/socket" -l "$fixture/postgres.log" start
  fi
  ;;
 run)
  require_owned
  "$bin/pg_ctl" -D "$fixture/data" status >/dev/null
  export BR_REALPG_FIXTURE="$fixture"
  export BR_REALPG_ADMIN_PASSWORD="$(cat "$fixture/admin.pw")"
  export BR_REALPG_SERVER_PASSWORD="$(cat "$fixture/server.pw")"
  cd "$root/multiplayer/server"
  node test/wave17_realpg_authority.js
  ;;
 verify)
  require_owned
  "$bin/pg_ctl" -D "$fixture/data" status >/dev/null
  "$bin/psql" -h "$fixture/socket" -p "$port" -U wave17_admin -d "$db" -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/test/wave17_realpg_authority_verify.sql"
  ;;
 stop)
  require_owned
  if "$bin/pg_ctl" -D "$fixture/data" status >/dev/null; then
    "$bin/pg_ctl" -D "$fixture/data" stop -m fast
  fi
  echo "Owned disposable QA cluster stopped; files retained."
  ;;
 *) echo "Usage: $0 start|resume|run|verify|stop" >&2; exit 2 ;;
esac
