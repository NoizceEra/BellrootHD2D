"use strict";
const {randomUUID}=require("node:crypto");
const {createCombatResources,createTacticCooldowns,MAX_ENERGY}=require("./world_combat_resources");
const Chorlings=require("./world_chorlings");
const {createVitals,SUPPORT,REVIVE}=require("./world_combat_vitals");
const {damageWithLoadout}=require("./world_loadout");
const {createSpace,CHECKPOINT}=require("./world_dungeon_space");
const GATE={x:.6,z:1.8}, CAP=4, TTL=60000, RUN_MS=300000;
// Invite anti-grief (mirrors party/trade decline rest): an invite-phase
// leave/decline rests the opener's next open and the decliner against
// the whole roster for 30s, so open->decline->reopen cannot loop and
// rotating the opener inside the same party cannot bypass the rest.
// Expiry (AFK member, full TTL waited) and started/completed runs
// carry no rest: legitimate retries and farming are unaffected.
const INVITE_REST_MS=30000;
// Payout recency (owner mandate 2026-12-18, aligned with
// world_progression CONTRIBUTION_WINDOW_MS): a clear pays only members
// who struck/supported within this window of the final blow, so one
// early hit cannot AFK-leech the vault. Members downed at clear earn
// with a doubled window — incapacitated in the instance is presence,
// not leeching, but AFK long enough to be pulse-downed still pays 0. Retry of a failed payout reuses the earned
// snapshot taken at clear, ungated, like the Colossus claim reconcile.
const PAYOUT_RECENCY_MS=30000;
const WAVES=[{name:"Rootbound Guardian",hp:90},{name:"Vault Keeper",hp:150}];
function createDungeons({peers,send,clock=Date.now,onClear=async()=>{},onEnter=()=>{},onExit=()=>{},region="chimecross",chorlingCooldowns=createTacticCooldowns(clock)}){
 const fen=region==="willowmere_fen";
 const gate=fen?{x:-100,z:-157}:GATE;
 const name=fen?"Siltbound Vault (Shared)":"Underroot Vault";
 const waves=fen?[{name:"Siltbound Sentinel",hp:105},{name:"Flood Echo",hp:175}]:WAVES;
 const runs=new Map(),membership=new Map();
 const openCooldown=new Map(),declineRests=new Map();
 const restKey=e=>e.accountId||e.characterId||e.id;
 function pruneRests(now){
  for(const [k,until]of openCooldown)if(now>=until)openCooldown.delete(k);
  for(const [k,r]of declineRests)if(now>=r.until)declineRests.delete(k);
 }
 const valid=p=>p?.joined&&p.mode==="input_v1"&&(!p.accountId||p.characterId)&&p.dungeonEnabled;
 const identity=p=>({id:p.id,accountId:p.accountId||null,characterId:p.characterId||null});
 const same=(a,p)=>a&&a.id===p.id&&a.accountId===(p.accountId||null)&&a.characterId===(p.characterId||null);
 const entry=p=>{const r=runs.get(membership.get(p.id));return same(r?.roster.get(p.id),p)?r:null};
 const nearby=p=>Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.hypot(p.x-gate.x,p.z-gate.z)<=4;
 const socket=id=>[...peers].find(([ws,p])=>p.id===id&&valid(p));
 function packet(r,p){
  const v=r.vitals.snapshot(p),resource=r.resources.snapshot(p),chorling=Chorlings.ability(p);
  if(chorling)resource.support_ms.chorling=Math.max(resource.support_ms.chorling||0,chorlingCooldowns.remaining(p));
  return {type:"dungeon_state",id:r.id,name,phase:r.phase,wave:r.wave,enemy:waves[r.wave]?.name||"",hp:r.hp,max_hp:waves[r.wave]?.hp||0,
   accepted:r.accepted.size,roster:[...r.roster].map(([id,e])=>({id,name:e.name,class_id:e.classId,online:!!socket(id)&&same(e,socket(id)[1]),accepted:r.accepted.has(id),rune:r.runes.get(id)||null})),
   expires_ms:Math.max(0,r.deadline-clock()),pulse_ms:r.pulse?Math.max(0,r.pulse-clock()):0,vitals:v,energy:resource.energy,global_ms:resource.global_ms,
   support_ms:resource.support_ms,abilities:[SUPPORT[p.classId],REVIVE,chorling].filter(Boolean).map(a=>({id:a.id,name:a.name,cost:a.cost})),notice:r.notice,...(r.space?{space:r.space.packet(p.id,r.wave),can_strike:r.space.near(p.id,r.space.enemy(r.wave),2.1)}:{})};
 }
 function broadcast(r){for(const id of r.roster.keys()){const e=socket(id);if(e&&same(r.roster.get(id),e[1]))send(e[0],packet(r,e[1]))}}
 function end(r,notice,decliner=null){
  if(r.phase==="invite"&&decliner){
   const now=clock();pruneRests(now);
   openCooldown.set(restKey(r.roster.get(r.openerId)),now+INVITE_REST_MS);
   declineRests.set(restKey(decliner),{until:now+INVITE_REST_MS,against:new Set([...r.roster.values()].map(restKey))});
   for(const m of [openCooldown,declineRests])while(m.size>10000)m.delete(m.keys().next().value);
  }
  const members=[];for(const id of r.roster.keys()){const e=socket(id);if(e&&same(r.roster.get(id),e[1])){send(e[0],{type:"dungeon_closed",notice});members.push(e[1])}membership.delete(id)}runs.delete(r.id);for(const q of members)onExit(q)}
 function active(r){return [...r.roster.keys()].map(id=>socket(id)).filter(e=>e&&same(r.roster.get(e[1].id),e[1])&&r.accepted.has(e[1].id))}
 function update(){
  const now=clock();
  for(const r of runs.values()){
   if(now>=r.deadline){end(r,"Expedition expired.");continue}
   if(r.phase!=="combat")continue;
   if(active(r).length<2){if(r.pulse){r.pulse=0;r.dodged.clear();r.notice="Waiting for allies to reconnect.";broadcast(r)}r.nextPulse=now+4000;continue;}
   if(r.pulse&&now>=r.pulse){
    for(const [ws,p]of active(r))if(!r.dodged.has(p.id)&&(!r.space||r.space.near(p.id,r.space.enemy(r.wave),2.5)))r.vitals.damage(p,r.wave===0?25:40);
    r.pulse=0;r.nextPulse=now+6500;r.dodged.clear();r.notice="Resonance resolved.";
    if(active(r).length&&active(r).every(([_,p])=>r.vitals.snapshot(p).downed)){
     r.phase="checkpoint";r.notice="Party downed. Rally at the checkpoint.";
    }
    broadcast(r);
   }else if(!r.pulse&&now>=r.nextPulse){r.pulse=now+2200;r.notice="Resonance incoming! Dodge.";broadcast(r)}
  }
 }
 function onJoin(ws,p){const r=entry(p);if(r)send(ws,packet(r,p))}
 function onDisconnect(p){const r=entry(p);if(r){p.dungeonEnabled=false;broadcast(r)}}
 function onSwitch(p){const r=entry(p);if(r)end(r,"Character changed; expedition closed.",r.phase==="invite"?p:null)}
 function locked(p){const r=entry(p);return !!r&&r.phase!=="invite"&&r.phase!=="complete"}
 function handle(ws,p,msg){
  if(!["dungeon_open","dungeon_accept","dungeon_action","dungeon_leave","dungeon_status","dungeon_move"].includes(msg.type))return false;
  const fail=code=>{send(ws,{type:"error",code});return true};
  if(!valid(p))return fail("dungeon_unavailable");
  update();let r=entry(p);
  if(msg.type==="dungeon_open"){
   if(r||membership.has(p.id)||!p.partyId||!nearby(p)||(fen&&!p.spatialDungeon))return fail("dungeon_party_required");
   const members=[...peers.values()].filter(q=>q.partyId===p.partyId);
   if(members.length<2||members.length>CAP||members.some(q=>!valid(q)||!nearby(q)||membership.has(q.id)||(fen&&!q.spatialDungeon)))return fail("dungeon_party_not_ready");
   pruneRests(clock());
   if(openCooldown.has(restKey(p))||members.some(q=>declineRests.get(restKey(q))?.against.has(restKey(p))))return fail("dungeon_invite_cooldown");
   r={id:randomUUID(),openerId:p.id,roster:new Map(members.map(q=>[q.id,{...identity(q),name:q.name,classId:q.classId}])),accepted:new Set([p.id]),runes:new Map(),phase:"invite",wave:0,hp:0,deadline:clock()+TTL,
    space:members.every(q=>q.spatialDungeon)?createSpace(members.map(q=>q.id)):null,resources:createCombatResources(clock),vitals:createVitals(clock),dodged:new Set(),contributions:new Map(),notice:"Accept the expedition invitation.",pulse:0,nextPulse:0};
   runs.set(r.id,r);for(const id of r.roster.keys())membership.set(id,r.id);broadcast(r);return true;
  }
  if(!r)return fail("dungeon_not_found");
  if(msg.type==="dungeon_status"){
   if(r.phase==="complete"&&r.rewardFailed&&!r.rewardPending){
    r.rewardPending=true;void Promise.resolve(onClear(r.id,r.earned.filter(([_,q])=>same(r.roster.get(q.id),q)))).then(()=>{r.rewardFailed=false;r.notice="Rewards recorded.";}).catch(()=>{r.notice="Reward storage unavailable. Refresh to retry.";}).finally(()=>{r.rewardPending=false;if(runs.has(r.id))broadcast(r)});
   }
   send(ws,packet(r,p));return true;
  }
  if(msg.type==="dungeon_leave"){end(r,"A member left the expedition.",r.phase==="invite"?p:null);return true}
  if(msg.type==="dungeon_accept"){
   if(r.phase!=="invite"||!nearby(p))return fail("dungeon_invite_unavailable");
   if(r.accepted.has(p.id)){send(ws,packet(r,p));return true}
   r.accepted.add(p.id);
   if(r.accepted.size===r.roster.size){
    if(active(r).length!==r.roster.size){end(r,"Party disconnected before entry.");return true}
    for(const [_,q] of active(r)){q.dx=0;q.dz=0;onEnter(q)}
    r.phase="runes";r.deadline=clock()+RUN_MS;r.notice="Two different adventurers must attune the vault runes.";
   }
   broadcast(r);return true;
  }
  if(msg.type==="dungeon_move"){
   if(!r.space||!r.accepted.has(p.id)||!["runes","combat","checkpoint"].includes(r.phase)||r.phase==="combat"&&r.vitals.snapshot(p).downed)return fail("dungeon_move_unavailable");
   const rejected=r.space.move(p.id,msg.direction,r.wave,r.phase,clock());if(rejected)return fail(rejected);
   broadcast(r);return true;
  }
  if(!r.accepted.has(p.id)||Object.keys(msg).some(k=>!["type","action"].includes(k)))return fail("invalid_dungeon_action");
  if(r.phase==="runes"){
   if(msg.action!=="attune")return fail("dungeon_rune_required");
   if(!r.runes.has(p.id)){
    const preferred=["hammer","blades"].includes(p.classId)?"anchor":"resonance";
    const used=new Set(r.runes.values());
    const rune=r.space?r.space.rune(p.id)?.id:used.has(preferred)?(preferred==="anchor"?"resonance":"anchor"):preferred;
    if(!rune||used.has(rune))return fail("dungeon_rune_out_of_range");
    r.runes.set(p.id,rune);r.notice=p.name+" attuned the "+rune+" rune.";
   }
   if(r.runes.size>=2){r.phase="combat";r.hp=waves[0].hp;r.nextPulse=clock()+4000;r.notice="The guardian awakens."}
   broadcast(r);return true;
  }
  if(r.phase==="checkpoint"){
   if(msg.action!=="rally")return fail("dungeon_checkpoint_required");
   if(active(r).length<2)return fail("dungeon_party_not_ready");
   if(r.space&&!r.space.near(p.id,CHECKPOINT,1.5))return fail("dungeon_checkpoint_out_of_range");
   for(const [_,q]of active(r))r.vitals.reset(q);
   r.phase="combat";r.hp=waves[r.wave].hp;r.nextPulse=clock()+4000;r.pulse=0;r.dodged.clear();r.notice="Checkpoint restored.";broadcast(r);return true;
  }
  if(r.phase!=="combat"||active(r).length<2)return fail("dungeon_combat_unavailable");
  if(r.vitals.snapshot(p).downed)return fail("dungeon_downed");
  if(msg.action==="dodge"){
   if(!r.pulse)return fail("dungeon_no_pulse");
   if(r.space&&r.space.near(p.id,r.space.enemy(r.wave),2.5))return fail("dungeon_move_out_of_pulse");
   r.dodged.add(p.id);if(r.contributions.has(p.id))r.contributions.set(p.id,clock());send(ws,packet(r,p));return true;
  }
  if(msg.action==="strike"||msg.action==="chorling"){
   if(r.space&&!r.space.near(p.id,r.space.enemy(r.wave),2.1))return fail("dungeon_enemy_out_of_range");
   let damage;
   if(msg.action==="chorling"){
    const ability=Chorlings.ability(p);
    if(!ability)return fail("chorling_not_owned");
    if(!r.contributions.has(p.id))return fail("chorling_engage_first");
    if(chorlingCooldowns.remaining(p))return fail("chorling_cooldown");
    const target=active(r).map(([_,q])=>({q,v:r.vitals.snapshot(q)}))
     .filter(({q,v})=>!v.downed&&(!r.space||r.space.near(p.id,r.space.positions.get(q.id),3.5)))
     .filter(({v})=>ability.effect==="mend"?v.hp<v.max_hp:v.shield<ability.power)
     .sort((a,b)=>a.v.hp-b.v.hp||a.q.id.localeCompare(b.q.id))[0];
    if((["mend","ward"].includes(ability.effect)&&!target)||(ability.effect==="delay"&&!r.pulse)||(ability.effect==="mark"&&r.markUntil>clock())||(ability.effect==="energy"&&r.resources.snapshot(p).energy>=MAX_ENERGY))return fail("support_no_target");
    const rejected=r.resources.consumeSupport(p,ability);if(rejected)return fail(rejected);
    chorlingCooldowns.start(p,ability.cooldown);
    damage=ability.effect==="damage"?ability.power:0;
    if(ability.effect==="mend")r.vitals.mend(target.q,ability.power);
    if(ability.effect==="ward")r.vitals.ward(target.q,ability.power);
    if(ability.effect==="delay")r.pulse+=ability.power;
    if(ability.effect==="mark"){r.markUntil=clock()+5000;r.markPower=ability.power}
    if(ability.effect==="energy")r.resources.restore(p,ability.power);
    r.notice=p.name+" used "+ability.name+".";
   }else{
    const rejected=r.resources.consume(p,null,1100);if(rejected)return fail(rejected);
    damage=damageWithLoadout(p,18);
    if(r.markUntil>clock()){damage=Math.round(damage*(100+r.markPower)/100);r.markUntil=0}
    r.notice=p.name+" struck for "+damage+".";
   }
   r.hp=Math.max(0,r.hp-damage);r.contributions.set(p.id,clock());
   if(r.hp===0){
    r.pulse=0;r.dodged.clear();r.markUntil=0;
    if(r.wave===0){r.wave=1;r.phase="checkpoint";r.notice="Guardian defeated. Rally at the checkpoint."}
    else{
     r.phase="complete";r.deadline=clock()+TTL;for(const [_,q]of active(r))onExit(q);r.notice="Vault cleared. Rewards are being recorded.";
     r.earned=active(r).filter(([_,q])=>{const last=r.contributions.get(q.id);return last!==undefined&&(clock()-last<=PAYOUT_RECENCY_MS||(r.vitals.snapshot(q).downed&&clock()-last<=2*PAYOUT_RECENCY_MS))});r.rewardPending=true;
     void Promise.resolve(onClear(r.id,r.earned)).then(()=>{r.notice="Vault cleared. Check your quest journal.";}).catch(()=>{r.rewardFailed=true;r.notice="Reward storage unavailable. Refresh to retry.";}).finally(()=>{r.rewardPending=false;if(runs.has(r.id))broadcast(r)});
    }
   }
   broadcast(r);return true;
  }
  const ability=msg.action==="revive"?REVIVE:SUPPORT[p.classId];
  if(!ability||ability.id!==msg.action)return fail("invalid_dungeon_action");
  const target=active(r).map(([_,q])=>({q,v:r.vitals.snapshot(q)})).filter(({q})=>!r.space||r.space.near(p.id,r.space.positions.get(q.id),3.5)).filter(({q,v})=>ability.id==="revive"?q!==p&&v.downed:ability.id==="mend"?!v.downed&&v.hp<v.max_hp:!v.downed&&v.shield<25).sort((a,b)=>a.v.hp-b.v.hp||a.q.id.localeCompare(b.q.id))[0];
  if(!target)return fail("support_no_target");
  const rejected=r.resources.consumeSupport(p,ability);if(rejected)return fail(rejected);
  r.vitals[ability.id](target.q);if(target.q!==p&&(ability.id!=="guard"||target.v.hp<target.v.max_hp))r.contributions.set(p.id,clock());
  r.notice=p.name+" supported "+target.q.name+".";broadcast(r);return true;
 }
 return {handle,update,onJoin,onDisconnect,onSwitch,locked,count:()=>runs.size};
}
module.exports={createDungeons,PAYOUT_RECENCY_MS,INVITE_REST_MS};
