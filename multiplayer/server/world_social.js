"use strict";
// Ephemeral world/nearby chat, self-mute and limited in-memory reports.
// No durable moderation evidence or moderation dashboard yet.
const CHANNELS=new Set(["world","nearby","party"]);
const REASONS=new Set(["spam","harassment","abuse","other"]);
const MAX_MESSAGE=180, HISTORY=30, COOLDOWN_MS=1800;
function sanitizeMessage(input){
 if(typeof input!=="string"||input.length>500)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_MESSAGE||/https?:\/\/|www\./i.test(content))return null;
 return content;
}
function createWorldSocial({send,peers,near,clock=Date.now,canReceive=p=>p.joined}){
 const history=[],reports=[];
 function idExists(id){return [...peers.values()].some(p=>p.joined&&p.id===id)}
 function handle(ws,peer,msg,blockedAccounts=new Set()){
  if(!peer.joined)return false;
  if(msg.type==="chat_mute"){
   if(typeof msg.target_id!=="string"||msg.target_id===peer.id||!idExists(msg.target_id)){
    send(ws,{type:"error",code:"invalid_target"});return true;
   }
   if(!peer.muted)peer.muted=new Set();
   if(msg.muted===false)peer.muted.delete(msg.target_id);
   else if(peer.muted.size<100)peer.muted.add(msg.target_id);
   else {send(ws,{type:"error",code:"mute_limit"});return true}
   send(ws,{type:"chat_mute_ack",id:msg.target_id,muted:peer.muted.has(msg.target_id)});
   return true;
  }
  if(msg.type==="chat_report"){
   if(typeof msg.target_id!=="string"||msg.target_id===peer.id||!idExists(msg.target_id)||!REASONS.has(msg.reason)){
    send(ws,{type:"error",code:"invalid_report"});return true;
   }
   const now=clock();
   if(!peer.reportWindow||now-peer.reportWindow>600000){peer.reportWindow=now;peer.reportCount=0}
   if(++peer.reportCount>5){send(ws,{type:"error",code:"report_rate_limited"});return true}
   reports.push({source_id:peer.id,target_id:msg.target_id,reason:msg.reason,at:now});
   if(reports.length>100)reports.shift();
   send(ws,{type:"chat_report_ack",target_id:msg.target_id});
   return true;
  }
  if(msg.type!=="chat")return false;
  const content=sanitizeMessage(msg.text),channel=msg.channel;
  if(!CHANNELS.has(channel)||!content){send(ws,{type:"error",code:"invalid_chat"});return true}
  if(channel==="party" && !peer.partyId){send(ws,{type:"error",code:"party_required"});return true}
  const now=clock();
  if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
  peer.lastChatAt=now;
  const event={type:"chat",channel,id:peer.id,name:peer.name,text:content,at:now};
  if(channel==="world"){history.push({event,accountId:peer.accountId||null});if(history.length>HISTORY)history.shift()}
  for(const [otherWs,other]of peers){
   if(!canReceive(other) || other.muted?.has(peer.id)||blockedAccounts.has(other.accountId))continue;
   if(channel==="nearby"&&!near(peer,other,22))continue;
   if(channel==="party"&&other.partyId!==peer.partyId)continue;
   send(otherWs,event);
  }
  return true;
 }
 function onJoin(ws,peer,blockedAccounts=new Set()){
  send(ws,{type:"chat_history",messages:history.filter(m=>!peer.muted?.has(m.event.id)&&!blockedAccounts.has(m.accountId)).slice(-15).map(m=>m.event)});
 }
 return {handle,onJoin,reportCount:()=>reports.length,sanitizeMessage};
}
module.exports={createWorldSocial,sanitizeMessage};
