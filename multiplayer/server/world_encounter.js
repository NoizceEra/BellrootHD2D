"use strict";
// Server-owned Sentinel: damage, participants, defeat and rewards are issued server-side.
// Existing Godot local combat remains independent of this shared encounter.
// Does not control the existing Godot client's local enemies/combat.
const {createCombatResources,COSTS}=require("./world_combat_resources");
const {damageWithLoadout,pulseDrainWithLoadout}=require("./world_loadout");
const POSITION=Object.freeze({x:5,z:4});
const MAX_HP=180, RESPAWN_MS=25000, STRIKE_RANGE=4.5, COOLDOWN_MS=1100;
const CLASS_DAMAGE=Object.freeze({bellstaff:13,bow:12,blades:11,hammer:17,windhook:12,sage:14});
// Experimental shared-cast slot tiers are server-owned, never client damage.
// Loadout ranks/talents are not synchronized yet; only the slot is accepted.
const SKILL_MULTIPLIER=Object.freeze([1,1.2,1.4,1.65]);
// Starting-kit damage slots and conservative actual spell cooldowns (ms).
// Heal/shield/dash skills are intentionally NOT attack requests.
const SKILL_NAMES=Object.freeze({
 bellstaff:["Chime Strike",null,"Resonance Point",null],
 bow:["Ricochet Shot","Volley","Piercing Gale",null],
 blades:["Twin Clap","Clapper Flurry","Thunder Rush",null],
 hammer:["Toll","Shockwave","Sunder",null],
 windhook:["Hook Lash","Gale Yank","Skyfall",null],
 sage:["Chime Strike",null,null,null]
});
const SKILL_COOLDOWNS=Object.freeze({
 bellstaff:[1100,null,12000,null],bow:[1100,9000,6000,null],
 blades:[1100,6000,7000,null],hammer:[1100,7000,6000,null],
 windhook:[1100,7000,8000,null],sage:[1100,null,null,null]
});
function createWorldEncounter({send,peers,clock=Date.now,onDefeat=null}){
 let hp=MAX_HP,downUntil=0,revision=0,pulse=null,nextPulseAt=0;
 const resources=createCombatResources(clock),contributors=new Map();
 const active=p=>p.joined&&(!p.accountId||p.characterId);
 function resourceState(peer){
  const snapshot=resources.snapshot(peer);
  const names=SKILL_NAMES[peer.classId]||[];
  return {...snapshot,skills:names.flatMap((name,slot)=>name&&SKILL_COOLDOWNS[peer.classId]?.[slot]?
   [{slot,name,cost:COSTS[slot],cooldown_ms:SKILL_COOLDOWNS[peer.classId][slot]}]:[])};
 }
 function state(){
  const now=clock();
  return {type:"encounter_state",id:"grove_sentinel",name:"Grove Sentinel",
    x:POSITION.x,z:POSITION.z,hp,max_hp:MAX_HP,revision,
    active:hp>0,respawn_at:hp<=0?downUntil:0,contributor_count:contributors.size,
    pulse:pulse?{radius:pulse.radius,resolve_in_ms:Math.max(0,pulse.at-now)}:null,
    phase:hp<=0?"resting":hp<=60?"rumbling":hp<=120?"stirring":"steady"};
 }
 function broadcast(){const snapshot=state();for(const [ws,p]of peers)if(active(p))send(ws,snapshot)}
 function onJoin(ws){send(ws,state());const p=peers.get(ws);if(p&&active(p)&&p.mode==="input_v1")send(ws,resourceState(p))}
 function update(){
  const now=clock();
  if(hp===0 && downUntil>0 && now>=downUntil){
   hp=MAX_HP;downUntil=0;pulse=null;nextPulseAt=0;revision++;contributors.clear();broadcast();
  }
  if(hp<=0)return;
  if(pulse&&now>=pulse.at){
   const resolved=pulse;pulse=null;nextPulseAt=now+6000;revision++;
   let affected=0;
   for(const [ws,p] of peers){
    if(!active(p)||p.mode!=="input_v1"||!contributors.has(p.id))continue;
    if(!Number.isFinite(p.x)||!Number.isFinite(p.z)||Math.hypot(p.x-POSITION.x,p.z-POSITION.z)>resolved.radius)continue;
    resources.drain(p,pulseDrainWithLoadout(p,resolved.cost));send(ws,resourceState(p));affected++;
   }
   broadcast();
   const packet={type:"encounter_pulse",id:"grove_sentinel",revision,x:POSITION.x,z:POSITION.z,radius:resolved.radius,affected};
   for(const [ws,p] of peers)if(active(p))send(ws,packet);
  }
  if(hp<=120&&contributors.size&&!pulse&&now>=nextPulseAt){
   pulse={at:now+2000,radius:hp<=60?3.8:2.8,cost:hp<=60?35:20};
   revision++;broadcast();
  }
 }
 function handle(ws,peer,msg){
  const skill=msg.type==="encounter_skill";
  if(msg.type!=="encounter_strike"&&!skill)return false;
  if(!peer.joined||peer.mode!=="input_v1"||!peers.has(ws)||peers.get(ws)!==peer||
     peer.accountId&&!peer.characterId){
   send(ws,{type:"error",code:"encounter_requires_server_movement"});return true;
  }
  const slot=msg.slot;
  if(msg.target_id!=="grove_sentinel"||msg.ability!==undefined||msg.damage!==undefined||
     (skill? !Number.isInteger(slot)||slot<0||slot>3||
      !SKILL_COOLDOWNS[peer.classId]?.[slot] : slot!==undefined)){
   send(ws,{type:"error",code:"invalid_encounter_action"});return true;
  }
  update();
  if(hp<=0){send(ws,{type:"error",code:"encounter_resting"});return true}
  if(!Number.isFinite(peer.x)||!Number.isFinite(peer.z)||Math.hypot(peer.x-POSITION.x,peer.z-POSITION.z)>STRIKE_RANGE){
   send(ws,{type:"error",code:"encounter_out_of_range"});return true;
  }
  const now=clock();
  const cooldown=skill?SKILL_COOLDOWNS[peer.classId][slot]:COOLDOWN_MS;
  const rejection=resources.consume(peer,skill?slot:null,cooldown);
  if(rejection){send(ws,resourceState(peer));send(ws,{type:"error",code:rejection});return true;}
  send(ws,resourceState(peer));
  const base=skill?Math.round((CLASS_DAMAGE[peer.classId]||10)*SKILL_MULTIPLIER[slot]):CLASS_DAMAGE[peer.classId]||10;
  const damage=Math.min(hp,damageWithLoadout(peer,base));
  const previous=contributors.get(peer.id);
  const sameCharacter=previous&&previous.characterId===(peer.characterId||null)&&
   previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:(sameCharacter?previous.damage:0)+damage,
   characterId:peer.characterId||null,accountId:peer.accountId||null});
  hp=Math.max(0,hp-damage);
  revision++;
  if(hp===0){downUntil=now+RESPAWN_MS;pulse=null;nextPulseAt=0;}
  broadcast();
  const hit={type:"encounter_hit",id:"grove_sentinel",source_id:peer.id,
    source_name:peer.name,damage,remaining_hp:hp,revision,defeated:hp===0,
    action:skill?"skill":"strike",slot:skill?slot:null,
    ability_name:skill?SKILL_NAMES[peer.classId]?.[slot]||"Shared Art":null,
    source_calling:peer.classId};
  for(const [targetWs,target] of peers)if(active(target))send(targetWs,hit);
  if(hp===0&&onDefeat){
   const eligible=new Map(contributors),defeatRevision=revision;
   Promise.resolve().then(()=>onDefeat(eligible,defeatRevision)).catch(()=>{});
  }
  return true;
 }
 function onDisconnect(peer){if(peer.id&&contributors.delete(peer.id)){if(!contributors.size)pulse=null;broadcast();}resources.prune(new Set([...peers.values()].filter(p=>p!==peer&&active(p)).map(p=>p.id)))}
 function onCharacterSwitch(peer){if(peer.id&&contributors.delete(peer.id)){if(!contributors.size)pulse=null;broadcast()}}
 return {handle,onJoin,onDisconnect,onCharacterSwitch,update,state};
}
module.exports={createWorldEncounter,POSITION,MAX_HP,CLASS_DAMAGE};
