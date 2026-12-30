#!/usr/bin/env bash
# Isolated QA only: creates/reuses one named disposable local PostgreSQL 16 cluster.
set -euo pipefail
umask 077
run="${BR_REALPG_RUN:-}"
case "$run" in baseline) port=55690;; baseline2) port=55694;; candidate) port=55691;; candidate2) port=55692;; candidate3) port=55693;; candidate4) port=55695;; baseline3) port=55696;; candidate5) port=55697;; candidate6) port=55698;; *) exit 2;; esac
fixture="$(realpath "${BR_REALPG_ROOT:-$HOME}")/bellroot-wave29-realpg-authority-20261229-$run"
bin="${BR_PG_BIN:-/usr/lib/postgresql/16/bin}"

db=wave29_realpg_authority
marker=wave29_realpg_authority_$port
root="$(cd "$(dirname "$0")/.." && pwd)"
require_owned() {
  test -d "$fixture" && test "$(cat "$fixture/OWNER_MARKER")" = "$marker" &&
  test "$(realpath "$fixture")" = "$fixture" && test "$(cat "$fixture/data/PG_VERSION")" = "16"
}
require_free_port() {
  python3 - "$port" <<'PYPORT'
import socket, sys
with socket.socket() as s:
    s.bind(("127.0.0.1", int(sys.argv[1])))
PYPORT
}
start() {
  if [[ -e "$fixture" ]]; then
    echo "Fixture already exists; use resume after verifying marker." >&2; exit 1
  fi
  require_free_port
  mkdir -m 700 "$fixture"
  mkdir -m 700 "$fixture/socket"
  printf '%s\n' "$marker" > "$fixture/OWNER_MARKER"
  openssl rand -hex 20 > "$fixture/admin.pw"
  openssl rand -hex 20 > "$fixture/server.pw"
  "$bin/initdb" -D "$fixture/data" --username=wave29_admin --auth-local=trust --auth-host=scram-sha-256 --pwfile="$fixture/admin.pw" --no-locale --encoding=UTF8 > "$fixture/initdb.log"
  "$bin/pg_ctl" -D "$fixture/data" -o "-h 127.0.0.1 -p $port -k ''" -l "$fixture/postgres.log" start
  export PGPASSWORD="$(cat "$fixture/admin.pw")"
  sp="$(cat "$fixture/server.pw")"
  printf "CREATE ROLE bellroot_server LOGIN PASSWORD '%s' NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS;\nCREATE ROLE anon NOLOGIN;\nCREATE ROLE authenticated NOLOGIN;\nCREATE DATABASE $db OWNER wave29_admin;\n" "$sp" |
    "$bin/psql" -h 127.0.0.1 -p "$port" -U wave29_admin -d postgres -v ON_ERROR_STOP=1 -q
  "$bin/psql" -h 127.0.0.1 -p "$port" -U wave29_admin -d "$db" -v ON_ERROR_STOP=1 -q -c "REVOKE CREATE ON SCHEMA public FROM PUBLIC"
  echo "Disposable QA fixture initialized (loopback:$port only)."
}
case "${1:-}" in
 start) start ;;
 resume)
  require_owned
  if ! "$bin/pg_ctl" -D "$fixture/data" status >/dev/null; then
    require_free_port
    "$bin/pg_ctl" -D "$fixture/data" -o "-h 127.0.0.1 -p $port -k ''" -l "$fixture/postgres.log" start
  fi
  ;;
 run)
  require_owned
  "$bin/pg_ctl" -D "$fixture/data" status >/dev/null
  export BR_REALPG_FIXTURE="$fixture"
  export BR_REALPG_ADMIN_PASSWORD="$(cat "$fixture/admin.pw")"
  export BR_REALPG_SERVER_PASSWORD="$(cat "$fixture/server.pw")"
  cd "$root"
  node test/wave29_realpg_policy.js
  ;;
 verify)
  require_owned
  "$bin/pg_ctl" -D "$fixture/data" status >/dev/null
  PGPASSWORD="$(cat "$fixture/admin.pw")" "$bin/psql" -h 127.0.0.1 -p "$port" -U wave29_admin -d "$db" -v ON_ERROR_STOP=1 -c "SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy;"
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
