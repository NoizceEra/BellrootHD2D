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

test("Sentinel prunes out-of-leash contributors and resets when abandoned",()=>{
 let now=100000;const messages=[],a={},b={};
 const p1={id:"a",name:"Moss",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const p2={id:"b",name:"Fern",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x,z:POSITION.z};
 const encounter=createWorldEncounter({send:(ws,msg)=>messages.push({ws,msg}),peers:new Map([[a,p1],[b,p2]]),clock:()=>now});
 encounter.handle(a,p1,{type:"encounter_strike",target_id:"grove_sentinel"});
 encounter.handle(b,p2,{type:"encounter_strike",target_id:"grove_sentinel"});
 const damaged=encounter.state().hp;
 assert(damaged<MAX_HP);assert.equal(encounter.state().contributor_count,2);
 // Inside the 5.5 leash but outside strike/pulse range: retained.
 p1.x=POSITION.x+5;now+=200;encounter.update();
 assert.equal(encounter.state().contributor_count,2);
 assert.equal(encounter.state().hp,damaged);
 // One contributor leaves the leash: pruned, no reset while one remains.
 p1.x=POSITION.x+100;now+=200;encounter.update();
 assert.equal(encounter.state().contributor_count,1);
 assert.equal(encounter.state().hp,damaged,"no reset while a contributor remains");
 // Last contributor leaves: full abandon resets HP and clears pulse.
 p2.x=POSITION.x+100;now+=200;encounter.update();
 assert.equal(encounter.state().contributor_count,0);
 assert.equal(encounter.state().hp,MAX_HP,"abandoned Sentinel resets");
 assert.equal(encounter.state().pulse,null);
 // Disconnect abandonment resets too (no prune needed that tick).
 p1.x=POSITION.x;now+=2000;
 encounter.handle(a,p1,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert(encounter.state().hp<MAX_HP);
 encounter.onDisconnect(p1);now+=200;encounter.update();
 assert.equal(encounter.state().hp,MAX_HP,"disconnect abandonment resets");
 assert.equal(encounter.state().contributor_count,0);
});

test("encounter broadcasts are AOI-gated with 28/34 hysteresis and entry resync",()=>{
 let now=100000;const events=[];const wsA={},wsB={};
 const a={id:"a",name:"Moss",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const b={id:"b",name:"Fern",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x+100,z:POSITION.z};
 const peers=new Map([[wsA,a],[wsB,b]]);
 const encounter=createWorldEncounter({send:(ws,msg)=>events.push({ws,msg}),peers,clock:()=>now});
 const forB=type=>events.filter(e=>e.ws===wsB&&e.msg.type===type).length;
 encounter.onJoin(wsA);encounter.onJoin(wsB);
 assert.equal(forB("encounter_state"),1,"far peer still gets the one join snapshot");
 encounter.handle(wsA,a,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert(events.some(e=>e.ws===wsA&&e.msg.type==="encounter_hit"));
 assert.equal(forB("encounter_state"),1,"far peer gets no fight state");
 assert.equal(forB("encounter_hit"),0,"far peer gets no hit events");
 // Hysteresis: 30u does not enter, 28u enters with a resync state.
 b.x=POSITION.x+30;now+=1000;encounter.update();
 assert.equal(forB("encounter_state"),1,"30u is outside the enter radius");
 b.x=POSITION.x+28;now+=1000;encounter.update();
 assert.equal(forB("encounter_state"),2,"walking into 28u resyncs fresh state");
 // Seen peer keeps receiving out to 34u, stops beyond, 30u does not re-enter.
 b.x=POSITION.x+34;now+=1200;
 encounter.handle(wsA,a,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(forB("encounter_hit"),1,"seen peer at 34u still receives");
 b.x=POSITION.x+35;now+=1200;
 encounter.handle(wsA,a,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(forB("encounter_hit"),1,"beyond 34u the audience drops");
 b.x=POSITION.x+30;now+=1200;
 encounter.handle(wsA,a,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(forB("encounter_hit"),1,"30u does not re-enter after exit");
 // A contributor who walks away stops receiving too.
 a.x=POSITION.x+100;b.x=POSITION.x;now+=1000;encounter.update();
 const hitsForA=events.filter(e=>e.ws===wsA&&e.msg.type==="encounter_hit").length;
 now+=1200;encounter.handle(wsB,b,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(events.filter(e=>e.ws===wsA&&e.msg.type==="encounter_hit").length,hitsForA,
  "far ex-contributor receives nothing");
 // Disconnect prunes the seen entry: same socket back at 30u is not seen.
 const statesBefore=forB("encounter_state");
 peers.delete(wsB);encounter.onDisconnect(b);
 b.x=POSITION.x+30;peers.set(wsB,b);now+=1000;encounter.update();
 assert.equal(forB("encounter_state"),statesBefore,"pruned socket at 30u gets no resync");
});
