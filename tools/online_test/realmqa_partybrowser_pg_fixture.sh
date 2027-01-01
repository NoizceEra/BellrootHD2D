#!/bin/sh
# Disposable Wave15 loopback browser-only cluster; never use main or hosted DB.
set -eu
[ "${BELLROOT_PERSISTENT_REALM_QA:-}" = 1 ] || { echo 'Explicit opt-in required'; exit 2; }
[ "${NODE_ENV:-}" != production ] && [ -z "${RENDER:-}${VERCEL:-}${RAILWAY_ENVIRONMENT:-}${BELLROOT_DATABASE_URL:-}${DATABASE_URL:-}" ] || { echo 'Hosted configuration refused'; exit 2; }
B=${BELLROOT_QA_PG_BIN:-/usr/lib/postgresql/16/bin}
case "${BELLROOT_REALM_PARTYBROWSER_SLOT:-one}" in
 one) D="$HOME/bellroot-wave18-partybrowser-20261228"; P=55519; MARKER=bellroot-wave18-partybrowser-disposable-20261228;;
 two) D="$HOME/bellroot-wave18-partybrowser-hardware-20261228"; P=55520; MARKER=bellroot-wave18-partybrowser-hardware-disposable-20261228;;
 three) D="$HOME/bellroot-wave18-partybrowser-integrated-20261228"; P=55521; MARKER=bellroot-wave18-partybrowser-integrated-disposable-20261228;;
 four) D="$HOME/bellroot-wave19-party-lifecycle-20261228"; P=55529; MARKER=bellroot-wave19-party-lifecycle-disposable-20261228;;
 five) D="$HOME/bellroot-wave19-party-lifecycle-retry-20261228"; P=55530; MARKER=bellroot-wave19-party-lifecycle-retry-disposable-20261228;;
 six) D="$HOME/bellroot-wave19-party-lifecycle-integrated-20261228"; P=55531; MARKER=bellroot-wave19-party-lifecycle-integrated-disposable-20261228;;
 seven) D="$HOME/bellroot-wave20-gather-20261228"; P=55539; MARKER=bellroot-wave20-gather-disposable-20261228;;
 eight) D="$HOME/bellroot-wave20-gather-integrated-20261228"; P=55540; MARKER=bellroot-wave20-gather-integrated-disposable-20261228;;
 nine) D="$HOME/bellroot-wave20-exploration-integrated-20261228"; P=55541; MARKER=bellroot-wave20-exploration-integrated-disposable-20261228;;
 ten) D="$HOME/bellroot-wave21-touch-base-20261228"; P=55542; MARKER=bellroot-wave21-touch-base-disposable-20261228;;
 eleven) D="$HOME/bellroot-wave21-touch-candidate-20261228"; P=55543; MARKER=bellroot-wave21-touch-candidate-disposable-20261228;;
 twelve) D="$HOME/bellroot-wave21-touch-integrated-20261228"; P=55544; MARKER=bellroot-wave21-touch-integrated-disposable-20261228;;
 thirteen) D="$HOME/bellroot-wave22-map-base-20261229"; P=55545; MARKER=bellroot-wave22-map-base-disposable-20261229;;
 fourteen) D="$HOME/bellroot-wave22-map-candidate-20261229"; P=55546; MARKER=bellroot-wave22-map-candidate-disposable-20261229;;
 fifteen) D="$HOME/bellroot-wave22-map-integrated-20261229"; P=55547; MARKER=bellroot-wave22-map-integrated-disposable-20261229;;
 sixteen) D="$HOME/bellroot-wave22-map-final-integrated-20261229"; P=55548; MARKER=bellroot-wave22-map-final-integrated-disposable-20261229;;
 seventeen) D="$HOME/bellroot-wave23-social-base-20261229"; P=55549; MARKER=bellroot-wave23-social-base-disposable-20261229;;
 eighteen) D="$HOME/bellroot-wave23-social-candidate-20261229"; P=55550; MARKER=bellroot-wave23-social-candidate-disposable-20261229;;
 nineteen) D="$HOME/bellroot-wave23-social-integrated-20261229"; P=55551; MARKER=bellroot-wave23-social-integrated-disposable-20261229;;
 twenty) D="$HOME/bellroot-wave23-social-final-20261229"; P=55552; MARKER=bellroot-wave23-social-final-disposable-20261229;;
 twentyone) D="$HOME/bellroot-wave24-settings-base-20261229"; P=55553; MARKER=bellroot-wave24-settings-base-disposable-20261229;;
 twentytwo) D="$HOME/bellroot-wave24-settings-candidate-20261229"; P=55554; MARKER=bellroot-wave24-settings-candidate-disposable-20261229;;
 twentythree) D="$HOME/bellroot-wave24-settings-integrated-20261229"; P=55555; MARKER=bellroot-wave24-settings-integrated-disposable-20261229;;
 twentyfour) D="$HOME/bellroot-wave24-settings-base-retry-20261229"; P=55556; MARKER=bellroot-wave24-settings-base-retry-disposable-20261229;;
 twentyfive) D="$HOME/bellroot-wave24-settings-candidate-retry-20261229"; P=55557; MARKER=bellroot-wave24-settings-candidate-retry-disposable-20261229;;
 twentysix) D="$HOME/bellroot-wave24-settings-centered-20261229"; P=55558; MARKER=bellroot-wave24-settings-centered-disposable-20261229;;
 twentyseven) D="$HOME/bellroot-wave25-menu-base-20261229"; P=55559; MARKER=bellroot-wave25-menu-base-disposable-20261229;;
 twentyeight) D="$HOME/bellroot-wave25-menu-candidate-20261229"; P=55560; MARKER=bellroot-wave25-menu-candidate-disposable-20261229;;
 twentynine) D="$HOME/bellroot-wave25-menu-integrated-20261229"; P=55561; MARKER=bellroot-wave25-menu-integrated-disposable-20261229;;
 thirty) D="$HOME/bellroot-wave25-menu-retry-20261229"; P=55562; MARKER=bellroot-wave25-menu-retry-disposable-20261229;;
 thirtyone) D="$HOME/bellroot-wave25-menu-modal-20261229"; P=55563; MARKER=bellroot-wave25-menu-modal-disposable-20261229;;
 thirtytwo) D="$HOME/bellroot-wave25-menu-modal-retry-20261229"; P=55564; MARKER=bellroot-wave25-menu-modal-retry-disposable-20261229;;
 thirtythree) D="$HOME/bellroot-wave25-menu-paged-20261229"; P=55565; MARKER=bellroot-wave25-menu-paged-disposable-20261229;;
 thirtyfour) D="$HOME/bellroot-wave25-menu-paged-retry-20261229"; P=55566; MARKER=bellroot-wave25-menu-paged-retry-disposable-20261229;;
 thirtyfive) D="$HOME/bellroot-wave26-title-base-20261229"; P=55567; MARKER=bellroot-wave26-title-base-disposable-20261229;;
 thirtysix) D="$HOME/bellroot-wave26-title-candidate-20261229"; P=55568; MARKER=bellroot-wave26-title-candidate-disposable-20261229;;
 thirtyseven) D="$HOME/bellroot-wave26-title-integrated-20261229"; P=55569; MARKER=bellroot-wave26-title-integrated-disposable-20261229;;
 thirtyeight) D="$HOME/bellroot-wave26-title-retry-20261229"; P=55570; MARKER=bellroot-wave26-title-retry-disposable-20261229;;
 thirtynine) D="${BELLROOT_QA_SCRATCH:-$HOME}/bellroot-wave27-quick-base-20261229"; P=55571; MARKER=bellroot-wave27-quick-base-disposable-20261229;;
 forty) D="${BELLROOT_QA_SCRATCH:-$HOME}/bellroot-wave27-quick-candidate-20261229"; P=55572; MARKER=bellroot-wave27-quick-candidate-disposable-20261229;;
 fortyone) D="${BELLROOT_QA_SCRATCH:-$HOME}/bellroot-wave27-quick-integrated-20261229"; P=55573; MARKER=bellroot-wave27-quick-integrated-disposable-20261229;;
 fortytwo) D="${BELLROOT_QA_SCRATCH:-$HOME}/bellroot-wave27-quick-retry-20261229"; P=55574; MARKER=bellroot-wave27-quick-retry-disposable-20261229;;
 fortythree) D="$HOME/bellroot-wave28-duel-base-20261229"; P=55575; MARKER=bellroot-wave28-duel-base-disposable-20261229;;
 fortyfour) D="$HOME/bellroot-wave28-duel-candidate-20261229"; P=55576; MARKER=bellroot-wave28-duel-candidate-disposable-20261229;;
 fortyfive) D="$HOME/bellroot-wave28-duel-integrated-20261229"; P=55577; MARKER=bellroot-wave28-duel-integrated-disposable-20261229;;
 fortysix) D="$HOME/bellroot-wave28-duel-retry-20261229"; P=55578; MARKER=bellroot-wave28-duel-retry-disposable-20261229;;
 fortyseven) D="$HOME/bellroot-wave29-ready-base-20261229"; P=55579; MARKER=bellroot-wave29-ready-base-disposable-20261229;;
 fortyeight) D="$HOME/bellroot-wave29-ready-candidate-20261229"; P=55580; MARKER=bellroot-wave29-ready-candidate-disposable-20261229;;
 fortynine) D="$HOME/bellroot-wave29-ready-integrated-20261229"; P=55581; MARKER=bellroot-wave29-ready-integrated-disposable-20261229;;
 fifty) D="$HOME/bellroot-wave29-ready-retry-20261229"; P=55582; MARKER=bellroot-wave29-ready-retry-disposable-20261229;;
 fiftyone) D="$HOME/bellroot-wave32-loot-candidate-20261230"; P=55583; MARKER=bellroot-wave32-loot-candidate-disposable-20261230;;
 fiftytwo) D="$HOME/bellroot-wave32-loot-integrated-20261230"; P=55584; MARKER=bellroot-wave32-loot-integrated-disposable-20261230;;
 fiftythree) D="$HOME/bellroot-wave32-loot-retry-20261230"; P=55585; MARKER=bellroot-wave32-loot-retry-disposable-20261230;;
 fiftyfour) D="$HOME/bellroot-wave33-ledger-candidate-20270101"; P=55586; MARKER=bellroot-wave33-ledger-candidate-disposable-20270101;;
 fiftyfive) D="$HOME/bellroot-wave33-ledger-integrated-20270101"; P=55587; MARKER=bellroot-wave33-ledger-integrated-disposable-20270101;;
 fiftysix) D="$HOME/bellroot-wave33-ledger-retry-20270101"; P=55588; MARKER=bellroot-wave33-ledger-retry-disposable-20270101;;
 *) echo 'Unknown disposable party fixture slot'; exit 2;;
esac
[ "${BELLROOT_REALM_BROWSERCOMBAT_QA:-}" = 1 ] || { echo 'Browser combat opt-in required'; exit 2; }
MARK="$D/.bellroot-browserqa-fixture"
psql_admin() { "$B/psql" -h 127.0.0.1 -p "$P" -U qa_admin -v ON_ERROR_STOP=1 "$@"; }
case "${1:-}" in
 start)
  [ ! -e "$D" ] || { echo 'Refuse existing directory; use restart of owned fixture only'; exit 2; }
  if ss -ltn | grep -q ":$P "; then echo 'Fixture port occupied'; exit 2; fi
  "$B/initdb" -D "$D" -U qa_admin --auth=trust -E UTF8 >/dev/null
  printf '%s\n' "$MARKER" > "$MARK"
  case "$MARKER" in bellroot-wave27-*|bellroot-wave28-*|bellroot-wave29-*|bellroot-wave32-*|bellroot-wave33-*) SOCKETS='' ;; *) SOCKETS="$D" ;; esac
  "$B/pg_ctl" -D "$D" -w -l "$D/server.log" -o "-p $P -c listen_addresses=127.0.0.1 -c unix_socket_directories='$SOCKETS'" start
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
