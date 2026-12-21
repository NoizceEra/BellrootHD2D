"use strict";
// Routing ratchet: every packet type a handler accepts and the welcome
// advertises must be forwarded by world_presence dispatch. Party
// marker/loot/ping/banner, commission_* and guild_motd/guild_events
// were built, unit-tested and advertised but silently dropped at the
// router because unit tests call handlers directly. This drives each
// type through a real socket: a routed packet always answers (here a
// solo guest gets the handler's generic refusal), a dropped one is
// silence.
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");
async function connect(url,origin){
 return await new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,{origin});
  ws.once("open",()=>resolve(ws));
  ws.once("error",reject);
 });
}
function inbox(ws){
 const messages=[];ws.on("message",data=>{try{messages.push(JSON.parse(String(data)))}catch{}});
 return {messages,async wait(pred,timeout=2500,from=0){
  const start=Date.now();
  while(Date.now()-start<timeout){
   const item=messages.slice(from).find(pred);
   if(item)return item;
   await new Promise(r=>setTimeout(r,15));
  }
  throw Error("Timed out waiting; last: "+JSON.stringify(messages.slice(-5)));
 }};
}
test("advertised party/commission/guild packets are routed, not dropped",async()=>{
 const was=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const oldOrigins=process.env.BELLROOT_ALLOWED_ORIGINS;process.env.BELLROOT_ALLOWED_ORIGINS="https://www.bellroot.fun";
 let app,ws;
 try{
  app=createApp({host:"127.0.0.1",port:0});
  const addr=await app.start(),url="ws://127.0.0.1:"+addr.port+"/world";
  ws=await connect(url,"https://www.bellroot.fun");
  const box=inbox(ws);
  ws.send(JSON.stringify({type:"join",name:"Route_01",class_id:"bow"}));
  const welcome=await box.wait(m=>m.type==="welcome");
  for(const feature of ["party_markers_v1","loot_rules_v1","party_ping_v1","party_banner_v1"])
   assert(welcome.features.includes(feature),feature+" advertised");
  // Solo guest: each handler answers with its generic refusal. Silence
  // (timeout) means presence dispatch dropped the packet.
  const probes=[
   [{type:"party_marker",action:"list"},"party_marker_unavailable"],
   [{type:"party_loot",action:"list"},"party_loot_unavailable"],
   [{type:"party_ping",kind:"help"},"party_ping_unavailable"],
   [{type:"party_banner",action:"list"},"party_banner_unavailable"],
   [{type:"commission_open",target_id:"nobody"},"economy_account_required"],
   [{type:"commission_cancel"},"economy_account_required"],
   [{type:"guild_motd"},"social_account_required"],
   [{type:"guild_events",action:"list"},"social_account_required"],
  ];
  for(const [packet,code] of probes){
   const before=box.messages.length;
   ws.send(JSON.stringify(packet));
   const reply=await box.wait(m=>m.type==="error"&&m.code===code,2500,before);
   assert(reply,packet.type+" routed -> "+code);
   assert(box.messages.length>before);
   // Economy/social controllers pace at 400/600ms; stay under the
   // per-peer 15 msg/s cap and clear controller cooldowns.
   await new Promise(r=>setTimeout(r,650));
  }
 }finally{
  if(ws)ws.terminate();
  if(app)await app.close();
  if(was===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=was;
  if(oldOrigins===undefined)delete process.env.BELLROOT_ALLOWED_ORIGINS;else process.env.BELLROOT_ALLOWED_ORIGINS=oldOrigins;
 }
});
