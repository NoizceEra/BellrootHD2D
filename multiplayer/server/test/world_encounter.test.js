"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldEncounter,MAX_HP,POSITION,CLASS_DAMAGE}=require("../world_encounter");
test("shared encounter damage is server-derived, range gated, and has no reward packets",()=>{
 let now=10000;const events=[];const ws1={},ws2={};
 const a={id:"a",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const b={id:"b",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x,z:POSITION.z};
 const peers=new Map([[ws1,a],[ws2,b]]);
 const encounter=createWorldEncounter({send:(ws,msg)=>events.push({ws,msg}),peers,clock:()=>now});
 encounter.onJoin(ws1);assert.equal(events[0].msg.hp,MAX_HP);
 assert.equal(encounter.handle(ws1,a,{type:"encounter_strike",target_id:"grove_sentinel",damage:9999}),true);
 assert.equal(encounter.state().hp,MAX_HP);
 assert.equal(encounter.handle(ws1,a,{type:"encounter_strike",target_id:"grove_sentinel"}),true);
 assert.equal(encounter.state().hp,MAX_HP-CLASS_DAMAGE.hammer);
 assert(events.some(e=>e.ws===ws2&&e.msg.type==="encounter_state"));
 const hit=events.find(e=>e.ws===ws2&&e.msg.type==="encounter_hit");
 assert.equal(hit.msg.source_id,"a");assert.equal(hit.msg.damage,CLASS_DAMAGE.hammer);
 assert.equal(hit.msg.remaining_hp,MAX_HP-CLASS_DAMAGE.hammer);
 assert.equal(hit.msg.defeated,false);
 const before=encounter.state().hp;
 encounter.handle(ws1,a,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,before);
 b.x=100;
 encounter.handle(ws2,b,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,before);
 assert(!events.some(e=>e.msg.type==="reward"||e.msg.type==="inventory"));
});
test("legacy position-spoof clients cannot strike and defeated encounter respawns",()=>{
 let now=2000;const socket={},peer={id:"a",joined:true,mode:"legacy",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const events=[],encounter=createWorldEncounter({send:(ws,msg)=>events.push(msg),peers:new Map([[socket,peer]]),clock:()=>now});
 encounter.handle(socket,peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,MAX_HP);
 assert.equal(events.at(-1).code,"encounter_requires_server_movement");
 peer.mode="input_v1";
 for(let i=0;i<20;i++){now+=1200;encounter.handle(socket,peer,{type:"encounter_strike",target_id:"grove_sentinel"});}
 assert.equal(encounter.state().hp,0);
 const rev=encounter.state().revision;now+=26000;encounter.update();
 assert.equal(encounter.state().hp,MAX_HP);assert(encounter.state().revision>rev);
});
