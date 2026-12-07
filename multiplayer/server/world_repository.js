"use strict";
// Database authority for verified OIDC identities. All SQL is parameterized.
// No guest-token reward migration; only SERVER actions may mutate character data.
const { randomUUID } = require("node:crypto");
const CLASSES = new Set(["bellstaff","bow","blades","hammer","windhook","sage"]);
const NAME = /^[A-Za-z0-9_]{2,20}$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
function createWorldRepository(pool){
 if(!pool||typeof pool.connect!=="function")throw Error("pool required");
 async function tx(work){
  const client=await pool.connect();
  try{
   await client.query("BEGIN");
   const value=await work(client);
   await client.query("COMMIT");
   return value;
  }catch(e){
   try{await client.query("ROLLBACK")}catch{}
   throw e;
  }finally{client.release()}
 }
 function checkId(id){if(typeof id!=="string"||!UUID.test(id))throw Error("invalid_id")}
 async function ensureAccount(issuer,subject){
  if(typeof issuer!=="string"||typeof subject!=="string"||
   issuer.length>300||subject.length>256||!issuer.startsWith("https://")||!subject)throw Error("invalid_identity");
  // PostgreSQL text disallows NUL; JSON-array encoding is collision-safe here.
  const authKey=JSON.stringify([issuer,subject]);
  return tx(async client=>{
   await client.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",[authKey]);
   const existing=await client.query("SELECT account_id FROM auth_identities WHERE provider='oidc' AND provider_subject=$1",[authKey]);
   if(existing.rows[0])return existing.rows[0].account_id;
   const id=randomUUID();
   await client.query("INSERT INTO player_accounts(account_id) VALUES($1)",[id]);
   await client.query("INSERT INTO auth_identities(provider,provider_subject,account_id) VALUES('oidc',$1,$2)",[authKey,id]);
   return id;
  });
 }
 async function listCharacters(accountId){
  checkId(accountId);
  const result=await pool.query("SELECT character_id,handle,calling,level,xp,coins,region_id,pos_x,pos_z,revision FROM player_characters WHERE account_id=$1 ORDER BY created_at ASC",[accountId]);
  return result.rows.map(row=>({...row,xp:String(row.xp),coins:String(row.coins),revision:String(row.revision)}));
 }
 async function createCharacter(accountId,handle,calling){
  checkId(accountId);
  if(typeof handle!=="string"||!NAME.test(handle)||/^(admin|administrator|mod|moderator|staff|system|bellroot|grove)$/i.test(handle)||!CLASSES.has(calling))throw Error("invalid_character");
  return tx(async client=>{
   await client.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",[accountId]);
   const count=await client.query("SELECT count(*)::integer AS total FROM player_characters WHERE account_id=$1",[accountId]);
   if(Number(count.rows[0].total)>=3)throw Error("character_limit");
   const id=randomUUID();
   try{
    const created=await client.query("INSERT INTO player_characters(character_id,account_id,handle,calling,pos_x,pos_z) VALUES($1,$2,$3,$4,$5,$6) RETURNING character_id,handle,calling,level,region_id,pos_x,pos_z,revision",[id,accountId,handle,calling,0.6,1.8]);
    return created.rows[0];
   }catch(error){if(error.code==="23505")throw Error("handle_taken");throw error}
  });
 }
 async function characterForAccount(accountId,characterId){
  checkId(accountId);checkId(characterId);
  const result=await pool.query("SELECT character_id,handle,calling,level,xp,coins,region_id,pos_x,pos_z,revision FROM player_characters WHERE account_id=$1 AND character_id=$2",[accountId,characterId]);
  return result.rows[0]||null;
 }
 async function persistPosition(accountId,characterId,{x,z,regionId}){
  checkId(accountId);checkId(characterId);
  if(!Number.isFinite(x)||!Number.isFinite(z)||Math.abs(x)>5000||Math.abs(z)>5000||
    typeof regionId!=="string"||!["chimecross","cloudgrove"].includes(regionId))throw Error("invalid_position");
  const result=await pool.query("UPDATE player_characters SET pos_x=$3,pos_z=$4,region_id=$5,revision=revision+1,updated_at=now() WHERE account_id=$1 AND character_id=$2 RETURNING revision",[accountId,characterId,x,z,regionId]);
  return result.rows.length===1;
 }
 // Internal-only operation; never exposed as a client message or HTTP endpoint.
 async function applyEarnedReward({accountId,characterId,mutationId,coins=0,xp=0}){
  checkId(accountId);checkId(characterId);checkId(mutationId);
  if(!Number.isSafeInteger(coins)||coins<0||coins>10000||!Number.isSafeInteger(xp)||xp<0||xp>10000)
    throw Error("invalid_reward");
  return tx(async client=>{
   const locked=await client.query("SELECT revision,coins,xp FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId]);
   if(!locked.rows[0])throw Error("character_not_found");
   const duplicate=await client.query("SELECT character_id,result FROM mutation_receipts WHERE mutation_id=$1",[mutationId]);
   if(duplicate.rows[0]){
    if(duplicate.rows[0].character_id!==characterId)throw Error("mutation_conflict");
    return {...duplicate.rows[0].result,duplicate:true};
   }
   const updated=await client.query("UPDATE player_characters SET coins=coins+$3,xp=xp+$4,revision=revision+1,updated_at=now() WHERE account_id=$1 AND character_id=$2 RETURNING coins,xp,revision",[accountId,characterId,coins,xp]);
   const receipt={coins:String(updated.rows[0].coins),xp:String(updated.rows[0].xp),revision:String(updated.rows[0].revision)};
   await client.query("INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result) VALUES($1,$2,'server_reward',$3,$4)",[mutationId,characterId,updated.rows[0].revision,JSON.stringify(receipt)]);
   return receipt;
  });
 }
 return {ensureAccount,listCharacters,createCharacter,characterForAccount,persistPosition,applyEarnedReward,close:()=>pool.end()};
}
function makePostgresRepository(connectionString){
 if(typeof connectionString!=="string"||!/^postgres(ql)?:\/\//.test(connectionString))throw Error("Postgres URL required");
 const {Pool}=require("pg");
 const pool=new Pool({connectionString,max:4,idleTimeoutMillis:15000,connectionTimeoutMillis:5000});
 return createWorldRepository(pool);
}
module.exports={createWorldRepository,makePostgresRepository};
