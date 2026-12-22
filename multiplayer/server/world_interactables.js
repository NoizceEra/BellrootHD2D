"use strict";
// M28 shared-world environmental interaction: two distinct players cooperate
// at the Harmony Bell. Activation and cooldown are owned by the server.
// Guest progress stays session-only; only configured verified accounts persist.
const {nameVisibleTo}=require("./recipient_filter");
const BELL=Object.freeze({id:"chimecross_harmony_bell",name:"Chimecross Harmony Bell",x:2.2,z:1.8});
const RANGE=3.0,WINDOW_MS=45000,REST_MS=20000,REQUIRED=2;
function createWorldInteractables({send,peers,clock=Date.now,onComplete=null}){
 const contributors=new Map();
 let revision=0,expiresAt=0,restUntil=0;
 // AOI audience (2026-12-22): bell state/events were instance-wide, so a
 // far peer learned participant names for a bell it could not see. Mirror
 // encounter/presence hysteresis (enter 28u / exit 34u around the bell);
 // home-phase peers are do-not-disturb (world-chat precedent). Entry
 // resync in update() seeds a peer who walks into range.
 const AOI_ENTER=28,AOI_EXIT=34,seen=new Set();
 const active=p=>p.joined&&(!p.accountId||p.characterId)&&!p.homePhase;
 function audience(ws,p){
  if(!active(p)){seen.delete(ws);return false}
  const d=Math.hypot(p.x-BELL.x,p.z-BELL.z);
  if(!Number.isFinite(d)){seen.delete(ws);return false}
  if(seen.has(ws)){if(d>AOI_EXIT){seen.delete(ws);return false}return true}
  if(d<=AOI_ENTER){seen.add(ws);return true}
  return false;
 }
 // Participant names are per-recipient: a contributor the viewer muted/
 // blocked, or who is hidden (showPresence===false), is not named to that
 // viewer (self/same-account always named). participant_count stays the
 // true total so the bell UI count/cooldown sync never desyncs. Live peer
 // lookup wins over the ring-time record so toggling hidden after ringing
 // takes effect; a departed contributor falls back to the stored record.
 function visibleNames(viewer,entries){
  const names=[];
  for(const entry of entries){
   const live=[...peers.values()].find(p=>p.id===entry.id);
   const actor=live?{id:entry.id,accountId:entry.accountId,showPresence:live.showPresence}:entry;
   if(!viewer||nameVisibleTo(viewer,actor))names.push(entry.name);
  }
  return names;
 }
 function snapshot(viewer=null){
  const now=clock();
  return {type:"world_interactable_state",id:BELL.id,name:BELL.name,x:BELL.x,z:BELL.z,
   revision,phase:restUntil>now?"resting":contributors.size?"gathering":"ready",
   participants:visibleNames(viewer,contributors.values()),
   participant_count:contributors.size,
   required:REQUIRED,expires_at:expiresAt,cooldown_until:restUntil};
 }
 function broadcast(){
  for(const [ws,p] of peers)if(audience(ws,p))send(ws,snapshot(p));
 }
 function update(){
  const now=clock();
  if(restUntil&&now>=restUntil){
   restUntil=0;expiresAt=0;contributors.clear();revision++;broadcast();
  }else if(expiresAt&&now>=expiresAt&&!restUntil){
   expiresAt=0;contributors.clear();revision++;broadcast();
  }
  for(const ws of seen)if(!peers.has(ws))seen.delete(ws);
  for(const [ws,p]of peers){const was=seen.has(ws);if(audience(ws,p)&&!was)send(ws,snapshot(p))}
 }
 function onJoin(ws){
  const was=seen.has(ws);update();const p=peers.get(ws);
  // update() already resynced a fresh entrant; only re-send to a peer
  // who was already in the audience (fresh phase on rejoin).
  if(p&&was&&audience(ws,p))send(ws,snapshot(p));
 }
 function handle(ws,peer,msg){
  if(msg.type!=="world_interact")return false;
  if(msg.target_id!==BELL.id||msg.reward!==undefined||msg.damage!==undefined){
   send(ws,{type:"error",code:"invalid_world_interaction"});return true;
  }
  if(peers.get(ws)!==peer||!peer.joined||peer.mode!=="input_v1"||
     peer.accountId&&!peer.characterId){
   send(ws,{type:"error",code:"interaction_requires_server_movement"});return true;
  }
  update();
  if(restUntil){send(ws,{type:"error",code:"bell_resting"});return true}
  if(!Number.isFinite(peer.x)||!Number.isFinite(peer.z)||
     Math.hypot(peer.x-BELL.x,peer.z-BELL.z)>RANGE){
   send(ws,{type:"error",code:"bell_out_of_range"});return true;
  }
  if(contributors.has(peer.id)){
   send(ws,{type:"error",code:"bell_already_rung"});return true;
  }
  const now=clock();
  if(!expiresAt)expiresAt=now+WINDOW_MS;
  contributors.set(peer.id,{id:peer.id,name:peer.name,accountId:peer.accountId||null,
   characterId:peer.characterId||null,showPresence:peer.showPresence,at:now});
  revision++;
  const completed=contributors.size>=REQUIRED;
  if(completed){
   const eligible=new Map(contributors);
   restUntil=now+REST_MS;expiresAt=0;
   broadcast();
   for(const [otherWs,other]of peers)if(audience(otherWs,other))
    send(otherWs,{type:"world_interaction_event",id:BELL.id,event:"harmony_activated",
     revision,x:BELL.x,z:BELL.z,participants:visibleNames(other,eligible.values()),
     participant_count:eligible.size});
   if(onComplete)Promise.resolve().then(()=>onComplete(eligible,revision,{x:BELL.x,z:BELL.z,at:now})).catch(()=>{});
  }else{
   broadcast();
   send(ws,{type:"world_interaction_event",id:BELL.id,event:"bell_rung",
    revision,x:BELL.x,z:BELL.z,participants:[peer.name],participant_count:contributors.size});
  }
  return true;
 }
 function onDisconnect(ws,peer){
  seen.delete(ws);
  if(!restUntil&&peer.id&&contributors.delete(peer.id)){revision++;if(!contributors.size)expiresAt=0;broadcast()}
 }
 function onCharacterSwitch(peer){
  if(!restUntil&&contributors.delete(peer.id)){revision++;if(!contributors.size)expiresAt=0;broadcast()}
 }
 return {handle,onJoin,onDisconnect,onCharacterSwitch,update,snapshot};
}
module.exports={createWorldInteractables,BELL,RANGE,WINDOW_MS,REST_MS,REQUIRED};
