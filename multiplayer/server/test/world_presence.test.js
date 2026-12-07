"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");
async function connect(url,origin){
 return await new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,origin?{origin}:{});
  ws.once("open",()=>resolve(ws));
  ws.once("error",reject);
 });
}
function inbox(ws){
 const messages=[];ws.on("message",data=>{try{messages.push(JSON.parse(String(data)))}catch{}});
 return async(pred,timeout=2500)=>{
  const now=Date.now();
  while(Date.now()-now<timeout){
   const item=messages.find(pred);
   if(item)return item;
   await new Promise(r=>setTimeout(r,15));
  }
  throw Error("Timed out waiting for "+JSON.stringify(messages.slice(-5)));
 };
}
test("new world route is disabled unless explicitly enabled; legacy route remains available",async t=>{
 const was=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 const app=createApp({host:"127.0.0.1",port:0});
 try{
  const addr=await app.start(),base="ws://127.0.0.1:"+addr.port;
  await assert.rejects(connect(base+"/world"),/503/);
  const old=await connect(base+"/ws");t.after(()=>old.terminate());
  const wait=inbox(old);
  old.send(JSON.stringify({type:"join",room:"chimecross",name:"Fern",class_id:"bow"}));
  assert.equal((await wait(m=>m.type==="welcome")).cell,"chimecross-training-v1");
 }finally{await app.close();if(was===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=was}
});
test("enabled public shared-world presence synchronizes real positions and disconnects",async()=>{
 const was=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const oldOrigins=process.env.BELLROOT_ALLOWED_ORIGINS;process.env.BELLROOT_ALLOWED_ORIGINS="https://www.bellroot.fun";
 let app,a,b;
 try{
  app=createApp({host:"127.0.0.1",port:0});
  const addr=await app.start(),url="ws://127.0.0.1:"+addr.port+"/world";
  await assert.rejects(connect(url,"https://evil.example"),/403/);
  a=await connect(url,"https://www.bellroot.fun");
  b=await connect(url,"https://www.bellroot.fun");
  const wa=inbox(a),wb=inbox(b);
  a.send(JSON.stringify({type:"join",name:"Moss_01",class_id:"bellstaff"}));
  const initial=await wa(m=>m.type==="welcome");
  assert(initial.features.includes("presence"));
  b.send(JSON.stringify({type:"join",name:"Fern_02",class_id:"bow"}));
  const joined=await wb(m=>m.type==="welcome");
  assert.equal(joined.players.length,2);
  assert(joined.players.some(p=>p.id===initial.id));
  await wa(m=>m.type==="player_join" && m.player.id===joined.id);
  a.send(JSON.stringify({type:"position",x:8,z:4}));
  const moved=await wb(m=>m.type==="player_move" && m.id===initial.id && m.x===8);
  assert.equal(moved.z,4);
  a.close();
  await wb(m=>m.type==="player_leave" && m.id===initial.id);
 }finally{
  if(a)a.terminate();if(b)b.terminate();
  if(app)await app.close();
  if(was===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=was;
  if(oldOrigins===undefined)delete process.env.BELLROOT_ALLOWED_ORIGINS;else process.env.BELLROOT_ALLOWED_ORIGINS=oldOrigins;
 }
});

test("public production world cannot run without an origin allowlist",()=>{
 const previous={NODE_ENV:process.env.NODE_ENV,BELLROOT_PUBLIC_WORLD_ENABLED:process.env.BELLROOT_PUBLIC_WORLD_ENABLED,BELLROOT_ALLOWED_ORIGINS:process.env.BELLROOT_ALLOWED_ORIGINS};
 try{
  process.env.NODE_ENV="production";
  process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
  delete process.env.BELLROOT_ALLOWED_ORIGINS;
  assert.throws(()=>createApp({signingKey:"bellroot-test-auth-key-thirty-two-char-long"}),/BELLROOT_ALLOWED_ORIGINS/);
 }finally{
  for(const [key,value] of Object.entries(previous)){
   if(value===undefined)delete process.env[key];else process.env[key]=value;
  }
 }
});
test("reserved public names cannot impersonate staff or game system",()=>{
 const {normalizeName}=require("../world_presence");
 for(const name of ["Admin","admin","Moderator","System","Bellroot","Grove"])assert.equal(normalizeName(name),null);
 assert.equal(normalizeName("Moss_Guard"),"Moss_Guard");
});
