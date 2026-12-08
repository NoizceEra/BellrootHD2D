"use strict";
// M28 public service smoke. Two ephemeral signed guests only; no durable accounts.
const {WebSocket}=require("../multiplayer/server/node_modules/ws");
const endpoint=process.env.BELLROOT_WORLD_URL||"wss://bellroot-coop-alpha.onrender.com/world";
const origin="https://www.bellroot.fun";
const stamp=String(Date.now()%100000000);
function connect(){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(endpoint,{origin,handshakeTimeout:18000});
  ws.once("open",()=>resolve(ws));ws.once("error",reject);
 });
}
function inbox(ws){
 const messages=[];
 ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return async(pred,timeout=20000)=>{
  const until=Date.now()+timeout;
  while(Date.now()<until){
   const found=messages.find(pred);
   if(found)return found;
   await new Promise(resolve=>setTimeout(resolve,40));
  }
  throw Error("Timed out; last packets "+JSON.stringify(messages.slice(-7)));
 };
}
(async()=>{
 let a,b;
 try{
  [a,b]=await Promise.all([connect(),connect()]);
  const wa=inbox(a),wb=inbox(b);
  const nameA="M28A_"+stamp,nameB="M28B_"+stamp;
  a.send(JSON.stringify({type:"join",name:nameA,class_id:"bow",movement_protocol:"input_v1"}));
  b.send(JSON.stringify({type:"join",name:nameB,class_id:"hammer",movement_protocol:"input_v1"}));
  const one=await wa(m=>m.type==="welcome"),two=await wb(m=>m.type==="welcome");
  if(!one.features.includes("world_interactables_v1"))throw Error("Public server is not M28");
  if(!one.players.some(p=>p.id===two.id))
   await wa(m=>m.type==="player_join"&&m.player?.id===two.id);
  if(!two.players.some(p=>p.id===one.id))
   await wb(m=>m.type==="player_join"&&m.player?.id===one.id);
  await wb(m=>m.type==="world_interactable_state"&&m.phase==="ready");
  a.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  await wb(m=>m.type==="world_interactable_state"&&m.phase==="gathering");
  b.send(JSON.stringify({type:"world_interact",target_id:"chimecross_harmony_bell"}));
  const event=await wa(m=>m.type==="world_interaction_event"&&m.event==="harmony_activated");
  const rewardA=await wa(m=>m.type==="progression_reward"&&m.source==="chimecross_harmony_bell");
  const rewardB=await wb(m=>m.type==="progression_reward"&&m.source==="chimecross_harmony_bell");
  if(event.participants.length!==2||rewardA.earned.xp!==12||rewardB.earned.coins!==3)throw Error("Incomplete shared activation");
  console.log("M28_LIVE_TWO_PEER_PASS",JSON.stringify({names:[nameA,nameB],shared:event.event,rewardA:rewardA.earned,rewardB:rewardB.earned}));
 }catch(err){console.error("M28_LIVE_TWO_PEER_FAIL",String(err));process.exitCode=1}
 finally{for(const ws of [a,b])if(ws)ws.terminate()}
})();
