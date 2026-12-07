"use strict";
// Public canary: checks session-scoped trial reward only. No database/user data.
const {WebSocket}=require("ws");
const endpoint=process.env.BELLROOT_WORLD_ENDPOINT||"wss://bellroot-coop-alpha.onrender.com/world";
async function connect(){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(endpoint,{origin:"https://www.bellroot.fun",handshakeTimeout:65000});
 ws.once("open",()=>resolve(ws));ws.once("error",reject);
});}
function listen(ws){
 const messages=[];ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return {messages,wait:async(pred,timeout=12000)=>{
  const until=Date.now()+timeout;
  while(Date.now()<until){
   const found=messages.find(pred);if(found)return found;
   await new Promise(done=>setTimeout(done,25));
  }
  throw Error("Timed out: "+JSON.stringify(messages.slice(-6)));
 }};
}
(async()=>{
 let ws,resumed;
 try{
  ws=await connect();const inbox=listen(ws);
  ws.send(JSON.stringify({type:"join",name:"QA_SentinelTrial",class_id:"hammer",movement_protocol:"input_v1"}));
  const welcome=await inbox.wait(m=>m.type==="welcome");
  if(!welcome.features.includes("shared_progression_v1"))throw Error("new release not deployed");
  const initial=await inbox.wait(m=>m.type==="progression_state");
  if(initial.scope!=="session_only"||initial.xp!==0||initial.coins!==0)throw Error("unexpected trial initial state");
  const encounter=await inbox.wait(m=>m.type==="encounter_state");
  if(!encounter.active)throw Error("sentinel resting; canary contested");
  ws.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  await inbox.wait(m=>m.type==="position_ack"&&m.x>=1.3,5000);
  ws.send(JSON.stringify({type:"input",seq:2,dx:0,dz:0}));
  // 11 hammer strikes at 17 server-calculated damage; no client rewards.
  for(let i=0;i<11;i++){
   ws.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
   if(i<10)await new Promise(r=>setTimeout(r,1170));
  }
  const earned=await inbox.wait(m=>m.type==="progression_reward"&&m.source==="grove_sentinel",8000);
  const state=await inbox.wait(m=>m.type==="progression_state"&&m.xp>=30,3000);
  if(earned.scope!=="session_only"||earned.earned.xp!==30||earned.earned.coins!==6||
   state.inventory?.sentinel_leaf!==1||state.quests?.grove_vigil!==1)
   throw Error("invalid trial reward state "+JSON.stringify({earned,state}));
  ws.terminate();ws=null;
  // Signed guest identity may persist, but trial rewards MUST NOT.
  resumed=await connect();const second=listen(resumed);
  resumed.send(JSON.stringify({type:"join",name:"QA_SentinelTrial",class_id:"hammer",
   movement_protocol:"input_v1",session:welcome.guest_session}));
  await second.wait(m=>m.type==="welcome");
  const reset=await second.wait(m=>m.type==="progression_state");
  if(reset.xp!==0||reset.coins!==0||reset.inventory?.sentinel_leaf)
   throw Error("session-only progression incorrectly survived reconnect");
  console.log("LIVE_SENTINEL_TRIAL_PASS",JSON.stringify({endpoint,scope:earned.scope,
   xp:earned.earned.xp,coins:earned.earned.coins,leaf:state.inventory.sentinel_leaf,
   groveVigil:state.quests.grove_vigil,reconnectReset:true}));
 }finally{if(ws)ws.terminate();if(resumed)resumed.terminate()}
})().catch(e=>{console.error("LIVE_SENTINEL_TRIAL_FAIL",e.message);process.exitCode=1});
