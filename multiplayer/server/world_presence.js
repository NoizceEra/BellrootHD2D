"use strict";
// Public world-presence layer: real players appear in Bellroot's overworld.
// This is NOT an authoritative combat, inventory, or persistent account service.
const { randomUUID } = require("node:crypto");
const { WebSocketServer, WebSocket } = require("ws");
const MAX_CONNECTIONS = 24;
const MAX_PAYLOAD = 512;
const MAX_COORD = 5000;
const MAX_SPEED = 24; // max display travel distance / sec; teleport on map changes not supported yet
function within(value){return typeof value==="number" && Number.isFinite(value)&&Math.abs(value)<=MAX_COORD}
function normalizeName(name){
 if(typeof name!=="string") return null;
 const trimmed=name.trim();
 return /^[a-zA-Z0-9 _-]{2,20}$/.test(trimmed)?trimmed:null;
}
function startWorldPresence({server,allowedOrigins=new Set(),enabled=false}){
 const peers=new Map();
 const wss=new WebSocketServer({noServer:true,maxPayload:MAX_PAYLOAD,perMessageDeflate:false,verifyClient(info,done){
  if(!enabled)return done(false,503,"Shared world unavailable");
  if(peers.size>=MAX_CONNECTIONS)return done(false,503,"Shared world capacity");
  if(allowedOrigins.size && (!info.origin||!allowedOrigins.has(info.origin)))return done(false,403,"Origin not allowed");
  done(true);
 }});
 function emit(ws,object){if(ws.readyState===WebSocket.OPEN)ws.send(JSON.stringify(object))}
 function players(){return [...peers.values()].filter(x=>x.joined).map(x=>({id:x.id,name:x.name,class_id:x.classId,x:x.x,z:x.z}))}
 function broadcast(object,except){
  for(const [ws,peer] of peers)if(peer.joined&&ws!==except)emit(ws,object);
 }
 wss.on("connection",ws=>{
  const peer={id:randomUUID(),joined:false,name:"",classId:"bellstaff",x:0,z:0,lastMove:0,lastMessage:0,rate:0,rateStart:Date.now()};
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
    const name=normalizeName(msg.name),cls=msg.class_id;
    if(!name||!["bellstaff","bow","blades","hammer","windhook","sage"].includes(cls)){
     emit(ws,{type:"error",code:"invalid_identity"});return;
    }
    peer.joined=true;peer.name=name;peer.classId=cls;
    emit(ws,{type:"welcome",id:peer.id,capacity:MAX_CONNECTIONS,players:players(),features:["presence"]});
    broadcast({type:"player_join",player:{id:peer.id,name:peer.name,class_id:peer.classId,x:0,z:0}},ws);
    return;
   }
   if(msg.type==="position"){
    if(now-peer.lastMessage<90)return;
    peer.lastMessage=now;
    if(!within(msg.x)||!within(msg.z))return;
    if(peer.lastMove){
     const distance=Math.hypot(msg.x-peer.x,msg.z-peer.z);
     if(distance>MAX_SPEED*Math.max(.1,(now-peer.lastMove)/1000)+2){emit(ws,{type:"error",code:"movement_out_of_bounds"});return}
    }
    peer.x=msg.x;peer.z=msg.z;peer.lastMove=now;
    broadcast({type:"player_move",id:peer.id,x:peer.x,z:peer.z},ws);
   }
  });
  ws.on("close",()=>{clearTimeout(timeout);peers.delete(ws);if(peer.joined)broadcast({type:"player_leave",id:peer.id})});
  ws.on("error",()=>{});
 });
 return {wss,close:async()=>{for(const ws of wss.clients)ws.terminate();await new Promise(resolve=>wss.close(resolve))}};
}
module.exports={startWorldPresence,normalizeName};
