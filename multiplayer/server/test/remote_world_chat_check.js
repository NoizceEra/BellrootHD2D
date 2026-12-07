"use strict";
// Live Bellroot soft-launch verification, no user data or tokens logged.
const {WebSocket}=require("ws");
const endpoint=process.env.BELLROOT_WORLD_ENDPOINT||"wss://bellroot-coop-alpha.onrender.com/world";
async function connect(){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(endpoint,{origin:"https://www.bellroot.fun",handshakeTimeout:65000});
 ws.once("open",()=>resolve(ws));ws.once("error",reject);
})}
function listener(ws){
 const items=[];
 ws.on("message",raw=>{try{items.push(JSON.parse(String(raw)))}catch{}});
 return async(pred,timeout=9000)=>{
  const end=Date.now()+timeout;
  while(Date.now()<end){const msg=items.find(pred);if(msg)return msg;await new Promise(r=>setTimeout(r,25))}
  throw Error("Timed out waiting for live shared-world chat frame");
 };
}
(async()=>{
 let a,b;
 try{
  a=await connect();b=await connect();const wa=listener(a),wb=listener(b);
  a.send(JSON.stringify({type:"join",name:"QA_ChatA",class_id:"bow"}));
  const joined=await wa(m=>m.type==="welcome");
  if(!joined.features.includes("world_chat_v1"))throw Error("Chat feature not deployed");
  b.send(JSON.stringify({type:"join",name:"QA_ChatB",class_id:"sage"}));
  await wb(m=>m.type==="welcome");
  const message="Bellroot QA: the grove is connected";
  a.send(JSON.stringify({type:"chat",channel:"world",text:message,name:"ForgedStaff"}));
  const heard=await wb(m=>m.type==="chat"&&m.text===message);
  if(heard.name!=="QA_ChatA"||heard.id!==joined.id)throw Error("Sender identity spoofed");
  console.log("LIVE_CHAT_PASS",JSON.stringify({endpoint,worldChat:true,serverName:heard.name,originAllowed:true}));
 }finally{if(a)a.terminate();if(b)b.terminate()}
})().catch(error=>{console.error("LIVE_CHAT_FAIL",error.message);process.exitCode=1});
