"use strict";
// Non-destructive live smoke: temporary guests, no attacks, accounts or durable rewards.
const {WebSocket}=require("../multiplayer/server/node_modules/ws");
const assert=require("node:assert/strict");
const endpoint=process.env.BELLROOT_WORLD_URL||"wss://bellroot-coop-alpha.onrender.com/world";
const origin="https://www.bellroot.fun",tag=Date.now().toString(36);
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function open(map,i,opt=true){
 const w=new WebSocket(endpoint,{origin,handshakeTimeout:15000}),events=[];
 w.on("message",r=>{try{events.push(JSON.parse(String(r)));if(events.length>600)events.shift()}catch{}});
 await new Promise((res,rej)=>{w.once("open",res);w.once("error",rej)});
 const send=msg=>w.send(JSON.stringify(msg));
 const wait=async pred=>{const end=Date.now()+15000;while(Date.now()<end){const m=events.find(pred);if(m)return m;if(w.readyState!==WebSocket.OPEN)throw Error("socket closed");await sleep(40)}throw Error("missing protocol packet")};
 send({type:"join",name:"QA30_"+i+"_"+tag,class_id:"bow",map,regional_combat:opt,movement_protocol:"input_v1"});
 return {w,send,wait,events,welcome:await wait(m=>m.type==="welcome")};
}
(async()=>{
 const clients=[];
 try{
  const a=await open("cloudgrove",1);clients.push(a);
  const b=await open("cloudgrove",2);clients.push(b);
  const c=await open("chimecross",3);clients.push(c);
  assert(a.welcome.features.includes("regional_combat_v1"));assert(b.welcome.features.includes("encounter_vitals_v1"));
  assert.equal(a.welcome.instance,b.welcome.instance);assert.deepEqual(a.welcome.spawn,{x:30,z:-155});
  const first=await a.wait(m=>m.type==="encounter_state"&&m.id==="sky_warden");
  await b.wait(m=>m.type==="encounter_state"&&m.id==="sky_warden");
  const next=await a.wait(m=>m.type==="encounter_state"&&m.id==="sky_warden"&&m.revision>first.revision);
  assert.equal(next.max_hp,240);assert(next.ai);
  const resources=await a.wait(m=>m.type==="encounter_resources");
  assert.equal(resources.vitals.max_hp,100);assert(resources.support.some(x=>x.id==="revive"));
  const inventory=await a.wait(m=>m.type==="progression_state");
  assert(inventory.loadout);assert.equal(inventory.scope,"session_only");
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(m=>m.code==="invalid_encounter_action");
  c.send({type:"encounter_strike",target_id:"sky_warden"});await c.wait(m=>m.code==="invalid_encounter_action");
  await c.wait(m=>m.type==="encounter_state"&&m.id==="grove_sentinel");
  assert(!c.events.some(m=>m.id==="sky_warden"));
  console.log("M30_LIVE_REGION_PASS",JSON.stringify({region:a.welcome.map,instance:a.welcome.instance,enemy:next.id,revision:next.revision,checks:8}));
 }catch(e){console.error("M30_LIVE_REGION_FAIL",e.message);process.exitCode=1}
 finally{for(const c of clients)c.w.terminate()}
})();
