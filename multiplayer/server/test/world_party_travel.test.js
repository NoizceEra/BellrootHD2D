"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");

function client(url){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url),seen=[];
  ws.on("message",raw=>seen.push(JSON.parse(String(raw))));
  ws.once("error",reject);
  const wait=async match=>{const till=Date.now()+4000;while(Date.now()<till){const at=seen.findIndex(match);if(at>=0)return seen.splice(at,1)[0];await new Promise(done=>setTimeout(done,15))}throw Error("missing event")};
  ws.once("open",()=>resolve({ws,seen,wait,send:m=>ws.send(JSON.stringify(m))}));
 });
}
const pause=ms=>new Promise(done=>setTimeout(done,ms));

test("a party survives walking to another map, and its chat reaches across maps",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app;const open=[];
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey:"test-server-long-signer-for-party-travel"});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  const join=async(name,map,guest_session)=>{
   const c=await client(base);open.push(c);
   c.send({type:"join",name,class_id:"bow",map,movement_protocol:"input_v1",...(guest_session?{session:guest_session}:{})});
   c.welcome=await c.wait(m=>m.type==="welcome");return c;
  };
  let ada=await join("Ada","chimecross");const bo=await join("Bo","chimecross");
  ada.send({type:"party_invite",target_id:bo.welcome.id});
  bo.send({type:"party_accept",invite_id:(await bo.wait(m=>m.type==="party_invite")).invite_id});
  await ada.wait(m=>m.type==="party_state"&&m.members.length===2);

  ada.ws.close(1000,"map change");
  await bo.wait(m=>m.type==="party_state"&&m.members.some(p=>p.name==="Ada"&&!p.online));
  await pause(100);
  ada=await join("Ada","cloudgrove",ada.welcome.guest_session);
  const back=await ada.wait(m=>m.type==="party_state");
  assert.equal(back.members.filter(p=>p.online).length,2);
  bo.send({type:"chat",channel:"party",text:"where are you"});
  await ada.wait(m=>m.type==="chat"&&m.channel==="party");
  // Friends on different maps are in one party but cannot invite from there.
  assert.equal(ada.welcome.players.some(p=>p.id===bo.welcome.id),false);

  // Following the friend puts both in view of each other again.
  bo.ws.close(1000,"map change");await pause(100);
  const followed=await join("Bo","cloudgrove",bo.welcome.guest_session);
  assert(followed.welcome.players.some(p=>p.id===ada.welcome.id));
  await followed.wait(m=>m.type==="party_state"&&m.members.filter(p=>p.online).length===2);

  // A clean close with no travel reason still leaves the party.
  followed.ws.close(1000);
  await ada.wait(m=>m.type==="party_state"&&m.members.length===1);
 }finally{
  for(const c of open)c.ws.terminate();
  if(app)await app.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
