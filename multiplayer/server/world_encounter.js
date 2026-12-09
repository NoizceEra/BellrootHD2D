"use strict";
// Server-owned Sentinel: damage, participants, defeat and rewards are issued server-side.
// Existing Godot local combat remains independent of this shared encounter.
// Does not control the existing Godot client's local enemies/combat.
const {createCombatResources,COSTS}=require("./world_combat_resources");
const {damageWithLoadout,pulseDrainWithLoadout}=require("./world_loadout");
const {createVitals,SUPPORT,REVIVE}=require("./world_combat_vitals");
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
 const resources=createCombatResources(clock),vitals=createVitals(clock),contributors=new Map(),lastVitals=new Map();
 let lastPrune=0;
 const active=p=>p.joined&&(!p.accountId||p.characterId);
 function resourceState(peer){
  const snapshot=resources.snapshot(peer);
  const names=SKILL_NAMES[peer.classId]||[];
  return {...snapshot,vitals:vitals.snapshot(peer),support:[SUPPORT[peer.classId],REVIVE].filter(Boolean).map(a=>({id:a.id,name:a.name,cost:a.cost,cooldown_ms:a.cooldown})),skills:names.flatMap((name,slot)=>name&&SKILL_COOLDOWNS[peer.classId]?.[slot]?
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
 function sendResources(ws,p){
  const packet=resourceState(p);lastVitals.set(p.id,JSON.stringify([packet.vitals.hp,packet.vitals.shield,packet.vitals.downed]));send(ws,packet);
 }
 function onJoin(ws){send(ws,state());const p=peers.get(ws);if(p&&active(p)&&p.mode==="input_v1")sendResources(ws,p)}
 function near(a,b,range){return Number.isFinite(a.x)&&Number.isFinite(a.z)&&Number.isFinite(b.x)&&Number.isFinite(b.z)&&Math.hypot(a.x-b.x,a.z-b.z)<=range}
 function eligible(p){return active(p)&&p.mode==="input_v1";}
 function addSupport(peer,amount){
  const previous=contributors.get(peer.id);
  const same=previous&&previous.characterId===(peer.characterId||null)&&previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:same?previous.damage:0,support:(same?previous.support||0:0)+amount,characterId:peer.characterId||null,accountId:peer.accountId||null});
 }
 function supportAction(ws,peer,msg){
  const ability=msg.action==="revive"?REVIVE:SUPPORT[peer.classId];
  if(!ability||msg.action!==ability.id||Object.keys(msg).some(k=>!["type","action"].includes(k))){send(ws,{type:"error",code:"invalid_support_action"});return true}
  if(!vitals.snapshot(peer).hp){send(ws,{type:"error",code:"encounter_downed"});return true}
  // Only real nearby combat participants can receive support; choose deterministically.
  const candidates=[...peers].filter(([_,p])=>eligible(p)&&contributors.has(p.id)&&near(p,POSITION,STRIKE_RANGE)&&near(peer,p,4.5))
   .map(([socket,p])=>({socket,p,v:vitals.snapshot(p)}))
   .filter(({v,p})=>ability.id==="revive"?p!==peer&&v.downed:ability.id==="mend"?!v.downed&&v.hp<v.max_hp:!v.downed&&v.shield<25)
   .sort((a,b)=>ability.id==="guard"?a.v.shield-b.v.shield||a.p.id.localeCompare(b.p.id):a.v.hp-b.v.hp||Number(a.p===peer)-Number(b.p===peer)||a.p.id.localeCompare(b.p.id));
  const target=candidates[0];
  if(!target){send(ws,{type:"error",code:"support_no_target"});return true}
  const rejected=resources.consumeSupport(peer,ability);
  if(rejected){sendResources(ws,peer);send(ws,{type:"error",code:rejected});return true}
  const amount=vitals[ability.id](target.p);
  // No prebuff farming: support credit requires healing/revival or guarding
  // someone who already took damage, and never credits self-support.
  if(target.p!==peer&&(ability.id!=="guard"||target.v.hp<target.v.max_hp))addSupport(peer,amount);
  sendResources(ws,peer);if(target.p!==peer)sendResources(target.socket,target.p);
  revision++;broadcast();
  const packet={type:"encounter_support_event",id:"grove_sentinel",action:ability.id,source_id:peer.id,source_name:peer.name,target_id:target.p.id,target_name:target.p.name,amount,revision};
  for(const [other,p]of peers)if(active(p))send(other,packet);
  return true;
 }
 function update(){
  const now=clock();
  if(now-lastPrune>=1000){
   lastPrune=now;const ids=new Set();
   for(const [ws,p]of peers)if(eligible(p)){
    ids.add(p.id);const v=vitals.snapshot(p),signature=JSON.stringify([v.hp,v.shield,v.downed]);
    if(lastVitals.has(p.id)&&lastVitals.get(p.id)!==signature)sendResources(ws,p);
   }
   resources.prune(ids);vitals.prune(ids);for(const id of lastVitals.keys())if(!ids.has(id))lastVitals.delete(id);
  }
  if(hp===0 && downUntil>0 && now>=downUntil){
   hp=MAX_HP;downUntil=0;pulse=null;nextPulseAt=0;revision++;
   for(const [ws,p] of peers)if(eligible(p)&&contributors.has(p.id)){vitals.reset(p);sendResources(ws,p)}
   contributors.clear();broadcast();
  }
  if(hp<=0)return;
  if(pulse&&now>=pulse.at){
   const resolved=pulse;pulse=null;nextPulseAt=now+6000;revision++;
   let affected=0;
   for(const [ws,p] of peers){
    if(!active(p)||p.mode!=="input_v1"||!contributors.has(p.id))continue;
    if(!Number.isFinite(p.x)||!Number.isFinite(p.z)||Math.hypot(p.x-POSITION.x,p.z-POSITION.z)>resolved.radius)continue;
    if(vitals.snapshot(p).downed)continue;
    resources.drain(p,pulseDrainWithLoadout(p,resolved.cost));vitals.damage(p,resolved.hpDamage);sendResources(ws,p);affected++;
   }
   broadcast();
   const packet={type:"encounter_pulse",id:"grove_sentinel",revision,x:POSITION.x,z:POSITION.z,radius:resolved.radius,affected};
   for(const [ws,p] of peers)if(active(p))send(ws,packet);
  }
  if(hp<=120&&contributors.size&&!pulse&&now>=nextPulseAt){
   pulse={at:now+2000,radius:hp<=60?3.8:2.8,cost:hp<=60?35:20,hpDamage:hp<=60?45:30};
   revision++;broadcast();
  }
 }
 function handle(ws,peer,msg){
  const skill=msg.type==="encounter_skill";
  const support=msg.type==="encounter_support";
  if(msg.type!=="encounter_strike"&&!skill&&!support)return false;
  if(!peer.joined||peer.mode!=="input_v1"||!peers.has(ws)||peers.get(ws)!==peer||
     peer.accountId&&!peer.characterId){
   send(ws,{type:"error",code:"encounter_requires_server_movement"});return true;
  }
  const slot=msg.slot;
  if(!support&&(msg.target_id!=="grove_sentinel"||msg.ability!==undefined||msg.damage!==undefined||
     (skill? !Number.isInteger(slot)||slot<0||slot>3||
      !SKILL_COOLDOWNS[peer.classId]?.[slot] : slot!==undefined))){
   send(ws,{type:"error",code:"invalid_encounter_action"});return true;
  }
  update();
  if(hp<=0){send(ws,{type:"error",code:"encounter_resting"});return true}
  if(!Number.isFinite(peer.x)||!Number.isFinite(peer.z)||Math.hypot(peer.x-POSITION.x,peer.z-POSITION.z)>STRIKE_RANGE){
   send(ws,{type:"error",code:"encounter_out_of_range"});return true;
  }
  if(vitals.snapshot(peer).downed){send(ws,{type:"error",code:"encounter_downed"});return true}
  if(support)return supportAction(ws,peer,msg);
  const now=clock();
  const cooldown=skill?SKILL_COOLDOWNS[peer.classId][slot]:COOLDOWN_MS;
  const rejection=resources.consume(peer,skill?slot:null,cooldown);
  if(rejection){sendResources(ws,peer);send(ws,{type:"error",code:rejection});return true;}
  sendResources(ws,peer);
  const base=skill?Math.round((CLASS_DAMAGE[peer.classId]||10)*SKILL_MULTIPLIER[slot]):CLASS_DAMAGE[peer.classId]||10;
  const damage=Math.min(hp,damageWithLoadout(peer,base));
  const previous=contributors.get(peer.id);
  const sameCharacter=previous&&previous.characterId===(peer.characterId||null)&&
   previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:(sameCharacter?previous.damage:0)+damage,support:sameCharacter?previous.support||0:0,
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
