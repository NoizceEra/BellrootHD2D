"use strict";
// World/nearby/party/whisper chat with recipient-side moderation: each peer carries
// directional blockedAccounts/mutedAccounts sets (accounts THIS peer blocked
// or muted, loaded from durable social records at join and refreshed after
// block/unblock/mute actions). A one-way block stops the blocker receiving
// the blocked account; it never silences the blocker for anyone else and
// does not signal the blocked party. Session peer-id mute remains as the
// guest fallback. Reports are still limited in-memory only; no durable
// moderation evidence or moderation dashboard yet.
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
const CHANNELS=new Set(["world","nearby","party","whisper"]);
// Proximity emotes: fixed allowlist, server-authored verb phrase (clients
// send only the id, never text, so nothing can be injected). Delivered to
// peers within nearby range (22) plus the sender echo; never in history.
const EMOTES={wave:"waves",bow:"bows",cheer:"cheers",clap:"claps",laugh:"laughs",dance:"dances among the roots",sit:"sits down to rest",thank:"offers thanks"};
const REASONS=new Set(["spam","harassment","abuse","other"]);
const MAX_MESSAGE=180, HISTORY=30, COOLDOWN_MS=1800;
// /who online list (who_v1): server-wide, bounded, region-only (never
// coordinates or account ids). Presence opt-out (showPresence===false,
// cached from social_preferences) and mute/block in either direction
// hide a player silently; the requester always sees themselves.
const WHO_CAP=50, WHO_COOLDOWN_MS=2000, WHO_FILTER=/^[a-zA-Z0-9 _-]{1,20}$/;
function sanitizeMessage(input){
 if(typeof input!=="string"||input.length>500)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_MESSAGE||/https?:\/\/|www\./i.test(content))return null;
 return content;
}
function createWorldSocial({send,peers,near,clock=Date.now,canReceive=p=>p.joined,everyone=null}){
 const world=everyone||peers; // server-wide view for /who + whisper reach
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
  if(msg.type==="who"){
   const filter=msg.filter===undefined?"":msg.filter;
   if(typeof filter!=="string"||(filter&&!WHO_FILTER.test(filter))){send(ws,{type:"error",code:"invalid_who"});return true}
   const now=clock();
   if(now-(peer.lastWhoAt||0)<WHO_COOLDOWN_MS){send(ws,{type:"error",code:"who_cooldown"});return true}
   peer.lastWhoAt=now;
   const needle=filter.trim().toLowerCase(),seenIds=new Set(),rows=[];
   for(const other of world.values()){
    if(!other.joined||seenIds.has(other.id)||!canReceive(other)||other.homePhase||other.underrootExclusive)continue;
    seenIds.add(other.id);
    const self=other===peer;
    if(!self&&(other.showPresence===false||filtered(other,peer)||filtered(peer,other)))continue;
    const region=typeof other.inst?.map==="string"?other.inst.map:null;
    if(needle&&!other.name.toLowerCase().includes(needle)&&!(region||"").toLowerCase().includes(needle))continue;
    rows.push({id:other.id,name:other.name,class_id:typeof other.classId==="string"?other.classId:null,region,in_party:!!other.partyId,self});
   }
   rows.sort((a,b)=>(b.self-a.self)||String(a.region).localeCompare(String(b.region))||a.name.toLowerCase().localeCompare(b.name.toLowerCase()));
   send(ws,{type:"who",total:rows.length,truncated:rows.length>WHO_CAP,players:rows.slice(0,WHO_CAP)});
   return true;
  }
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
  if(msg.type==="emote"){
   const verb=typeof msg.emote==="string"&&Object.hasOwn(EMOTES,msg.emote)?EMOTES[msg.emote]:undefined;
   if(!verb){send(ws,{type:"error",code:"invalid_emote"});return true}
   // Optional target must be online, in nearby range and receivable;
   // refused before the cooldown is spent, like whisper_unavailable.
   let target=null;
   if(msg.target_id!==undefined){
    if(typeof msg.target_id!=="string"||msg.target_id===peer.id){send(ws,{type:"error",code:"emote_target_unavailable"});return true}
    for(const other of peers.values())if(other.joined&&other.id===msg.target_id){target=other;break}
    if(!target||!canReceive(target)||!near(peer,target,22)){send(ws,{type:"error",code:"emote_target_unavailable"});return true}
   }
   const now=clock();
   const dedupeChannel="emote:"+msg.emote+(target?":"+target.id:"");
   if(isDuplicateChat(peer.recentChats,dedupeChannel,verb,now)){send(ws,{type:"error",code:"chat_duplicate"});return true}
   if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
   peer.lastChatAt=now;
   rememberChat(peer.recentChats||=[],dedupeChannel,verb,now);
   const event={type:"emote",emote:msg.emote,id:peer.id,name:peer.name,text:verb,at:now};
   if(target){event.target_id=target.id;event.target_name=target.name}
   for(const [otherWs,other]of peers){
    if(other!==peer&&(!canReceive(other)||filtered(other,peer)||!near(peer,other,22)))continue;
    send(otherWs,event);
   }
   return true;
  }
  if(msg.type!=="chat")return false;
  const content=sanitizeMessage(msg.text),channel=msg.channel;
  if(!CHANNELS.has(channel)||!content){send(ws,{type:"error",code:"invalid_chat"});return true}
  if(channel==="party" && !peer.partyId){send(ws,{type:"error",code:"party_required"});return true}
  // Whisper is a private 1:1 line to an online peer (msg.target_id). An
  // offline/unknown/self target is refused before the cooldown is spent,
  // exactly like party_required. A target who muted/blocked the sender is
  // NOT signalled (see header): the sender still gets their own echo below
  // and the recipient simply never receives it.
  let whisperTarget=null,whisperWs=null;
  if(channel==="whisper"){
   if(typeof msg.target_id!=="string"||msg.target_id===peer.id){send(ws,{type:"error",code:"whisper_unavailable"});return true}
   for(const [otherWs,other]of world)if(other.joined&&other.id===msg.target_id){whisperWs=otherWs;whisperTarget=other;break}
   if(!whisperTarget||!canReceive(whisperTarget)){send(ws,{type:"error",code:"whisper_unavailable"});return true}
  }
  const now=clock();
  // Identical repeat in the same channel inside the dedupe window is
  // suppressed before the cooldown check so the sender gets the clearer
  // notice; it updates neither timestamp (see chat_dedupe.js). Whispers
  // dedupe per recipient, so the same line to two people stays legal.
  const dedupeChannel=channel==="whisper"?"whisper:"+msg.target_id:channel;
  if(isDuplicateChat(peer.recentChats,dedupeChannel,content,now)){send(ws,{type:"error",code:"chat_duplicate"});return true}
  if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
  peer.lastChatAt=now;
  rememberChat(peer.recentChats||=[],dedupeChannel,content,now);
  const event={type:"chat",channel,id:peer.id,name:peer.name,text:content,at:now};
  if(channel==="whisper"){
   // Never enters world history; only sender echo + recipient (unless the
   // recipient muted/blocked the sender, which stays silent both ways).
   event.target_id=whisperTarget.id;event.target_name=whisperTarget.name;
   send(ws,event);
   if(!filtered(whisperTarget,peer))send(whisperWs,event);
   return true;
  }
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
module.exports={createWorldSocial,sanitizeMessage,EMOTES,WHO_CAP};
