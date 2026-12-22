"use strict";
// Cooldown parity: chat_mute toggle, save_get, and character
// create/select were the last DB-backed packets with only an
// in-flight mutex. Stock-client flows must never trip the new gates:
// create retries on handle_taken (max 4) then select, save_get right
// after select and right after save_conflict, no-op mute acks.
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path");
const {createApp}=require("../index");
const {createWorldRepository}=require("../world_repository");
const {createWorldSocial,MUTE_COOLDOWN_MS}=require("../world_social");
const signingKey="test-server-long-signer-for-cooldown-parity";

test("chat_mute toggle cools down, no-op ack is free",()=>{
 let now=100000;const a={},b={},seen=[];
 const alice={id:"a",name:"Alice",joined:true,characterId:"char-a",x:0,z:0,accountId:"acct-a"};
 const bob={id:"b",name:"Bob",joined:true,characterId:"char-b",x:0,z:0,accountId:"acct-b"};
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),
  peers:new Map([[a,alice],[b,bob]]),near:()=>true,clock:()=>now});
 const last=()=>seen.at(-1).msg;
 social.handle(b,bob,{type:"chat_mute",target_id:"a"});
 assert.deepEqual(last(),{type:"chat_mute_ack",id:"a",muted:true});
 // No-op re-mute inside the cooldown acks free, spends nothing.
 social.handle(b,bob,{type:"chat_mute",target_id:"a"});
 assert.deepEqual(last(),{type:"chat_mute_ack",id:"a",muted:true});
 // A real toggle inside the cooldown is refused, state unchanged.
 social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 assert.equal(last().code,"mute_cooldown");
 assert(bob.muted.has("a")&&bob.mutedAccounts.has("acct-a"));
 now+=MUTE_COOLDOWN_MS;
 social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 assert.deepEqual(last(),{type:"chat_mute_ack",id:"a",muted:false});
 assert(!bob.muted.has("a")&&!bob.mutedAccounts.has("acct-a"));
 // Reconnect shape: durable account mute loaded, session set empty.
 // Unmute is a real change (clears the account set), not a free no-op.
 bob.mutedAccounts.add("acct-a");
 social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 assert.equal(last().code,"mute_cooldown","reconnect unmute must not ack as no-op");
 now+=MUTE_COOLDOWN_MS;
 social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 assert.deepEqual(last(),{type:"chat_mute_ack",id:"a",muted:false});
 assert(!bob.mutedAccounts.has("acct-a"));
});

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
 const wait=async p=>{const till=Date.now()+4000;while(Date.now()<till){const r=seen.find(p);if(r)return r;await new Promise(done=>setTimeout(done,10))}throw Error("missing event")};
 return {seen,wait};
}

test("save_get and character packets are rate gated without breaking stock flows",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();
 let muteWrites=0;
 repo.social={ready:async()=>false,setMute:async()=>{muteWrites++;return true}};
 const verifier={verifyToken:async token=>({issuer:"https://id.example.test",subject:token,expiresAt:Math.floor(Date.now()/1000)+60})};
 let app;const sockets=[];
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,oidcVerifier:verifier,worldRepository:repo});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  const join=async(name,token)=>{
   const ws=await open(base);sockets.push(ws);const box=inbox(ws);
   ws.send(JSON.stringify({type:"join",name,class_id:"bow",oidc_token:token}));
   const welcome=await box.wait(m=>m.type==="welcome");
   await box.wait(m=>m.type==="account_ready");
   ws.send(JSON.stringify({type:"character_create",handle:name,calling:"bow"}));
   const created=await box.wait(m=>m.type==="character_created");
   ws.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
   await box.wait(m=>m.type==="character_selected");
   return {ws,...box,welcome,characterId:created.character.character_id};
  };
  const alpha=await join("CoolFrog","cooler");
  await new Promise(done=>setTimeout(done,100));
  // Same-character re-select is a legitimate refresh, not gated
  // beyond the attempt window (counted below).
  alpha.ws.send(JSON.stringify({type:"character_select",character_id:alpha.characterId}));
  await alpha.wait(m=>m.type==="character_selected"&&
   alpha.seen.filter(x=>x.type==="character_selected").length>=2);
  await new Promise(done=>setTimeout(done,100));
  // save_get right after select is the stock flow: allowed once,
  // then a sequential read loop is rate limited.
  alpha.ws.send(JSON.stringify({type:"save_get"}));
  await alpha.wait(m=>m.type==="save_state");
  await new Promise(done=>setTimeout(done,100));
  alpha.ws.send(JSON.stringify({type:"save_get"}));
  await alpha.wait(m=>m.type==="error"&&m.code==="save_rate_limited");
  // save_conflict re-arms the stock re-read immediately.
  const blob=JSON.stringify({class:"bow",level:3,xp:10,flags:{coins:4},pos:[0,0]});
  alpha.ws.send(JSON.stringify({type:"save_put",data:blob,base_revision:5}));
  await alpha.wait(m=>m.type==="save_conflict");
  alpha.ws.send(JSON.stringify({type:"save_get"}));
  await alpha.wait(m=>m.type==="save_state"&&m.revision===0);
  // Mute toggle persists once; the no-op repeat writes nothing.
  const beta=await join("MuteFrog","muter");
  alpha.ws.send(JSON.stringify({type:"chat_mute",target_id:beta.welcome.id}));
  await alpha.wait(m=>m.type==="chat_mute_ack"&&m.muted===true);
  alpha.ws.send(JSON.stringify({type:"chat_mute",target_id:beta.welcome.id}));
  await new Promise(done=>setTimeout(done,150));
  assert.equal(alpha.seen.filter(m=>m.type==="chat_mute_ack").length,2);
  assert.equal(muteWrites,1,"no-op mute fired a durable write");
  // Pace past the 15-packet/s socket rate window before the burst.
  await new Promise(done=>setTimeout(done,1100));
  // Character attempt window: create+select+re-select used 3 of 8; five invalid
  // creates fill it, the next attempt is cooled (stock retries max 4).
  for(let i=0;i<5;i++){
   alpha.ws.send(JSON.stringify({type:"character_create",handle:"SpamFrog"+i,calling:"nope"}));
   const till=Date.now()+4000;
   while(alpha.seen.filter(m=>m.type==="error"&&m.code==="invalid_character").length<i+1&&Date.now()<till)
    await new Promise(done=>setTimeout(done,10));
   await new Promise(done=>setTimeout(done,50));
  }
  assert.equal(alpha.seen.filter(m=>m.type==="error"&&m.code==="invalid_character").length,5,
   JSON.stringify(alpha.seen.filter(m=>m.type==="error").map(m=>m.code)));
  alpha.ws.send(JSON.stringify({type:"character_create",handle:"SpamFrogX",calling:"nope"}));
  await alpha.wait(m=>m.type==="error"&&m.code==="character_cooldown");
 }finally{
  for(const ws of sockets)ws.terminate();
  if(app)await app.close();
  await repo.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
