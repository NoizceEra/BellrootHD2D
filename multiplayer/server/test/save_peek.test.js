"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");

const wait=(ws,type)=>new Promise((resolve,reject)=>{
 const t=setTimeout(()=>reject(Error("timeout "+type)),4000);
 ws.on("message",raw=>{const m=JSON.parse(raw);if(m.type===type){clearTimeout(t);resolve(m)}});
});

test("save_peek returns the account's hero and never seats the caller",async t=>{
 const saves={a:{data:'{"level":2}'},b:{data:'{"level":9}'}};
 const repository={
  ensureAccount:async(issuer,subject)=>subject,
  listCharacters:async account=>account==="returning"?[{character_id:"a",handle:"First"},{character_id:"b",handle:"Second"}]:[],
  getSave:async(account,id)=>saves[id]
 };
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const app=createApp({port:0,host:"127.0.0.1",signingKey:"k".repeat(48),worldRepository:repository,
  oidcVerifier:{verifyToken:async token=>({issuer:"https://id.test",subject:token,expiresAt:Date.now()+60000})}});
 const address=await app.start();
 t.after(()=>app.close());
 const peek=async(token,name)=>{
  const ws=new WebSocket("ws://127.0.0.1:"+address.port+"/world");
  const seen=[];ws.on("message",raw=>seen.push(JSON.parse(raw).type));
  await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});
  const reply=wait(ws,"save_peek"),closed=new Promise(r=>ws.once("close",r));
  ws.send(JSON.stringify({type:"join",save_peek:true,name,oidc_token:token}));
  const out=await reply;await closed;
  assert.deepEqual(seen,["save_peek"]);
  return out.data;
 };
 assert.equal(await peek("returning","second"),saves.b.data);
 assert.equal(await peek("returning","Stranger"),saves.a.data);
 assert.equal(await peek("newcomer","Stranger"),null);
});
