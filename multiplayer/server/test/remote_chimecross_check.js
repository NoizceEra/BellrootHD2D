"use strict";
// Real two-client opt-in Chimecross authored-wall acceptance. No account data,
// progression mutations, or local gameplay saves. Run manually after deployment.
const {WebSocket}=require("ws");
const ENDPOINT=process.env.BELLROOT_WORLD_ENDPOINT||"wss://bellroot-coop-alpha.onrender.com/world";
async function open(){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(ENDPOINT,{origin:"https://www.bellroot.fun",handshakeTimeout:65000});
 ws.once("open",()=>resolve(ws));ws.once("error",reject);
});}
function inbox(ws){
 const history=[];ws.on("message",raw=>{try{history.push(JSON.parse(String(raw)))}catch{}});
 return {history,wait:async fn=>{
  const deadline=Date.now()+11000;
  while(Date.now()<deadline){const found=history.find(fn);if(found)return found;await new Promise(r=>setTimeout(r,25))}
  throw Error("Timed out awaiting world state: "+JSON.stringify(history.slice(-3)));
 }};
}
async function drive(ws,axis,ms,seqStart){
 let seq=seqStart,end=Date.now()+ms;
 while(Date.now()<end){
  ws.send(JSON.stringify({type:"input",seq:seq++,dx:axis[0],dz:axis[1]}));
  await new Promise(r=>setTimeout(r,120));
 }
 ws.send(JSON.stringify({type:"input",seq:seq++,dx:0,dz:0}));
 await new Promise(r=>setTimeout(r,160));
 return seq;
}
(async()=>{
 let gate,stone;
 try{
  gate=await open();stone=await open();
  const ga=inbox(gate),sa=inbox(stone);
  gate.send(JSON.stringify({type:"join",name:"QA_OrchardGate",class_id:"bow",movement_protocol:"input_v1"}));
  stone.send(JSON.stringify({type:"join",name:"QA_StoneWall",class_id:"sage",movement_protocol:"input_v1"}));
  const gw=await ga.wait(m=>m.type==="welcome"),sw=await sa.wait(m=>m.type==="welcome");
  if(gw.movement_protocol!=="input_v1"||sw.movement_protocol!=="input_v1")throw Error("Server-owned movement unavailable");
  await drive(gate,[1,0],1400,1);
  const through=ga.history.filter(m=>m.type==="position_ack").at(-1);
  if(!through||through.x<4.35)throw Error("Authored Orchard Gate closed: "+JSON.stringify(through));
  let seq=await drive(stone,[0,1],1600,1);
  seq=await drive(stone,[1,0],1500,seq);
  const blocked=sa.history.filter(m=>m.type==="position_ack").at(-1);
  if(!blocked||blocked.x>4.1-0.25+0.04||blocked.z<5.2)
    throw Error("Authored east stone wall breached: "+JSON.stringify(blocked));
  await sa.wait(m=>m.type==="player_move"&&m.id===gw.id&&m.x>4.35);
  console.log("LIVE_CHIMECROSS_COLLISION_PASS",JSON.stringify({
   endpoint:ENDPOINT,gateX:through.x,solidWallX:blocked.x,solidWallZ:blocked.z,peerVisible:true
  }));
 }finally{if(gate)gate.terminate();if(stone)stone.terminate()}
})().catch(err=>{console.error("LIVE_CHIMECROSS_COLLISION_FAIL",err.message);process.exitCode=1});
