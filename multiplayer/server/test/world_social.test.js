"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");
const {sanitizeMessage}=require("../world_social");
function connect(url){return new Promise((resolve,reject)=>{const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)})}
function inbox(ws){const messages=[];ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});return async pred=>{const end=Date.now()+2500;while(Date.now()<end){const event=messages.find(pred);if(event)return event;await new Promise(r=>setTimeout(r,15))}throw Error(JSON.stringify(messages.slice(-6)))}}
test("world chat sanitizer rejects control, links, long and non-text",()=>{
 assert.equal(sanitizeMessage("<hello>"),"<hello>");
 assert.equal(sanitizeMessage("hello\u200b world"),"hello world");
 for(const value of ["","  ","http://evil.example","www.evil.example","x".repeat(181),42,{}])assert.equal(sanitizeMessage(value),null);
});
test("two public players exchange world and nearby chat; cooldown, origin history and anti-forgery",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,c;
 try{
  app=createApp({host:"127.0.0.1",port:0});const port=(await app.start()).port,url="ws://127.0.0.1:"+port+"/world";
  a=await connect(url);b=await connect(url);
  const wa=inbox(a),wb=inbox(b);
  a.send(JSON.stringify({type:"join",name:"Moss_A",class_id:"bow"}));
  const welcome=await wa(m=>m.type==="welcome");assert(welcome.features.includes("world_chat_v1"));
  b.send(JSON.stringify({type:"join",name:"Fern_B",class_id:"sage"}));
  await wb(m=>m.type==="welcome");
  a.send(JSON.stringify({type:"chat",channel:"world",text:"Hello from Chimecross!",id:"spoof",name:"Admin"}));
  const msg=await wb(m=>m.type==="chat"&&m.text==="Hello from Chimecross!");
  assert.equal(msg.name,"Moss_A");assert.equal(msg.id,welcome.id);assert.equal(msg.channel,"world");
  a.send(JSON.stringify({type:"chat",channel:"world",text:"Too soon"}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="chat_cooldown")).code,"chat_cooldown");
  c=await connect(url);const wc=inbox(c);
  c.send(JSON.stringify({type:"join",name:"Otter_C",class_id:"hammer"}));
  await wc(m=>m.type==="welcome");
  const history=await wc(m=>m.type==="chat_history");
  assert(history.messages.some(m=>m.text==="Hello from Chimecross!"));
  assert(!JSON.stringify(history).includes("Too soon"));
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
