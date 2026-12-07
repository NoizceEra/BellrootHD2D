"use strict";
// Bellroot shared world: opt-in server-owned locomotion, compatible with
// older client position packets until the web release is verified.
// NOT authoritative for game combat, inventory, quests, or durable accounts.
const { randomUUID,createHmac }=require("node:crypto");
const { WebSocketServer,WebSocket }=require("ws");
const { issueGuest,resumeGuest }=require("./guest_identity");
const { TICK_MS,SPAWN,normalizeIntent,advance }=require("./world_movement");
const CAPACITY=24, MAX_PAYLOAD=9216, MAX_COORD=5000, MAX_SPEED=24;
const CLASSES=new Set(["bellstaff","bow","blades","hammer","windhook","sage"]);
const AOI_RADIUS=28, AOI_EXIT=34;
function validCoord(v){return typeof v==="number"&&Number.isFinite(v)&&Math.abs(v)<=MAX_COORD}
function normalizeName(value){if(typeof value!=="string")return null;const name=value.trim();return /^[a-zA-Z0-9 _-]{2,20}$/.test(name)?name:null}
function startWorldPresence({server,allowedOrigins=new Set(),enabled=false,signingKey="",oidcVerifier=null}){
 const peers=new Map();
 const canResume=typeof signingKey==="string"&&signingKey.length>=32;
 const wss=new WebSocketServer({noServer:true,maxPayload:MAX_PAYLOAD,perMessageDeflate:false,verifyClient(info,done){
  if(!enabled)return done(false,503,"Shared world unavailable");
  if(peers.size>=CAPACITY)return done(false,503,"Shared world capacity");
  if(allowedOrigins.size&&(!info.origin||!allowedOrigins.has(info.origin)))return done(false,403,"Origin not allowed");
  done(true);
 }});
 function emit(ws,msg){if(ws.readyState===WebSocket.OPEN)ws.send(JSON.stringify(msg))}
 function summary(p){return {id:p.id,name:p.name,class_id:p.classId,x:p.x,z:p.z}}
 function near(a,b,radius=AOI_RADIUS){return Math.hypot(a.x-b.x,a.z-b.z)<=radius}
 function occupants(of){return [...peers.values()].filter(p=>p.joined&&p!==of&&near(of,p)).map(summary)}
 function syncAOI(ws,peer){
  if(!peer.joined)return;
  for(const [otherWs,other] of peers){
   if(!other.joined||other===peer)continue;
   const otherVisible=other.visible.has(peer.id);
   const peerVisible=peer.visible.has(other.id);
   const distance=Math.hypot(peer.x-other.x,peer.z-other.z);
   const showOther=distance<=(peerVisible?AOI_EXIT:AOI_RADIUS);
   if(showOther&&!peerVisible){peer.visible.add(other.id);emit(ws,{type:"player_join",player:summary(other)})}
   else if(!showOther&&peerVisible){peer.visible.delete(other.id);emit(ws,{type:"player_leave",id:other.id})}
   if(showOther&&!otherVisible){other.visible.add(peer.id);emit(otherWs,{type:"player_join",player:summary(peer)})}
   else if(!showOther&&otherVisible){other.visible.delete(peer.id);emit(otherWs,{type:"player_leave",id:peer.id})}
  }
 }
 function moveNotice(ws,peer){
  syncAOI(ws,peer);
  for(const [otherWs,other]of peers)if(other.joined&&other!==peer&&other.visible.has(peer.id)){
   emit(otherWs,{type:"player_move",id:peer.id,x:peer.x,z:peer.z});
  }
 }
 let lastTick=Date.now();
 const ticker=setInterval(()=>{
  const now=Date.now(),elapsed=Math.min(150,now-lastTick);lastTick=now;
  for(const [ws,peer] of peers){
   if(!peer.joined||peer.mode!=="input_v1")continue;
   if(advance(peer,elapsed,now))moveNotice(ws,peer);
   // The owner sees server coordinates for correction even while idle.
   if(ws.readyState===WebSocket.OPEN)emit(ws,{type:"position_ack",seq:peer.seq,x:peer.x,z:peer.z});
  }
 },TICK_MS);
 ticker.unref();
 wss.on("connection",ws=>{
  const peer={id:null,joined:false,name:"",classId:"bellstaff",x:SPAWN.x,z:SPAWN.z,
   mode:"legacy",seq:-1,dx:0,dz:0,lastIntentAt:0,lastMove:0,lastMessage:0,
   rate:0,rateStart:Date.now(),visible:new Set(),joining:false};
  peers.set(ws,peer);
  const timeout=setTimeout(()=>{if(!peer.joined)ws.close(1008,"Join timeout")},10000);
  timeout.unref();
  ws.on("message",async raw=>{
   const now=Date.now();
   if(now-peer.rateStart>=1000){peer.rate=0;peer.rateStart=now}
   if(++peer.rate>15){ws.close(1008,"Rate limited");return}
   let msg;try{msg=JSON.parse(String(raw))}catch{return}
   if(!msg||typeof msg!=="object"||Array.isArray(msg))return;
   if(!peer.joined){
    if(msg.type!=="join"||peer.joining)return;
    peer.joining=true;
    try {
    let authenticatedId=null;
    if(msg.oidc_token!==undefined){
     if(msg.session || !oidcVerifier || typeof msg.oidc_token!=="string"){
      emit(ws,{type:"error",code:"unauthorized"});return;
     }
     try {
      const claims=await oidcVerifier.verifyToken(msg.oidc_token);
      if(ws.readyState!==WebSocket.OPEN || !peers.has(ws))return;
      if(!canResume)throw Error("signing_key_unavailable");
      authenticatedId="acct_"+createHmac("sha256",signingKey)
       .update("bellroot-oidc-sub-v1:").update(claims.issuer).update("\\0")
       .update(claims.subject).digest("hex").slice(0,32);
      if([...peers.values()].some(p=>p!==peer&&p.joined&&p.id===authenticatedId)){
       emit(ws,{type:"error",code:"already_online"});return;
      }
     }catch{emit(ws,{type:"error",code:"unauthorized"});return;}
    }
    let resumed=null;
    if(msg.session!==undefined&&msg.session!==null&&msg.session!==""){
     resumed=resumeGuest(msg.session,signingKey,now);
     if(!resumed){emit(ws,{type:"error",code:"invalid_session"});return}
     if([...peers.values()].some(p=>p!==peer&&p.joined&&p.id===resumed.id)){
      emit(ws,{type:"error",code:"already_online"});return;
     }
    }
    const name=resumed?.name||normalizeName(msg.name),classId=resumed?.classId||msg.class_id;
    if(!name||!CLASSES.has(classId)){emit(ws,{type:"error",code:"invalid_identity"});return}
    peer.joined=true;peer.id=authenticatedId||resumed?.id||randomUUID();peer.name=name;peer.classId=classId;
    peer.mode=msg.movement_protocol==="input_v1"?"input_v1":"legacy";
    const token=canResume&&!authenticatedId?issueGuest({id:peer.id,name,classId,now},signingKey):null;
    const welcome={type:"welcome",id:peer.id,capacity:CAPACITY,players:[summary(peer),...occupants(peer)],
      features:["presence","input_movement_v1","nearby_presence_v1",...(oidcVerifier?["oidc_identity_v1"]:[])],
      movement_protocol:peer.mode,spawn:{x:peer.x,z:peer.z}};
    if(token)welcome.guest_session=token;
    emit(ws,welcome);
    // Only nearby players are announced, and never their private session.
    syncAOI(ws,peer);
    return;
    } finally {peer.joining=false;}
   }
   if(peer.mode==="input_v1"){
    if(msg.type==="position"){emit(ws,{type:"error",code:"input_required"});return}
    if(msg.type==="input"){
     const input=normalizeIntent(msg);
     if(!input){emit(ws,{type:"error",code:"invalid_input"});return}
     if(input.seq<=peer.seq)return;
     peer.seq=input.seq;peer.dx=input.dx;peer.dz=input.dz;peer.lastIntentAt=now;
    }
    return;
   }
   if(msg.type==="position"){
    if(now-peer.lastMessage<90)return;
    peer.lastMessage=now;
    if(!validCoord(msg.x)||!validCoord(msg.z))return;
    if(peer.lastMove){
     const distance=Math.hypot(msg.x-peer.x,msg.z-peer.z);
     if(distance>MAX_SPEED*Math.max(.1,(now-peer.lastMove)/1000)+2){
      emit(ws,{type:"error",code:"movement_out_of_bounds"});return;
     }
    }
    peer.x=msg.x;peer.z=msg.z;peer.lastMove=now;moveNotice(ws,peer);
   }
  });
  ws.on("close",()=>{
   clearTimeout(timeout);peers.delete(ws);
   if(peer.joined)for(const [otherWs,other]of peers)if(other.visible.delete(peer.id))
    emit(otherWs,{type:"player_leave",id:peer.id});
  });
  ws.on("error",()=>{});
 });
 return {wss,close:async()=>{clearInterval(ticker);for(const ws of wss.clients)ws.terminate();await new Promise(resolve=>wss.close(resolve))}};
}
module.exports={startWorldPresence,normalizeName};
