"use strict";
// Server-owned Sentinel: damage, participants, defeat and rewards are issued server-side.
// Existing Godot local combat remains independent of this shared encounter.
// Does not control the existing Godot client's local enemies/combat.
const POSITION=Object.freeze({x:5,z:4});
const MAX_HP=180, RESPAWN_MS=25000, STRIKE_RANGE=4.5, COOLDOWN_MS=1100;
const CLASS_DAMAGE=Object.freeze({bellstaff:13,bow:12,blades:11,hammer:17,windhook:12,sage:14});
function createWorldEncounter({send,peers,clock=Date.now,onDefeat=null}){
 let hp=MAX_HP,downUntil=0,revision=0;
 const lastHit=new Map(),contributors=new Map();
 function state(){
  const now=clock();
  return {type:"encounter_state",id:"grove_sentinel",name:"Grove Sentinel",
    x:POSITION.x,z:POSITION.z,hp,max_hp:MAX_HP,revision,
    active:hp>0,respawn_at:hp<=0?downUntil:0};
 }
 function broadcast(){const snapshot=state();for(const [ws,p]of peers)if(p.joined)send(ws,snapshot)}
 function onJoin(ws){send(ws,state())}
 function update(){
  if(hp===0 && downUntil>0 && clock()>=downUntil){
   hp=MAX_HP;downUntil=0;revision++;lastHit.clear();contributors.clear();broadcast();
  }
 }
 function handle(ws,peer,msg){
  if(msg.type!=="encounter_strike")return false;
  if(!peer.joined||peer.mode!=="input_v1"){
   send(ws,{type:"error",code:"encounter_requires_server_movement"});return true;
  }
  if(msg.target_id!=="grove_sentinel"||msg.ability!==undefined||msg.damage!==undefined){
   send(ws,{type:"error",code:"invalid_encounter_action"});return true;
  }
  update();
  if(hp<=0){send(ws,{type:"error",code:"encounter_resting"});return true}
  if(Math.hypot(peer.x-POSITION.x,peer.z-POSITION.z)>STRIKE_RANGE){
   send(ws,{type:"error",code:"encounter_out_of_range"});return true;
  }
  const now=clock();
  if(now-(lastHit.get(peer.id)??-Infinity)<COOLDOWN_MS){
   send(ws,{type:"error",code:"encounter_cooldown"});return true;
  }
  lastHit.set(peer.id,now);
  const damage=CLASS_DAMAGE[peer.classId]||10;
  const previous=contributors.get(peer.id);
  const sameCharacter=previous&&previous.characterId===(peer.characterId||null)&&
   previous.accountId===(peer.accountId||null);
  contributors.set(peer.id,{damage:(sameCharacter?previous.damage:0)+damage,
   characterId:peer.characterId||null,accountId:peer.accountId||null});
  hp=Math.max(0,hp-damage);
  revision++;
  if(hp===0)downUntil=now+RESPAWN_MS;
  broadcast();
  const hit={type:"encounter_hit",id:"grove_sentinel",source_id:peer.id,
    source_name:peer.name,damage,remaining_hp:hp,revision,defeated:hp===0};
  for(const [targetWs,target] of peers)if(target.joined)send(targetWs,hit);
  if(hp===0&&onDefeat){
   const eligible=new Map(contributors);
   Promise.resolve().then(()=>onDefeat(eligible,revision)).catch(()=>{});
  }
  return true;
 }
 return {handle,onJoin,update,state};
}
module.exports={createWorldEncounter,POSITION,MAX_HP,CLASS_DAMAGE};
