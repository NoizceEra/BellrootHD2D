"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");
const signingKey="isolated-test-signing-key-that-is-long-enough-for-hmac";
function open(url){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject);
});}
function inbox(ws){
 const messages=[];ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return async pred=>{
  const until=Date.now()+3000;
  while(Date.now()<until){
   const found=messages.find(pred);if(found)return found;
   await new Promise(r=>setTimeout(r,20));
  }
  throw Error("Expected event not seen: "+JSON.stringify(messages.slice(-5)));
 };
}
test("optional signed-provider identity is stable, private and cannot be forged by nickname",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const verifier={verifyToken:async token=>{
  if(token!=="valid-provider-token")throw Error("invalid");
  return {issuer:"https://login.example.test",subject:"user123",expiresAt:Math.floor(Date.now()/1000)+300};
 }};
 let app,a,b,c;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,oidcVerifier:verifier});
  const port=(await app.start()).port,url="ws://127.0.0.1:"+port+"/world";
  a=await open(url);const wa=inbox(a);
  a.send(JSON.stringify({type:"join",name:"FernUser",class_id:"bow",oidc_token:"valid-provider-token"}));
  const welcome=await wa(m=>m.type==="welcome");
  assert.match(welcome.id,/^acct_[0-9a-f]{32}$/);
  assert(!("guest_session" in welcome));
  assert(welcome.features.includes("oidc_identity_v1"));
  b=await open(url);const wb=inbox(b);
  b.send(JSON.stringify({type:"join",name:"Pretender",class_id:"bow",oidc_token:"forged"}));
  assert.equal((await wb(m=>m.type==="error")).code,"unauthorized");
  b.terminate();b=null;
  c=await open(url);const wc=inbox(c);
  c.send(JSON.stringify({type:"join",name:"FernUser",class_id:"bow"}));
  const spoof=await wc(m=>m.type==="welcome");
  assert.notEqual(spoof.id,welcome.id);
  a.close();
  await wc(m=>m.type==="player_leave"&&m.id===welcome.id);
  const b2=await open(url);b=b2;const wb2=inbox(b);
  b.send(JSON.stringify({type:"join",name:"NewDisplay",class_id:"sage",oidc_token:"valid-provider-token"}));
  const resumed=await wb2(m=>m.type==="welcome");
  assert.equal(resumed.id,welcome.id);
  assert(!("guest_session" in resumed));
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
test("partial account configuration fails closed rather than silently enabling auth",()=>{
 const previous={issuer:process.env.BELLROOT_OIDC_ISSUER,audience:process.env.BELLROOT_OIDC_AUDIENCE,jwks:process.env.BELLROOT_OIDC_JWKS_URL};
 try{
  process.env.BELLROOT_OIDC_ISSUER="https://auth.example.test";
  delete process.env.BELLROOT_OIDC_AUDIENCE;
  delete process.env.BELLROOT_OIDC_JWKS_URL;
  assert.throws(()=>createApp({port:0,host:"127.0.0.1"}),/OIDC configuration must specify/);
 }finally{
  for(const [key,val]of [["BELLROOT_OIDC_ISSUER",previous.issuer],["BELLROOT_OIDC_AUDIENCE",previous.audience],["BELLROOT_OIDC_JWKS_URL",previous.jwks]]){
   if(val===undefined)delete process.env[key];else process.env[key]=val;
  }
 }
});
