"use strict";
// Manual only: verifies the deployed PUBLIC presence service, not game authority.
const {WebSocket}=require("ws");
const endpoint=process.env.BELLROOT_WORLD_ENDPOINT || "wss://bellroot-coop-alpha.onrender.com/world";
const origin="https://www.bellroot.fun";
async function open(){
 return await new Promise((resolve,reject)=>{
  const ws=new WebSocket(endpoint,{origin,handshakeTimeout:80000});
  ws.once("open",()=>resolve(ws));
  ws.once("error",reject);
 });
}
function inbox(ws){
 const events=[];ws.on("message",raw=>{try{events.push(JSON.parse(String(raw)))}catch{}});
 return async(predicate)=>{
  const start=Date.now();
  while(Date.now()-start<12000){
   const event=events.find(predicate);
   if(event)return event;
   await new Promise(r=>setTimeout(r,30));
  }
  throw Error("Expected presence event missing; got "+JSON.stringify(events.slice(-5)));
 };
}
(async()=>{
 let a,b,c;
 try{
  a=await open();b=await open();
  const waitA=inbox(a),waitB=inbox(b);
  a.send(JSON.stringify({type:"join",name:"QA_Moss",class_id:"bellstaff"}));
  const welcomeA=await waitA(m=>m.type==="welcome");
  b.send(JSON.stringify({type:"join",name:"QA_Fern",class_id:"bow"}));
  const welcomeB=await waitB(m=>m.type==="welcome");
  if(welcomeB.players.length<2)throw Error("Clients not co-located");
  a.send(JSON.stringify({type:"position",x:11,z:4}));
  const movement=await waitB(m=>m.type==="player_move"&&m.id===welcomeA.id&&m.x===11&&m.z===4);
  if(!movement)throw Error("No movement event");
  a.close(1000,"QA complete");
  await waitB(m=>m.type==="player_leave"&&m.id===welcomeA.id);
  if(typeof welcomeA.guest_session==="string"){
   c=await open();const waitC=inbox(c);
   c.send(JSON.stringify({type:"join",session:welcomeA.guest_session,name:"Spoof_Attempt",class_id:"hammer"}));
   const resumed=await waitC(m=>m.type==="welcome");
   if(resumed.id!==welcomeA.id)throw Error("Guest session did not retain ID");
   if(!resumed.players.some(p=>p.id===welcomeA.id&&p.name==="QA_Moss"))throw Error("Guest identity was forged on resume");
   console.log("LIVE_GUEST_RECONNECT_PASS",{sameId:true,tokenNotLogged:true});
  }else console.log("GUEST_RECONNECT_NOT_DEPLOYED");
  console.log("LIVE_SHARED_PRESENCE_PASS",JSON.stringify({endpoint,peers:welcomeB.players.length,position:[movement.x,movement.z]}));
 }finally{
  if(a)a.terminate();if(b)b.terminate();if(c)c.terminate();
 }
})().catch(e=>{console.error("LIVE_SHARED_PRESENCE_FAIL",e.message);process.exitCode=1});
