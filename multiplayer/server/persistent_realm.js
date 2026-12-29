"use strict";
// Isolated opt-in realm gate. Never silently promote a guest/legacy room to
// durable authority. No migrations or game-record reads happen here.
const {migrations,matchesApplied}=require("./migrate_world");
const MODE="persistent_realm_v1";
const PROBE_TIMEOUT_MS=2500, PROBE_INTERVAL_MS=1500, MAX_AGE_MS=4000;
const ACCESS=Object.freeze({
 player_accounts:["SELECT","INSERT"],auth_identities:["SELECT","INSERT"],
 player_characters:["SELECT","INSERT","UPDATE"],character_inventory:["SELECT","INSERT","UPDATE","DELETE"],
 character_quests:["SELECT","INSERT","UPDATE","DELETE"],world_objects:["SELECT"],mutation_receipts:["SELECT","INSERT"],
 character_saves:["SELECT","INSERT","UPDATE","DELETE"],
 social_preferences:["SELECT","INSERT","UPDATE","DELETE"],social_friends:["SELECT","INSERT","UPDATE","DELETE"],
 social_blocks:["SELECT","INSERT","UPDATE","DELETE"],social_guilds:["SELECT","INSERT","UPDATE","DELETE"],
 social_guild_members:["SELECT","INSERT","UPDATE","DELETE"],social_guild_invites:["SELECT","INSERT","UPDATE","DELETE"],
 social_guild_receipts:["SELECT","INSERT","UPDATE","DELETE"],social_guild_activity:["SELECT","INSERT","UPDATE","DELETE"],
 economy_equipment:["SELECT","INSERT","UPDATE","DELETE"],economy_stock:["SELECT","INSERT","UPDATE","DELETE"],
 character_homes:["SELECT","INSERT","UPDATE","DELETE"],settlement_projects:["SELECT","INSERT","UPDATE"],
 settlement_daily:["SELECT","INSERT","UPDATE"],market_escrow:["SELECT","INSERT","UPDATE"],
 festival_progress:["SELECT","INSERT","UPDATE"],character_discoveries:["SELECT","INSERT","UPDATE"],
 boss_reward_claims:["SELECT","INSERT","UPDATE"],social_mutes:["SELECT","INSERT","DELETE"],
 social_mail:["SELECT","INSERT","UPDATE","DELETE"],social_friend_notes:["SELECT","INSERT","UPDATE","DELETE"]
});
const PRIVS=["SELECT","INSERT","UPDATE","DELETE","TRUNCATE","REFERENCES","TRIGGER"];
async function probePostgres(pool){
 const query=(text,values=[])=>pool.query({text,values,query_timeout:PROBE_TIMEOUT_MS});
 const role=(await query(
  `SELECT current_user AS name, rolsuper, rolbypassrls, rolcreaterole, rolcreatedb, rolreplication,
   has_schema_privilege(current_user,'public','CREATE') AS schema_create,
   EXISTS(SELECT 1 FROM pg_roles r WHERE r.rolname<>current_user
    AND pg_has_role(current_user,r.oid,'MEMBER') AND (r.rolsuper OR r.rolbypassrls OR r.rolcreaterole OR r.rolcreatedb OR r.rolreplication OR r.rolname IN ('pg_read_all_data','pg_write_all_data'))) AS elevated_membership
   FROM pg_roles WHERE rolname=current_user`
 )).rows[0];
 if(!role||role.name!=="bellroot_server"||["rolsuper","rolbypassrls","rolcreaterole","rolcreatedb","rolreplication","schema_create","elevated_membership"].some(p=>role[p]!==false))return false;
 // Check catalog privileges and RLS on real tables, not just a CONNECT or
 // cached feature flag. Column-only ledger access leaves applied_at private.
 const names=[...Object.keys(ACCESS),"bellroot_schema_migrations"];
 const tables=(await query(`SELECT c.relname AS name,c.relrowsecurity AS rls,
  pg_get_userbyid(c.relowner)=current_user AS owner,
  has_table_privilege(current_user,c.oid,'SELECT') AS "SELECT",
  has_table_privilege(current_user,c.oid,'INSERT') AS "INSERT",
  has_table_privilege(current_user,c.oid,'UPDATE') AS "UPDATE",
  has_table_privilege(current_user,c.oid,'DELETE') AS "DELETE",
  has_table_privilege(current_user,c.oid,'TRUNCATE') AS "TRUNCATE",
  has_table_privilege(current_user,c.oid,'REFERENCES') AS "REFERENCES",
  has_table_privilege(current_user,c.oid,'TRIGGER') AS "TRIGGER",
  has_any_column_privilege(current_user,c.oid,'SELECT') AS column_select,
  has_any_column_privilege(current_user,c.oid,'INSERT') AS column_insert,
  has_any_column_privilege(current_user,c.oid,'UPDATE') AS column_update,
  has_any_column_privilege(current_user,c.oid,'REFERENCES') AS column_references
  FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname='public' AND c.relkind='r' AND c.relname=ANY($1::text[])`,[names])).rows;
 if(tables.length!==names.length)return false;
 for(const name of names){
  const row=tables.find(t=>t.name===name);
  if(!row||row.rls!==true||row.owner!==false)return false;
  const needed=ACCESS[name]||[];
  if(PRIVS.some(p=>row[p]!==needed.includes(p)))return false;
  for(const p of ["SELECT","INSERT","UPDATE","REFERENCES"])
   if(row["column_"+p.toLowerCase()]!==(needed.includes(p)||name==="bellroot_schema_migrations"&&p==="SELECT"))return false;
 }
 // Effective browser and PUBLIC authority are not allowed, including
 // inherited roles and column-level rights that a table-only check misses.
 const leaked=(await query(`WITH protected_tables AS (
  SELECT c.oid,c.relacl,c.relowner FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
  WHERE n.nspname='public' AND c.relname=ANY($1::text[])
 )
 SELECT 1 FROM protected_tables t CROSS JOIN pg_roles r
 WHERE r.rolname IN ('anon','authenticated') AND
  (pg_has_role(r.oid,'bellroot_server','MEMBER') OR
   has_table_privilege(r.oid,t.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER') OR
   has_any_column_privilege(r.oid,t.oid,'SELECT,INSERT,UPDATE,REFERENCES'))
 UNION ALL
 SELECT 1 FROM protected_tables t CROSS JOIN LATERAL aclexplode(COALESCE(t.relacl,acldefault('r',t.relowner))) a WHERE a.grantee=0
 UNION ALL
 SELECT 1 FROM protected_tables t JOIN pg_attribute p ON p.attrelid=t.oid
 CROSS JOIN LATERAL aclexplode(p.attacl) a WHERE p.attnum>0 AND NOT p.attisdropped AND a.grantee=0
 LIMIT 1`,[names])).rows;
 if(leaked.length)return false;
 const policies=(await query(`SELECT tablename AS name,policyname,roles::text AS roles,cmd,qual,with_check,permissive
  FROM pg_policies WHERE schemaname='public' AND tablename=ANY($1::text[])`,[names])).rows;
 if(policies.length!==names.length)return false;
 for(const name of names){
  const p=policies.find(p=>p.name===name);
  const isLedger=name==="bellroot_schema_migrations";
  if(!p||p.policyname!==(isLedger?"ledger_readiness":"server_all")||p.roles!=="{bellroot_server}"||
   p.cmd!==(isLedger?"SELECT":"ALL")||p.qual!=="true"||p.with_check!==(isLedger?null:"true")||p.permissive!=="PERMISSIVE")return false;
 }
 const ledgerAccess=(await query(`SELECT
  has_column_privilege(current_user,'public.bellroot_schema_migrations','name','SELECT') AS name,
  has_column_privilege(current_user,'public.bellroot_schema_migrations','sha256','SELECT') AS digest,
  has_column_privilege(current_user,'public.bellroot_schema_migrations','applied_at','SELECT') AS applied_at`)).rows[0];
 if(!ledgerAccess||ledgerAccess.name!==true||ledgerAccess.digest!==true||ledgerAccess.applied_at!==false)return false;
 const expected=migrations();
 const ledger=(await query("SELECT name,sha256 FROM public.bellroot_schema_migrations")).rows;
 return ledger.length===expected.length&&expected.every(f=>ledger.some(r=>r.name===f.name&&matchesApplied(f,r.sha256)));
}
function createPersistentReadiness({enabled,signingKey,allowedOrigins,oidcVerifier,repository,underrootCandidate}){
 const configReady=enabled===true&&typeof signingKey==="string"&&signingKey.length>=32&&allowedOrigins.size>0&&
  typeof oidcVerifier?.verifyToken==="function"&&!underrootCandidate&&
  ["probePersistentRealm","ensureActiveAccount","listCharacters","createCharacter","characterForAccount","persistPosition","progressionForAccount","applyEarnedReward"].every(m=>typeof repository?.[m]==="function");
 let stopped=false,expiry=0,pending=null,lastChecked=0;
 const available=()=>configReady&&!stopped&&Date.now()<expiry;
 async function check(force=false){
  if(!configReady||stopped)return false;
  if(!force&&available())return true;
  if(pending)return pending;
  if(!force&&Date.now()-lastChecked<500)return false;
  let timer;
  // The raw probe remains single-flight even after a timeout. A hung pool
  // cannot accumulate one query for each incoming connection.
  const raw=Promise.resolve().then(async()=>{
   if(typeof oidcVerifier.ready==="function"&&!await oidcVerifier.ready())return false;
   return await repository.probePersistentRealm()===true;
  }).catch(()=>false);
  pending=Promise.race([raw,new Promise(resolve=>{timer=setTimeout(()=>resolve(false),PROBE_TIMEOUT_MS)})])
   .then(ok=>{clearTimeout(timer);lastChecked=Date.now();expiry=ok&&!stopped?lastChecked+MAX_AGE_MS:0;return available()});
  void raw.finally(()=>{void pending?.finally(()=>{pending=null;})});
  return pending;
 }
 const timer=configReady?setInterval(()=>void check(true),PROBE_INTERVAL_MS):null;
 timer?.unref();
 return {available,check,close(){stopped=true;expiry=0;clearInterval(timer)}};
}
module.exports={MODE,ACCESS,probePostgres,createPersistentReadiness};
