"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createCombatResources}=require("../world_combat_resources");
const {createWorldEncounter,POSITION}=require("../world_encounter");
const {createWorldProgression}=require("../world_progression");
const {startWorldPresence}=require("../world_presence");
const http=require("node:http"),{WebSocket}=require("ws");

test("shared energy, global cooldown and slot cooldown are enforced across identity reconnect",()=>{
 let now=10000;const r=createCombatResources(()=>now),a={id:"same"};
 assert.equal(r.consume(a,2,6000),null);
 assert.equal(r.snapshot(a).energy,68);
 assert.equal(r.consume({id:"same"},0,1100),"encounter_cooldown");
 now+=1100;assert.equal(r.consume(a,1,9000),null);
 now+=4900;assert.equal(r.consume(a,2,6000),null);
 assert.equal(r.snapshot(a).energy,40);
 now+=1100;assert.equal(r.consume(a,0,1100),null);
 // Simulate repeated expensive distinct skill requests without regeneration.
 const b={id:"other"};assert.equal(r.consume(b,2,0),null);
 now+=1100;assert.equal(r.consume(b,2,0),null);
 now+=1100;assert.equal(r.consume(b,2,0),null);
 now+=1100;assert.equal(r.consume(b,2,0),"encounter_energy");
 now+=10000;assert.equal(r.consume(b,2,0),null);
});
test("encounter rejects nonfinite positions and never sends private resources or hit state to unselected account",()=>{
 const a={},b={},p={id:"a",joined:true,mode:"input_v1",classId:"hammer",x:NaN,z:POSITION.z},
 q={id:"b",joined:true,mode:"input_v1",accountId:"b",characterId:null};
 const out=[],enc=createWorldEncounter({peers:new Map([[a,p],[b,q]]),send:(ws,msg)=>out.push({ws,msg}),clock:()=>10000});
 enc.handle(a,p,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert.equal(out.at(-1).msg.code,"encounter_out_of_range");
 p.x=POSITION.x;enc.handle(a,p,{type:"encounter_strike",target_id:"grove_sentinel"});
 assert(out.some(x=>x.ws===a&&x.msg.type==="encounter_resources"));
 assert(!out.some(x=>x.ws===b));
});
test("guest reward callback replay is rejected per source",async()=>{
 const a={},p={id:"a",joined:true,mode:"input_v1",x:5,z:4},out=[];
 const progression=createWorldProgression({peers:new Map([[a,p]]),send:(_,msg)=>out.push(msg)});
 const c=new Map([["a",{damage:1,lastHit:10000}]]);
 await progression.awardDefeat(c,4,"grove_sentinel",{x:5,z:4,at:10000});await progression.awardDefeat(c,4,"grove_sentinel",{x:5,z:4,at:10000});
 await progression.awardBellActivation(c,4,{x:5,z:4,at:10000});await progression.awardBellActivation(c,4,{x:5,z:4,at:10000});
 assert.equal(p.trialProgress.xp,42);assert.equal(p.trialProgress.coins,9);
 assert.equal(out.filter(m=>m.type==="progression_reward").length,2);
});
test("late database reward cannot update new character selection epoch",async()=>{
 const a={},p={id:"a",joined:true,mode:"input_v1",accountId:"owner",characterId:"char",selectionEpoch:1,x:5,z:4},out=[];
 let finish,started;const begun=new Promise(r=>started=r);
 const repository={applyEarnedReward:async()=>({duplicate:false}),progressionForAccount:()=>{started();return new Promise(r=>finish=r)}};
 const progression=createWorldProgression({peers:new Map([[a,p]]),send:(_,m)=>out.push(m),repository});
 const pending=progression.awardDefeat(new Map([["a",{damage:1,lastHit:10000,accountId:"owner",characterId:"char"}]]),1,"grove_sentinel",{x:5,z:4,at:10000});
 await begun;p.selectionEpoch=3;finish({level:1,xp:30,coins:6,inventory:{},quests:{}});
 await pending;assert(!out.some(m=>m.type==="progression_reward"));assert.equal(p.trialProgress,undefined);
});
function open(url){return new Promise((res,rej)=>{const w=new WebSocket(url);w.events=[];w.on("message",r=>w.events.push(JSON.parse(String(r))));w.once("open",()=>res(w));w.once("error",rej)})}
async function until(w,p){const end=Date.now()+3000;while(Date.now()<end){const m=w.events.find(p);if(m)return m;await new Promise(r=>setTimeout(r,15))}throw Error("missing event")}
test("live sockets: safe appearance changes are instance-local and Chimecross events cannot be invoked in Cloudgrove",async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,instanceCap:2});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 const join=async(name,map="chimecross",look)=>{const w=await open(url);all.push(w);w.send(JSON.stringify({type:"join",name,map,class_id:"bow",movement_protocol:"input_v1",look}));return [w,await until(w,m=>m.type==="welcome")]};
 try{
  const [a,aw]=await join("FrogA","chimecross","look:leather0.none.bow1");
  const [b,bw]=await join("FrogB");
  const [c,cw]=await join("FrogC");
  const [d,dw]=await join("FrogD","cloudgrove");
  assert(bw.players.some(p=>p.id===aw.id&&p.look==="look:leather0.none.bow1"));
  assert.notEqual(cw.instance,aw.instance);
  assert(!dw.features.includes("shared_encounter_v1"));
  assert(!dw.features.includes("world_interactables_v1"));
  a.send(JSON.stringify({type:"appearance",look:"look:leather0.none.bow2"}));
  await until(b,m=>m.type==="player_appearance"&&m.id===aw.id&&m.look==="look:leather0.none.bow2");
  a.send(JSON.stringify({type:"appearance",look:"look:leather0.none.bow999"}));
  await until(a,m=>m.code==="invalid_appearance");
  d.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  await until(d,m=>m.code==="event_not_in_region");
  d.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  await new Promise(r=>setTimeout(r,150));
  assert.equal(d.events.filter(m=>m.code==="event_not_in_region").length,2);
  assert(!c.events.some(m=>m.type==="player_appearance"));
  assert(!d.events.some(m=>m.type==="encounter_state"||m.type==="world_interactable_state"));
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});

test("Sentinel telegraphs a server-owned resonance pulse and only drains in-range contributors",()=>{
 let now=10000;const a={},b={},c={},out=[];
 const one={id:"one",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const two={id:"two",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const witness={id:"w",joined:true,mode:"input_v1",classId:"bow",x:POSITION.x,z:POSITION.z};
 const e=createWorldEncounter({peers:new Map([[a,one],[b,two],[c,witness]]),send:(ws,msg)=>out.push({ws,msg}),clock:()=>now});
 function hit(ws,p){e.handle(ws,p,{type:"encounter_strike",target_id:"grove_sentinel"})}
 hit(a,one);hit(b,two);now+=1200;hit(a,one);hit(b,two);
 e.update();assert.equal(e.state().hp,112);assert.equal(e.state().pulse.radius,2.8);
 two.x=POSITION.x+4; // dodges but remains within encounter attack range
 now+=2000;e.update();
 const pulses=out.filter(m=>m.msg.type==="encounter_pulse");
 assert.equal(pulses.length,3);assert.equal(pulses[0].msg.affected,1);
 assert.equal(out.filter(m=>m.ws===a&&m.msg.type==="encounter_resources").at(-1).msg.energy,80);
 assert.equal(out.filter(m=>m.ws===b&&m.msg.type==="encounter_resources").at(-1).msg.energy,100);
 assert(!out.some(m=>m.ws===c&&m.msg.type==="encounter_resources"));
 assert.equal(e.state().pulse,null);
});
