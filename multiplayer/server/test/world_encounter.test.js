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

test("shared skill slots use server damage, reject forged payloads and enforce cooldown",()=>{
 let now=5000;const messages=[],ws={},peer={id:"skill-frog",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x,z:POSITION.z};
 const encounter=createWorldEncounter({send:(s,m)=>messages.push(m),peers:new Map([[ws,peer]]),clock:()=>now});
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:2,damage:5000});
 assert.equal(encounter.state().hp,MAX_HP);
 assert.equal(messages.at(-1).code,"invalid_encounter_action");
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:2});
 assert.equal(encounter.state().hp,MAX_HP-Math.round(CLASS_DAMAGE.bow*1.4));
 const hit=messages.find(m=>m.type==="encounter_hit");
 assert.equal(hit.action,"skill");assert.equal(hit.slot,2);
 assert.equal(hit.ability_name,"Piercing Gale");
 assert.equal(hit.source_calling,"bow");
 now+=1300;
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:2});
 assert.equal(messages.at(-1).code,"encounter_cooldown","slot 2 must respect its own slower cooldown");
 now+=4900;
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:2});
 assert.equal(encounter.state().hp,MAX_HP-2*Math.round(CLASS_DAMAGE.bow*1.4));
 assert.equal(encounter.state().phase,"steady");
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:7});
 assert.equal(messages.at(-1).code,"invalid_encounter_action");
 encounter.handle(ws,peer,{type:"encounter_skill",target_id:"grove_sentinel",slot:3});
 assert.equal(messages.at(-1).code,"invalid_encounter_action","mobility/heal/shield slot cannot mint shared damage");
});

test("encounter cannot use an unselected account or a detached socket to damage the Sentinel",()=>{
 let now=3000;
 const ws={},peer={id:"account",joined:true,mode:"input_v1",classId:"hammer",
  accountId:"verified",characterId:null,x:POSITION.x,z:POSITION.z};
 const messages=[],peers=new Map([[ws,peer]]);
 const encounter=createWorldEncounter({send:(to,msg)=>messages.push({to,msg}),peers,clock:()=>now});
 encounter.handle(ws,peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,MAX_HP);
 assert.equal(messages.at(-1).msg.code,"encounter_requires_server_movement");
 peer.characterId="owned";
 encounter.handle({},peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,MAX_HP,"detached or forged socket cannot hit");
 encounter.handle(ws,peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().hp,MAX_HP-CLASS_DAMAGE.hammer);
});

test("shared Sentinel contributor count follows active participants and character switches",()=>{
 let now=8000;const messages=[],a={},b={};
 const p1={id:"a",name:"Moss",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x,z:POSITION.z};
 const p2={id:"b",name:"Fern",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const encounter=createWorldEncounter({send:(ws,msg)=>messages.push({ws,msg}),peers:new Map([[a,p1],[b,p2]]),clock:()=>now});
 assert.equal(encounter.state().contributor_count,0);
 encounter.handle(a,p1,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().contributor_count,1);
 encounter.handle(b,p2,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(encounter.state().contributor_count,2);
 encounter.onCharacterSwitch(p1);
 assert.equal(encounter.state().contributor_count,1);
 encounter.onDisconnect(p2);
 assert.equal(encounter.state().contributor_count,0);
 assert(messages.some(x=>x.msg.type==="encounter_state"&&x.msg.contributor_count===2));
});
