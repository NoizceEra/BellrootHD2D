"use strict";
// Private expedition smoke with ephemeral signed guests only. No production accounts or durable rewards.
const {WebSocket}=require("../multiplayer/server/node_modules/ws");
const assert=require("node:assert/strict");
const endpoint=process.env.BELLROOT_WORLD_URL||"wss://bellroot-coop-alpha.onrender.com/world";
const tag=Date.now().toString(36),sleep=ms=>new Promise(r=>setTimeout(r,ms)),clients=[];
async function join(i,session,instance){
 const w=new WebSocket(endpoint,{origin:"https://www.bellroot.fun",handshakeTimeout:18000}),events=[];clients.push(w);
 w.on("message",raw=>{try{events.push(JSON.parse(String(raw)));if(events.length>1000)events.shift()}catch{}});
 await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
 const send=m=>w.send(JSON.stringify(m));
 const wait=async(pred,ms=15000)=>{const end=Date.now()+ms;while(Date.now()<end){const found=events.find(pred);if(found)return found;if(w.readyState!==WebSocket.OPEN)throw Error("socket closed");await sleep(30)}throw Error("packet timeout")};
 send({type:"join",name:"QA31_"+i+"_"+tag,class_id:"hammer",map:"chimecross",dungeons:true,movement_protocol:"input_v1",...(session?{session,instance}:{})});
 return {w,send,wait,events,last:()=>events.filter(m=>m.type==="dungeon_state").at(-1),welcome:await wait(m=>m.type==="welcome")};
}
(async()=>{
 try{
  const a=await join(1),b=await join(2),outside=await join(3);
  assert(a.welcome.features.includes("dungeons_v1"));assert.equal(a.welcome.instance,b.welcome.instance);
  a.send({type:"party_invite",target_id:b.welcome.id});
  const invite=await b.wait(m=>m.type==="party_invite");b.send({type:"party_accept",invite_id:invite.invite_id});
  await a.wait(m=>m.type==="party_state"&&m.members.length===2);
  a.send({type:"dungeon_open"});const initial=await b.wait(m=>m.type==="dungeon_state"&&m.phase==="invite");
  b.send({type:"dungeon_accept"});await a.wait(m=>m.type==="dungeon_state"&&m.phase==="runes");
  outside.send({type:"dungeon_action",action:"attune"});await outside.wait(m=>m.code==="dungeon_not_found");
  a.send({type:"dungeon_action",action:"attune"});b.send({type:"dungeon_action",action:"attune"});
  await a.wait(m=>m.type==="dungeon_state"&&m.phase==="combat"&&m.wave===0);
  console.log("PASS party consent, private runes and outsider isolation");
  let deadline=Date.now()+35000;
  while(Date.now()<deadline&&a.last()?.phase!=="complete"){
   const current=a.last();
   if(current.phase==="checkpoint"){a.send({type:"dungeon_action",action:"rally"});await sleep(250);continue}
   if(current.phase==="combat"){
    for(const p of [a,b]){
     if(p.last()?.pulse_ms>0)p.send({type:"dungeon_action",action:"dodge"});
     p.send({type:"dungeon_action",action:"strike"});
    }
   }
   await sleep(1250);
  }
  assert.equal(a.last()?.phase,"complete");
  for(const p of [a,b]){
   const reward=await p.wait(m=>m.type==="progression_reward"&&m.source==="underroot_vault");
   assert.equal(reward.scope,"session_only");assert.equal(reward.earned.vault_shard,1);assert.equal(reward.earned.coins,35);
   const ledger=await p.wait(m=>m.type==="progression_state"&&m.inventory?.vault_shard===1);
   assert(ledger.journal.some(q=>q.id==="underroot_expedition"&&q.complete));
  }
  assert(!outside.events.some(m=>m.type==="dungeon_state"));
  a.send({type:"dungeon_leave"});await b.wait(m=>m.type==="dungeon_closed");
  console.log("M31_LIVE_DUNGEON_PASS",JSON.stringify({instance:a.welcome.instance,phases:2,partySize:2,scope:"session_only"}));
 }catch(e){console.error("M31_LIVE_DUNGEON_FAIL",e.message);process.exitCode=1}
 finally{for(const w of clients)w.terminate()}
})();
