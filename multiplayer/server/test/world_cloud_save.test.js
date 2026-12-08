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
test("character cloud save round-trips over the world socket with conflict and rate protection",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();
 const verifier={verifyToken:async token=>({issuer:"https://id.example.test",subject:token,expiresAt:Math.floor(Date.now()/1000)+60})};
 let app,ws;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,oidcVerifier:verifier,worldRepository:repo});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  ws=await open(base);const wait=inbox(ws);
  ws.send(JSON.stringify({type:"join",name:"SaveFrog",class_id:"bow",oidc_token:"saver"}));
  const welcome=await wait(m=>m.type==="welcome");
  assert(welcome.features.includes("cloud_save_v1"));
  await wait(m=>m.type==="account_ready");
  ws.send(JSON.stringify({type:"save_get"}));
  assert.equal((await wait(m=>m.type==="error"&&m.code==="character_selection_required")).code,"character_selection_required");
  ws.send(JSON.stringify({type:"character_create",handle:"SaveFrog",calling:"bow"}));
  const created=await wait(m=>m.type==="character_created");
  ws.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  await wait(m=>m.type==="character_selected");
  ws.send(JSON.stringify({type:"save_get"}));
  const empty=await wait(m=>m.type==="save_state");
  assert.equal(empty.data,null);assert.equal(empty.revision,0);
  const blob=JSON.stringify({class:"bow",level:3,xp:10,flags:{coins:4},pos:[0,0]});
  ws.send(JSON.stringify({type:"save_put",data:blob,base_revision:0}));
  assert.equal((await wait(m=>m.type==="save_ok")).revision,1);
  ws.send(JSON.stringify({type:"save_put",data:blob,base_revision:1}));
  assert.equal((await wait(m=>m.type==="error"&&m.code==="save_rate_limited")).code,"save_rate_limited");
  ws.send(JSON.stringify({type:"save_get"}));
  const got=await wait(m=>m.type==="save_state"&&m.revision===1);
  assert.equal(JSON.parse(got.data).level,3);
  await new Promise(done=>setTimeout(done,4100));
  ws.send(JSON.stringify({type:"save_put",data:blob,base_revision:0}));
  assert.equal((await wait(m=>m.type==="save_conflict")).revision,1);
  await new Promise(done=>setTimeout(done,4100));
  ws.send(JSON.stringify({type:"save_put",data:"{\"class\":1}",base_revision:1}));
  assert.equal((await wait(m=>m.type==="error"&&m.code==="invalid_save")).code,"invalid_save");
 }finally{
  if(ws)ws.terminate();
  if(app)await app.close();
  await repo.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
