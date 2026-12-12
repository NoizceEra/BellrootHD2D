#!/usr/bin/env bash
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-ur21.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55499 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
start(){ "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/postgres.log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null; }
start
psql(){ "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 "$@"; }
psql -f "$root/multiplayer/server/candidates/underroot_vault.sql"
psql -c "INSERT INTO vault_qa.runs(id,expires_at) VALUES('R',now()+interval '1 hour'),('S',now()+interval '1 hour'),('E',now()-interval '1 second'); INSERT INTO vault_qa.members(run_id,character_id,account_id) VALUES('R','A','a'),('R','B','b'),('S','A','a'),('S','C','c'),('E','A','a'),('E','B','b');"
call(){ psql -c "SET ROLE vault_worker; SELECT vault_qa.action($1);"; }
check(){ test "$1" = "$2" || { echo "FAIL $3: $1 != $2"; exit 1; }; echo "PASS $3"; }
check "$(call "'R','b','A','consent',0")" denied forged_identity
check "$(call "'R','c','C','consent',0")" denied cross_instance
check "$(call "'E','a','A','consent',0")" expired expiry
check "$(call "'R','a','A','consent',0")" consented consent_a
check "$(call "'R','a','A','contribute',0")" consent_required no_solo_start
check "$(call "'R','b','B','consent',0")" consented consent_b
check "$(call "'R','a','A','advance',0")" no_contribution no_empty_clear
check "$(call "'R','a','A','claim',0")" ineligible no_early_payout
check "$(call "'R','a','A','contribute',0")" contributed contribute_a
check "$(call "'R','a','A','contribute',0")" already_contributed no_repeated_credit
call "'R','a','A','advance',0" >"$scratch/a" & pa=$!
call "'R','b','B','advance',0" >"$scratch/b" & pb=$!
wait "$pa";wait "$pb"
check "$(cat "$scratch/a" "$scratch/b"|sort|paste -sd, -)" stage:1,stale concurrent_stage
check "$(call "'R','b','B','contribute',1")" contributed contribute_b
check "$(call "'R','a','A','advance',1")" stage:2 second_stage
check "$(call "'R','a','A','contribute',2")" contributed third_credit
check "$(call "'R','b','B','advance',2")" stage:3 completed
"$bin/pg_ctl" -D "$scratch/db" -m fast -w stop >/dev/null
start
check "$(call "'R','b','B','resume',0")" stage:3 restart_recovery
psql -c "BEGIN; SET ROLE vault_worker; SELECT vault_qa.action('R','a','A','claim',3); ROLLBACK;" >/dev/null
check "$(psql -c "SELECT count(*) FROM vault_qa.payouts")" 0 aborted_claim
call "'R','a','A','claim',3" >"$scratch/a" & pa=$!
call "'R','a','A','claim',3" >"$scratch/b" & pb=$!
wait "$pa";wait "$pb"
check "$(cat "$scratch/a" "$scratch/b"|sort|paste -sd, -)" already_claimed,claimed concurrent_claim
check "$(call "'R','b','B','claim',3")" claimed second_player
check "$(call "'R','b','B','claim',3")" already_claimed replay_claim
check "$(call "'S','a','A','resume',0")" stage:0 isolated_stage
check "$(call "'S','a','A','consent',0")" consented second_run_a
check "$(call "'S','c','C','consent',0")" consented second_run_c
for stage in 0 1 2;do
 check "$(call "'S','a','A','contribute',$stage")" contributed "second_run_credit_$stage"
 check "$(call "'S','a','A','advance',$stage")" "stage:$((stage+1))" "second_run_clear_$stage"
done
check "$(call "'S','c','C','claim',3")" ineligible idle_player_denied
check "$(call "'S','a','A','claim',3")" already_claimed cross_run_reward_denied
check "$(psql -c "SELECT count(*)||':'||sum(quantity) FROM vault_qa.payouts")" 2:2 exact_payout
for role in anon authenticated vault_worker;do
 if psql -c "SET ROLE $role; INSERT INTO vault_qa.payouts VALUES('C','R','brass_fragment',1);" >/dev/null 2>&1;then echo "FAIL write $role";exit 1;fi
 echo "PASS restricted_write_$role"
done
for role in anon authenticated;do
 if psql -c "SET ROLE $role; SELECT vault_qa.action('R','a','A','claim',3);" >/dev/null 2>&1;then echo "FAIL execute $role";exit 1;fi
 echo "PASS restricted_execute_$role"
done
echo POSTGRES_VAULT_PASS
