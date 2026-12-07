"use strict";
// Authoritative single-zone locomotion for the experimental shared overworld.
// Clients submit direction only. Time and coordinates come from the server.
const TICK_MS = 50;
const SPEED = 4.0;
const INPUT_TTL_MS = 300;
const SPAWN = Object.freeze({x:0.6,z:1.8});
const BOUNDS = Object.freeze({minX:-34,maxX:34,minZ:-34,maxZ:34});
function normalizeIntent(msg){
 if(!msg || !Number.isSafeInteger(msg.seq) || msg.seq < 0 || msg.seq > 2147483647) return null;
 if(typeof msg.dx !== "number" || typeof msg.dz !== "number" ||
    !Number.isFinite(msg.dx) || !Number.isFinite(msg.dz) ||
    Math.abs(msg.dx)>1 || Math.abs(msg.dz)>1) return null;
 const length=Math.hypot(msg.dx,msg.dz);
 if(length>1.01) return null;
 return {seq:msg.seq,dx:msg.dx,dz:msg.dz};
}
function advance(peer,elapsedMs,now){
 if(!peer || peer.mode!=="input_v1" || !peer.joined) return false;
 const delta=Math.min(Math.max(elapsedMs,0),200)/1000;
 if(delta===0)return false;
 const fresh=peer.lastIntentAt>0 && now-peer.lastIntentAt<=INPUT_TTL_MS;
 const dx=fresh?peer.dx:0, dz=fresh?peer.dz:0;
 if(!dx && !dz)return false;
 const beforeX=peer.x,beforeZ=peer.z;
 peer.x=Math.max(BOUNDS.minX,Math.min(BOUNDS.maxX,peer.x+dx*SPEED*delta));
 peer.z=Math.max(BOUNDS.minZ,Math.min(BOUNDS.maxZ,peer.z+dz*SPEED*delta));
 return peer.x!==beforeX || peer.z!==beforeZ;
}
module.exports={TICK_MS,SPEED,INPUT_TTL_MS,SPAWN,BOUNDS,normalizeIntent,advance};
