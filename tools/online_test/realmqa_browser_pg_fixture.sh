#!/bin/sh
# Disposable Wave15 loopback browser-only cluster; never use main or hosted DB.
set -eu
[ "${BELLROOT_PERSISTENT_REALM_QA:-}" = 1 ] || { echo 'Explicit opt-in required'; exit 2; }
[ "${NODE_ENV:-}" != production ] && [ -z "${RENDER:-}${VERCEL:-}${RAILWAY_ENVIRONMENT:-}${BELLROOT_DATABASE_URL:-}${DATABASE_URL:-}" ] || { echo 'Hosted configuration refused'; exit 2; }
B=/usr/lib/postgresql/16/bin
D="$HOME/bellroot-wave15-browserqa-20261228"
P=55492
MARKER=bellroot-wave15-browserqa-disposable-20261228
# Explicitly separate Wave16 fixture; never reuse the prior evidence database.
if [ "${BELLROOT_REALM_WATCHDOG_QA:-}" = 1 ]; then
 D="$HOME/bellroot-wave16-watchdogqa-20261228"
 P=55493
 MARKER=bellroot-wave16-watchdogqa-disposable-20261228
fi
MARK="$D/.bellroot-browserqa-fixture"
psql_admin() { "$B/psql" -h 127.0.0.1 -p "$P" -U qa_admin -v ON_ERROR_STOP=1 "$@"; }
case "${1:-}" in
 start)
  [ ! -e "$D" ] || { echo 'Refuse existing directory; use restart of owned fixture only'; exit 2; }
  if ss -ltn | grep -q ":$P "; then echo 'Fixture port occupied'; exit 2; fi
  "$B/initdb" -D "$D" -U qa_admin --auth=trust -E UTF8 >/dev/null
  printf '%s\n' "$MARKER" > "$MARK"
  "$B/pg_ctl" -D "$D" -w -l "$D/server.log" -o "-p $P -c listen_addresses=127.0.0.1 -c unix_socket_directories=$D" start
  psql_admin -d postgres <<'SQL'
CREATE ROLE bellroot_server LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS NOINHERIT;
CREATE ROLE anon LOGIN NOINHERIT;
CREATE ROLE authenticated LOGIN NOINHERIT;
CREATE DATABASE realmqa_browser;
SQL
  # Marker is one of the two fixed literals selected above, never user input.
  psql_admin -d realmqa_browser -v marker="$MARKER" <<'SQL'
CREATE SCHEMA realmqa_fixture;
CREATE TABLE realmqa_fixture.marker(value text PRIMARY KEY CHECK(value=:'marker'));
INSERT INTO realmqa_fixture.marker VALUES(:'marker');
SQL
  ;;
 restart|stop)
  [ -f "$MARK" ] && [ "$(cat "$MARK")" = "$MARKER" ] || { echo 'Owned fixture marker missing'; exit 2; }
  if [ "$1" = restart ]; then "$B/pg_ctl" -D "$D" -w restart -m fast; else "$B/pg_ctl" -D "$D" -w stop -m fast; fi;;
 *) echo 'Usage: realmqa_browser_pg_fixture.sh start|restart|stop'; exit 2;;
esac
