"use strict";
// M28 shared-world environmental interaction: two distinct players cooperate
// at the Harmony Bell. Activation and cooldown are owned by the server.
// Guest progress stays session-only; only configured verified accounts persist.
const BELL=Object.freeze({id:"chimecross_harmony_bell",name:"Chimecross Harmony Bell",x:2.2,z:1.8});
const RANGE=3.0,WINDOW_MS=45000,REST_MS=20000,REQUIRED=2;
function createWorldInteractables({send,peers,clock=Date.now,onComplete=null}){
 const contributors=new Map();
 let revision=0,expiresAt=0,restUntil=0;
 function snapshot(){
  const now=clock();
  return {type:"world_interactable_state",id:BELL.id,name:BELL.name,x:BELL.x,z:BELL.z,
   revision,phase:restUntil>now?"resting":contributors.size?"gathering":"ready",
   participants:[...contributors.values()].map(p=>p.name),
   required:REQUIRED,expires_at:expiresAt,cooldown_until:restUntil};
 }
 function broadcast(){
  const packet=snapshot();
  for(const [ws,p] of peers)if(p.joined&&(!p.accountId||p.characterId))send(ws,packet);
 }
 function update(){
  const now=clock();
  if(restUntil&&now>=restUntil){
   restUntil=0;expiresAt=0;contributors.clear();revision++;broadcast();
  }else if(expiresAt&&now>=expiresAt&&!restUntil){
   expiresAt=0;contributors.clear();revision++;broadcast();
  }
 }
 function onJoin(ws){update();send(ws,snapshot())}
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
   characterId:peer.characterId||null,at:now});
  revision++;
  const completed=contributors.size>=REQUIRED;
  if(completed){
   const eligible=new Map(contributors);
   restUntil=now+REST_MS;expiresAt=0;
   broadcast();
   const event={type:"world_interaction_event",id:BELL.id,event:"harmony_activated",
    revision,x:BELL.x,z:BELL.z,participants:[...eligible.values()].map(p=>p.name)};
   for(const [otherWs,other]of peers)if(other.joined&&(!other.accountId||other.characterId))send(otherWs,event);
   if(onComplete)Promise.resolve().then(()=>onComplete(eligible,revision,{x:BELL.x,z:BELL.z,at:now})).catch(()=>{});
  }else{
   broadcast();
   send(ws,{type:"world_interaction_event",id:BELL.id,event:"bell_rung",
    revision,x:BELL.x,z:BELL.z,participants:[peer.name]});
  }
  return true;
 }
 function onDisconnect(ws,peer){
  if(!restUntil&&peer.id&&contributors.delete(peer.id)){revision++;if(!contributors.size)expiresAt=0;broadcast()}
 }
 function onCharacterSwitch(peer){
  if(!restUntil&&contributors.delete(peer.id)){revision++;if(!contributors.size)expiresAt=0;broadcast()}
 }
 return {handle,onJoin,onDisconnect,onCharacterSwitch,update,snapshot};
}
module.exports={createWorldInteractables,BELL,RANGE,WINDOW_MS,REST_MS,REQUIRED};
