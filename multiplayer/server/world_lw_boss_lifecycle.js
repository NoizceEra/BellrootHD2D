"use strict";
// LW13: isolated per-instance encounter lifecycle, not a socket or payout API.
// Only the future combat adapter may call creditDamage/creditSupport, after
// authoritative hit validation. No client damage, reward or identity input.
const B=require("./world_colossus_schedule");
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const verified=a=>typeof a?.accountId==="string"&&UUID.test(a.accountId)&&typeof a?.characterId==="string"&&UUID.test(a.characterId);
const MAX_CREDIT=100,MAX_SUPPORT=600,MAX_PARTICIPANTS=32;
// Avoid collecting credit for duplicate client-originated identities. Only the
// authoritative combat adapter may invoke these methods after verifying hits.

function createLifecycle({clock=Date.now,instance="prototype"}={}){
 if(typeof instance!=="string"||! /^[a-zA-Z0-9_-]{1,40}$/.test(instance))throw Error("boss_instance_invalid");
 let window=null,hp=B.HP,status="resting",sequence=0,tell=null,lastNow=-1;
 const credits=new Map();
 // Receipt projection stays internal and contains no reward or storage writes.
 // Do not call this proof of durable payout without an idempotent DB receipt.
 function creditSummary(){
  tick();
  return [...credits].map(([characterId,c])=>({characterId,accountId:c.account,
   damage:c.damage,support:c.support,eligible:c.damage>=20||c.support>=30}));
 }
 function proof(){
  tick();
  return Object.freeze({event_id:window.event_id,instance,status,phase:B.phase(hp),
   hp,max_hp:B.HP,participants:credits.size,eligible:status==="defeated"?eligible().length:0,
   reward_available:false,receipt_authority:false});
 }
 function tick(){
  const now=clock();if(now<lastNow)throw Error("boss_clock_regression");
  const w=B.windowAt(now);lastNow=now;
  if(!window||w.epoch!==window.epoch){
   window=w;hp=B.HP;credits.clear();status=w.active?"active":"resting";sequence=0;tell=null;
  }else if(!w.active&&status==="active"){status="expired";credits.clear();tell=null}
  if(status==="active"&&(!tell||now>=tell.recovery_ms)){
   if(now+3300<=w.end_ms)tell=B.telegraph(hp,sequence++,now);else tell=null;
  }
  return now;
 }
 function snapshot(){
  tick();
  return {event_id:window.event_id,instance,status,hp,max_hp:B.HP,phase:B.phase(hp),telegraph:tell?{...tell,center:{...tell.center}}:null,participant_count:credits.size,end_ms:window.end_ms,next_ms:window.next_ms};
 }
 function credit(actor,amount,kind){
  tick();
  if(status!=="active"||!verified(actor)||!Number.isSafeInteger(amount)||amount<1||amount>MAX_CREDIT)return false;
  const key=actor.characterId.toLowerCase(),account=actor.accountId.toLowerCase();
  let c=credits.get(key);
  if(c&&c.account!==account)return false;
  if(!c){if(credits.size>=MAX_PARTICIPANTS)return false;c={account,damage:0,support:0};credits.set(key,c)}
  if(kind==="damage"){const actual=Math.min(amount,hp);hp-=actual;c.damage+=actual}
  else c.support=Math.min(MAX_SUPPORT,c.support+amount);
  if(hp===0){status="defeated";tell=null}
  return true;
 }
 function eligible(){
  tick();if(status!=="defeated")return [];
  // Internal IDs only. No reward issuance; deterministic event/character key
  // must be wired to existing receipt machinery before production combat.
  return [...credits].filter(([,c])=>c.damage>=20||c.support>=30).map(([characterId,c])=>({characterId,accountId:c.account,key:window.event_id+":"+characterId})).sort((a,b)=>a.characterId.localeCompare(b.characterId));
 }
 return {snapshot,proof,creditSummary,creditDamage:(a,n)=>credit(a,n,"damage"),creditSupport:(a,n)=>credit(a,n,"support"),eligible};
}
module.exports={createLifecycle};
