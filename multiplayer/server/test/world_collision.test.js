"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const m=require("../world_movement");
function peer(x,z,dx,dz){return {mode:"input_v1",joined:true,x,z,dx,dz,lastIntentAt:1000}}
test("Chimecross collision set is generated from the actual Godot wall layout",()=>{
 assert.equal(m.WORLD_BLOCKERS.length,16);
 assert(m.WORLD_BLOCKERS.every(m.validBlocker));
 assert(!m.blocked(m.SPAWN.x,m.SPAWN.z,m.WORLD_BLOCKERS));
 assert(m.validBlocker({minX:1,maxX:2,minZ:1,maxZ:3}));
 assert(!m.validBlocker({minX:3,maxX:2,minZ:1,maxZ:3}));
});
test("collision export is reproducible and rejects stale authored wall geometry",()=>{
 const {spawnSync}=require("node:child_process");
 const path=require("node:path");
 const program=path.resolve(__dirname,"../../../tools/export_chimecross_collision.js");
 const result=spawnSync(process.execPath,[program,"--check"],{encoding:"utf8",timeout:3500});
 assert.equal(result.status,0,result.stderr);
 assert.match(result.stdout,/CHIMECROSS_COLLISION_SYNC_OK/);
});
test("four authored Chimecross gates are open; adjacent stone wall sections block",()=>{
 const wall=m.WORLD_BLOCKERS;
 for(const [x,z] of [[-8.1,-16.4],[-8.1,14],[-20.7,1.2],[4.1,.75]])
  assert(!m.blocked(x,z,wall),`gate sealed at ${x},${z}`);
 for(const [x,z] of [[-15,-16.4],[-15,14],[-20.7,7],[4.1,7]])
  assert(m.blocked(x,z,wall),`stone wall missing at ${x},${z}`);
});
test("server-owned input traverses orchard gate but not adjacent stone",()=>{
 const open=peer(3,0.75,1,0),solid=peer(3,7,1,0);
 for(let step=0;step<7;step++){
  open.lastIntentAt=1000+step*50;solid.lastIntentAt=1000+step*50;
  m.advance(open,50,1000+step*50);
  m.advance(solid,50,1000+step*50);
 }
 assert(open.x>4.25,`orchard gate unexpectedly blocked at ${open.x}`);
 assert(solid.x<4.1-m.PLAYER_RADIUS+.02,`walked through solid wall at ${solid.x}`);
});
test("server refuses tunneling through narrow collision in a long tick",()=>{
 const wall=[{minX:1.1,maxX:1.19,minZ:-1,maxZ:1}];
 const p=peer(0,0,1,0);
 m.advance(p,200,1100,wall);
 assert(p.x<1.1-m.PLAYER_RADIUS+0.001);
 assert(p.x>0);
});
test("collision slides along obstacles without moving through them",()=>{
 const wall=[{minX:0.9,maxX:1.4,minZ:-1,maxZ:1}];
 const p=peer(0.6,0,Math.SQRT1_2,Math.SQRT1_2);
 const moved=m.advance(p,200,1100,wall);
 assert(moved);
 assert(p.x<=0.9-m.PLAYER_RADIUS);
 assert(p.z>0);
});
test("diagonal input speed is normalized and world bounds are retained",()=>{
 const p=peer(0,0,1,1);
 m.advance(p,200,1100,[]);
 assert(Math.hypot(p.x,p.z)<=m.SPEED*.2+0.000001);
 p.x=33.95;p.z=33.95;
 m.advance(p,200,1100,[]);
 assert(p.x<=m.BOUNDS.maxX&&p.z<=m.BOUNDS.maxZ);
});
test("stale input and malformed or backward clock refuse movement",()=>{
 const p=peer(0,0,1,0);
 assert.equal(m.advance(p,100,1401,[]),false);
 assert.equal(m.advance(p,-100,1050,[]),false);
 assert.equal(m.advance(p,Infinity,1050,[]),false);
 assert.equal(m.advance(p,100,900,[]),false);
 assert.deepEqual([p.x,p.z],[0,0]);
});
