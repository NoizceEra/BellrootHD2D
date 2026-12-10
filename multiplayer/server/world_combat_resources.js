"use strict";
// Shared encounter resource budget, separate from offline RPG mana/gear.
const {combat}=require("./world_content").content;
const MAX_ENERGY=combat.energy, REGEN_PER_SECOND=combat.regen;
const COSTS=Object.freeze([...combat.slots.map(s=>s.cost),24,38]);
const GLOBAL_MS=combat.globalMs, RETAIN_MS=60000;
function createCombatResources(clock=Date.now){
 const records=new Map();
 function get(peer){
  const now=clock();
  let r=records.get(peer.id);
  if(!r){r={energy:MAX_ENERGY,at:now,globalUntil:0,slots:[0,0,0,0,0,0],support:Object.create(null)};records.set(peer.id,r)}
  r.energy=Math.min(MAX_ENERGY,r.energy+Math.max(0,now-r.at)*REGEN_PER_SECOND/1000);
  r.at=now;
  return r;
 }
 function snapshot(peer){
  const r=get(peer),now=clock();
  return {type:"encounter_resources",energy:Math.floor(r.energy),max_energy:MAX_ENERGY,
   regen_per_second:REGEN_PER_SECOND,global_ms:Math.max(0,r.globalUntil-now),
   slot_ms:r.slots.slice(0,peer.extendedSkills?6:4).map(until=>Math.max(0,until-now)),support_ms:Object.fromEntries(Object.entries(r.support).map(([id,until])=>[id,Math.max(0,until-now)]))};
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
 function consumeSupport(peer,ability){
  const r=get(peer),now=clock();
  if(now<r.globalUntil||now<(r.support[ability.id]||0))return "encounter_cooldown";
  if(r.energy<ability.cost)return "encounter_energy";
  r.energy-=ability.cost;r.globalUntil=now+GLOBAL_MS;r.support[ability.id]=now+ability.cooldown;return null;
 }
 function prune(active){
  const now=clock();
  for(const [id,r] of records)if(!active.has(id)&&now-r.at>RETAIN_MS)records.delete(id);
 }
 function drain(peer,amount){const r=get(peer);r.energy=Math.max(0,r.energy-amount);return snapshot(peer)}
 function restore(peer,amount){const r=get(peer);const gained=Math.min(MAX_ENERGY-r.energy,amount);r.energy+=gained;return gained}
 return {snapshot,consume,consumeSupport,prune,drain,restore};
}
// One deadline across all shared encounters in this server process. Verified
// accounts and signed guest session IDs retain it through reconnect/switch.
function createTacticCooldowns(clock=Date.now){
 const deadlines=new Map(),key=p=>p.accountId?"account:"+p.accountId:"guest:"+p.id;
 function remaining(p){const k=key(p),left=Math.max(0,(deadlines.get(k)||0)-clock());if(!left)deadlines.delete(k);return left}
 function start(p,ms){const now=clock();for(const [k,until]of deadlines)if(until<=now)deadlines.delete(k);deadlines.set(key(p),now+ms)}
 return {remaining,start};
}
module.exports={createCombatResources,createTacticCooldowns,MAX_ENERGY,COSTS,GLOBAL_MS};
