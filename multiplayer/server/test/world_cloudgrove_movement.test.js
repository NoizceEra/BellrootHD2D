"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const m=require("../world_movement");
const cfg=m.mapConfig("cloudgrove");
function peer(x,z,dx,dz){return {mode:"input_v1",joined:true,x,z,dx,dz,lastIntentAt:1000}}
function run(p,ticks){for(let i=0;i<ticks;i++)m.advance(p,50,1000,cfg)}
test("Cloudgrove walkable set is exported from the Godot source and reproducible",()=>{
 const {spawnSync}=require("node:child_process");
 const path=require("node:path");
 const program=path.resolve(__dirname,"../../../tools/export_cloudgrove_collision.js");
 const result=spawnSync(process.execPath,[program,"--check"],{encoding:"utf8",timeout:3500});
 assert.equal(result.status,0,result.stderr);
 assert.match(result.stdout,/CLOUDGROVE_COLLISION_SYNC_OK/);
 assert.equal(cfg.walkable.length,29);
 for(const [x,z] of [[150,-173],[155,-205],[180,-207],[190,-177]])assert(!m.standable(cfg,x,z),"local expansion is not shared");
 assert(m.standable(cfg,cfg.spawn.x,cfg.spawn.z),"landing must be standable");
 // The sanctuary and its bridge are native-only until a coordinated server release.
 assert(!m.standable(cfg,30,-238),"Crown Grove is not shared");
 assert(!m.standable(cfg,30,-228),"Crown Grove bridge is not shared");
});
test("unknown maps fall back to Chimecross rules",()=>{
 assert.equal(m.mapConfig("nowhere"),m.MAPS.chimecross);
 assert(m.standable(m.MAPS.chimecross,m.SPAWN.x,m.SPAWN.z));
 assert(!m.standable(m.MAPS.chimecross,200,0));
});
test("a Cloudgrove player cannot walk off the landing island into the sky",()=>{
 // Landing south edge is z=-150 (x 24..36); beyond it nothing but sky except bridges.
 const p=peer(33,-151,0,1);
 run(p,80);
 assert(p.z<=-150-m.PLAYER_RADIUS+1e-9,"stopped at the island edge, z="+p.z);
 assert(m.standable(cfg,p.x,p.z));
});
test("bridges connect islands: landing to market on foot",()=>{
 const p=peer(30,-155,0,-1);
 run(p,200);
 assert(p.z<-165,"crossed the north bridge, z="+p.z);
 assert(m.standable(cfg,p.x,p.z));
});
test("Chimecross coordinates are sky in Cloudgrove and vice versa",()=>{
 assert(!m.standable(cfg,0.6,1.8));
 assert(!m.standable(m.MAPS.chimecross,cfg.spawn.x,cfg.spawn.z));
});

test("Silverwind Gardens bridge joins Driftglass Quay; new house and sky edge block",()=>{
 const p=peer(108,-174,1,0);run(p,100);
 assert(p.x>124&&p.x<140,m.standable(cfg,p.x,p.z));
 assert(m.standable(cfg,124,-177));
 assert(!m.standable(cfg,124,-178.9));
 assert(!m.standable(cfg,141,-174));
});


test("Cloudgrove exporter refuses unreviewed geometry changes",()=>{
 const fs=require("node:fs"),path=require("node:path");
 const {generate}=require("../../../tools/export_cloudgrove_collision");
 const source=fs.readFileSync(path.resolve(__dirname,"../../../scripts/cloudgrove.gd"),"utf8").replace(/\r\n/g,"\n");
 assert.equal(JSON.parse(generate(source)).walkable.length,29);
 const shifted=source.replace("Rect2(-12,-76,24,16)","Rect2(-12,-77,24,16)");
 assert.notEqual(shifted,source);
 assert.throws(()=>generate(shifted),/Unreviewed Cloudgrove geometry/);
 const movedShared=source.replace("Rect2(-6, 10, 12, 10)","Rect2(-6, 9, 12, 10)");
 assert.notEqual(movedShared,source);
 assert.throws(()=>generate(movedShared),/Unreviewed Cloudgrove geometry/);
});
