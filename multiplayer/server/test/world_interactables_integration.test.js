"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {WebSocket}=require("ws"),{createApp}=require("../index");
function open(url){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject);
})}
function listen(ws){
 const events=[];
 ws.on("message",raw=>{try{events.push(JSON.parse(String(raw)))}catch{}});
 return async pred=>{
  const end=Date.now()+4500;
  while(Date.now()<end){
   const found=events.find(pred);if(found)return found;
   await new Promise(resolve=>setTimeout(resolve,15));
  }
  throw Error("Missing packet: "+JSON.stringify(events.slice(-8)));
 };
}
test("two live world WebSocket clients awaken the Harmony Bell and receive independent rewards",async()=>{
 const previous=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,c;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey:"bellroot-test-harmony-key-2026-very-long"});
  const url="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await open(url);b=await open(url);c=await open(url);
  const wa=listen(a),wb=listen(b),wc=listen(c);
  a.send(JSON.stringify({type:"join",name:"MossBell",class_id:"hammer",movement_protocol:"input_v1"}));
  b.send(JSON.stringify({type:"join",name:"FernBell",class_id:"bow",movement_protocol:"input_v1"}));
  c.send(JSON.stringify({type:"join",name:"Observer",class_id:"sage"}));
  const aw=await wa(m=>m.type==="welcome"),bw=await wb(m=>m.type==="welcome");
  await wc(m=>m.type==="welcome");
  assert(aw.features.includes("world_interactables_v1"));
  assert(bw.players.some(p=>p.id===aw.id));
  await wa(m=>m.type==="world_interactable_state"&&m.phase==="ready");
  c.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  await wc(m=>m.type==="error"&&m.code==="interaction_requires_server_movement");
  a.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  await wb(m=>m.type==="world_interactable_state"&&m.phase==="gathering"&&m.participants.includes("MossBell"));
  b.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  const awakened=await wc(m=>m.type==="world_interaction_event"&&m.event==="harmony_activated");
  assert.equal(awakened.participants.length,2);
  const rewardA=await wa(m=>m.type==="progression_reward"&&m.source==="chimecross_harmony_bell");
  const rewardB=await wb(m=>m.type==="progression_reward"&&m.source==="chimecross_harmony_bell");
  assert.deepEqual(rewardA.earned,{xp:12,coins:3});
  assert.equal(rewardB.scope,"session_only");
  assert.equal((await wa(m=>m.type==="progression_state"&&m.xp===12)).coins,3);
  await wb(m=>m.type==="world_interactable_state"&&m.phase==="resting");
  b.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  await wb(m=>m.type==="error"&&m.code==="bell_resting");
  const s=await wc(m=>m.type==="world_interactable_state"&&m.phase==="resting");
  assert.equal(s.required,2);
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(previous===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
  else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=previous;
 }
});
