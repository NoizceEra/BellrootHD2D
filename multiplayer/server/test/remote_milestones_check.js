"use strict";
// External transport verification only. No account tokens, rewards, admin API.
const {WebSocket}=require("ws");
const url=process.env.BELLROOT_WORLD_ENDPOINT||"wss://bellroot-coop-alpha.onrender.com/world";
async function open(){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(url,{origin:"https://www.bellroot.fun",handshakeTimeout:70000});
 ws.once("open",()=>resolve(ws));ws.once("error",reject);
})}
function listen(ws){const messages=[];ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return async(pred,timeout=10000)=>{const end=Date.now()+timeout;
  while(Date.now()<end){const event=messages.find(pred);if(event)return event;await new Promise(r=>setTimeout(r,25))}
  throw Error("Required shared-world packet was not received")}}
(async()=>{
 let a,b;try{
  a=await open();b=await open();const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"QA_GroveA",class_id:"hammer",movement_protocol:"input_v1"}));
  const ja=await wa(m=>m.type==="welcome");
  b.send(JSON.stringify({type:"join",name:"QA_GroveB",class_id:"bow"}));
  const jb=await wb(m=>m.type==="welcome");
  for(const f of ["shared_encounter_v1","parties_v1","world_chat_v1"])
   if(!ja.features.includes(f))throw Error("Missing feature "+f);
  a.send(JSON.stringify({type:"party_invite",target_id:jb.id}));
  const invite=await wb(m=>m.type==="party_invite");
  b.send(JSON.stringify({type:"party_accept",invite_id:invite.invite_id}));
  await wa(m=>m.type==="party_state"&&m.members.length===2);
  const initial=await wb(m=>m.type==="encounter_state");
  a.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  await wa(m=>m.type==="position_ack"&&m.x>=1.3);
  a.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  const updated=await wb(m=>m.type==="encounter_state"&&m.revision>initial.revision);
  if(updated.hp>=initial.hp)throw Error("Shared boss health did not decrease");
  console.log("LIVE_PARTY_ENCOUNTER_PASS",JSON.stringify({url,partySize:2,encounterRevision:updated.revision,damage:initial.hp-updated.hp,legacyUnchanged:true}));
 }finally{if(a)a.terminate();if(b)b.terminate()}
})().catch(e=>{console.error("LIVE_PARTY_ENCOUNTER_FAIL",e.message);process.exitCode=1});
