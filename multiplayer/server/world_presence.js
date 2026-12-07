"use strict";
// Experimental guest presence in Bellroot's real overworld. This remains
// visual presence, NOT shared combat/quests/saves or an account system.
const { randomUUID } = require("node:crypto");
const { WebSocketServer, WebSocket } = require("ws");
const { issueGuest, resumeGuest } = require("./guest_identity");
const MAX_CONNECTIONS = 24, MAX_PAYLOAD = 2048, MAX_COORD = 5000, MAX_SPEED = 24;
const CLASSES = new Set(["bellstaff","bow","blades","hammer","windhook","sage"]);
function within(v){return typeof v==="number"&&Number.isFinite(v)&&Math.abs(v)<=MAX_COORD}
function normalizeName(name){
 if(typeof name!=="string")return null;
 const n=name.trim();return /^[a-zA-Z0-9 _-]{2,20}$/.test(n)?n:null;
}
function startWorldPresence({server,allowedOrigins=new Set(),enabled=false,signingKey=""}){
 const peers=new Map();
 // The public session token is signed using domain-separated HMAC, never
 // accepted as game authority and never broadcast to other clients.
 const canResume=typeof signingKey==="string"&&signingKey.length>=32;
 const wss=new WebSocketServer({noServer:true,maxPayload:MAX_PAYLOAD,perMessageDeflate:false,verifyClient(info,done){
  if(!enabled)return done(false,503,"Shared world unavailable");
  if(peers.size>=MAX_CONNECTIONS)return done(false,503,"Shared world capacity");
  if(allowedOrigins.size&&(!info.origin||!allowedOrigins.has(info.origin)))return done(false,403,"Origin not allowed");
  done(true);
 }});
 function emit(ws,msg){if(ws.readyState===WebSocket.OPEN)ws.send(JSON.stringify(msg))}
 function summary(p){return {id:p.id,name:p.name,class_id:p.classId,x:p.x,z:p.z}}
 function players(){return [...peers.values()].filter(p=>p.joined).map(summary)}
 function broadcast(msg,except){for(const [ws,p] of peers)if(p.joined&&ws!==except)emit(ws,msg)}
 wss.on("connection",ws=>{
  const peer={id:null,joined:false,name:"",classId:"bellstaff",x:0,z:0,
    lastMove:0,lastMessage:0,rate:0,rateStart:Date.now()};
  peers.set(ws,peer);
  const timeout=setTimeout(()=>{if(!peer.joined)ws.close(1008,"Join timeout")},10000);
  timeout.unref();
  ws.on("message",raw=>{
   const now=Date.now();
   if(now-peer.rateStart>=1000){peer.rate=0;peer.rateStart=now}
   if(++peer.rate>15){ws.close(1008,"Rate limited");return}
   let msg;try{msg=JSON.parse(String(raw))}catch{return}
   if(!msg||typeof msg!=="object"||Array.isArray(msg))return;
   if(!peer.joined){
    if(msg.type!=="join")return;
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
    peer.joined=true;
    peer.id=resumed?.id||randomUUID();
    peer.name=name;peer.classId=classId;
    const guestToken=canResume?issueGuest({id:peer.id,name:peer.name,classId,now},signingKey):null;
    const welcome={type:"welcome",id:peer.id,capacity:MAX_CONNECTIONS,players:players(),features:["presence"]};
    if(guestToken)welcome.guest_session=guestToken; // private to the joining client
    emit(ws,welcome);
    broadcast({type:"player_join",player:summary(peer)},ws);
    return;
   }
   if(msg.type==="position"){
    if(now-peer.lastMessage<90)return;
    peer.lastMessage=now;
    if(!within(msg.x)||!within(msg.z))return;
    if(peer.lastMove){
     const distance=Math.hypot(msg.x-peer.x,msg.z-peer.z);
     if(distance>MAX_SPEED*Math.max(.1,(now-peer.lastMove)/1000)+2){
      emit(ws,{type:"error",code:"movement_out_of_bounds"});return;
     }
    }
    peer.x=msg.x;peer.z=msg.z;peer.lastMove=now;
    broadcast({type:"player_move",id:peer.id,x:peer.x,z:peer.z},ws);
   }
  });
  ws.on("close",()=>{
   clearTimeout(timeout);peers.delete(ws);
   if(peer.joined)broadcast({type:"player_leave",id:peer.id});
  });
  ws.on("error",()=>{});
 });
 return {wss,close:async()=>{for(const ws of wss.clients)ws.terminate();await new Promise(resolve=>wss.close(resolve))}};
}
module.exports={startWorldPresence,normalizeName};
