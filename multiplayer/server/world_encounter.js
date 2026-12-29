"use strict";
// Server-owned Sentinel: damage, participants, defeat and rewards are issued server-side.
// Existing Godot local combat remains independent of this shared encounter.
// Does not control the existing Godot client's local enemies/combat.
const {createCombatResources,createTacticCooldowns,COSTS}=require("./world_combat_resources");
const {damageWithLoadout,pulseDrainWithLoadout,loadoutFor}=require("./world_loadout");
const {createVitals,SUPPORT,REVIVE}=require("./world_combat_vitals");
const {createEnemyAI}=require("./world_enemy_ai");
const {filtered}=require("./recipient_filter");
const POSITION=Object.freeze({x:5,z:4});
const MAX_HP=180, RESPAWN_MS=25000, STRIKE_RANGE=4.5, COOLDOWN_MS=require("./world_content").content.combat.globalMs;
const {content}=require("./world_content");
const {combat}=content;
const Chorlings=require("./world_chorlings");
const CLASS_DAMAGE=Object.freeze(Object.fromEntries(Object.entries(combat.callings).map(([id,c])=>[id,c.damage])));
const SKILL_MULTIPLIER=Object.freeze([...combat.slots.map(s=>s.multiplier),1.35,1.75]);
const SKILL_NAMES=Object.freeze(Object.fromEntries(Object.entries(combat.callings).map(([id,c])=>[id,c.names])));
const SKILL_COOLDOWNS=Object.freeze(Object.fromEntries(Object.entries(combat.callings).map(([id,c])=>[id,c.cooldowns])));
const ADVANCED_NAMES=Object.freeze({bellstaff:["Echo Lance","Great Toll"],bow:["Briar Volley","Starfall Arrow"],blades:["Crosswind Cut","Twin Crescendo"],hammer:["Rootbreaker","Mountain Toll"],windhook:["Gale Rend","Tempest Hook"],sage:["Runic Bolt","Astral Chime"]});
function skillFor(peer,slot){
 if(!Number.isInteger(slot)||slot<0||slot>5)return null;
 if(slot<4){const name=SKILL_NAMES[peer.classId]?.[slot],cooldown=SKILL_COOLDOWNS[peer.classId]?.[slot];return name&&cooldown?{slot,name,cost:COSTS[slot],cooldown_ms:cooldown}:null}
 const level=loadoutFor(peer).ready?peer.trialProgress?.level:0;
 const name=ADVANCED_NAMES[peer.classId]?.[slot-4];
 if(!peer.extendedSkills||!name||!Number.isSafeInteger(level)||level<(slot===4?5:10))return null;
 return {slot,name,cost:COSTS[slot],cooldown_ms:slot===4?8500:15000};
}
function createWorldEncounter({send,peers,clock=Date.now,onDefeat=null,config=null,tacticCooldowns=createTacticCooldowns(clock),chorlingCooldowns=createTacticCooldowns(clock),sharedBudget=null}){
 const ai=config?createEnemyAI(config):null,pos=ai?ai.pos:POSITION,maximum=config?.hp||MAX_HP,id=config?.id||"grove_sentinel",name=config?.name||"Grove Sentinel";
 let lastAIState=0;
 let hp=maximum,downUntil=0,revision=0,pulse=null,nextPulseAt=0;
 const resources=sharedBudget?.resources||createCombatResources(clock),vitals=sharedBudget?.vitals||createVitals(clock),contributors=new Map(),lastVitals=new Map();
 let lastPrune=0,mark=null;
 function tacticFor(p){
  const t=p.tacticsEnabled&&combat.callings[p.classId]?.tactic;
  if(!t)return null;
  const level=loadoutFor(p).ready&&Number.isSafeInteger(p.trialProgress?.level)?p.trialProgress.level:1;
  return {...t,cost:t.cost-(level>=5?3:0),cooldown:Math.max(COOLDOWN_MS,t.cooldown-(level>=10?1000:0)),mastery:level>=10?2:level>=5?1:0};
 }
 function tacticReady(p,t){
  const c=contributors.get(p.id),now=clock();
  if(!c||c.characterId!==(p.characterId||null)||c.accountId!==(p.accountId||null)||!c.damage)return false;
  if(tacticCooldowns.remaining(p)>0)return false;
  if(t.effect==="ward")return vitals.snapshot(p).shield<t.strength;
  if(t.effect==="mark")return !mark||mark.until<=now;
  if(t.effect==="combo")return now-(c.lastHit||0)<=5000;
  if(t.effect==="delay")return !!pulse&&!pulse.delayed;
  if(t.effect==="narrow")return !!pulse&&!pulse.narrowed&&pulse.radius>.5;
  return false;
 }
 const active=p=>p.joined&&(!p.accountId||p.characterId)&&(!config||p.regionalCombat);
 // AOI audience (2026-12-21): encounter broadcasts were instance-wide, so an
 // idle far peer received every living mob's 5Hz patrol state and every hit
 // event from fights it could not see. Mirror presence hysteresis (enter
 // 28u / exit 34u around the encounter position); event sources/targets are
 // within strike/support range of pos by construction, so no contributor
 // exception is needed and a far ex-contributor stops receiving.
 const AOI_ENTER=28,AOI_EXIT=34,seen=new Set();
 function audience(ws,p){
  if(!active(p)){seen.delete(ws);return false}
  const d=Math.hypot(p.x-pos.x,p.z-pos.z);
  if(!Number.isFinite(d)){seen.delete(ws);return false}
  if(seen.has(ws)){if(d>AOI_EXIT){seen.delete(ws);return false}return true}
  if(d<=AOI_ENTER){seen.add(ws);return true}
  return false;
 }
 function pruneSeen(){for(const ws of seen)if(!peers.has(ws))seen.delete(ws)}
 function resourceState(peer){
  const snapshot=resources.snapshot(peer);
  const names=SKILL_NAMES[peer.classId]||[];
  const t=tacticFor(peer);
  return {...snapshot,...(peer.companionAuthority?{chorling_remaining_ms:chorlingCooldowns.remaining(peer)}:{}),...(t?{tactic:{id:t.id,name:t.name,effect:t.effect,cost:t.cost,cooldown_ms:t.cooldown,mastery:t.mastery,remaining_ms:Math.max(snapshot.support_ms.tactic||0,tacticCooldowns.remaining(peer),0)}}:{}),vitals:vitals.snapshot(peer),support:[SUPPORT[peer.classId],REVIVE].filter(Boolean).map(a=>({id:a.id,name:a.name,cost:a.cost,cooldown_ms:a.cooldown})),skills:Array.from({length:peer.extendedSkills?6:4},(_,slot)=>skillFor(peer,slot)).filter(Boolean)};
 }
 function state(){
  const now=clock();
  return {type:"encounter_state",id,name,art:config?.art||"golem",pattern:config?.pattern||"guardian",
    x:pos.x,z:pos.z,hp,max_hp:maximum,revision,...(ai?{ai:ai.state()}:{}),
    active:hp>0,respawn_at:hp<=0?downUntil:0,contributor_count:contributors.size,
    ...(mark&&mark.until>now?{marked_ms:mark.until-now}:{}),pulse:pulse?{radius:pulse.radius,resolve_in_ms:Math.max(0,pulse.at-now)}:null,
    phase:hp<=0?"resting":hp<=maximum/3?"rumbling":hp<=maximum*2/3?"stirring":"steady"};
 }
 function broadcast(){const snapshot=state();for(const [ws,p]of peers)if(audience(ws,p))send(ws,snapshot)}
 function sendResources(ws,p){
  const packet=resourceState(p);lastVitals.set(p.id,JSON.stringify([packet.vitals.hp,packet.vitals.shield,packet.vitals.downed]));send(ws,packet);
 }
 function onJoin(ws){const p=peers.get(ws);if(!p||!active(p))return;send(ws,state());audience(ws,p);if(p.mode==="input_v1")sendResources(ws,p)}
 function near(a,b,range){return Number.isFinite(a.x)&&Number.isFinite(a.z)&&Number.isFinite(b.x)&&Number.isFinite(b.z)&&Math.hypot(a.x-b.x,a.z-b.z)<=range}
 function eligible(p){return active(p)&&p.mode==="input_v1";}
 function addSupport(peer,amount){
  const previous=contributors.get(peer.id);
  const same=previous&&previous.characterId===(peer.characterId||null)&&previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:same?previous.damage:0,support:(same?previous.support||0:0)+amount,lastHit:same?previous.lastHit:0,lastSupport:clock(),characterId:peer.characterId||null,accountId:peer.accountId||null});
 }
 function supportAction(ws,peer,msg){
  const ability=msg.action==="revive"?REVIVE:SUPPORT[peer.classId];
  if(!ability||msg.action!==ability.id||Object.keys(msg).some(k=>!["type","action"].includes(k))){send(ws,{type:"error",code:"invalid_support_action"});return true}
  if(!vitals.snapshot(peer).hp){send(ws,{type:"error",code:"encounter_downed"});return true}
  // Only real nearby combat participants can receive support; choose deterministically.
  const candidates=[...peers].filter(([_,p])=>eligible(p)&&contributors.has(p.id)&&near(p,pos,STRIKE_RANGE)&&near(peer,p,4.5))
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
  const packet={type:"encounter_support_event",id,action:ability.id,source_id:peer.id,source_name:peer.name,target_id:target.p.id,target_name:target.p.name,amount,revision};
  // Name packets honour recipient mute/block (2026-12-22, chat/title
  // precedent): drop for a viewer who filtered source or target; the
  // nameless encounter_state still syncs their fight. Hidden actors are
  // NOT suppressed here: AOI viewers already see their nameplate via
  // player_join, matching nearby-chat/title/away delivery.
  for(const [other,p]of peers)if(audience(other,p)&&!filtered(p,peer)&&!filtered(p,target.p))send(other,packet);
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
   // AOI entry resync: a peer who walked into range since the last
   // broadcast gets fresh state now (the Sentinel has no periodic
   // broadcast to heal a stale snapshot); departed sockets are pruned.
   pruneSeen();
   for(const [ws,p]of peers){const was=seen.has(ws);if(audience(ws,p)&&!was)send(ws,state())}
  }
  if(hp===0 && downUntil>0 && now>=downUntil){
   hp=maximum;if(ai)ai.reset();downUntil=0;pulse=null;nextPulseAt=0;revision++;
   for(const [ws,p] of peers)if(eligible(p)&&contributors.has(p.id)){vitals.reset(p);sendResources(ws,p)}
   contributors.clear();mark=null;broadcast();
  }
  if(hp<=0)return;
  // Abandoned or out-of-leash encounters reset rather than allowing
  // ranged farming. This applies to the Sentinel too, not just AI
  // encounters: without it, chip damage, contributor_count and pulse
  // cycling persisted indefinitely while a contributor stayed online
  // anywhere on the map, and stale damage kept tactic/chorling gates
  // satisfied on return. Sentinel leash mirrors Sky Warden's 5.5 —
  // just outside STRIKE_RANGE, so stepping out of the pulse radius
  // does not drop a contributor, but leaving the fight does.
  {
   const home=config?.home||POSITION,leash=config?.leash||5.5;
   let pruned=false;
   for(const [key,c] of contributors){
    const participant=[...peers.values()].find(p=>p.id===key&&eligible(p));
    if(!participant||!near(participant,home,leash)){contributors.delete(key);pruned=true}
   }
   // Not gated on pruned: a disconnect/character-switch can also
   // empty the contributor set, and that abandonment resets too.
   if(!contributors.size&&hp<maximum){hp=maximum;pulse=null;mark=null;nextPulseAt=0;ai?.reset();revision++;broadcast();}
   else if(pruned){if(!contributors.size)pulse=null;revision++;broadcast();}
  }
  if(ai&&ai.tick(now,peers,contributors,p=>!vitals.snapshot(p).downed,!!pulse)&&now-lastAIState>=200){lastAIState=now;revision++;broadcast();}
  if(pulse&&now>=pulse.at){
   const resolved=pulse;pulse=null;nextPulseAt=now+(config?.pulse?.interval||6000);revision++;
   let affected=0;
   for(const [ws,p] of peers){
    if(!active(p)||p.mode!=="input_v1"||!contributors.has(p.id))continue;
    if(!Number.isFinite(p.x)||!Number.isFinite(p.z)||Math.hypot(p.x-pos.x,p.z-pos.z)>resolved.radius)continue;
    if(vitals.snapshot(p).downed)continue;
    resources.drain(p,pulseDrainWithLoadout(p,resolved.cost));vitals.damage(p,resolved.hpDamage);sendResources(ws,p);affected++;
   }
   broadcast();
   const packet={type:"encounter_pulse",id,revision,x:pos.x,z:pos.z,radius:resolved.radius,affected};
   for(const [ws,p] of peers)if(audience(ws,p))send(ws,packet);
  }
  if((hp<=maximum*2/3||ai)&&contributors.size&&!pulse&&now>=nextPulseAt){
   const low=hp<=maximum/3,profile=config?.pulse;
   pulse=profile?{at:now+profile.windup,radius:profile.radius+(low?.4:0),cost:profile.cost+(low?5:0),hpDamage:profile.damage+(low?6:0)}:{at:now+2000,radius:low?3.8:2.8,cost:low?35:20,hpDamage:low?45:30};
   revision++;broadcast();
  }
 }
 function handle(ws,peer,msg){
  const skill=msg.type==="encounter_skill";
  const support=msg.type==="encounter_support";
  if(msg.type!=="encounter_strike"&&!skill&&!support)return false;
  if(!active(peer)||peer.mode!=="input_v1"||!peers.has(ws)||peers.get(ws)!==peer||
     peer.accountId&&!peer.characterId){
   send(ws,{type:"error",code:"encounter_requires_server_movement"});return true;
  }
  const slot=msg.slot;
  if(!support&&(msg.target_id!==id||msg.ability!==undefined||msg.damage!==undefined||
     (skill? !skillFor(peer,slot) : slot!==undefined))){
   send(ws,{type:"error",code:"invalid_encounter_action"});return true;
  }
  update();
  if(hp<=0){send(ws,{type:"error",code:"encounter_resting"});return true}
  if(!Number.isFinite(peer.x)||!Number.isFinite(peer.z)||Math.hypot(peer.x-pos.x,peer.z-pos.z)>STRIKE_RANGE||(config&&!near(peer,config.home,config.leash))){
   send(ws,{type:"error",code:"encounter_out_of_range"});return true;
  }
  if(vitals.snapshot(peer).downed){send(ws,{type:"error",code:"encounter_downed"});return true}
  const companion=support&&msg.action==="chorling"?Chorlings.ability(peer):null;
  if(support&&msg.action==="chorling"){
   const deny=code=>{sendResources(ws,peer);send(ws,{type:"error",code});return true};
   if(!companion||Object.keys(msg).some(k=>!["type","action"].includes(k)))return deny("chorling_not_owned");
   const prev=contributors.get(peer.id);
   if(!prev||!prev.damage||prev.accountId!==(peer.accountId||null)||prev.characterId!==(peer.characterId||null))return deny("chorling_engage_first");
   if(chorlingCooldowns.remaining(peer)>0)return deny("chorling_cooldown");
   const effect=companion.effect,amount=companion.power;
   const healTarget=effect==="mend"?[...peers].filter(([_,p])=>eligible(p)&&contributors.has(p.id)&&contributors.get(p.id).characterId===(p.characterId||null)&&contributors.get(p.id).accountId===(p.accountId||null)&&near(p,pos,STRIKE_RANGE)&&near(peer,p,4.5)).map(([socket,p])=>({socket,p,v:vitals.snapshot(p)})).filter(t=>!t.v.downed&&t.v.hp<t.v.max_hp).sort((a,b)=>a.v.hp-b.v.hp||a.p.id.localeCompare(b.p.id))[0]:null;
   if(effect==="mend"&&!healTarget||effect==="ward"&&vitals.snapshot(peer).shield>=amount||effect==="delay"&&(!pulse||pulse.delayed)||effect==="mark"&&mark&&mark.until>clock()||effect==="energy"&&resources.snapshot(peer).energy>70)return deny("chorling_no_target");
   const rejected=resources.consumeSupport(peer,companion);
   if(rejected)return deny(rejected);
   chorlingCooldowns.start(peer,companion.cooldown);
   if(effect!=="damage"){
    if(effect==="ward")vitals.ward(peer,amount);
    if(effect==="mend"){vitals.mend(healTarget.p,amount);sendResources(healTarget.socket,healTarget.p)}
    if(effect==="delay"){pulse.at+=amount;pulse.delayed=true}
    if(effect==="mark")mark={until:clock()+6000,strength:amount};
    if(effect==="energy")resources.restore(peer,amount);
    sendResources(ws,peer);revision++;broadcast();
    send(ws,{type:"chorling_assist",companion:peer.companion,name:companion.name,effect,cooldown_ms:companion.cooldown});
    return true;
   }
  }
  const tactic=support&&msg.action==="tactic"?tacticFor(peer):null;
  if(support&&msg.action==="tactic"){
   if(!tactic||Object.keys(msg).some(k=>!["type","action"].includes(k))){send(ws,{type:"error",code:"invalid_support_action"});return true}
   if(!tacticReady(peer,tactic)){sendResources(ws,peer);send(ws,{type:"error",code:"tactic_not_ready"});return true}
   const rejected=resources.consumeSupport(peer,tactic);
   if(rejected){sendResources(ws,peer);send(ws,{type:"error",code:rejected});return true}
   tacticCooldowns.start(peer,tactic.cooldown);
   if(tactic.effect!=="combo"){
    if(tactic.effect==="ward")vitals.ward(peer,tactic.strength);
    if(tactic.effect==="mark")mark={until:clock()+6000,strength:tactic.strength};
    if(tactic.effect==="delay"){pulse.at+=tactic.strength;pulse.delayed=true}
    if(tactic.effect==="narrow"){pulse.radius=Math.max(.5,pulse.radius-tactic.strength);pulse.narrowed=true}
    sendResources(ws,peer);revision++;broadcast();
    const packet={type:"encounter_tactic",id,effect:tactic.effect,ability_name:tactic.name,source_id:peer.id,source_name:peer.name,revision};
    for(const [other,p]of peers)if(p.tacticsEnabled&&audience(other,p)&&!filtered(p,peer))send(other,packet);
    return true;
   }
  }else if(support&&!companion)return supportAction(ws,peer,msg);
  const now=clock();
  const cooldown=skill?skillFor(peer,slot).cooldown_ms:COOLDOWN_MS;
  const rejection=tactic||companion?null:resources.consume(peer,skill?slot:null,cooldown);
  if(rejection){sendResources(ws,peer);send(ws,{type:"error",code:rejection});return true;}
  sendResources(ws,peer);
  const base=skill?Math.round((CLASS_DAMAGE[peer.classId]||10)*SKILL_MULTIPLIER[slot]):CLASS_DAMAGE[peer.classId]||10;
  const multiplier=(tactic?tactic.strength/100:1)*(mark&&mark.until>now?1+mark.strength/100:1);
  if(!companion)mark=null;
  const damage=Math.min(hp,companion?companion.power:damageWithLoadout(peer,Math.round(base*multiplier)));
  const previous=contributors.get(peer.id);
  const sameCharacter=previous&&previous.characterId===(peer.characterId||null)&&
   previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:(sameCharacter?previous.damage:0)+damage,support:sameCharacter?previous.support||0:0,
   lastHit:now,lastSupport:sameCharacter?previous.lastSupport||0:0,characterId:peer.characterId||null,accountId:peer.accountId||null});
  hp=Math.max(0,hp-damage);
  revision++;
  if(hp===0){downUntil=now+RESPAWN_MS;pulse=null;nextPulseAt=0;}
  broadcast();
  const hit={type:"encounter_hit",id,source_id:peer.id,
    source_name:peer.name,damage,remaining_hp:hp,revision,defeated:hp===0,
    action:skill||tactic||companion?"skill":"strike",slot:skill?slot:null,
    ability_name:companion?companion.name:tactic?tactic.name:skill?skillFor(peer,slot)?.name||"Shared Art":null,
    source_calling:peer.classId};
  for(const [targetWs,target] of peers)if(audience(targetWs,target)&&!filtered(target,peer))send(targetWs,hit);
  if(companion)send(ws,{type:"chorling_assist",companion:peer.companion,name:companion.name,effect:companion.effect,cooldown_ms:companion.cooldown});
  if(hp===0&&onDefeat){
   const eligible=new Map(contributors),defeatRevision=revision;
   Promise.resolve().then(()=>onDefeat(eligible,defeatRevision,id,{x:pos.x,z:pos.z,at:now})).catch(()=>{});
  }
  return true;
 }
 function onDisconnect(peer){pruneSeen();if(peer.id)lastVitals.delete(peer.id);if(peer.id&&contributors.delete(peer.id)){if(!contributors.size)pulse=null;broadcast();}resources.prune(new Set([...peers.values()].filter(p=>p!==peer&&active(p)).map(p=>p.id)))}
 function onCharacterSwitch(peer){pruneSeen();if(peer.id&&contributors.delete(peer.id)){if(!contributors.size)pulse=null;broadcast()}}
 return {handle,onJoin,onDisconnect,onCharacterSwitch,update,state};
}
module.exports={createWorldEncounter,POSITION,MAX_HP,CLASS_DAMAGE};
