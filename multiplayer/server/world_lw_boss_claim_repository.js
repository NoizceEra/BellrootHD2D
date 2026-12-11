"use strict";
// LB12 server-only durable boss obligations, not client-exposed.
// Grant actual loot with existing replay-safe reward mutation receipts FIRST,
// then mark obligation paid. A crash between is safe to replay.
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const EVENT=/^mossbound_colossus:[0-9]{1,14}$/;
function createBossClaimRepository(pool,tx){
 const identity=(a,c)=>{if(!UUID.test(a||"")||!UUID.test(c||""))throw Error("boss_claim_identity")};
 function event(id){if(typeof id!=="string"||!EVENT.test(id))throw Error("boss_claim_event")}
 async function record(eventId,claims){
  event(eventId);
  if(!Array.isArray(claims)||claims.length>32||claims.some(p=>!p||!UUID.test(p.accountId||"")||!UUID.test(p.characterId||"")))throw Error("boss_claim_invalid");
  const unique=[...new Map(claims.map(p=>[p.characterId,p])).values()].sort((a,b)=>a.characterId.localeCompare(b.characterId));
  return tx(async c=>{
   for(const p of unique){
    const owner=(await c.query("SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[p.accountId,p.characterId])).rows[0];
    const state=(await c.query("SELECT status FROM player_accounts WHERE account_id=$1",[p.accountId])).rows[0];
    if(!owner||state?.status!=="active")throw Error("boss_claim_identity");
    await c.query("INSERT INTO boss_reward_claims(event_id,character_id,account_id,status) VALUES($1,$2,$3,'pending') ON CONFLICT(event_id,character_id) DO NOTHING",[eventId,p.characterId,p.accountId]);
   }
   return unique.length;
  });
 }
 async function pending({accountId,characterId}){
  identity(accountId,characterId);
  const result=await pool.query("SELECT event_id FROM boss_reward_claims WHERE account_id=$1 AND character_id=$2 AND status='pending' ORDER BY created_at,event_id LIMIT 32",[accountId,characterId]);
  return result.rows.map(row=>({eventId:row.event_id}));
 }
 async function markPaid({accountId,characterId,eventId}){
  identity(accountId,characterId);event(eventId);
  const result=await pool.query("UPDATE boss_reward_claims SET status='paid',paid_at=now() WHERE account_id=$1 AND character_id=$2 AND event_id=$3 AND status='pending' RETURNING event_id",[accountId,characterId,eventId]);
  return result.rows.length===1;
 }
 return {record,pending,markPaid};
}
module.exports={createBossClaimRepository};
