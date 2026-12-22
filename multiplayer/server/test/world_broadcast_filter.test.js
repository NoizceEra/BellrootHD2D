"use strict";
// Bell + encounter name broadcasts honour recipient mute/block (and, for
// the stored bell participant record, hidden presence), mirroring chat.
// Nameless state still syncs; self/same-account always named.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldInteractables,BELL}=require("../world_interactables");
const {createWorldEncounter,POSITION}=require("../world_encounter");

function bellFixture(){
 const out=[],socks={};
 const make=(id,name,extra={})=>({id,name,joined:true,mode:"input_v1",
  x:BELL.x,z:BELL.z,accountId:null,characterId:null,...extra});
 const peers=new Map();
 const add=(key,peer)=>{socks[key]={};peers.set(socks[key],peer);return peer};
 const world=createWorldInteractables({peers,send:(ws,msg)=>out.push({ws,msg}),clock:()=>10000});
 const ring=(key,peer)=>world.handle(socks[key],peer,{type:"world_interact",target_id:BELL.id});
 const to=(key,type)=>out.filter(e=>e.ws===socks[key]&&e.msg.type===type).map(e=>e.msg);
 return {out,socks,peers,add,world,ring,to,make};
}

test("bell participants redact muted/blocked/hidden contributors per viewer, count stays true",()=>{
 const f=bellFixture();
 const moss=f.add("moss",f.make("one","Moss",{accountId:"acct-moss",characterId:"c1"}));
 const fern=f.add("fern",f.make("two","Fern",{mutedAccounts:new Set(["acct-moss"])}));
 const ash=f.add("ash",f.make("three","Ash",{blockedIds:new Set(["one"])}));
 const wren=f.add("wren",f.make("four","Wren"));
 f.ring("moss",moss);
 // Muter/blocker see phase + true count, not the name; others and self do.
 for(const key of ["fern","ash"]){
  const state=f.to(key,"world_interactable_state").at(-1);
  assert.equal(state.phase,"gathering");assert.deepEqual(state.participants,[]);
  assert.equal(state.participant_count,1);
 }
 assert.deepEqual(f.to("wren","world_interactable_state").at(-1).participants,["Moss"]);
 assert.deepEqual(f.to("moss","world_interactable_state").at(-1).participants,["Moss"]);
 // Reverse direction unaffected: Moss still sees Fern ring/complete.
 f.ring("fern",fern);
 const harmony=f.to("ash","world_interaction_event").find(m=>m.event==="harmony_activated");
 assert.deepEqual(harmony.participants,["Fern"]);assert.equal(harmony.participant_count,2);
 assert.deepEqual(f.to("moss","world_interaction_event")
  .find(m=>m.event==="harmony_activated").participants,["Moss","Fern"]);
});

test("hidden bell contributor is named only to self, incl. join snapshot and after toggling",()=>{
 const f=bellFixture();
 const moss=f.add("moss",f.make("one","Moss",{showPresence:false}));
 const fern=f.add("fern",f.make("two","Fern"));
 f.ring("moss",moss);
 assert.deepEqual(f.to("fern","world_interactable_state").at(-1).participants,[]);
 assert.equal(f.to("fern","world_interactable_state").at(-1).participant_count,1);
 assert.deepEqual(f.to("moss","world_interactable_state").at(-1).participants,["Moss"]);
 // A later joiner in range gets the redacted snapshot too.
 const ash=f.add("ash",f.make("three","Ash"));
 f.world.onJoin(f.socks.ash);
 assert.deepEqual(f.to("ash","world_interactable_state").at(-1).participants,[]);
 // Toggling visible after ringing names them on the next broadcast;
 // toggling back hides again (live lookup wins over ring-time record).
 moss.showPresence=true;f.ring("fern",fern);
 assert.deepEqual(f.to("ash","world_interaction_event")
  .find(m=>m.event==="harmony_activated").participants,["Moss","Fern"]);
});

test("bell state/event are AOI-gated 28/34 with entry resync; home phase excluded",()=>{
 const f=bellFixture();
 const moss=f.add("moss",f.make("one","Moss"));
 const far=f.add("far",f.make("two","Far",{x:BELL.x+40}));
 const home=f.add("home",f.make("three","Home",{homePhase:"inside"}));
 f.world.onJoin(f.socks.far);
 assert.equal(f.to("far","world_interactable_state").length,0);
 f.ring("moss",moss);
 assert.equal(f.to("far","world_interactable_state").length,0);
 assert.equal(f.to("home","world_interactable_state").length,0);
 // 30u is inside exit but outside enter: no entry. 28u enters + resync.
 far.x=BELL.x+30;f.world.update();
 assert.equal(f.to("far","world_interactable_state").length,0);
 far.x=BELL.x+28;f.world.update();
 assert.deepEqual(f.to("far","world_interactable_state").at(-1).participants,["Moss"]);
 // Seen peer held to 34u, dropped beyond.
 far.x=BELL.x+34;f.world.update();
 const fern=f.add("fern",f.make("four","Fern"));
 f.ring("fern",fern);
 assert(f.to("far","world_interaction_event").some(m=>m.event==="harmony_activated"));
 far.x=BELL.x+35;f.world.update();
 assert.equal(f.to("far","world_interactable_state").at(-1).phase,"resting");
});

function encounterFixture(){
 let now=10000;const out=[],socks={};
 const make=(id,name,extra={})=>({id,name,joined:true,mode:"input_v1",
  classId:"hammer",x:POSITION.x,z:POSITION.z,...extra});
 const peers=new Map();
 const add=(key,peer)=>{socks[key]={};peers.set(socks[key],peer);return peer};
 const enc=createWorldEncounter({send:(ws,msg)=>out.push({ws,msg}),peers,clock:()=>now});
 const to=(key,type)=>out.filter(e=>e.ws===socks[key]&&e.msg.type===type).map(e=>e.msg);
 return {out,socks,add,enc,to,make,tick:ms=>{now+=ms}};
}

test("encounter hit drops for recipient who muted/blocked the striker; state still syncs",()=>{
 const f=encounterFixture();
 const moss=f.add("moss",f.make("one","Moss",{accountId:"acct-moss",characterId:"c1"}));
 f.add("fern",f.make("two","Fern",{muted:new Set(["one"])}));
 f.add("ash",f.make("three","Ash",{blockedAccounts:new Set(["acct-moss"])}));
 f.add("wren",f.make("four","Wren"));
 f.enc.handle(f.socks.moss,moss,{type:"encounter_strike",target_id:"grove_sentinel"});
 for(const key of ["fern","ash"]){
  assert.equal(f.to(key,"encounter_hit").length,0,key);
  assert(f.to(key,"encounter_state").length>0,key+" state syncs");
 }
 assert.equal(f.to("wren","encounter_hit").at(-1).source_name,"Moss");
 assert.equal(f.to("moss","encounter_hit").at(-1).source_name,"Moss");
});

test("hidden encounter actor still named to AOI viewers (nameplate parity)",()=>{
 const f=encounterFixture();
 const moss=f.add("moss",f.make("one","Moss",{showPresence:false}));
 f.add("fern",f.make("two","Fern"));
 f.enc.handle(f.socks.moss,moss,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(f.to("fern","encounter_hit").at(-1).source_name,"Moss");
});

test("encounter support event drops when recipient filtered source or target only",()=>{
 const f=encounterFixture();
 // Fern (sage mend) heals Moss after Moss takes pulse damage is complex;
 // use guard (bellstaff) on a shieldless contributor instead: Moss strikes
 // (contributor, shield 0), Wren guards the lowest-shield candidate.
 const moss=f.add("moss",f.make("one","Moss"));
 const wren=f.add("wren",f.make("two","Wren",{classId:"hammer"}));
 f.add("ash",f.make("three","Ash",{muted:new Set(["one"])})); // muted target
 f.add("birch",f.make("four","Birch",{muted:new Set(["two"])})); // muted source
 f.add("cedar",f.make("five","Cedar"));
 f.enc.handle(f.socks.moss,moss,{type:"encounter_strike",target_id:"grove_sentinel"});
 f.tick(2000);
 f.enc.handle(f.socks.wren,wren,{type:"encounter_support",action:"guard"});
 const ev=f.to("cedar","encounter_support_event").at(-1);
 assert(ev,"unfiltered viewer gets support event");
 assert.equal(ev.source_name,"Wren");
 assert.equal(f.to("ash","encounter_support_event").length,0);
 assert.equal(f.to("birch","encounter_support_event").length,0);
 assert(f.to("wren","encounter_support_event").length>0,"source self-echo");
});
