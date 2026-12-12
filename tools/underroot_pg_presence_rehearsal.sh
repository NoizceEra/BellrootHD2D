#!/usr/bin/env bash
set -euo pipefail
umask 077
pooled="${UR_QA_POOLED:-0}"
if [[ "$pooled" != 0 && "$pooled" != 1 ]]; then exit 2; fi
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-ur24.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55521 PGDATABASE=postgres
if [[ "$pooled" = 1 ]]; then
 "$bin/initdb" -D "$scratch/db" --auth-local=trust --auth-host=scram-sha-256 --no-locale >/dev/null
 "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=127.0.0.1" -w start >/dev/null
else
 "$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
 "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null
fi
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_travel.sql"
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_presence.sql"
"$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -v graph="$(cat "$root/multiplayer/server/content/underroot_routes_candidate.json")" -v collision="$(cat "$root/multiplayer/server/content/underroot_collision_candidate.json")" <<'SQL'
INSERT INTO travel_qa.contracts VALUES(1,:'graph'::jsonb,:'collision'::jsonb);
SQL
if [[ "$pooled" = 1 ]]; then
 for f in 001_world_foundation 002_character_saves; do
  "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/schema/$f.sql"
 done
 "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_bound.sql"
 "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_bound_exchange.sql"
 "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_bound_economy.sql"
 if [[ "${UR_QA_VAULT_PAIR:-0}" = 1 ]]; then
  "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_bound_vault.sql"
  export UR_QA_VAULT_PAIR=1
  export WSLENV="${WSLENV:+$WSLENV:}UR_QA_VAULT_PAIR"
  if [[ "${UR_QA_VAULT_NATIVE:-0}" = 1 ]]; then
   export UR_QA_VAULT_NATIVE=1
   export WSLENV="${WSLENV:+$WSLENV:}UR_QA_VAULT_NATIVE"
  fi
 fi
 if [[ "${UR_QA_COMPANION_PAIR:-0}" = 1 ]]; then
  "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -f "$root/multiplayer/server/candidates/underroot_bound_companions.sql"
  export UR_QA_COMPANION_PAIR=1
  export WSLENV="${WSLENV:+$WSLENV:}UR_QA_COMPANION_PAIR"
 fi
 "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -v economy="$(cat "$root/multiplayer/server/content/underroot_economy_candidate.json")" <<'SQL'
INSERT INTO travel_qa.economy_contract VALUES(1,:'economy'::jsonb);
SQL
 pw="$(python3 -c 'import secrets;print(secrets.token_hex(24))')"
 "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 -v pw="$pw" <<'SQL'
CREATE ROLE ur_fixture LOGIN NOSUPERUSER NOBYPASSRLS PASSWORD :'pw';
GRANT travel_worker TO ur_fixture;
GRANT USAGE ON SCHEMA public TO ur_fixture;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.player_accounts,public.auth_identities,public.player_characters,public.character_inventory,public.character_quests,public.world_objects,public.mutation_receipts,public.character_saves TO ur_fixture;
SQL
 export UR_POOL_PASSWORD="$pw" UR_QA_POOLED=1
 export WSLENV="${WSLENV:+$WSLENV:}UR_QA_POOLED:UR_POOL_PASSWORD"
fi
export UR_QA_SOCKET="$scratch/socket" UR_QA_USER="$(id -un)"
export WSLENV="${WSLENV:+$WSLENV:}UR_QA_SOCKET:UR_QA_USER"
# Default uses the fixed-query socket bridge; pooled mode uses restricted pg on loopback only.
"/mnt/c/Program Files/nodejs/node.exe" --test "$(wslpath -w "$root/multiplayer/server/test/underroot_pg_presence.test.js")"
if [[ "$pooled" = 1 && "${UR_QA_VAULT_PAIR:-0}" = 1 ]]; then
 "$bin/pg_ctl" -D "$scratch/db" -m fast -w stop >/dev/null
 "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=127.0.0.1" -w start >/dev/null
 result="$("$bin/psql" -X -qAt -v ON_ERROR_STOP=1 <<'SQL'
SELECT stage||':'||hp||':'||(SELECT count(*) FROM travel_qa.vault_claims WHERE instance_id='vault-pair')||':'||(SELECT sum(quantity) FROM travel_qa.vault_claims WHERE instance_id='vault-pair')||':'||(SELECT count(*) FROM travel_qa.vault_members WHERE instance_id='vault-pair' AND consented AND contribution>0)
FROM travel_qa.vault_runs WHERE instance_id='vault-pair';
SQL
)"
 test "$result" = '3:0:2:2:2'
 echo 'PASS Vault completion and both unique reward receipts survive actual PostgreSQL restart'
 result="$("$bin/psql" -X -qAt -v ON_ERROR_STOP=1 <<'SQL'
SELECT (NOT has_table_privilege('travel_worker','travel_qa.vault_claims','INSERT') AND NOT has_table_privilege('authenticated','travel_qa.vault_claims','INSERT') AND NOT has_function_privilege('authenticated','travel_qa.vault_action(text,text,text,bigint,text,text,text)','EXECUTE') AND NOT has_function_privilege('travel_worker','travel_qa.vault_snapshot(text,text,text,integer,integer,boolean)','EXECUTE'));
SQL
)"
 test "$result" = t
 echo 'PASS private Vault mutation and helper execution privilege boundary'
fi
if [[ "$pooled" = 1 && "${UR_QA_ECONOMY_ONLY:-0}" != 1 && "${UR_QA_REFUGE_PAIR:-0}" != 1 && "${UR_QA_COMPANION_PAIR:-0}" != 1 && "${UR_QA_VAULT_PAIR:-0}" != 1 ]]; then
 # Real database stop/start, retaining only this disposable cluster.
 "$bin/pg_ctl" -D "$scratch/db" -m fast -w stop >/dev/null
 "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=127.0.0.1" -w start >/dev/null
 result="$("$bin/psql" -X -qAt -v ON_ERROR_STOP=1 <<'SQL'
SELECT count(*)||':'||min(t.revision)||':'||min(b.pearl)||':'||min(b.resin)||':'||min(b.rootglass)||':'||min(b.fibre)
FROM public.player_characters c JOIN public.player_accounts a USING(account_id)
JOIN travel_qa.characters t ON t.character_id=c.character_id::text AND t.account_id=a.account_id::text
JOIN travel_qa.supplies b ON b.character_id=t.character_id
WHERE c.handle='BarterNative' AND a.status='active' AND b.traded_resin AND b.traded_fibre
AND (SELECT count(*) FROM travel_qa.exchange_receipts e WHERE e.character_id=t.character_id)=2;
SQL
)"
 test "$result" = '1:2:1:1:0:1'
 echo 'PASS pooled account, revision, supplies and receipts survive PostgreSQL restart'
fi
