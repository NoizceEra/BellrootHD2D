"use strict";
// Opt-in authoritative presence locomotion. Coordinates advance on server time.
// Static box collision is exported from the native Godot scene, identical in full/lite.
// Dynamic campaign gates, non-box shapes and local interiors remain separate.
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
const WORLD_BLOCKERS=Object.freeze(COLLISION.blockers.filter(validBlocker).map(rect=>Object.freeze({...rect})));
if(WORLD_BLOCKERS.length!==COLLISION.blockers.length)throw Error("Invalid Chimecross collider");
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
function blocked(x,z,blockers,radius=PLAYER_RADIUS,trusted=false){
 for(const b of blockers){
  if(!trusted&&!validBlocker(b))continue;
  if(x+radius>b.minX && x-radius<b.maxX &&
     z+radius>b.minZ && z-radius<b.maxZ)return true;
 }
 return false;
}
const CLOUDGROVE=require("./cloudgrove_collision.json");
if(CLOUDGROVE.version!==1||CLOUDGROVE.region!=="cloudgrove"||
   !Array.isArray(CLOUDGROVE.walkable)||CLOUDGROVE.walkable.length!==29)
 throw Error("Missing verified Cloudgrove walkable geometry");
const CLOUDGROVE_WALKABLE=Object.freeze(CLOUDGROVE.walkable.map(rect=>Object.freeze({...rect})));
// Per-map movement rules. Chimecross is open ground with wall blockers inside
// fixed bounds; Cloudgrove is sky islands, so you may only stand on listed ground.
const REEDMARSH=require("./reedmarsh_collision.json");
if(REEDMARSH.version!==1||REEDMARSH.region!=="reedmarsh"||!Array.isArray(REEDMARSH.blockers)||!REEDMARSH.blockers.length||!REEDMARSH.blockers.every(validBlocker))throw Error("Missing valid Reedmarsh collision export");
const SETTLEMENTS=require("./settlement_collision.json");
if(Object.values(SETTLEMENTS).some(rows=>!Array.isArray(rows)||!rows.every(validBlocker)))throw Error("Invalid settlement geometry");
const extras=map=>Object.freeze((SETTLEMENTS[map]||[]).map(r=>Object.freeze({...r})));
const NATIVE=require("./native_static_collision.json");
if(!["chimecross","cloudgrove","reedmarsh"].every(map=>Array.isArray(NATIVE[map])&&NATIVE[map].length>0&&NATIVE[map].every(validBlocker)))throw Error("Invalid native static geometry");
const solids=map=>Object.freeze([...NATIVE[map].map(r=>Object.freeze({...r})),...(map==="reedmarsh"?REEDMARSH.blockers.slice(-4):[]),...extras(map)]);
// Bucket long walls and trees by 4-unit cells once, not every 20Hz tick.
const GRID=4;
function spatial(blockers){
 const cells=new Map();
 for(const b of blockers)for(let x=Math.floor(b.minX/GRID);x<=Math.floor(b.maxX/GRID);x++)for(let z=Math.floor(b.minZ/GRID);z<=Math.floor(b.maxZ/GRID);z++){
  const key=x+","+z;if(!cells.has(key))cells.set(key,[]);cells.get(key).push(b);
 }
 return cells;
}
const FEN=require("./willowmere_collision.json");
if(FEN.version!==1||FEN.region!=="willowmere_fen"||!Array.isArray(FEN.blockers)||!FEN.blockers.length||!FEN.blockers.every(validBlocker))throw Error("Invalid Lilyglass Fen geometry");
const MAPS=Object.freeze({
 willowmere_fen:Object.freeze({spawn:Object.freeze(FEN.spawn),bounds:Object.freeze(FEN.bounds),blockers:Object.freeze(FEN.blockers.map(r=>Object.freeze({...r})))}),
 reedmarsh:Object.freeze({spawn:Object.freeze(REEDMARSH.spawn),bounds:Object.freeze(REEDMARSH.bounds),blockers:solids("reedmarsh")}),
 chimecross:Object.freeze({spawn:SPAWN,bounds:BOUNDS,blockers:solids("chimecross")}),
 cloudgrove:Object.freeze({spawn:Object.freeze({...CLOUDGROVE.spawn}),walkable:CLOUDGROVE_WALKABLE,blockers:solids("cloudgrove")}),
});
// Safe social capital uses its own reviewed layout, not the ecology catalog.
const city=require("./lebellia_collision.json");
if(city.version!==1||city.region!=="lebellia"||!city.blockers.every(validBlocker))throw Error("Invalid Lebellia collision");
const LEBELLIA=Object.freeze({spawn:Object.freeze(city.spawn),bounds:Object.freeze(city.bounds),blockers:Object.freeze(city.blockers.map(r=>Object.freeze({...r})))});
const INDEX=new WeakMap([...Object.values(MAPS),LEBELLIA].map(cfg=>[cfg,spatial(cfg.blockers)]));
function solidAt(cfg,x,z,radius){
 const grid=INDEX.get(cfg);
 if(!grid)return blocked(x,z,cfg.blockers||[],radius);
 for(let i=Math.floor((x-radius)/GRID);i<=Math.floor((x+radius)/GRID);i++)for(let j=Math.floor((z-radius)/GRID);j<=Math.floor((z+radius)/GRID);j++){
  if(blocked(x,z,grid.get(i+","+j)||[],radius,true))return true;
 }
 return false;
}
function covered(x,z,rects){
 for(const b of rects)if(x>=b.minX&&x<=b.maxX&&z>=b.minZ&&z<=b.maxZ)return true;
 return false;
}
// Whole footprint must be on ground: all four corners inside the walkable union.
function standable(cfg,x,z,radius=PLAYER_RADIUS){
 if(!Number.isFinite(x)||!Number.isFinite(z))return false;
 if(cfg.walkable){
  return covered(x-radius,z-radius,cfg.walkable)&&covered(x+radius,z-radius,cfg.walkable)&&
   covered(x-radius,z+radius,cfg.walkable)&&covered(x+radius,z+radius,cfg.walkable)&&!solidAt(cfg,x,z,radius);
 }
 const B=cfg.bounds;
 return x>=B.minX&&x<=B.maxX&&z>=B.minZ&&z<=B.maxZ&&!solidAt(cfg,x,z,radius);
}
if(!standable(MAPS.willowmere_fen,MAPS.willowmere_fen.spawn.x,MAPS.willowmere_fen.spawn.z))throw Error("Invalid Lilyglass Fen spawn");
if(!standable(MAPS.reedmarsh,MAPS.reedmarsh.spawn.x,MAPS.reedmarsh.spawn.z))throw Error("Invalid Reedmarsh spawn");
// Story maps: friends see each other, nothing else is server-run there. Doors,
// lifts and gates move the hero inside them, so the client reports its position
// and only the outer bounds are checked (no walk geometry, no speed limit).
const story=(spawn,minX,maxX,minZ,maxZ)=>Object.freeze({spawn:Object.freeze(spawn),bounds:Object.freeze({minX,maxX,minZ,maxZ}),blockers:Object.freeze([])});
const STORY_MAPS=Object.freeze({
 willowmere:story({x:-100,z:-60},-220,-20,-240,-40),
 underroot:story({x:650,z:300},600,1200,270,430),
 great_plains:story({x:1261,z:400},1200,1550,340,460),
});
function mapConfig(map){return map==="lebellia"?LEBELLIA:Object.hasOwn(STORY_MAPS,map)?STORY_MAPS[map]:Object.hasOwn(MAPS,map)?MAPS[map]:MAPS.chimecross}
function advance(peer,elapsedMs,now,area){
 const cfg=Array.isArray(area)?{bounds:BOUNDS,blockers:area}:area||mapConfig(peer&&peer.map);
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
  const B=cfg.bounds;
  const nx=B?Math.max(B.minX,Math.min(B.maxX,x+stepX)):x+stepX;
  if(standable(cfg,nx,z))x=nx;
  const nz=B?Math.max(B.minZ,Math.min(B.maxZ,z+stepZ)):z+stepZ;
  if(standable(cfg,x,nz))z=nz;
 }
 peer.x=x;peer.z=z;
 return x!==fromX||z!==fromZ;
}
module.exports={TICK_MS,SPEED,INPUT_TTL_MS,SPAWN,BOUNDS,PLAYER_RADIUS,WORLD_BLOCKERS,
 MAPS,STORY_MAPS,mapConfig,standable,normalizeIntent,validBlocker,blocked,advance};
