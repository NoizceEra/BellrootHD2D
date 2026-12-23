"use strict";
// Through the real presence router: a message type missing from its allow-list
// is silently dropped even when the handler's unit test passes.
const {test}=require("node:test");
const assert=require("node:assert/strict");
const http=require("node:http");
const {WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
test("chat_mode, set phrases, opt-in typing and party credit work end to end",async()=>{
 const server=http.createServer();
 const world=startWorldPresence({server,enabled:true,safeChat:true,signingKey:"isolated-test-signing-key-that-is-long-enough-for-hmac"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const open=async name=>{
  const ws=new WebSocket("ws://127.0.0.1:"+server.address().port+"/world"),got=[];
  ws.on("message",raw=>got.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});
  const send=async(msg,wait=250)=>{ws.send(JSON.stringify(msg));await sleep(wait)};
  await send({type:"join",name,class_id:"bow",map:"chimecross"},500);
  return {ws,got,send,of:type=>got.filter(m=>m.type===type),id:()=>got.find(m=>m.type==="welcome").id};
 };
 try{
  const a=await open("Ada"),b=await open("Bo");
  assert.equal(a.of("welcome")[0].safe_chat,true);
  await a.send({type:"chat_mode",free:false});
  assert.equal(a.of("chat_mode")[0].phrases.hello,"Hello!");
  await a.send({type:"chat",channel:"nearby",text:"typed"});
  assert.equal(a.of("error")[0].code,"chat_phrases_only");
  await a.send({type:"chat_mode",free:true});
  await b.send({type:"chat_mode",free:true});
  await a.send({type:"chat",channel:"nearby",text:"you shit"});
  assert.deepEqual(b.of("chat").map(m=>m.text),["you ****"]);
  await a.send({type:"party_invite",target_id:b.id()},500);
  await b.send({type:"party_accept",invite_id:b.of("party_invite")[0].invite_id},500);
  await a.send({type:"party_deed",kind:"imp",discord:false,aloft:false});
  assert.deepEqual(b.of("party_deed").map(m=>m.kind),["imp"]);
  a.ws.terminate();b.ws.terminate();
 }finally{await world.close();server.close()}
});
