"use strict";
// Manual deployed SW03 transport smoke: direction input, authoritative ACK,
// nearby player visibility and rejection of client-coordinate teleporting.
const {WebSocket}=require("ws");
const url=process.env.BELLROOT_WORLD_ENDPOINT||"wss://bellroot-coop-alpha.onrender.com/world";
function connect(){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(url,{origin:"https://www.bellroot.fun",handshakeTimeout:80000});
 ws.once("open",()=>resolve(ws));ws.once("error",reject);
});}
function waitMessages(ws){
 const seen=[];ws.on("message",data=>{try{seen.push(JSON.parse(String(data)))}catch{}});
 return async (fn,ms=9000)=>{
  const until=Date.now()+ms;
  while(Date.now()<until){const evt=seen.find(fn);if(evt)return evt;await new Promise(r=>setTimeout(r,25))}
  throw Error("Missing expected event: "+JSON.stringify(seen.slice(-4)));
 };
}
(async()=>{
 let a,b;
 try{
  a=await connect();b=await connect();
  const wa=waitMessages(a),wb=waitMessages(b);
  a.send(JSON.stringify({type:"join",name:"QA_InputFrog",class_id:"bow",movement_protocol:"input_v1"}));
  const joinA=await wa(v=>v.type==="welcome");
  if(joinA.movement_protocol!=="input_v1")throw Error("New movement protocol not active");
  b.send(JSON.stringify({type:"join",name:"QA_Observer",class_id:"sage"}));
  const joinB=await wb(v=>v.type==="welcome");
  if(!joinB.players.some(p=>p.id===joinA.id))throw Error("Players not sharing area");
  a.send(JSON.stringify({type:"position",x:5000,z:5000}));
  await wa(v=>v.type==="error"&&v.code==="input_required");
  a.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  const ack=await wa(v=>v.type==="position_ack"&&v.seq===1&&v.x>0.6);
  const remote=await wb(v=>v.type==="player_move"&&v.id===joinA.id&&v.x>0.6);
  if(ack.x>4||ack.z!==1.8||remote.x>4)throw Error("Authoritative bounds violated");
  console.log("LIVE_WORLD_INPUT_PASS",JSON.stringify({mode:joinA.movement_protocol,ownerX:ack.x,observerX:remote.x,features:joinA.features}));
 }finally{if(a)a.terminate();if(b)b.terminate()}
})().catch(e=>{console.error("LIVE_WORLD_INPUT_FAIL",e.message);process.exitCode=1});
