"use strict";
// World/nearby/party chat with recipient-side moderation: each peer carries
// directional blockedAccounts/mutedAccounts sets (accounts THIS peer blocked
// or muted, loaded from durable social records at join and refreshed after
// block/unblock/mute actions). A one-way block stops the blocker receiving
// the blocked account; it never silences the blocker for anyone else and
// does not signal the blocked party. Session peer-id mute remains as the
// guest fallback. Reports are still limited in-memory only; no durable
// moderation evidence or moderation dashboard yet.
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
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
 function findPeer(id){return [...peers.values()].find(p=>p.joined&&p.id===id)||null}
 function idExists(id){return !!findPeer(id)}
 // Recipient-side filter: true when `other` must not receive from `sender`.
 function filtered(other,sender){
  if(other.muted?.has(sender.id))return true;
  return !!sender.accountId&&(!!other.blockedAccounts?.has(sender.accountId)||!!other.mutedAccounts?.has(sender.accountId));
 }
 function handle(ws,peer,msg){
  if(!peer.joined)return false;
  if(msg.type==="chat_mute"){
   const target=typeof msg.target_id==="string"&&msg.target_id!==peer.id?findPeer(msg.target_id):null;
   if(!target){
    send(ws,{type:"error",code:"invalid_target"});return true;
   }
   if(!peer.muted)peer.muted=new Set();
   if(!peer.mutedAccounts)peer.mutedAccounts=new Set();
   if(msg.muted===false){
    peer.muted.delete(msg.target_id);
    if(target.accountId)peer.mutedAccounts.delete(target.accountId);
   }else if(peer.muted.size<100&&peer.mutedAccounts.size<100){
    peer.muted.add(msg.target_id);
    if(target.accountId)peer.mutedAccounts.add(target.accountId);
   }else {send(ws,{type:"error",code:"mute_limit"});return true}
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
  // Identical repeat in the same channel inside the dedupe window is
  // suppressed before the cooldown check so the sender gets the clearer
  // notice; it updates neither timestamp (see chat_dedupe.js).
  if(isDuplicateChat(peer.recentChats,channel,content,now)){send(ws,{type:"error",code:"chat_duplicate"});return true}
  if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
  peer.lastChatAt=now;
  rememberChat(peer.recentChats||=[],channel,content,now);
  const event={type:"chat",channel,id:peer.id,name:peer.name,text:content,at:now};
  if(channel==="world"){history.push({event,accountId:peer.accountId||null});if(history.length>HISTORY)history.shift()}
  for(const [otherWs,other]of peers){
   if(!canReceive(other) || filtered(other,peer))continue;
   if(channel==="nearby"&&!near(peer,other,22))continue;
   if(channel==="party"&&other.partyId!==peer.partyId)continue;
   send(otherWs,event);
  }
  return true;
 }
 function onJoin(ws,peer){
  send(ws,{type:"chat_history",messages:history.filter(m=>!peer.muted?.has(m.event.id)&&!(m.accountId&&(peer.blockedAccounts?.has(m.accountId)||peer.mutedAccounts?.has(m.accountId)))).slice(-15).map(m=>m.event)});
 }
 return {handle,onJoin,reportCount:()=>reports.length,sanitizeMessage};
}
module.exports={createWorldSocial,sanitizeMessage};
