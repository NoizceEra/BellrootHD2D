"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const http=require("node:http");
const {WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
async function firstReply(requireAccount){
 const server=http.createServer();
 const world=startWorldPresence({server,enabled:true,requireAccount,signingKey:"isolated-test-signing-key-that-is-long-enough-for-hmac"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const ws=new WebSocket("ws://127.0.0.1:"+server.address().port+"/world");
 try{
  await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});
  const reply=new Promise(r=>ws.once("message",raw=>r(JSON.parse(String(raw)))));
  ws.send(JSON.stringify({type:"join",name:"Visitor",class_id:"bow",map:"chimecross"}));
  return await reply;
 }finally{ws.terminate();await world.close();server.close()}
}
test("guests still join by default; an account-required world refuses them",async()=>{
 assert.equal((await firstReply(false)).type,"welcome");
 assert.deepEqual(await firstReply(true),{type:"error",code:"account_required"});
});
