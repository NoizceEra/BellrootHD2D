#!/bin/sh
# Disposable, loopback-only PostgreSQL 16 cluster for the staged persistent alpha.
# No production URLs, no real records. Existing clusters are never removed.
set -eu
[ "${BELLROOT_PERSISTENT_REALM_QA:-}" = 1 ] || { echo 'Explicit fixture opt-in required'; exit 2; }
[ "${NODE_ENV:-}" != production ] && [ -z "${RENDER:-}${VERCEL:-}${RAILWAY_ENVIRONMENT:-}${BELLROOT_DATABASE_URL:-}${DATABASE_URL:-}" ] || { echo 'Hosted configuration refused'; exit 2; }
B=/usr/lib/postgresql/16/bin
D="$HOME/bellroot-wave14-realmqa-20261228"
P=55491
MARK="$D/.bellroot-realmqa-fixture"
psql_admin() { "$B/psql" -h 127.0.0.1 -p "$P" -U qa_admin -v ON_ERROR_STOP=1 "$@"; }
case "${1:-}" in
 start)
  [ ! -e "$D" ] || { echo 'Existing fixture refused; use restart or inspect manually'; exit 2; }
  if ss -ltn | grep -q ":$P "; then echo 'Fixture port occupied'; exit 2; fi
  "$B/initdb" -D "$D" -U qa_admin --auth=trust -E UTF8 >/dev/null
  printf '%s\n' bellroot-realmqa-disposable-20261228 > "$MARK"
  "$B/pg_ctl" -D "$D" -w -l "$D/server.log" -o "-p $P -c listen_addresses=127.0.0.1 -c unix_socket_directories=$D" start
  psql_admin -d postgres <<'SQL'
CREATE ROLE bellroot_server LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOINHERIT;
CREATE ROLE anon LOGIN NOINHERIT;
CREATE ROLE authenticated LOGIN NOINHERIT;
CREATE DATABASE realmqa_lf;
CREATE DATABASE realmqa_negative;
SQL
  for db in realmqa_lf realmqa_negative; do
    psql_admin -d "$db" <<'SQL'
CREATE SCHEMA realmqa_fixture;
CREATE TABLE realmqa_fixture.marker(value text PRIMARY KEY CHECK (value='bellroot-realmqa-disposable-20261228'));
INSERT INTO realmqa_fixture.marker VALUES('bellroot-realmqa-disposable-20261228');
SQL
  done
  ;;
 restart|stop|restore|persistent_restore|persistent_restore_v2)
  [ -f "$MARK" ] && [ "$(cat "$MARK")" = bellroot-realmqa-disposable-20261228 ] || { echo 'Owned fixture marker missing'; exit 2; }
  case "$1" in
   restart) "$B/pg_ctl" -D "$D" -w restart -m fast;;
   stop) "$B/pg_ctl" -D "$D" -w stop -m fast;;
   restore|persistent_restore|persistent_restore_v2)
    case "$1" in restore) target=realmqa_restore;; persistent_restore) target=realmqa_restore_persistent;; persistent_restore_v2) target=realmqa_restore_v2_persistent;; esac
    psql_admin -d postgres -c "CREATE DATABASE $target"
    "$B/pg_dump" -h 127.0.0.1 -p "$P" -U qa_admin -Fc -d realmqa_lf -f "$D/$target.dump"
    sha256sum "$D/$target.dump"
    "$B/pg_restore" --exit-on-error -h 127.0.0.1 -p "$P" -U qa_admin -d "$target" "$D/$target.dump"
    ;;
  esac
  ;;
 *) echo 'Usage: realmqa_pg_fixture.sh start|restart|stop|restore|persistent_restore|persistent_restore_v2'; exit 2;;
esac
