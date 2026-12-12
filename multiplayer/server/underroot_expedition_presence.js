"use strict";
// Private QA expedition visibility. Only committed, server-owned snapshots enter.
const {clearArrival}=require("./underroot_travel_candidate");
const RADIUS=28,MAX_VISIBLE=29;
function createExpeditionPresence({now=()=>Date.now()}={}){
 const entries=new Map();
 let dirty=false;
 const valid=e=>e&&e.current()&&e.peer.underrootAuthExpiry*1000>now()&&e.peer.selectionEpoch===e.epoch&&e.peer.characterId===e.character;
 function tick(){
  for(const [p,e] of entries)if(!valid(e)){entries.delete(p);dirty=true;}
  if(!dirty)return;
  dirty=false;
  for(const e of entries.values()){
   const rows=[];
   for(const other of entries.values()){
    if(other===e||other.region!==e.region||other.instance!==e.instance)continue;
    const distance=Math.hypot(other.x-e.x,other.z-e.z);
    if(distance<=RADIUS)rows.push({distance,actor:{id:other.peer.id,name:other.peer.name,class_id:other.peer.classId,x:other.x,z:other.z,revision:other.revision}});
   }
   rows.sort((a,b)=>a.distance-b.distance||a.actor.id.localeCompare(b.actor.id));
   const packet={type:"underroot_presence",region:e.region,instance:e.instance,revision:e.revision,players:rows.slice(0,MAX_VISIBLE).map(r=>r.actor)};
   const key=JSON.stringify(packet);
   if(key!==e.sent){e.sent=key;try{e.send(packet)}catch{entries.delete(e.peer);dirty=true;}}
  }
 }
 function commit(peer,snap,current,send){
  if(!current()||typeof peer.id!=="string"||!peer.id||!snap?.ok||snap.characterId!==peer.characterId||typeof snap.instanceId!=="string"||!Number.isSafeInteger(snap.revision)||snap.revision<0||!clearArrival(snap.region,snap.position))return;
  const previous=entries.get(peer);
  if(previous&&previous.epoch===peer.selectionEpoch&&snap.revision<previous.revision)return;
  const next={peer,current,send,epoch:peer.selectionEpoch,character:peer.characterId,region:snap.region,instance:snap.instanceId,x:snap.position.x,z:snap.position.z,revision:snap.revision,sent:previous?.sent};
  if(!previous||["epoch","character","region","instance","x","z","revision"].some(k=>previous[k]!==next[k]))dirty=true;
  entries.set(peer,next);
  tick();
 }
 function forget(peer){if(entries.delete(peer))dirty=true;tick()}
 return Object.freeze({commit,forget,tick});
}
module.exports={createExpeditionPresence};
