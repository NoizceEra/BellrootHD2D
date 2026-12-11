"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {createLivingWorld}=require("../world_living");
test("LB10 live living-world route checks verified festival actions and only sends private stage to owner",async()=>{
 let now=Date.UTC(2026,11,7),output=[];
 const id=randomUUID(),p={id:"test",joined:true,livingWorld:true,regionalCombat:true,mode:"input_v1",classId:"hammer",
  x:.6,z:1.8,fieldGuideEnabled:true,accountId:randomUUID(),characterId:id,progressionCharacterId:id,progressionEpoch:0,selectionEpoch:0};
 const peers=new Map([[1,p]]),world=createLivingWorld({map:"chimecross",peers,clock:()=>now,send:(ws,m)=>output.push({ws,m}),festivalEnabled:true});
 world.onJoin(1,p);
 let state=output.find(v=>v.m.type==="living_state")?.m;
 assert.equal(state.field_guide.calendar.activity.stage,0);
 const fest=state.field_guide.calendar.activity.festival_id;
 assert.equal(await world.handle(1,p,{type:"living_festival",festival_id:fest,step:0}),true);
 assert(output.some(v=>v.m.type==="living_festival_result"&&v.m.stage===1));
 now+=1000;p.x=100;
 await world.handle(1,p,{type:"living_festival",festival_id:fest,step:1});
 assert.equal(output.at(-1).m.code,"festival_out_of_range");
 const site=world.sites[0];p.x=site.x;p.z=site.z;now+=1000;
 await world.handle(1,p,{type:"living_festival",festival_id:fest,step:1});
 assert(output.some(v=>v.m.type==="living_festival_result"&&v.m.stage===2));
 now+=1000;
 await world.handle(1,p,{type:"living_festival",festival_id:fest,step:1});
 assert.equal(output.at(-1).m.code,"festival_order");
 const off=createLivingWorld({map:"chimecross",peers,clock:()=>now,send:(ws,m)=>output.push({ws,m})});
 off.onJoin(1,p);
 assert.equal(output.filter(v=>v.m.type==="living_state").at(-1).m.field_guide.calendar.activity,undefined);
 await off.handle(1,p,{type:"living_festival",festival_id:fest,step:0});
 assert.equal(output.at(-1).m.code,"festival_unavailable");
});
