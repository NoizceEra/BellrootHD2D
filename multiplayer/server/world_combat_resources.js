"use strict";
// Shared encounter resource budget, separate from offline RPG mana/gear.
const MAX_ENERGY=100, REGEN_PER_SECOND=5;
const COSTS=Object.freeze([8,26,32,0]);
const GLOBAL_MS=1100, RETAIN_MS=60000;
function createCombatResources(clock=Date.now){
 const records=new Map();
 function get(peer){
  const now=clock();
  let r=records.get(peer.id);
  if(!r){r={energy:MAX_ENERGY,at:now,globalUntil:0,slots:[0,0,0,0]};records.set(peer.id,r)}
  r.energy=Math.min(MAX_ENERGY,r.energy+Math.max(0,now-r.at)*REGEN_PER_SECOND/1000);
  r.at=now;
  return r;
 }
 function snapshot(peer){
  const r=get(peer),now=clock();
  return {type:"encounter_resources",energy:Math.floor(r.energy),max_energy:MAX_ENERGY,
   regen_per_second:REGEN_PER_SECOND,global_ms:Math.max(0,r.globalUntil-now),
   slot_ms:r.slots.map(until=>Math.max(0,until-now))};
 }
 function consume(peer,slot,cooldown){
  const r=get(peer),now=clock(),skill=slot!==null,cost=skill?COSTS[slot]:0;
  if(now<r.globalUntil||(skill&&now<r.slots[slot]))return "encounter_cooldown";
  if(r.energy<cost)return "encounter_energy";
  r.energy-=cost;r.globalUntil=now+GLOBAL_MS;
  if(skill)r.slots[slot]=now+cooldown;
  return null;
 }
 // Retain cooldown/energy across reconnect and character switching within
 // the same live instance; prune idle disconnected identities after full regen.
 function prune(active){
  const now=clock();
  for(const [id,r] of records)if(!active.has(id)&&now-r.at>RETAIN_MS)records.delete(id);
 }
 function drain(peer,amount){const r=get(peer);r.energy=Math.max(0,r.energy-amount);return snapshot(peer)}
 return {snapshot,consume,prune,drain};
}
module.exports={createCombatResources,MAX_ENERGY,COSTS,GLOBAL_MS};
