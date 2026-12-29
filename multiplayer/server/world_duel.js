"use strict";
// Cozy opt-in tap-sparring (duel_v1): per-instance, in-memory only, like
// world_parties.js / world_social.js. A duel is a friendly game of gentle
// taps — first to 3, 90s cap — with no death, loot, XP, or save change of
// any kind. Both players must opt in: a nearby challenge (<=20, same
// instance) does nothing until the other player accepts, and declining is
// always free. Mute/block (session + durable account sets) and hidden
// presence (showPresence === false) are respected silently in both
// directions: the challenger only ever sees the generic duel_unavailable,
// exactly as for a far away, busy, or nonexistent target, and the other
// player receives nothing at all. Payloads carry names and tap counts
// only — never coordinates or account ids. State dies with the instance:
// disconnect, leaving, character switch, wandering too far apart, or the
// 90s cap all end a duel cleanly with no penalty.
const {randomUUID}=require("node:crypto");
const {filtered:shielded}=require("./recipient_filter");
const CHALLENGE_RANGE=20,TAP_RANGE=8,TARGET_TAPS=3;
const CHALLENGE_TTL_MS=30000,DUEL_MS=90000,TAP_COOLDOWN_MS=800;
const CHALLENGE_COOLDOWN_MS=5000,REMATCH_COOLDOWN_MS=10000,DECLINE_COOLDOWN_MS=30000;
function createWorldDuel({peers,send,near,canReceive=null,inOverworld=()=>true,clock=Date.now}){
 const challenges=new Map(); // challengeId -> {source,target,expires}
 const duels=new Map(); // duelId -> {players:[id,id],names,taps:Map,lastTap:Map,endsAt}
 const pairCooldowns=new Map(); // "idA\0idB" (sorted) -> until; rematch/decline anti-spam
 function peerById(id){for(const [ws,p]of peers)if(p.joined&&p.id===id)return {ws,p};return null}
 function pairKey(a,b){return a<b?a+"\0"+b:b+"\0"+a}
 // Privacy filter, both directions: either side muting/blocking the other
 // (session peer id or durable account sets) or hiding presence makes the
 // pair unavailable, with no signal about which rule fired.
 // Shared recipient_filter (session mute + blockedIds shield + durable
 // account sets), both directions; hand-rolled copy omitted blockedIds.
 function filtered(a,b){
  return a.showPresence===false||b.showPresence===false||shielded(a,b)||shielded(b,a);
 }
 function busy(id){
  for(const duel of duels.values())if(duel.players.includes(id))return true;
  for(const pending of challenges.values())if(pending.source===id||pending.target===id)return true;
  return false;
 }
 function duelOf(id){for(const [duelId,duel]of duels)if(duel.players.includes(id))return {duelId,duel};return null}
 function purgeChallengesFor(id){
  for(const [challengeId,pending]of challenges)
   if(pending.source===id||pending.target===id)challenges.delete(challengeId);
 }
 function endDuel(duelId,reason,winnerId=null){
  const duel=duels.get(duelId);if(!duel)return;
  duels.delete(duelId);
  // A short rematch cooldown keeps tap-sparring from becoming tap-spamming;
  // it applies to the pair, whichever of them asks next.
  pairCooldowns.set(pairKey(duel.players[0],duel.players[1]),clock()+REMATCH_COOLDOWN_MS);
  for(const id of duel.players){
   const entry=peerById(id);if(!entry)continue;
   const other=duel.players.find(otherId=>otherId!==id);
   send(entry.ws,{type:"duel_ended",reason,opponent:duel.names.get(other),
    winner:winnerId?duel.names.get(winnerId):null,
    your_taps:duel.taps.get(id),opponent_taps:duel.taps.get(other)});
  }
 }
 // Lazy expiry + auto-end, called from the presence ticker and at the top
 // of every handler so stale state never blocks or scores.
 function tick(){
  const now=clock();
  for(const [challengeId,pending]of [...challenges])
   if(pending.expires<=now)challenges.delete(challengeId);
  for(const [key,until]of [...pairCooldowns])if(until<=now)pairCooldowns.delete(key);
  for(const [duelId,duel]of [...duels]){
   const a=peerById(duel.players[0]),b=peerById(duel.players[1]);
   if(!a||!b||a.p.homePhase||b.p.homePhase){endDuel(duelId,"left");continue}
   // Consent remains revocable after acceptance. Authoritative moderation
   // state is checked on every tick and before any tap can score. Use the
   // same generic unavailable outcome as accept; no winner or rule leak.
   if(filtered(a.p,b.p)||!inOverworld(a.p)||!inOverworld(b.p)||(canReceive&&(!canReceive(a.p)||!canReceive(b.p)))){
    endDuel(duelId,"unavailable");continue;
   }
   if(!near(a.p,b.p,CHALLENGE_RANGE)){endDuel(duelId,"distance");continue}
   if(duel.endsAt<=now){
    const [x,y]=duel.players;
    const winner=duel.taps.get(x)===duel.taps.get(y)?null:(duel.taps.get(x)>duel.taps.get(y)?x:y);
    endDuel(duelId,"time",winner);
   }
  }
 }
 function unavailable(ws){send(ws,{type:"error",code:"duel_unavailable"})}
 function challenge(ws,p,msg){
  tick();
  const target=typeof msg.target_id==="string"?peerById(msg.target_id):null;
  // One generic refusal for self / unknown / far / busy / muted / blocked /
  // hidden-presence / not-yet-in-world: probing reveals nothing, and the
  // target is never notified of a refused challenge.
  if(!target||target.p.id===p.id||p.homePhase||target.p.homePhase||!inOverworld(p)||!inOverworld(target.p)||(canReceive&&(!canReceive(p)||!canReceive(target.p)))||
     filtered(p,target.p)||!near(p,target.p,CHALLENGE_RANGE)||busy(p.id)||busy(target.p.id)){
   unavailable(ws);return;
  }
  // Dedupe + cooldowns come after availability so a refusal above never
  // consumes them; a repeat challenge to the same pending target is
  // impossible here because busy() already refused it generically.
  if((pairCooldowns.get(pairKey(p.id,target.p.id))||0)>clock()||
     clock()-(p.lastDuelChallengeAt||0)<CHALLENGE_COOLDOWN_MS){
   send(ws,{type:"error",code:"duel_cooldown"});return;
  }
  p.lastDuelChallengeAt=clock();
  const challengeId=randomUUID();
  challenges.set(challengeId,{source:p.id,target:target.p.id,expires:clock()+CHALLENGE_TTL_MS});
  send(target.ws,{type:"duel_challenge",challenge_id:challengeId,name:p.name,
   expires_at:clock()+CHALLENGE_TTL_MS,target_taps:TARGET_TAPS});
  send(ws,{type:"duel_challenge_sent",name:target.p.name});
 }
 function accept(ws,p,msg){
  tick();
  const pending=typeof msg.challenge_id==="string"?challenges.get(msg.challenge_id):null;
  if(!pending||pending.target!==p.id){unavailable(ws);return}
  challenges.delete(msg.challenge_id);
  const source=peerById(pending.source);
  // Re-validate at accept time: either side may have moved away, muted,
  // hidden presence, or started another duel since the challenge. The
  // challenger hears only that it did not start, never why.
  if(!source||p.homePhase||source.p.homePhase||!inOverworld(p)||!inOverworld(source.p)||(canReceive&&(!canReceive(p)||!canReceive(source.p)))||
     filtered(source.p,p)||!near(source.p,p,CHALLENGE_RANGE)||duelOf(p.id)||duelOf(source.p.id)){
   unavailable(ws);
   if(source)send(source.ws,{type:"duel_ended",reason:"unavailable",opponent:p.name,
    winner:null,your_taps:0,opponent_taps:0});
   return;
  }
  purgeChallengesFor(p.id);purgeChallengesFor(source.p.id);
  const duelId=randomUUID();
  const duel={players:[source.p.id,p.id],
   names:new Map([[source.p.id,source.p.name],[p.id,p.name]]),
   taps:new Map([[source.p.id,0],[p.id,0]]),
   lastTap:new Map([[source.p.id,0],[p.id,0]]),
   endsAt:clock()+DUEL_MS};
  duels.set(duelId,duel);
  for(const entry of [source,{ws,p}]){
   const other=duel.players.find(id=>id!==entry.p.id);
   send(entry.ws,{type:"duel_started",duel_id:duelId,opponent:duel.names.get(other),
    target_taps:TARGET_TAPS,ends_at:duel.endsAt});
  }
 }
 function decline(ws,p,msg){
  tick();
  const pending=typeof msg.challenge_id==="string"?challenges.get(msg.challenge_id):null;
  // Declining is free and safe: no penalty, no broadcast. A stale or
  // foreign decline deletes and reveals nothing.
  if(!pending||pending.target!==p.id){unavailable(ws);return}
  challenges.delete(msg.challenge_id);
  // The pair rests a while so a decline cannot be answered with a fresh
  // challenge every few seconds.
  pairCooldowns.set(pairKey(pending.source,p.id),clock()+DECLINE_COOLDOWN_MS);
  const source=peerById(pending.source);
  if(source)send(source.ws,{type:"duel_declined",name:p.name});
  send(ws,{type:"duel_decline_sent"});
 }
 function tap(ws,p){
  tick();
  const found=duelOf(p.id);
  if(!found){unavailable(ws);return}
  const {duelId,duel}=found;
  const otherId=duel.players.find(id=>id!==p.id);
  const other=peerById(otherId);
  if(!other){endDuel(duelId,"left");return}
  // tick() already auto-ended beyond CHALLENGE_RANGE; between TAP_RANGE
  // and that, the tap simply does not land yet.
  if(!near(p,other.p,TAP_RANGE)){send(ws,{type:"error",code:"duel_too_far"});return}
  if(clock()-(duel.lastTap.get(p.id)||0)<TAP_COOLDOWN_MS){
   send(ws,{type:"error",code:"duel_tap_cooldown"});return;
  }
  duel.lastTap.set(p.id,clock());
  duel.taps.set(p.id,duel.taps.get(p.id)+1);
  if(duel.taps.get(p.id)>=TARGET_TAPS){endDuel(duelId,"taps",p.id);return}
  for(const id of duel.players){
   const entry=peerById(id);if(!entry)continue;
   const rival=duel.players.find(otherPlayer=>otherPlayer!==id);
   send(entry.ws,{type:"duel_tap",name:p.name,opponent:duel.names.get(rival),
    your_taps:duel.taps.get(id),opponent_taps:duel.taps.get(rival),
    target_taps:TARGET_TAPS});
  }
 }
 function leave(ws,p){
  tick();
  const hadChallenge=[...challenges.values()].some(pending=>pending.source===p.id||pending.target===p.id);
  purgeChallengesFor(p.id);
  const found=duelOf(p.id);
  if(found){endDuel(found.duelId,"left");return}
  if(hadChallenge){send(ws,{type:"duel_left"});return}
  unavailable(ws);
 }
 // Disconnect / instance leave / character switch: pending challenges die
 // silently and an active duel ends for the other player with no winner
 // and no penalty, whoever went away.
 function onLeave(p){
  purgeChallengesFor(p.id);
  const found=duelOf(p.id);
  if(found)endDuel(found.duelId,"left");
 }
 function handle(ws,p,msg){
  if(msg.type!=="duel")return false;
  if(!p.joined)return true;
  if(msg.action==="challenge")challenge(ws,p,msg);
  else if(msg.action==="accept")accept(ws,p,msg);
  else if(msg.action==="decline")decline(ws,p,msg);
  else if(msg.action==="tap")tap(ws,p);
  else if(msg.action==="leave")leave(ws,p);
  else unavailable(ws);
  return true;
 }
 return {handle,tick,onLeave,onDisconnect:onLeave,onCharacterSwitch:onLeave,
  active:id=>!!duelOf(id),duelCount:()=>duels.size};
}
module.exports={createWorldDuel,CHALLENGE_RANGE,TAP_RANGE,TARGET_TAPS,
 CHALLENGE_TTL_MS,DUEL_MS,TAP_COOLDOWN_MS,CHALLENGE_COOLDOWN_MS,
 REMATCH_COOLDOWN_MS,DECLINE_COOLDOWN_MS};
