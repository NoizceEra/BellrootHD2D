"use strict";
const {randomUUID}=require("node:crypto");
const {content}=require("./world_content");
const {createLadder}=require("./world_pvp_ladder");
const {createQueue,MODES}=require("./world_pvp_queue");
const {createGuildQueue}=require("./world_pvp_guild_queue");
const {createTournament}=require("./world_pvp_tournament");
const Balance=require("./world_pvp_balance");
const {seasonFor}=require("./world_pvp_repository");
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
function createDuels({enabled=false,competitive=false,durableRanked=false,rankedStore=null,guildFor=null,tournaments=false,everyone,send,ready,arenaCheck=inArena,blocked=async()=>false,clock=Date.now}){
 const invites=new Map(),matches=new Map(),byPeer=new Map(),lastInvite=new WeakMap();
 const eligible=p=>!!p&&p.joined&&p.mode==="input_v1"&&p.accountId&&p.characterId&&!p.pendingCharacter&&!p.homePhase&&!p.underrootExclusive&&arenaCheck(p)&&ready(p);
 const current=(ws,p)=>everyone.get(ws)===p;
 const same=(a,b)=>eligible(a)&&eligible(b)&&a!==b&&a.accountId!==b.accountId&&a.inst===b.inst;
 const dist=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
 const err=(ws,code)=>send(ws,{type:"duel_error",code});
 const ladder=createLadder(),rankPending=new WeakSet(),rankedRatings=new WeakMap(),rankAdmission=new WeakMap(),consentEpoch=new WeakMap();
 const epoch=p=>consentEpoch.get(p)||0;
 function invalidate(p){consentEpoch.set(p,epoch(p)+1);rankAdmission.delete(p)}
 const identity=p=>({accountId:p.accountId,characterId:p.characterId});
 const sameIdentity=(p,id)=>p.accountId===id.accountId&&p.characterId===id.characterId;
 const rankFor=p=>durableRanked?(rankedRatings.get(p)?.rating??1000):ladder.rating(p);
 async function loadRank(ws,p){
  const id=identity(p),season=seasonFor(clock());
  try{
   if(!rankedStore||!await rankedStore.ready())throw Error("storage");
   const state=await rankedStore.standings(id,season);
   if(!current(ws,p)||!sameIdentity(p,id)||!eligible(p)||rankPending.has(p))return null;
   rankedRatings.set(p,{season,rating:state.personal.rating});return state;
  }catch{err(ws,"ranked_storage_unavailable");return null}
 }
 function settleRank(m,winnerSlot){
  const loserSlot=m.slots.find(s=>s.team!==winnerSlot.team);
  if(!durableRanked){ladder.record(m.id,m.slots[0].p,m.slots[1].p,winnerSlot.p);return}
  const participants=m.slots.map(s=>({ws:s.ws,p:s.p,id:{accountId:s.account,characterId:s.character}}));
  const result={matchId:m.id,season:m.season,winner:{accountId:winnerSlot.account,characterId:winnerSlot.character},loser:{accountId:loserSlot.account,characterId:loserSlot.character},endedAt:clock()};
  for(const s of participants)rankPending.add(s.p);
  const complete=(message,rated)=>{
   for(const s of participants){
    rankPending.delete(s.p);rankedRatings.delete(s.p);
    if(current(s.ws,s.p)&&sameIdentity(s.p,s.id))send(s.ws,{type:"duel_rank_receipt",message,rated,season:m.season});
   }
  };
  // A retry uses the exact same server-generated match receipt.
  Promise.resolve().then(()=>rankedStore.record(result)).catch(()=>rankedStore.record(result)).then(r=>complete(r.rated?"Season rating recorded.":"Unrated: repeated opponent limit.",r.rated)).catch(()=>complete("Rating storage unavailable; receipt not confirmed.",false));
 }
 const pending=p=>[...invites.values()].some(i=>i.a===p||i.b===p);
 const queue=createQueue({valid:(ws,p)=>current(ws,p)&&eligible(p)&&!byPeer.has(p)&&!pending(p)&&!rankPending.has(p)&&!guildQueue?.has(p)&&!tournament.held(p),blocked,start:startQueued,send,clock,rating:rankFor,max:24});
 const guildQueue=typeof guildFor==="function"?createGuildQueue({valid:(ws,p)=>current(ws,p)&&eligible(p)&&!byPeer.has(p)&&!pending(p)&&!rankPending.has(p)&&!queue.has(p)&&!tournament.held(p),guildFor,blocked,start:startQueued,send,clock}):null;
 const tournament=createTournament({valid:e=>current(e.ws,e.p)&&eligible(e.p)&&e.p.accountId===e.account&&e.p.characterId===e.character&&e.p.inst===e.inst,start:es=>startMatch("tournament4",es),cancel:id=>{const m=matches.get(id);if(m)finish(m,"tournament_cancelled")},send});
 const queued=p=>queue.has(p)||Boolean(guildQueue?.has(p))||tournament.held(p);
 function enemy(m,a){
  return m.slots.filter(b=>b.team!==a.team).sort((x,y)=>Number(y.hp>0)-Number(x.hp>0)||dist(a.p,x.p)-dist(a.p,y.p))[0];
 }
 function startMatch(mode,entries){
  if(entries.length<2||!entries.every(e=>current(e.ws,e.p)&&eligible(e.p)&&!byPeer.has(e.p)))return false;
  if(!entries.slice(1).every(e=>same(entries[0].p,e.p))||new Set(entries.map(e=>e.p.accountId)).size!==entries.length)return false;
  const start=clock()+RULES.countdown,slots=entries.map((e,i)=>({ws:e.ws,p:e.p,character:e.p.characterId,account:e.p.accountId,team:i%2,hp:RULES.health,last:-Infinity,energy:RULES.energy,energyAt:start,signatureAt:0,guardAt:0,guardUntil:0}));
  for(const s of slots)Balance.init(s);
  const m={id:randomUUID(),mode,start,end:start+RULES.matchMs,slots,instance:entries[0].p.inst,season:seasonFor(start)};
  matches.set(m.id,m);for(const a of slots)byPeer.set(a.p,m);
  notify(m,"duel_start");return m.id;
 }
 function startQueued(mode,entries){
  if(entries.length!==(mode==="guild2"?4:MODES[mode])||entries.some(e=>pending(e.p)))return false;
  return mode==="tournament4"?(tournaments&&tournament.begin(entries)):startMatch(mode,entries);
 }
 function effect(m,actor,target,action,damage){
  for(const slot of m.slots)if(current(slot.ws,slot.p))send(slot.ws,{type:"duel_effect",duel_id:m.id,actor_id:actor.p.id,target_id:target.p.id,action,damage});
 }
 function eliminate(m,a,reason){
  a.hp=0;
  if(!m.slots.some(b=>b.team===a.team&&b.hp>0))finish(m,reason,enemy(m,a).p);
  else notify(m,"duel_state");
 }
 function refreshEnergy(a,now){
  a.energy=Math.min(RULES.energy,a.energy+Math.max(0,now-a.energyAt)*RULES.regenPerSecond/1000);
  a.energyAt=now;
 }
 function packet(m,i,type,extra={}){
  const a=m.slots[i],b=enemy(m,a),now=clock();
  refreshEnergy(a,now);
  return {type,duel_id:m.id,mode:m.mode,team:a.team,team_alive:m.slots.filter(x=>x.team===a.team&&x.hp>0).length,rival_alive:m.slots.filter(x=>x.team!==a.team&&x.hp>0).length,opponent:b.p.name,remaining_ms:Math.max(0,m.end-now),roster:m.slots.map(s=>({name:s.p.name,hp:s.hp,team:s.team})),hp:a.hp,opponent_hp:b.hp,starts_at:m.start,ends_at:m.end,countdown_ms:Math.max(0,m.start-now),energy:Math.floor(a.energy),signature:a.profile.signature.name,tactic:a.profile.tactic.name,tactic_cost:a.profile.tactic.cost,tactic_ready_ms:Math.max(0,a.tacticAt-now),signature_ready_ms:Math.max(0,a.signatureAt-now),guard_ready_ms:Math.max(0,a.guardAt-now),guard_remaining_ms:Math.max(0,a.guardUntil-now),...extra};
 }
 function notify(m,type,extra={}){
  for(let i=0;i<m.slots.length;i++){
   const a=m.slots[i];
   if(current(a.ws,a.p))send(a.ws,packet(m,i,type,extra));
  }
 }
 function finish(m,reason,winner=null){
  if(!matches.delete(m.id))return;
  for(const a of m.slots)byPeer.delete(a.p);
  const winnerSlot=m.slots.find(a=>a.p===winner);
  const rated=m.mode==="ranked"&&winnerSlot&&clock()>=m.start&&["knockout","surrender"].includes(reason);
  notify(m,"duel_end",{reason,winner_id:winner?.id||null,winner_team:winnerSlot?.team??null,rating_pending:Boolean(rated&&durableRanked)});
  if(rated)settleRank(m,winnerSlot);
  if(m.mode==="tournament4")tournament.result(m.id,winner,reason);
 }
 function validMatch(m){const a=m.slots[0];return m.slots.every(s=>current(s.ws,s.p)&&eligible(s.p)&&s.p.characterId===s.character&&s.p.accountId===s.account&&s.p.inst===m.instance&&(s===a||same(a.p,s.p)))}
 function tick(){
  const now=clock();
  queue.tick();guildQueue?.tick();tournament.tick();
  for(const [id,i] of invites)if(i.expires<=now||!current(i.ws,i.a)||!current(i.targetWs,i.b)||!same(i.a,i.b)||i.a.characterId!==i.aChar||i.b.characterId!==i.bChar)invites.delete(id);
  for(const m of matches.values()){
   if(!validMatch(m))finish(m,"unavailable");
   else if(now>=m.end)finish(m,"time_limit");
  }
 }
 function forget(p){
  invalidate(p);
  queue.leave(p,"Queue unavailable.");guildQueue?.leave(p,"Guild queue unavailable.");tournament.forget(p);
  for(const [id,i] of invites)if(i.a===p||i.b===p)invites.delete(id);
  const m=byPeer.get(p);if(m)finish(m,"unavailable");
 }
 async function handle(ws,p,msg){
  if(typeof msg.type!=="string"||!msg.type.startsWith("duel_"))return false;
  if(!enabled){err(ws,"duels_disabled");return true}
  tick();
  const now=clock();
  if(msg.type==="duel_queue_leave"){if(current(ws,p)){invalidate(p);queue.leave(p);guildQueue?.leave(p);tournament.forget(p)}return true}
  if(msg.type==="duel_surrender"){
   const m=byPeer.get(p),a=m?.slots.find(s=>s.p===p);
   if(m&&m.id===msg.duel_id&&a?.hp>0&&current(ws,p)){if(m.mode==="tournament4"&&now<m.start)finish(m,"tournament_cancelled");else eliminate(m,a,"surrender");}else err(ws,"no_duel");
   return true;
  }
  if(!current(ws,p)||!eligible(p)){err(ws,"arena_or_character_required");return true}
  if(msg.type==="duel_queue_join"){
   if(!competitive){err(ws,"competitive_disabled");return true}
   if(typeof msg.mode!=="string"||Object.keys(msg).some(k=>!["type","mode"].includes(k))){err(ws,"queue_unavailable");return true}
   if(msg.mode==="guild2"){
    if(!guildQueue||!await guildQueue.join(ws,p))err(ws,"guild_queue_unavailable");
    return true;
   }
   if(!Object.hasOwn(MODES,msg.mode)||guildQueue?.has(p)||tournament.held(p)||(msg.mode==="tournament4"&&!tournaments)){err(ws,"queue_unavailable");return true}
   if(msg.mode==="ranked"&&durableRanked){
    if(rankPending.has(p)||rankAdmission.has(p)){err(ws,"rating_pending");return true}
    const ticket={};rankAdmission.set(p,ticket);
    const consent=epoch(p),selection=p.selectionEpoch;
    const state=await loadRank(ws,p);
    if(rankAdmission.get(p)!==ticket)return true;
    rankAdmission.delete(p);
    if(!state||consent!==epoch(p)||selection!==p.selectionEpoch)return true;
   }
   if(!await queue.join(ws,p,msg.mode))err(ws,"queue_unavailable");
   return true;
  }
  if(msg.type==="duel_ladder"){
   if(!competitive){err(ws,"competitive_disabled");return true}
   if(durableRanked){
    if(rankPending.has(p)){err(ws,"rating_pending");return true}
    const state=await loadRank(ws,p);
    if(state)send(ws,{type:"duel_ladder",scope:"seasonal",...state});
   }else send(ws,{type:"duel_ladder",scope:"server_session",personal:ladder.personal(p),leaders:ladder.top()});
   return true;
  }
  if(msg.type==="duel_challenge"){
   if(now-(lastInvite.get(p)??-Infinity)<3000){err(ws,"challenge_cooldown");return true}
   lastInvite.set(p,now);
   const entry=[...everyone].find(([,x])=>x.id===msg.target_id);
   if(!entry||!same(p,entry[1])||dist(p,entry[1])>5||byPeer.has(p)||byPeer.has(entry[1])||queued(p)||queued(entry[1])){err(ws,"target_unavailable");return true}
   const [targetWs,b]=entry;
   const aChar=p.characterId,bChar=b.characterId,aEpoch=epoch(p),bEpoch=epoch(b),aSelect=p.selectionEpoch,bSelect=b.selectionEpoch;
   if(await blocked(p,b)||!current(ws,p)||!current(targetWs,b)||!same(p,b)||p.characterId!==aChar||b.characterId!==bChar||epoch(p)!==aEpoch||epoch(b)!==bEpoch||p.selectionEpoch!==aSelect||b.selectionEpoch!==bSelect||dist(p,b)>5||byPeer.has(p)||byPeer.has(b)||queued(p)||queued(b)){err(ws,"target_unavailable");return true}
   for(const i of invites.values())if(i.a===p||i.b===p||i.a===b||i.b===b){err(ws,"challenge_pending");return true}
   if(invites.size>=100){err(ws,"duels_busy");return true}
   const id=randomUUID();invites.set(id,{ws,a:p,targetWs,b,aChar,bChar,aEpoch,bEpoch,aSelect,bSelect,expires:clock()+RULES.inviteMs});
   send(targetWs,{type:"duel_invite",invite_id:id,from:p.name,expires_at:clock()+RULES.inviteMs,remaining_ms:RULES.inviteMs});
   send(ws,{type:"duel_notice",message:"Challenge sent."});return true;
  }
  if(msg.type==="duel_accept"||msg.type==="duel_decline"){
   const i=invites.get(msg.invite_id);
   if(!i||i.b!==p||i.targetWs!==ws){err(ws,"invite_unavailable");return true}
   invites.delete(msg.invite_id);
   if(msg.type==="duel_decline"){send(i.ws,{type:"duel_notice",message:"Challenge declined."});send(ws,{type:"duel_notice",message:"Challenge declined."});return true}
   if(await blocked(i.a,p)||clock()>=i.expires||!current(i.ws,i.a)||!current(ws,p)||!same(i.a,p)||i.a.characterId!==i.aChar||p.characterId!==i.bChar||epoch(i.a)!==i.aEpoch||epoch(p)!==i.bEpoch||i.a.selectionEpoch!==i.aSelect||p.selectionEpoch!==i.bSelect||dist(i.a,p)>5||byPeer.has(i.a)||byPeer.has(p)||queued(i.a)||queued(p)){err(ws,"invite_unavailable");return true}
   if(!startMatch("practice",[{ws:i.ws,p:i.a},{ws,p}])){err(ws,"invite_unavailable");return true}
   // Remove any other invitations involving these players.
   for(const [id,v] of invites)if(v.a===p||v.b===p||v.a===i.a||v.b===i.a)invites.delete(id);
   return true;
  }
  const m=byPeer.get(p);
  if(!m||m.id!==msg.duel_id){err(ws,"no_duel");return true}
  if(msg.type==="duel_status"){send(ws,packet(m,m.slots.findIndex(s=>s.p===p),"duel_state"));return true}
  if(!["duel_strike","duel_signature","duel_guard","duel_tactic"].includes(msg.type)){err(ws,"invalid_duel_action");return true}
  // Client never supplies damage, range, target, hit result or time.
  if(Object.keys(msg).some(k=>!["type","duel_id"].includes(k))){err(ws,"invalid_duel_action");return true}
  const a=m.slots.find(s=>s.p===p),b=enemy(m,a);
  if(a.hp<=0){err(ws,"eliminated");return true}
  if(now<m.start){err(ws,"countdown");return true}
  if(now-a.last<RULES.cooldown||now<a.delayedUntil){err(ws,"strike_cooldown");return true}
  refreshEnergy(a,now);
  if(msg.type==="duel_tactic"){
   const failure=Balance.tactic(a,b,now,dist(a.p,b.p));if(failure){err(ws,failure);return true}
   a.last=now;effect(m,a,["ward","combo"].includes(a.profile.tactic.kind)?a:b,"tactic",0);notify(m,"duel_state");return true
  }
  if(msg.type==="duel_guard"){
   if(now<a.guardAt){err(ws,"guard_cooldown");return true}
   if(a.energy<RULES.guardCost){err(ws,"duel_energy");return true}
   a.last=now;a.energy-=RULES.guardCost;a.guardAt=now+RULES.guardCooldown;a.guardUntil=now+RULES.guardMs;
   effect(m,a,a,"guard",0);notify(m,"duel_state");return true;
  }
  const special=msg.type==="duel_signature",profile=a.profile.signature;
  if(special&&now<a.signatureAt){err(ws,"signature_cooldown");return true}
  if(special&&a.energy<RULES.signatureCost){err(ws,"duel_energy");return true}
  a.last=now;
  if(dist(a.p,b.p)>Balance.range(a,special?profile.range:RULES.range,now)){err(ws,"out_of_range");return true}
  if(special){a.energy-=RULES.signatureCost;a.signatureAt=now+RULES.signatureCooldown}
  const damage=special?profile.damage:RULES.damage;
  const oldHP=b.hp;
  b.hp=Math.max(0,b.hp-Balance.damage(a,b,damage,now));
  effect(m,a,b,special?"signature":"strike",oldHP-b.hp);
  if(b.hp===0)eliminate(m,b,"knockout");else notify(m,"duel_state");
  return true;
 }
 return {handle,tick,forget,active:p=>byPeer.has(p)||tournament.held(p),stats:()=>({enabled,invites:invites.size,matches:matches.size,queued:queue.stats()+(guildQueue?.stats()||0)})};
}
module.exports={createDuels,ARENA,RULES,inArena,signatureFor};
