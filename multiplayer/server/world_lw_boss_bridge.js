"use strict";
// LB12 isolated opt-in Colossus bridge: actual server combat, never client damage.
// Host rollout requires migration/restart/two-client certification. Default OFF.
const B=require("./world_colossus_schedule");
const {createWorldEncounter}=require("./world_encounter");
const {content}=require("./world_content");
const {loadoutFor}=require("./world_loadout");
const {defeatEligible}=require("./world_progression");
function createBossBridge({clock=Date.now,peers,send,onReward=async()=>{},enabled=false,claimRepository=null,tacticCooldowns,chorlingCooldowns}={}){
 if(!(peers instanceof Map)||typeof send!=="function")throw Error("boss_bridge_contract");
 let eventId=null,encounter=null,defeated=null;
 const nearby=new Map(),REWARD=Object.freeze({xp:60,coins:12,item:"root_fibre"});
 let reconciling=false,lastReconcile=-1;
 async function reconcile(force=false){
  if(!enabled||!claimRepository||reconciling)return;
  const now=clock();if(!force&&lastReconcile>=0&&now-lastReconcile<5000)return;
  lastReconcile=now;reconciling=true;
  try{
   for(const [ws,p]of peers){
    if(!eligible(p)||peers.get(ws)!==p)continue;
    const accountId=p.accountId,characterId=p.characterId;
    let claims;
    try{claims=await claimRepository.pending({accountId,characterId})}catch{continue}
    for(const claim of claims.slice(0,32)){
     if(peers.get(ws)!==p||p.accountId!==accountId||p.characterId!==characterId||!eligible(p))break;
     try{
      await onReward(ws,p,{source:B.ID,key:"boss:"+claim.eventId,...REWARD});
      await claimRepository.markPaid({accountId,characterId,eventId:claim.eventId});
     }catch{} // Durable pending row survives. Retry at next bounded interval.
    }
   }
  }finally{reconciling=false}
 }
 const eligible=p=>p?.joined&&p.accountId&&p.characterId&&p.mode==="input_v1"&&p.regionalCombat&&p.livingWorld&&loadoutFor(p).ready;
 // Present = actually standing in the overworld. A dungeon-locked or
 // home-phase peer's frozen coords sit at the gate/entry, so they must
 // not fight, anchor or earn here; recorded-claim reconcile stays on
 // eligible() alone (an earned obligation is location-independent).
 const present=p=>eligible(p)&&!p.homePhase&&!p.inst?.dungeons?.locked?.(p);
 function sendBoss(ws,packet){send(ws,{...packet,type:"living_"+packet.type,enemy_id:B.ID})}
 function hide(){
  for(const [ws,p] of nearby)if(peers.get(ws)===p)sendBoss(ws,{type:"encounter_state",id:B.ID,name:"Mossbound Colossus",art:"golem",x:B.HOME.x,z:B.HOME.z,hp:0,max_hp:B.HP,active:false,revision:0});
  if(encounter)for(const p of nearby.values())encounter.onDisconnect(p);
  nearby.clear();encounter=null;
 }
 function ensure(){
  if(!enabled)return null;
  const w=B.windowAt(clock());
  if(!w.active){if(encounter)hide();return null}
  if(eventId!==w.event_id){
   if(encounter)hide();
   eventId=w.event_id;defeated=null;
   const fightId=eventId;
   encounter=createWorldEncounter({clock,peers:nearby,tacticCooldowns,chorlingCooldowns,
    config:{id:B.ID,name:"Mossbound Colossus",art:"golem",map:B.MAP,home:B.HOME,hp:B.HP,
     ...content.behaviours.mossbell,leash:8,speed:.75,
     pulse:{windup:1800,radius:2.7,damage:14,cost:18,interval:6000}},
    send:sendBoss,onDefeat:async(contributions,revision,enemyId,defeat)=>{
     if(defeated===fightId)return;
     defeated=fightId;
     // Gate at earn/record time only (owner mandate 2026-12-18): recent
     // contribution + within share radius of the defeat point, snapshot
     // synchronously. Durable-claim reconcile stays location-independent —
     // a recorded claim is an earned obligation, not a new payout decision.
     const snap=new Map([...nearby].map(([ws,p])=>[ws,{x:p.x,z:p.z}]));
     const targets=[];
     for(const [ws,p]of nearby){
      const c=contributions.get(p.id),s=snap.get(ws);
      if(!present(p)||!c||c.accountId!==p.accountId||c.characterId!==p.characterId||!(c.damage>=20||c.support>=20))continue;
      if(!defeatEligible(c,s.x,s.z,defeat))continue;
      targets.push({ws,p,accountId:p.accountId,characterId:p.characterId});
     }
     if(claimRepository){
      try{await claimRepository.record(fightId,targets.map(({accountId,characterId})=>({accountId,characterId})));await reconcile(true)}
      catch{for(const t of targets)if(peers.get(t.ws)===t.p)send(t.ws,{type:"error",code:"boss_claim_storage_unavailable"})}
     }else await Promise.allSettled(targets.map(t=>onReward(t.ws,t.p,{source:B.ID,key:"boss:"+fightId,...REWARD})));
    }});
  }
  return encounter;
 }
 function refresh(){
  if(!encounter)return;
  for(const [ws,p]of nearby)if(peers.get(ws)!==p||!present(p)){nearby.delete(ws);encounter.onDisconnect(p)}
  for(const [ws,p]of peers)if(present(p)&&!nearby.has(ws)){nearby.set(ws,p);encounter.onJoin(ws)}
 }
 function info(){
  if(!enabled)return null;
  const w=B.windowAt(clock());
  return {id:B.ID,event_id:w.event_id,active:w.active&&defeated!==w.event_id,defeated:defeated===w.event_id,
   arena:B.HOME,end_ms:w.end_ms,next_ms:w.next_ms,server_authoritative:true};
 }
 function update(){if(!enabled)return;void reconcile().catch(()=>{});const fight=ensure();if(!fight)return;refresh();if(defeated!==eventId)fight.update()}
 function onJoin(ws,p){if(!enabled||!present(p))return;ensure();refresh();void reconcile(true).catch(()=>{})}
 function remove(p){if(!encounter)return;for(const [ws,actor]of nearby)if(actor===p){nearby.delete(ws);encounter.onDisconnect(p)}}
 function handle(ws,p,msg){
  if(!enabled||!msg||msg.target_id!==B.ID)return false;
  const fail=code=>{send(ws,{type:"error",code});return true};
  if(!present(p)||peers.get(ws)!==p)return fail("boss_character_required");
  const types={living_strike:"encounter_strike",living_skill:"encounter_skill",living_support:"encounter_support"};
  if(!types[msg.type])return fail("boss_request");
  const allowed=msg.type==="living_skill"?["type","target_id","slot"]:msg.type==="living_support"?["type","target_id","action"]:["type","target_id"];
  if(Object.keys(msg).some(k=>!allowed.includes(k)))return fail("boss_request");
  const fight=ensure();
  if(!fight||defeated===eventId)return fail("boss_window_closed");
  refresh();
  const request={type:types[msg.type],...(msg.type==="living_skill"?{target_id:B.ID,slot:msg.slot}:msg.type==="living_support"?{action:msg.action}:{target_id:B.ID})};
  return fight.handle(ws,p,request);
 }
 return {enabled:()=>enabled,info,update,onJoin,remove,handle};
}
module.exports={createBossBridge};
