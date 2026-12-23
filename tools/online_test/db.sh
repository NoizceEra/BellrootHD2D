#!/bin/sh
# Disposable PostgreSQL for the local online test. Runs inside WSL (whose disk lives on D:).
# usage: db.sh start|stop|status|destroy      Data: ~/bellroot-online-testdb, port 55432, localhost only.
set -eu
B=$(ls -d /usr/lib/postgresql/*/bin | tail -1)
D="$HOME/bellroot-online-testdb"
case "${1:-status}" in
 start)
  [ -d "$D" ] || "$B/initdb" -D "$D" -U bellroot --auth=trust -E UTF8 >/dev/null
  "$B/pg_ctl" -D "$D" status >/dev/null 2>&1 || "$B/pg_ctl" -w -D "$D" -l "$D/server.log" \
    -o "-p 55432 -c listen_addresses=localhost -c unix_socket_directories=/tmp" start >/dev/null
  # Migrations 006+ grant to this role, as on a hosted database.
  "$B/psql" -q -h /tmp -p 55432 -U bellroot -d postgres -v ON_ERROR_STOP=1 -c "DO \$\$ BEGIN IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='bellroot_server') THEN CREATE ROLE bellroot_server NOLOGIN; END IF; END \$\$;"
  echo "ready postgres://bellroot:local@127.0.0.1:55432/postgres" ;;
 stop) "$B/pg_ctl" -D "$D" stop ;;
 status) "$B/pg_ctl" -D "$D" status ;;
 destroy) "$B/pg_ctl" -D "$D" stop >/dev/null 2>&1 || true; rm -rf "$D"; echo destroyed ;;
 *) echo "usage: db.sh start|stop|status|destroy" >&2; exit 2 ;;
esac
