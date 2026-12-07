"use strict";
// Opt-in authoritative presence locomotion. Coordinates advance on server time.
// Chimecross stone-wall colliders are exported from actual Godot source.
// Other world geometry, trees, water and interiors remain unmapped.
const TICK_MS=50;
const SPEED=4.0;
const INPUT_TTL_MS=300;
const SPAWN=Object.freeze({x:0.6,z:1.8});
const BOUNDS=Object.freeze({minX:-34,maxX:34,minZ:-34,maxZ:34});
const PLAYER_RADIUS=0.25;
const COLLISION=require("./chimecross_collision.json");
if(COLLISION.version!==1||COLLISION.region!=="chimecross"||
   !Array.isArray(COLLISION.blockers)||COLLISION.blockers.length!==16)
 throw Error("Missing verified Chimecross wall geometry");
const WORLD_BLOCKERS=Object.freeze(COLLISION.blockers.map(rect=>Object.freeze({...rect})));
function normalizeIntent(msg){
 if(!msg||!Number.isSafeInteger(msg.seq)||msg.seq<0||msg.seq>2147483647)return null;
 if(typeof msg.dx!=="number"||typeof msg.dz!=="number"||
  !Number.isFinite(msg.dx)||!Number.isFinite(msg.dz)||
  Math.abs(msg.dx)>1||Math.abs(msg.dz)>1)return null;
 if(Math.hypot(msg.dx,msg.dz)>1.01)return null;
 return {seq:msg.seq,dx:msg.dx,dz:msg.dz};
}
function validBlocker(b){
 return !!b&&[b.minX,b.maxX,b.minZ,b.maxZ].every(Number.isFinite)&&
  b.minX<b.maxX&&b.minZ<b.maxZ;
}
function blocked(x,z,blockers,radius=PLAYER_RADIUS){
 for(const b of blockers){
  if(!validBlocker(b))continue;
  if(x+radius>b.minX && x-radius<b.maxX &&
     z+radius>b.minZ && z-radius<b.maxZ)return true;
 }
 return false;
}
function advance(peer,elapsedMs,now,blockers=WORLD_BLOCKERS){
 if(!peer||peer.mode!=="input_v1"||!peer.joined)return false;
 if(!Number.isFinite(elapsedMs)||!Number.isFinite(now)||elapsedMs<=0)return false;
 const dt=Math.min(elapsedMs,200)/1000;
 const fresh=Number.isFinite(peer.lastIntentAt)&&peer.lastIntentAt>0&&
  now>=peer.lastIntentAt&&now-peer.lastIntentAt<=INPUT_TTL_MS;
 let dx=fresh?peer.dx:0,dz=fresh?peer.dz:0;
 if(!Number.isFinite(dx)||!Number.isFinite(dz))return false;
 const length=Math.hypot(dx,dz);
 if(length===0)return false;
 if(length>1){dx/=length;dz/=length}
 const fromX=peer.x,fromZ=peer.z;
 if(!Number.isFinite(fromX)||!Number.isFinite(fromZ))return false;
 // Substeps prevent tunneling across narrow blockers after a long server tick.
 // Axis-separated step attempts naturally slide alongside solid walls.
 const distance=SPEED*dt;
 const steps=Math.max(1,Math.ceil(distance/0.18));
 let x=fromX,z=fromZ;
 const stepX=dx*distance/steps,stepZ=dz*distance/steps;
 for(let i=0;i<steps;i++){
  const nx=Math.max(BOUNDS.minX,Math.min(BOUNDS.maxX,x+stepX));
  if(!blocked(nx,z,blockers))x=nx;
  const nz=Math.max(BOUNDS.minZ,Math.min(BOUNDS.maxZ,z+stepZ));
  if(!blocked(x,nz,blockers))z=nz;
 }
 peer.x=x;peer.z=z;
 return x!==fromX||z!==fromZ;
}
module.exports={TICK_MS,SPEED,INPUT_TTL_MS,SPAWN,BOUNDS,PLAYER_RADIUS,WORLD_BLOCKERS,
 normalizeIntent,validBlocker,blocked,advance};
