"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path");
const {createApp}=require("../index");
const {createWorldRepository,nextLevelXp}=require("../world_repository");
const {judgeSave,saveRulesFromEnv}=require("../world_save_rules");

const save=(level,flags={},xp=0)=>({class:"bow",level,xp,flags,pos:[0,0]});
const judge=(prev,next,context={})=>judgeSave(prev,next,{nextLevelXp,...context});

test("save rules accept ordinary play and refuse impossible jumps",()=>{
 assert.equal(judge(save(3,{coins:40}),save(4,{coins:700},20),{elapsedMs:20000}),"");
 // Spending, banking, selling and restarting are never a problem.
 assert.equal(judge(save(30,{coins:5000}),save(30,{coins:100}),{elapsedMs:20000}),"");
 assert.equal(judge(save(30,{coins:0,bank_chimes:90000}),save(30,{coins:90000}),{elapsedMs:20000}),"");
 assert.equal(judge(save(50,{coins:199530}),save(1,{coins:40}),{elapsedMs:20000}),"");
 assert.equal(judge(save(3,{coins:40}),save(90,{coins:40}),{elapsedMs:20000}),"xp_jump");
 assert.equal(judge(save(3,{coins:40}),save(3,{coins:999999}),{elapsedMs:20000}),"wealth_jump");
 assert.equal(judge(save(3,{bag:{potion_red:2}}),save(3,{bag:{potion_red:9000}}),{elapsedMs:20000}),"item_jump");
 // A long offline session earns room to grow.
 assert.equal(judge(save(3,{coins:40}),save(40,{coins:60000}),{elapsedMs:6*3600000}),"");
 assert.equal(judge(null,save(3,{coins:1e9})),"wealth_out_of_range");
 assert.equal(judge(null,save(3,{coins:-1})),"bad_wealth");
 assert.equal(judge(null,save(3,{bag:{potion_red:1e9}})),"items_out_of_range");
 assert.equal(judge(null,save(3,{},100000)),"xp_out_of_range");
});

test("browser saves import once; the window can be closed",()=>{
 const veteran=save(50,{coins:199530},800);
 assert.equal(judge(null,veteran),"");
 assert.equal(judge(null,veteran,{otherSaves:1}),"import_closed");
 assert.equal(judge(null,veteran,{now:2000,importUntil:1000}),"import_closed");
 assert.equal(judge(null,save(2,{coins:90}),{now:2000,importUntil:1000}),"");
 assert.deepEqual(saveRulesFromEnv({}),{mode:"enforce",importUntil:null});
 assert.equal(saveRulesFromEnv({BELLROOT_SAVE_RULES:"log"}).mode,"log");
 assert.equal(saveRulesFromEnv({BELLROOT_SAVE_IMPORT_UNTIL:"2027-02-01"}).importUntil,Date.parse("2027-02-01"));
 assert.throws(()=>saveRulesFromEnv({BELLROOT_SAVE_IMPORT_UNTIL:"soon"}),/IMPORT_UNTIL/);
});

function repository(options){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","002_character_saves.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join(String.fromCharCode(10))
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();
 return createWorldRepository(new Pool(),options);
}
function open(url){return new Promise((resolve,reject)=>{const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)})}
function inbox(ws){
 const seen=[];ws.on("message",raw=>{try{seen.push(JSON.parse(String(raw)))}catch{}});
 return async p=>{const till=Date.now()+4000;while(Date.now()<till){const at=seen.findIndex(p);if(at>=0)return seen.splice(at,1)[0];await new Promise(done=>setTimeout(done,15))}throw Error("missing event")};
}

test("a guest who adds an email keeps the same hero, and an edited save is refused",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository({saveRules:{mode:"enforce",importUntil:null}});
 // Supabase keeps the user id when a guest adds an email; only the claims change.
 const verifier={verifyToken:async token=>({issuer:"https://id.example.test",subject:token.split(":")[0],expiresAt:Math.floor(Date.now()/1000)+60})};
 let app;const sockets=[];
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey:"test-server-long-signer-for-save-rules",oidcVerifier:verifier,worldRepository:repo});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  const enter=async token=>{
   const ws=await open(base);sockets.push(ws);const wait=inbox(ws),send=m=>ws.send(JSON.stringify(m));
   send({type:"join",name:"SaveFrog",class_id:"bow",oidc_token:token});
   let character=(await wait(m=>m.type==="account_ready")).characters[0];
   if(!character){send({type:"character_create",handle:"SaveFrog",calling:"bow"});character=(await wait(m=>m.type==="character_created")).character}
   send({type:"character_select",character_id:character.character_id});await wait(m=>m.type==="character_selected");
   return {ws,wait,send,id:character.character_id};
  };
  const blob=JSON.stringify(save(3,{coins:40}));
  const guest=await enter("player-1:anonymous");
  guest.send({type:"save_put",data:blob,base_revision:0});await guest.wait(m=>m.type==="save_ok");
  guest.ws.close();await new Promise(done=>setTimeout(done,300));
  const upgraded=await enter("player-1:frog@example.test");
  assert.equal(upgraded.id,guest.id);
  upgraded.send({type:"save_get"});
  assert.equal((await upgraded.wait(m=>m.type==="save_state")).data,blob);
  upgraded.send({type:"save_put",data:JSON.stringify(save(3,{coins:5000000})),base_revision:1});
  const refused=await upgraded.wait(m=>m.type==="save_rejected");
  assert.deepEqual([refused.reason,refused.revision],["wealth_jump",1]);
  upgraded.send({type:"save_get"});
  assert.equal((await upgraded.wait(m=>m.type==="save_state")).data,blob);
 }finally{
  for(const ws of sockets)ws.terminate();
  if(app)await app.close();
  await repo.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
