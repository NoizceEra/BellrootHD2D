"use strict";
const {randomUUID}=require("node:crypto");
const {content}=require("./world_content");
// Experimental normalized sparring: no changes to character vitals, XP or inventory.
const ARENA=Object.freeze({map:"chimecross",minX:-32,maxX:-26,minZ:16,maxZ:22});
const RULES=Object.freeze({health:100,damage:20,range:3,cooldown:900,inviteMs:20000,countdown:3000,matchMs:90000,energy:100,regenPerSecond:8,guardCost:25,guardMs:1500,guardCooldown:6000,signatureCost:30,signatureCooldown:5000});
// Deliberately normalized PvP tuning, not PvE damage or permanent progression.
const signatureFor=p=>{
 const id=p.classId==="sage"?"bellstaff":p.classId,kit=content.combat.callings[id]||content.combat.callings.bellstaff;
 const ranged=["bow","bellstaff","sage"].includes(p.classId);
 return {name:kit.names[0],damage:ranged?26:30,range:ranged?4.5:3.2};
};
function inArena(p){
 return p?.inst?.map===ARENA.map&&Number.isFinite(p.x)&&Number.isFinite(p.z)&&p.x>=ARENA.minX&&p.x<=ARENA.maxX&&p.z>=ARENA.minZ&&p.z<=ARENA.maxZ;
}
function createDuels({enabled=false,everyone,send,ready,blocked=async()=>false,clock=Date.now}){
 const invites=new Map(),matches=new Map(),byPeer=new Map(),lastInvite=new WeakMap();
 const eligible=p=>!!p&&p.joined&&p.mode==="input_v1"&&p.accountId&&p.characterId&&!p.pendingCharacter&&!p.homePhase&&!p.underrootExclusive&&inArena(p)&&ready(p);
 const current=(ws,p)=>everyone.get(ws)===p;
 const same=(a,b)=>eligible(a)&&eligible(b)&&a!==b&&a.accountId!==b.accountId&&a.inst===b.inst;
 const dist=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
 const err=(ws,code)=>send(ws,{type:"duel_error",code});
 function refreshEnergy(a,now){
  a.energy=Math.min(RULES.energy,a.energy+Math.max(0,now-a.energyAt)*RULES.regenPerSecond/1000);
  a.energyAt=now;
 }
 function packet(m,i,type,extra={}){
  const a=m.slots[i],b=m.slots[1-i],now=clock();
  refreshEnergy(a,now);
  return {type,duel_id:m.id,opponent:b.p.name,hp:a.hp,opponent_hp:b.hp,starts_at:m.start,ends_at:m.end,countdown_ms:Math.max(0,m.start-now),energy:Math.floor(a.energy),signature:signatureFor(a.p).name,signature_ready_ms:Math.max(0,a.signatureAt-now),guard_ready_ms:Math.max(0,a.guardAt-now),guard_remaining_ms:Math.max(0,a.guardUntil-now),...extra};
 }
 function notify(m,type,extra={}){
  for(let i=0;i<2;i++){
   const a=m.slots[i],b=m.slots[1-i];
   if(current(a.ws,a.p))send(a.ws,packet(m,i,type,extra));
  }
 }
 function finish(m,reason,winner=null){
  if(!matches.delete(m.id))return;
  for(const a of m.slots)byPeer.delete(a.p);
  notify(m,"duel_end",{reason,winner_id:winner?.id||null});
 }
 function validMatch(m){const [a,b]=m.slots;return current(a.ws,a.p)&&current(b.ws,b.p)&&same(a.p,b.p)&&a.p.characterId===a.character&&b.p.characterId===b.character}
 function tick(){
  const now=clock();
  for(const [id,i] of invites)if(i.expires<=now||!current(i.ws,i.a)||!current(i.targetWs,i.b)||!same(i.a,i.b)||i.a.characterId!==i.aChar||i.b.characterId!==i.bChar)invites.delete(id);
  for(const m of matches.values()){
   if(!validMatch(m))finish(m,"unavailable");
   else if(now>=m.end)finish(m,"time_limit");
  }
 }
 function forget(p){
  for(const [id,i] of invites)if(i.a===p||i.b===p)invites.delete(id);
  const m=byPeer.get(p);if(m)finish(m,"unavailable");
 }
 async function handle(ws,p,msg){
  if(typeof msg.type!=="string"||!msg.type.startsWith("duel_"))return false;
  if(!enabled){err(ws,"duels_disabled");return true}
  tick();
  const now=clock();
  if(msg.type==="duel_surrender"){
   const m=byPeer.get(p);if(m&&m.id===msg.duel_id)finish(m,"surrender",m.slots.find(s=>s.p!==p).p);else err(ws,"no_duel");
   return true;
  }
  if(!current(ws,p)||!eligible(p)){err(ws,"arena_or_character_required");return true}
  if(msg.type==="duel_challenge"){
   if(now-(lastInvite.get(p)??-Infinity)<3000){err(ws,"challenge_cooldown");return true}
   lastInvite.set(p,now);
   const entry=[...everyone].find(([,x])=>x.id===msg.target_id);
   if(!entry||!same(p,entry[1])||dist(p,entry[1])>5||byPeer.has(p)||byPeer.has(entry[1])){err(ws,"target_unavailable");return true}
   const [targetWs,b]=entry;
   const aChar=p.characterId,bChar=b.characterId;
   if(await blocked(p,b)||!current(ws,p)||!current(targetWs,b)||!same(p,b)||p.characterId!==aChar||b.characterId!==bChar||dist(p,b)>5||byPeer.has(p)||byPeer.has(b)){err(ws,"target_unavailable");return true}
   for(const i of invites.values())if(i.a===p||i.b===p||i.a===b||i.b===b){err(ws,"challenge_pending");return true}
   if(invites.size>=100){err(ws,"duels_busy");return true}
   const id=randomUUID();invites.set(id,{ws,a:p,targetWs,b,aChar,bChar,expires:clock()+RULES.inviteMs});
   send(targetWs,{type:"duel_invite",invite_id:id,from:p.name,expires_at:clock()+RULES.inviteMs,remaining_ms:RULES.inviteMs});
   send(ws,{type:"duel_notice",message:"Challenge sent."});return true;
  }
  if(msg.type==="duel_accept"||msg.type==="duel_decline"){
   const i=invites.get(msg.invite_id);
   if(!i||i.b!==p||i.targetWs!==ws){err(ws,"invite_unavailable");return true}
   invites.delete(msg.invite_id);
   if(msg.type==="duel_decline"){send(i.ws,{type:"duel_notice",message:"Challenge declined."});send(ws,{type:"duel_notice",message:"Challenge declined."});return true}
   if(await blocked(i.a,p)||clock()>=i.expires||!current(i.ws,i.a)||!current(ws,p)||!same(i.a,p)||i.a.characterId!==i.aChar||p.characterId!==i.bChar||dist(i.a,p)>5||byPeer.has(i.a)||byPeer.has(p)){err(ws,"invite_unavailable");return true}
   const start=clock()+RULES.countdown,slot=(ws,p,character)=>({ws,p,character,hp:RULES.health,last:-Infinity,energy:RULES.energy,energyAt:start,signatureAt:0,guardAt:0,guardUntil:0}),m={id:randomUUID(),start,end:start+RULES.matchMs,slots:[slot(i.ws,i.a,i.aChar),slot(ws,p,i.bChar)]};
   matches.set(m.id,m);for(const a of m.slots)byPeer.set(a.p,m);
   // Remove any other invitations involving these players.
   for(const [id,v] of invites)if(v.a===p||v.b===p||v.a===i.a||v.b===i.a)invites.delete(id);
   notify(m,"duel_start");return true;
  }
  const m=byPeer.get(p);
  if(!m||m.id!==msg.duel_id){err(ws,"no_duel");return true}
  if(msg.type==="duel_status"){send(ws,packet(m,m.slots.findIndex(s=>s.p===p),"duel_state"));return true}
  if(!["duel_strike","duel_signature","duel_guard"].includes(msg.type)){err(ws,"invalid_duel_action");return true}
  // Client never supplies damage, range, target, hit result or time.
  if(Object.keys(msg).some(k=>!["type","duel_id"].includes(k))){err(ws,"invalid_duel_action");return true}
  const a=m.slots.find(s=>s.p===p),b=m.slots.find(s=>s.p!==p);
  if(now<m.start){err(ws,"countdown");return true}
  if(now-a.last<RULES.cooldown){err(ws,"strike_cooldown");return true}
  refreshEnergy(a,now);
  if(msg.type==="duel_guard"){
   if(now<a.guardAt){err(ws,"guard_cooldown");return true}
   if(a.energy<RULES.guardCost){err(ws,"duel_energy");return true}
   a.last=now;a.energy-=RULES.guardCost;a.guardAt=now+RULES.guardCooldown;a.guardUntil=now+RULES.guardMs;
   notify(m,"duel_state");return true;
  }
  const special=msg.type==="duel_signature",profile=signatureFor(a.p);
  if(special&&now<a.signatureAt){err(ws,"signature_cooldown");return true}
  if(special&&a.energy<RULES.signatureCost){err(ws,"duel_energy");return true}
  a.last=now;
  if(dist(a.p,b.p)>(special?profile.range:RULES.range)){err(ws,"out_of_range");return true}
  if(special){a.energy-=RULES.signatureCost;a.signatureAt=now+RULES.signatureCooldown}
  const damage=special?profile.damage:RULES.damage;
  b.hp=Math.max(0,b.hp-(now<b.guardUntil?Math.ceil(damage/2):damage));
  if(b.hp===0)finish(m,"knockout",p);else notify(m,"duel_state");
  return true;
 }
 return {handle,tick,forget,stats:()=>({enabled,invites:invites.size,matches:matches.size})};
}
module.exports={createDuels,ARENA,RULES,inArena,signatureFor};
