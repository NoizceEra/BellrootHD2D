#!/usr/bin/env bash
# Local disposable PostgreSQL only. No remote connection or real data.
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-ur20.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55498 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
"$bin/pg_ctl" -D "$scratch/db" -l "$scratch/postgres.log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
psql(){ "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 "$@"; }
psql -f "$root/multiplayer/server/candidates/underroot_economy.sql"
psql -c "INSERT INTO underroot_qa.satchels(character_id,account_id,pearl,resin,rootglass,fibre) VALUES ('A','acct-A',2,2,2,3),('B','acct-B',1,1,1,1);"
call(){ psql -c "SET ROLE underroot_worker; SELECT underroot_qa.exchange($1);"; }
check(){ test "$1" = "$2" || { echo "FAIL $3: $1 != $2"; exit 1; }; echo "PASS $3"; }
check "$(call "'acct-B','A','x',0,'resin'")" identity_denied cross_account
check "$(call "'acct-A','A','x',0,'bad'")" invalid unknown_action
call "'acct-A','A','r1',0,'resin'" >"$scratch/a" & pa=$!
call "'acct-A','A','r2',0,'resin'" >"$scratch/b" & pb=$!
wait "$pa"; wait "$pb"
check "$(cat "$scratch/a" "$scratch/b"|sort|paste -sd, -)" applied:1,stale_revision concurrent_revision
winner=r1; if grep -q stale_revision "$scratch/a";then winner=r2;fi
check "$(call "'acct-A','A','$winner',0,'resin'")" replayed:1 replay_current
check "$(call "'acct-A','A','$winner',0,'fibre'")" request_conflict payload_conflict
check "$(call "'acct-A','A','again',1,'resin'")" unavailable one_time_offer
# Transaction rolls back the write and receipt when caller aborts.
psql -c "BEGIN; SET ROLE underroot_worker; SELECT underroot_qa.exchange('acct-A','A','fault',1,'fibre'); ROLLBACK;" >"$scratch/rollback"
check "$(psql -c "SELECT revision||':'||rootglass||':'||fibre FROM underroot_qa.satchels WHERE character_id='A'")" 1:2:3 rollback_state
check "$(psql -c "SELECT count(*) FROM underroot_qa.receipts WHERE request_id='fault'")" 0 rollback_receipt
check "$(call "'acct-A','A','fault',1,'fibre'")" applied:2 retry_after_rollback
check "$(call "'acct-A','A','$winner',0,'resin'")" stale_revision stale_receipt
check "$(call "'acct-B','B','$winner',0,'resin'")" applied:1 isolated_character
check "$(psql -c "SELECT revision||':'||pearl||':'||resin||':'||rootglass||':'||fibre FROM underroot_qa.satchels WHERE character_id='A'")" 2:1:3:1:4 conservation
for role in anon authenticated underroot_worker;do
 if psql -c "SET ROLE $role; UPDATE underroot_qa.satchels SET pearl=999;" >/dev/null 2>&1;then echo "FAIL direct write $role";exit 1;fi
 echo "PASS restricted write $role"
done
for role in anon authenticated;do
 if psql -c "SET ROLE $role; SELECT underroot_qa.exchange('acct-A','A','bad',2,'resin');" >/dev/null 2>&1;then echo "FAIL browser execute $role";exit 1;fi
 echo "PASS restricted execute $role"
done
check "$(psql -c "SELECT count(*) FROM underroot_qa.receipts")" 3 receipt_count
echo POSTGRES_ECONOMY_PASS
