"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const C=require("../world_lw_caravan"),{mapConfig,standable}=require("../world_movement");
test("LB11 route models are collision-checked, deterministic, and have no boarding authority",()=>{
 for(const map of C.STOPS){
  const track=C.TRACKS[map],cfg=mapConfig(map);
  assert(track.distance>=0&&track.distance<=6);
  for(let i=0;i<=20;i++){
   const t=i/20,x=track.start.x+(track.end.x-track.start.x)*t,z=track.start.z+(track.end.z-track.start.z)*t;
   assert(standable(cfg,x,z,.5),map+" "+i);
  }
 }
 assert.equal(C.visualAt("cloudgrove",0),null);
});
test("LB11 scenery stays on departure map, advances monotonically and never teleports",()=>{
 const half=C.PERIOD/2,travel=C.DWELL;
 let before=C.visualAt("chimecross",travel-1),start=C.visualAt("chimecross",travel),mid=C.visualAt("chimecross",travel+(half-travel)/2),last=C.visualAt("chimecross",half-1);
 assert.equal(before.progress,0);assert.equal(start.progress,0);assert.equal(mid.progress,.5);assert(last.progress<1);
 assert.equal(C.visualAt("chimecross",half),null);
 const reed=C.visualAt("reedmarsh",half),reedEnd=C.visualAt("reedmarsh",half+C.DWELL+123);
 assert.equal(reed.phase,"boarding");assert(reedEnd.progress>0);
 for(const a of [start,mid,reed,reedEnd]){assert.equal(a.boardable,false);assert.equal(a.scenic_only,true)}
 const view=C.board("chimecross",travel);
 assert.equal(view.reward_available,false);assert.equal(view.visual.boardable,false);
 assert.equal(C.board("cloudgrove",travel),null);
});

test("LB11 optional server-authoritative boarding reuses existing reciprocal route without rewards or client coordinates",async()=>{
 const {createLivingWorld}=require("../world_living");
 const guest={id:"caravan_guest",joined:true,livingWorld:true,regionalCombat:true,mode:"input_v1",
 classId:"hammer",fieldGuideEnabled:true,x:mapConfig("chimecross").spawn.x,z:mapConfig("chimecross").spawn.z};
 let now=4000,packets=[],peers=new Map([[1,guest]]);
 const world=createLivingWorld({map:"chimecross",peers,clock:()=>now,caravanBoardingEnabled:true,send:(ws,m)=>packets.push(m)});
 world.onJoin(1,guest);
 assert.equal(packets.find(x=>x.type==="living_state").field_guide.calendar.caravan.boarding_enabled,true);
 await world.handle(1,guest,{type:"living_caravan_board",x:999});
 assert.equal(packets.at(-1).code,"caravan_unavailable");
 guest.x=100;
 await world.handle(1,guest,{type:"living_caravan_board"});
 assert.equal(packets.at(-1).code,"caravan_not_boarding");
 guest.x=mapConfig("chimecross").spawn.x;
 await world.handle(1,guest,{type:"living_caravan_board"});
 assert.equal(packets.at(-1).type,"living_travel");
 assert.equal(packets.at(-1).region,"reedmarsh");
 assert.deepEqual(packets.at(-1).spawn,mapConfig("reedmarsh").spawn);
 assert.equal(Object.hasOwn(packets.at(-1),"reward"),false);
 now=C.DWELL+2000;
 await world.handle(1,guest,{type:"living_caravan_board"});
 assert.equal(packets.at(-1).code,"caravan_not_boarding");
 const off=createLivingWorld({map:"chimecross",peers,clock:()=>now,send:(ws,m)=>packets.push(m)});
 await off.handle(1,guest,{type:"living_caravan_board"});
 assert.equal(packets.at(-1).code,"caravan_unavailable");
});
