#!/usr/bin/env bash
set -euo pipefail
umask 077
root="$(cd "$(dirname "$0")/.." && pwd)"
bin=/usr/lib/postgresql/16/bin
scratch="$(mktemp -d /tmp/bellroot-ur23.XXXXXX)"
cleanup(){ "$bin/pg_ctl" -D "$scratch/db" -m immediate stop >/dev/null 2>&1 || true; rm -rf -- "$scratch"; }
trap cleanup EXIT
mkdir "$scratch/socket"
unset PGSERVICE PGSERVICEFILE PGHOSTADDR PGUSER PGPASSWORD PGDATABASE PGOPTIONS PGSSLMODE
export PGHOST="$scratch/socket" PGPORT=55519 PGDATABASE=postgres
"$bin/initdb" -D "$scratch/db" -A trust --no-locale >/dev/null
start(){ "$bin/pg_ctl" -D "$scratch/db" -l "$scratch/log" -o "-k $scratch/socket -p $PGPORT -c listen_addresses=''" -w start >/dev/null; }
start
psql(){ "$bin/psql" -X -qAt -v ON_ERROR_STOP=1 "$@"; }
psql -f "$root/multiplayer/server/candidates/underroot_travel.sql"
psql -v graph="$(cat "$root/multiplayer/server/content/underroot_routes_candidate.json")" -v collision="$(cat "$root/multiplayer/server/content/underroot_collision_candidate.json")" <<'SQL'
INSERT INTO travel_qa.contracts VALUES(1,:'graph'::jsonb,:'collision'::jsonb);
INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES
('A','a','world-A',0,'underroot_archive',966,400,true,'["boot","accord_ledger","memorial_register","annex_index"]'),
('B','b','world-B',0,'underroot_archive',966,400,true,'[]'),
('C','c','world-A',0,'underroot_archive',966,400,true,'["boot"]'),
('D','d','world-A',0,'underroot_archive',0,0,true,'["boot"]'),
('E','e','world-A',0,'underroot_archive',966,400,false,'["boot"]');
SQL
check(){ test "$1" = "$2" || { echo "FAIL $3: $1 != $2"; exit 1; }; echo "PASS $3"; }
call(){ psql -v acct="$1" -v char="$2" -v inst="$3" -v protocol="$4" -v req="$5" <<'SQL'
SET ROLE travel_worker;
SELECT travel_qa.travel(:'acct',:'char',:'inst',:'protocol',:'req'::jsonb);
SQL
}
code(){ python3 -c 'import sys,json;x=json.load(sys.stdin);print(x.get("code", "replayed" if x.get("replayed") else "ok"))'; }
req(){ printf '{"type":"underroot_travel","target":"%s","revision":%s,"requestId":"%s"}' "$1" "$2" "$3"; }
a(){ call a A world-A underroot_travel_v1 "$1"; }
q="$(req underroot_annex 0 first)"
check "$(call b A world-A underroot_travel_v1 "$q"|code)" unauthorized wrong_account
check "$(call a A world-B underroot_travel_v1 "$q"|code)" unauthorized wrong_instance
check "$(call a A world-A old "$q"|code)" unauthorized old_protocol
check "$(a '{"type":"underroot_travel","target":"underroot_annex","revision":0,"requestId":"x","x":1050}'|code)" invalid_request spoof_position
check "$(a "$(req underroot_annex 0.5 frac)"|code)" invalid_request fractional_revision
check "$(a "$(req underroot_annex 9007199254740992 huge)"|code)" invalid_request revision_overflow
check "$(a 'null'|code)" invalid_request null_request
check "$(call b B world-B underroot_travel_v1 "$q"|code)" locked_destination locked_memory
check "$(call d D world-A underroot_travel_v1 "$q"|code)" out_of_range remote_port
check "$(call e E world-A underroot_travel_v1 "$q"|code)" locked_destination no_charter
check "$(a "$(req lebellia 0 external)"|code)" locked_destination external_denied
check "$(a "$(req underroot_landing 0 jump)"|code)" not_adjacent skip_region
psql -c "UPDATE travel_qa.characters SET in_combat=true WHERE character_id='A'"
check "$(a "$q"|code)" unavailable combat
psql -c "UPDATE travel_qa.characters SET in_combat=false WHERE character_id='A'"
a "$q" >"$scratch/a" & pa=$!
a "$(req underroot_annex 0 other)" >"$scratch/b" & pb=$!
wait "$pa";wait "$pb"
check "$(cat "$scratch/a" "$scratch/b"|python3 -c 'import sys,json;print(",".join(sorted(json.loads(x).get("code","ok") for x in sys.stdin)))')" ok,stale_revision concurrent_cas
winner="$(python3 -c 'import json,sys;print("first" if json.load(open(sys.argv[1]))["ok"] else "other")' "$scratch/a")"
q="$(req underroot_annex 0 "$winner")"
check "$(a "$q"|code)" replayed current_receipt
check "$(a "$(req underroot_archive 1 "$winner")"|code)" request_id_conflict request_conflict
"$bin/pg_ctl" -D "$scratch/db" -m fast -w stop >/dev/null
start
check "$(a "$q"|code)" replayed restart_receipt
check "$(a "$(req underroot_archive 1 back)"|code)" ok return_port
check "$(a "$q"|code)" stale_revision outdated_receipt
check "$(psql -c "SELECT revision||':'||region||':'||x||':'||z FROM travel_qa.characters WHERE character_id='A'")" 2:underroot_archive:966:400 server_spawn
check "$(psql -c "SELECT revision FROM travel_qa.characters WHERE character_id='B'")" 0 other_character_unchanged
psql -c "CREATE FUNCTION travel_qa.fail_receipt() RETURNS trigger LANGUAGE plpgsql AS \$\$ BEGIN RAISE EXCEPTION 'fixture failure'; END \$\$; CREATE TRIGGER fail_receipt BEFORE INSERT ON travel_qa.receipts FOR EACH ROW EXECUTE FUNCTION travel_qa.fail_receipt();"
if a "$(req underroot_annex 2 fault)" >/dev/null 2>&1;then echo 'FAIL injected fault';exit 1;fi
check "$(psql -c "SELECT revision FROM travel_qa.characters WHERE character_id='A'")" 2 atomic_rollback
psql -c "DROP TRIGGER fail_receipt ON travel_qa.receipts"
check "$(a "$(req underroot_annex 2 fault)"|code)" ok retry_after_rollback
for i in $(seq 3 37);do
 target=underroot_annex; if ((i%2==1));then target=underroot_archive;fi
 test "$(a "$(req "$target" "$i" "ret-$i")"|code)" = ok
done
check "$(psql -c "SELECT count(*) FROM travel_qa.receipts WHERE character_id='A'")" 32 bounded_receipts
check "$(a "$q"|code)" stale_revision pruned_old_revision
for role in anon authenticated travel_worker;do
 if psql -c "SET ROLE $role; UPDATE travel_qa.characters SET revision=0;" >/dev/null 2>&1;then echo "FAIL write $role";exit 1;fi
 echo "PASS restricted_write_$role"
done
for role in anon authenticated;do
 if psql -c "SET ROLE $role; SELECT travel_qa.travel('a','A','world-A','underroot_travel_v1','{}');" >/dev/null 2>&1;then echo "FAIL execute $role";exit 1;fi
 echo "PASS restricted_execute_$role"
done
# Compare exact result payloads for every directed edge and malformed state cases
# against the existing JS decision implementation. No production credentials.
if command -v node >/dev/null 2>&1; then
 node "$root/tools/underroot_travel_parity.js" >"$scratch/parity.json"
else
 "/mnt/c/Program Files/nodejs/node.exe" "$(wslpath -w "$root/tools/underroot_travel_parity.js")" >"$scratch/parity.json"
fi
psql -v corpus="$(cat "$scratch/parity.json")" <<'SQL'
INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory,alive,in_combat)
SELECT s->>'characterId','parity-account',s->>'instanceId',(s->>'revision')::bigint,s->>'region',(s->'position'->>'x')::float8,(s->'position'->>'z')::float8,(s->>'charter')::boolean,s->'memory',(s->>'alive')::boolean,(s->>'inCombat')::boolean
FROM (SELECT v->'state' AS s FROM jsonb_array_elements(:'corpus'::jsonb) v) q;
SQL
result="$(psql -v corpus="$(cat "$scratch/parity.json")" <<'SQL'
SET ROLE travel_worker;
WITH results AS MATERIALIZED (
 SELECT v->'expected' AS expected,travel_qa.travel('parity-account',v->'state'->>'characterId',v->'state'->>'instanceId',v->'state'->>'protocol',v->'request') AS actual
 FROM jsonb_array_elements(:'corpus'::jsonb) v
)
SELECT count(*)||':'||count(*) FILTER(WHERE expected IS DISTINCT FROM actual) FROM results;
SQL
)"
check "$result" 30:0 js_sql_exact_payload_parity
# Deliberately add an obstacle to a disposable transaction only.
result="$(psql <<'SQL'
BEGIN;
UPDATE travel_qa.contracts SET collision=jsonb_set(collision,'{regions,underroot_archive,boxes}',(collision#>'{regions,underroot_archive,boxes}')||'[{"min":[965,0,399],"max":[967,2,401]}]'::jsonb);
SET ROLE travel_worker;
SELECT travel_qa.travel('c','C','world-A','underroot_travel_v1','{"type":"underroot_travel","target":"underroot_annex","revision":0,"requestId":"blocked"}')->>'code';
RESET ROLE;
ROLLBACK;
SQL
)"
check "$result" blocked_geometry blocked_source_geometry
check "$(psql -c "SELECT revision FROM travel_qa.characters WHERE character_id='C'")" 0 blocked_state_unchanged
echo POSTGRES_TRAVEL_PASS
