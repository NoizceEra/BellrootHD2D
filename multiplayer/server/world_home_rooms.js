"use strict";
// W21.1 isolated room simulation. Not a public region or a persisted position.
// The presence adapter exposes opt-in, read-only shared cottage visits.
const {randomUUID}=require("node:crypto");
const {advance,normalizeIntent,standable}=require("./world_movement");
// Room-relative coordinates from interiors.gd: 12 x 9, cot and table solids.
// Walls include a quarter-unit player footprint; furnishings are decorative.
const ROOM=Object.freeze({
 spawn:Object.freeze({x:0,z:3.1}),
 bounds:Object.freeze({minX:-5.75,maxX:5.75,minZ:-4.25,maxZ:4.25}),
 blockers:Object.freeze([
  Object.freeze({minX:-5.15,maxX:-4.05,minZ:-4,maxZ:-2}),
  Object.freeze({minX:2,maxX:3.6,minZ:-1.7,maxZ:-.7})
 ])
});
// Guild hall shares the footprint but has two communal tables instead of a cot.
const GUILD_ROOM=Object.freeze({spawn:ROOM.spawn,bounds:ROOM.bounds,blockers:Object.freeze([
 Object.freeze({minX:-3.8,maxX:-2.2,minZ:-2.3,maxZ:-1.3}),
 Object.freeze({minX:2.2,maxX:3.8,minZ:-2.3,maxZ:-1.3}),
 Object.freeze({minX:-1,maxX:1,minZ:-4.125,maxZ:-3.475})
])});
const ROOM_CAP=8,MAX_ROOMS=64;
function createHomeRooms({social,isCurrent,clock=Date.now,roomCap=ROOM_CAP,maxRooms=MAX_ROOMS}){
 if(typeof social?.homeAccess!=="function"||typeof social?.blockedAccounts!=="function"||typeof isCurrent!=="function")throw Error("housing_dependencies");
 if(!Number.isSafeInteger(roomCap)||roomCap<1||roomCap>ROOM_CAP||!Number.isSafeInteger(maxRooms)||maxRooms<1||maxRooms>MAX_ROOMS)throw Error("housing_limits");
 const rooms=new Map(),sessions=new Map();
 // Serializes asynchronous authorization, capacity checks and room membership.
 // Alpha-sized and bounded; no database call on the movement tick.
 let queue=Promise.resolve();
 const serial=fn=>{const next=queue.then(fn);queue=next.catch(()=>{});return next};
 const fail=()=>{throw Error("social_home_unavailable")};
 const current=s=>isCurrent(s.socket,s.peer)&&s.peer.joined&&s.peer.socialEnabled&&s.peer.mode==="input_v1"&&!s.peer.pendingCharacter&&s.peer.accountId===s.account&&s.peer.characterId===s.character&&(s.peer.selectionEpoch||0)===s.epoch;
 const accessFor=(s,handle)=>s.kind==="guild"?social.guildHallAccess(s.account,s.character):social.homeAccess(s.account,handle);
 function remove(s){
  if(sessions.get(s.socket)!==s)return;
  sessions.delete(s.socket);s.room.members.delete(s.socket);
  if(!s.room.members.size)rooms.delete(s.room.key);
 }
 async function refresh(s){
  if(!current(s)){remove(s);return false}
  try{
   const access=await accessFor(s,s.room.handle);
   if(!current(s)||sessions.get(s.socket)!==s||access.ownerCharacter!==s.room.key||access.ownerAccount!==s.room.owner){remove(s);return false}
   const blocks=await social.blockedAccounts(s.account);
   if(!current(s)||sessions.get(s.socket)!==s){remove(s);return false}
   // Keep the newest layout when concurrent database reads return revisions.
   if(s.kind==="guild"||access.revision>=s.room.revision){s.room.revision=access.revision;s.room.layout={...access.layout}}
   if(s.kind==="guild"){s.role=access.guild.role;s.room.guild={renown:access.guild.renown,festival:access.guild.festival}}
   s.blocks=blocks;
   return true;
  }catch{remove(s);return false}
 }
 function publicView(s){
  return {room_id:s.room.publicId,kind:s.kind,handle:s.room.handle,revision:s.room.revision,read_only:s.kind==="guild"||s.character!==s.room.key,
   ...(s.kind==="guild"?{guild:{...s.room.guild,role:s.role}}:{}),
   layout:{...s.room.layout},self:{id:s.id,x:s.x,z:s.z,seq:s.seq},
   occupants:[...s.room.members.values()].filter(o=>o!==s&&current(o)&&!s.blocks.has(o.account)&&!o.blocks.has(s.account))
    .map(o=>({id:o.id,name:o.peer.name,class_id:o.peer.classId,x:o.x,z:o.z}))};
 }
 async function authorizedView(s){
  // Authorization is checked for every snapshot, for all occupants. A revoked
  // visitor cannot receive or appear in the next snapshot; storage fails closed.
  for(const member of [...s.room.members.values()])await refresh(member);
  if(sessions.get(s.socket)!==s||!current(s))return null;
  return publicView(s);
 }
 function enter(socket,peer,handle,kind="home"){return serial(async()=>{
  if(sessions.has(socket))fail();
  const s={socket,peer,kind,account:peer?.accountId,character:peer?.characterId,epoch:peer?.selectionEpoch||0,
   id:randomUUID(),mode:"input_v1",joined:true,x:ROOM.spawn.x,z:ROOM.spawn.z,seq:-1,dx:0,dz:0,lastIntentAt:0,blocks:new Set()};
  if(!s.account||!s.character||!current(s)||!["home","guild"].includes(kind)||kind==="home"&&typeof handle!=="string"||kind==="guild"&&typeof social.guildHallAccess!=="function")fail();
  const access=await accessFor(s,handle);
  if(!current(s))fail();
  let room=rooms.get(access.ownerCharacter);
  if(room){
   for(const member of [...room.members.values()])await refresh(member);
   room=rooms.get(access.ownerCharacter);
  }
  if(!current(s))fail();
  if(!room){
   if(rooms.size>=maxRooms)throw Error("social_home_capacity");
   room={key:access.ownerCharacter,kind,owner:access.ownerAccount,handle:access.handle,publicId:randomUUID(),revision:access.revision,layout:{...access.layout},members:new Map()};
   rooms.set(room.key,room);
  }
  if(room.owner!==access.ownerAccount||room.kind!==kind)fail();
  if(room.members.size>=roomCap)throw Error("social_home_capacity");
  s.room=room;room.members.set(socket,s);sessions.set(socket,s);
  const view=await authorizedView(s);
  if(!view)fail();
  return view;
 })}
 function leave(socket){return serial(()=>{const s=sessions.get(socket);if(s)remove(s);return Boolean(s)})}
 function snapshot(socket){return serial(async()=>{const s=sessions.get(socket);return s?authorizedView(s):null})}
 // Revalidate each occupant once per room, not once per recipient.
 function snapshots(){return serial(async()=>{
  const result=new Map();
  for(const room of [...rooms.values()]){
   const members=[...room.members.values()];
   for(const member of members)await refresh(member);
   for(const member of members)result.set(member.socket,sessions.get(member.socket)===member&&current(member)?publicView(member):null);
  }
  return result;
 })}
 function input(socket,msg){
  const s=sessions.get(socket);
  if(!s||!current(s))return false;
  const intent=normalizeIntent(msg);
  if(!intent||intent.seq<=s.seq)return false;
  s.seq=intent.seq;s.dx=intent.dx;s.dz=intent.dz;s.lastIntentAt=clock();return true;
 }
 function tick(elapsed,now=clock()){
  for(const s of sessions.values()){
   if(!current(s)){remove(s);continue}
   advance(s,elapsed,now,s.kind==="guild"?GUILD_ROOM:ROOM);
  }
 }
 return {enter,leave,snapshot,snapshots,input,tick,size:()=>sessions.size,roomCount:()=>rooms.size};
}
module.exports={ROOM,GUILD_ROOM,ROOM_CAP,MAX_ROOMS,createHomeRooms};
