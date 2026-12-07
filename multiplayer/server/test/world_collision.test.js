"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const m=require("../world_movement");
function peer(x,z,dx,dz){return {mode:"input_v1",joined:true,x,z,dx,dz,lastIntentAt:1000}}
test("collision model defaults to empty until Godot obstacle geometry is mapped",()=>{
 assert.deepEqual(m.WORLD_BLOCKERS,[]);
 assert(m.validBlocker({minX:1,maxX:2,minZ:1,maxZ:3}));
 assert(!m.validBlocker({minX:3,maxX:2,minZ:1,maxZ:3}));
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
