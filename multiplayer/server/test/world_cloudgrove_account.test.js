"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path");
const {createApp}=require("../index");
const {createWorldRepository}=require("../world_repository");
const signingKey="test-server-long-signer-for-world-saves";
function repository(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","002_character_saves.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join(String.fromCharCode(10))
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();
 return createWorldRepository(new Pool());
}
function open(url){return new Promise((resolve,reject)=>{const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)})}
function inbox(ws){
 const seen=[];ws.on("message",raw=>{try{seen.push(JSON.parse(String(raw)))}catch{}});
 return async p=>{const till=Date.now()+4000;while(Date.now()<till){const r=seen.find(p);if(r)return r;await new Promise(done=>setTimeout(done,15))}throw Error("missing event")};
}
test("authenticated characters play Cloudgrove under server movement and region persistence",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();
 const verifier={verifyToken:async token=>({issuer:"https://id.example.test",subject:token,expiresAt:Math.floor(Date.now()/1000)+60})};
 let app,ws,ws2;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,oidcVerifier:verifier,worldRepository:repo});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  ws=await open(base);const wait=inbox(ws);
  ws.send(JSON.stringify({type:"join",name:"SkyFrog",class_id:"bow",oidc_token:"sky",map:"cloudgrove"}));
  const welcome=await wait(m=>m.type==="welcome");
  assert.equal(welcome.map,"cloudgrove");assert.equal(welcome.movement_protocol,"input_v1");
  await wait(m=>m.type==="account_ready");
  ws.send(JSON.stringify({type:"character_create",handle:"SkyFrog",calling:"bow"}));
  const created=await wait(m=>m.type==="character_created");
  // A fresh character is saved in Chimecross; arriving by ferry puts it on the landing.
  ws.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  const picked=await wait(m=>m.type==="character_selected");
  assert.equal(picked.character.region_id,"cloudgrove","selection reports the map the server placed us on");
  assert(Math.abs(picked.character.pos_x-30)<0.01&&Math.abs(picked.character.pos_z+155)<0.01,"selection reports the landing, not the stale row");
  ws.send(JSON.stringify({type:"input",seq:1,dx:0,dz:1}));
  const south=await wait(m=>m.type==="position_ack"&&m.seq===1&&m.z>-155);
  assert(Math.abs(south.x-30)<0.01,"started at the Cloudgrove landing, x="+south.x);
  await new Promise(done=>setTimeout(done,1500));
  ws.send(JSON.stringify({type:"input",seq:2,dx:0,dz:1}));
  const edge=await wait(m=>m.type==="position_ack"&&m.seq===2);
  assert(edge.z<=-150,"server kept the player on the island, z="+edge.z);
  // Region and position persist as Cloudgrove, not Chimecross.
  await new Promise(done=>setTimeout(done,3800));
  const accountId=await repo.ensureAccount("https://id.example.test","sky");
  const saved=await repo.characterForAccount(accountId,created.character.character_id);
  assert.equal(saved.region_id,"cloudgrove");
  assert(saved.pos_z<-140,"persisted Cloudgrove coordinates, z="+saved.pos_z);
  // Reselecting in Chimecross sends the character back to that map's spawn.
  ws.terminate();
  ws2=await open(base);const wait2=inbox(ws2);
  ws2.send(JSON.stringify({type:"join",name:"SkyFrog",class_id:"bow",oidc_token:"sky",map:"chimecross"}));
  await wait2(m=>m.type==="account_ready");
  ws2.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  await wait2(m=>m.type==="character_selected");
  ws2.send(JSON.stringify({type:"input",seq:1,dx:0,dz:0}));
  const home=await wait2(m=>m.type==="position_ack");
  assert(Math.abs(home.x-0.6)<0.01&&Math.abs(home.z-1.8)<0.01,"Chimecross spawn restored");
 }finally{
  if(ws)ws.terminate();
  if(ws2)ws2.terminate();
  if(app)await app.close();
  await repo.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});

test("large valid cloud checkpoint fits world wire, oversized ordinary and guest messages do not",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();let app,a,b,g;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,worldRepository:repo,oidcVerifier:{verifyToken:async token=>({issuer:"https://wire.test",subject:token})}});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await open(base);const wait=inbox(a);
  a.send(JSON.stringify({type:"join",name:"WireFrog",class_id:"bow",oidc_token:"wire"}));
  assert((await wait(m=>m.type==="welcome")).features.includes("large_cloud_save_v1"));
  await wait(m=>m.type==="account_ready");
  a.send(JSON.stringify({type:"character_create",handle:"WireFrog",calling:"bow"}));
  const c=await wait(m=>m.type==="character_created");
  a.send(JSON.stringify({type:"character_select",character_id:c.character.character_id}));
  await wait(m=>m.type==="progression_state");
  const blob=JSON.stringify({class:"bow",level:3,xp:2,flags:{notes:"x".repeat(100000)},pos:[1,2]});
  a.send(JSON.stringify({type:"save_put",data:blob,base_revision:0}));
  await wait(m=>m.type==="save_ok"&&m.revision===1);
  a.send(JSON.stringify({type:"save_get"}));
  assert.equal((await wait(m=>m.type==="save_state"&&m.revision===1)).data,blob);
  assert.equal(a.readyState,WebSocket.OPEN);
  g=await open(base);const guest=inbox(g);g.send(JSON.stringify({type:"join",name:"GuestWire",class_id:"bow"}));await guest(m=>m.type==="welcome");
  const guestClose=new Promise(r=>g.once("close",r));g.send(JSON.stringify({type:"save_put",data:blob,base_revision:0}));assert.equal(await guestClose,1009);
  b=await open(base);const other=inbox(b);b.send(JSON.stringify({type:"join",name:"OtherWire",class_id:"bow",oidc_token:"other"}));await other(m=>m.type==="account_ready");
  b.send(JSON.stringify({type:"character_create",handle:"OtherWire",calling:"bow"}));const d=await other(m=>m.type==="character_created");
  b.send(JSON.stringify({type:"character_select",character_id:d.character.character_id}));await other(m=>m.type==="progression_state");
  const tooLarge=new Promise(r=>b.once("close",r));b.send(JSON.stringify({type:"chat",channel:"world",text:"x".repeat(10000)}));assert.equal(await tooLarge,1009);
 }finally{for(const w of [a,b,g])if(w)w.terminate();if(app)await app.close();await repo.close();if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before}
});
