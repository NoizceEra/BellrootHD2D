"use strict";
const { test } = require("node:test");
const assert = require("node:assert/strict");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
const { issueGuest, resumeGuest, TTL_SECONDS } = require("../guest_identity");
const key = "test-server-domain-separated-signing-key-2026";
const mockNow = Date.UTC(2026,11,7,20);
const guest = { name:"Fern_01",classId:"bow",now:mockNow };
function connect(url) {
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url);
  ws.once("open",()=>resolve(ws));ws.once("error",reject);
 });
}
function inbox(ws) {
 const messages=[];
 ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return async(fn,ms=3000)=>{
  const start=Date.now();
  while(Date.now()-start<ms){
   const m=messages.find(fn);
   if(m)return m;
   await new Promise(resolve=>setTimeout(resolve,15));
  }
  throw Error("Timed out: "+JSON.stringify(messages.slice(-5)));
 };
}
test("guest token has bounded lifetime, valid HMAC and cannot accept tampering",()=>{
 const token=issueGuest(guest,key);
 const recovered=resumeGuest(token,key,mockNow+1000);
 assert.equal(recovered.name,"Fern_01");
 assert.equal(recovered.classId,"bow");
 assert.equal(recovered.exp,Math.floor(mockNow/1000)+TTL_SECONDS);
 assert.equal(resumeGuest(token,key,mockNow+(TTL_SECONDS+1)*1000),null);
 assert.equal(resumeGuest(token,"other-valid-domain-separated-signing-key",mockNow),null);
 const [payload,mac]=token.split(".");
 assert.equal(resumeGuest(payload+"."+mac.replace(/^./,mac[0]==="A"?"B":"A"),key,mockNow),null);
 assert.equal(resumeGuest("garbage",key,mockNow),null);
 assert.throws(()=>issueGuest({...guest,name:"<script>"},key));
});
test("signed reconnect preserves guest id; rejects concurrent reuse; private token never broadcasts",async()=>{
 const before={enabled:process.env.BELLROOT_PUBLIC_WORLD_ENABLED,origins:process.env.BELLROOT_ALLOWED_ORIGINS};
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 process.env.BELLROOT_ALLOWED_ORIGINS="";
 let app,a,b,again,restored;
 try{
  app=createApp({port:0,host:"127.0.0.1",signingKey:key});
  const port=(await app.start()).port,url="ws://127.0.0.1:"+port+"/world";
  a=await connect(url);
  const wa=inbox(a);
  a.send(JSON.stringify({type:"join",name:"Fern_01",class_id:"bow"}));
  const welcome=await wa(m=>m.type==="welcome");
  assert.equal(typeof welcome.guest_session,"string");
  b=await connect(url);const wb=inbox(b);
  b.send(JSON.stringify({type:"join",name:"Moss_02",class_id:"bellstaff"}));
  const newWelcome=await wb(m=>m.type==="welcome");
  // Existing peer is in initial snapshot; private token is never exposed.
  assert(newWelcome.players.some(p=>p.id===welcome.id));
  assert(!JSON.stringify(newWelcome).includes(welcome.guest_session));
  again=await connect(url);const wAgain=inbox(again);
  again.send(JSON.stringify({type:"join",session:welcome.guest_session,name:"Impostor",class_id:"hammer"}));
  assert.equal((await wAgain(m=>m.type==="error")).code,"already_online");
  again.terminate();again=null;
  a.close(); await wb(m=>m.type==="player_leave"&&m.id===welcome.id);
  restored=await connect(url);const wr=inbox(restored);
  restored.send(JSON.stringify({type:"join",session:welcome.guest_session,name:"Impostor",class_id:"hammer"}));
  const resumed=await wr(m=>m.type==="welcome");
  assert.equal(resumed.id,welcome.id);
  assert(resumed.players.some(p=>p.name==="Fern_01"&&p.class_id==="bow"));
 }finally{
  for(const ws of [a,b,again,restored])if(ws)ws.terminate();
  if(app)await app.close();
  for(const [env,value] of [["BELLROOT_PUBLIC_WORLD_ENABLED",before.enabled],["BELLROOT_ALLOWED_ORIGINS",before.origins]]){
   if(value===undefined)delete process.env[env];else process.env[env]=value;
  }
 }
});
