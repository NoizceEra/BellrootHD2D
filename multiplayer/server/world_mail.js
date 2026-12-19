"use strict";
// Offline mail + guild presence (mail_v1 / guild_presence_v1, additive).
//
// Mail: a letter to a KNOWN player (a character handle that exists in
// durable social storage, resolved by the repository directory) who may be
// offline. Letters live in a bounded in-memory store keyed by recipient
// account: at most MAX_INBOX per recipient, MAX_BODY characters each,
// expiring after EXPIRY_MS, pruned on access. In-memory is deliberate for
// this slice (same precedent as chat reports): no schema change, no save
// format change, and a server restart simply loses undelivered letters —
// a durable social_mail table is the documented follow-up. Delivery is a
// mail_notice (unread count) on character select plus /mail list|read|
// delete; letters never enter world chat history. A recipient who blocked
// or muted the sender is respected silently: the sender gets the same
// mail_sent ack as a real delivery and nothing is stored, exactly like
// whisper mute/block. Anti-spam reuses the shared chat cooldown
// (peer.lastChatAt) and per-recipient duplicate suppression.
//
// Guild presence: roster online/offline + last-seen (in-memory, since
// server start; null when never seen this run) and a login/logout
// broadcast to online guildmates only. A member who turned show_presence
// off is never broadcast and reads as offline with no last-seen to
// everyone but themselves (same privacy rule as friend presence).
// Guildmates who blocked/muted the subject do not receive the broadcast,
// matching guild chat delivery. Account ids never leave the server.
const {randomUUID}=require("node:crypto");
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
const MAX_INBOX=20,MAX_BODY=280,EXPIRY_MS=14*86400000,COOLDOWN_MS=1800;
const MAX_ACCOUNTS=2000,MAX_LAST_SEEN=5000;
const HANDLE=/^[a-zA-Z0-9_]{2,20}$/;
function sanitizeMail(input){
 if(typeof input!=="string"||input.length>1000)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_BODY||/https?:\/\/|www\./i.test(content))return null;
 return content;
}
// directory (repository.social): async mailTarget(handle,actorAccount)
//   -> {account_id,handle}|null; async mailFiltered(recipient,sender)
//   -> bool; async guildRoster(account)
//   -> {name,members:[{account_id,handle,role,show_presence}]}|null.
function createMailPresence({send,everyone,clock=Date.now,directory=null}){
 const inboxes=new Map(); // accountId -> [{id,from_handle,text,at,read}]
 const lastSeen=new Map(); // accountId -> ms timestamp of last logout
 const onlineEntry=accountId=>[...everyone].find(([,p])=>p.joined&&p.characterId&&p.accountId===accountId)||null;
 function prune(accountId,now){
  const box=inboxes.get(accountId);if(!box)return [];
  const kept=box.filter(m=>now-m.at<EXPIRY_MS);
  if(kept.length)inboxes.set(accountId,kept);else inboxes.delete(accountId);
  return kept;
 }
 function noteSeen(accountId,now){
  lastSeen.delete(accountId);lastSeen.set(accountId,now);
  while(lastSeen.size>MAX_LAST_SEEN)lastSeen.delete(lastSeen.keys().next().value);
 }
 function rosterView(roster,viewerAccount){
  return {name:roster.name,members:roster.members.map(m=>{
   const self=m.account_id===viewerAccount;
   const visible=self||m.show_presence!==false;
   const online=visible&&!!onlineEntry(m.account_id);
   return {handle:m.handle,role:m.role,online,
    last_seen:!online&&visible?(lastSeen.get(m.account_id)||null):null};
  })};
 }
 async function broadcastPresence(peer,online){
  if(!directory||typeof directory.guildRoster!=="function"||!peer.accountId)return;
  let roster;try{roster=await directory.guildRoster(peer.accountId)}catch{return}
  if(!roster)return;
  const me=roster.members.find(m=>m.account_id===peer.accountId);
  if(!me||me.show_presence===false)return; // opted out: never broadcast
  const event={type:"guild_presence_event",handle:me.handle,online,at:clock()};
  for(const m of roster.members){
   if(m.account_id===peer.accountId)continue;
   const entry=onlineEntry(m.account_id);if(!entry)continue;
   const [ws,other]=entry;
   if(!other.socialEnabled)continue;
   if(other.mutedAccounts?.has(peer.accountId)||other.blockedAccounts?.has(peer.accountId))continue;
   send(ws,event);
  }
 }
 // Character selected (login): mark present, tell guildmates, deliver the
 // unread-mail notice once per socket.
 async function onJoin(ws,peer){
  if(!peer.accountId||!peer.characterId)return;
  noteSeen(peer.accountId,clock());
  if(!peer.mailNoticed){
   peer.mailNoticed=true;
   const unread=prune(peer.accountId,clock()).filter(m=>!m.read).length;
   if(unread>0)send(ws,{type:"mail_notice",unread});
  }
  if(!peer.presenceAnnounced){peer.presenceAnnounced=true;await broadcastPresence(peer,true)}
 }
 // Socket closing (logout): last-seen stamp + guildmate broadcast. Call
 // before the peer leaves `everyone` so recipients resolve normally; the
 // subject is excluded from recipients either way.
 async function onLeave(peer){
  if(!peer.accountId||!peer.characterId||!peer.presenceAnnounced)return;
  peer.presenceAnnounced=false;
  noteSeen(peer.accountId,clock());
  await broadcastPresence(peer,false);
 }
 async function handle(ws,peer,msg){
  if(!["mail_send","mail_list","mail_read","mail_delete","guild_presence"].includes(msg.type))return false;
  const error=code=>send(ws,{type:"error",code});
  if(!directory||typeof directory.mailTarget!=="function"){error("mail_unavailable");return true}
  const now=clock();
  if(msg.type==="guild_presence"){
   const roster=typeof directory.guildRoster==="function"?await directory.guildRoster(peer.accountId):null;
   if(!roster){error("guild_required");return true}
   send(ws,{type:"guild_presence",...rosterView(roster,peer.accountId)});
   return true;
  }
  if(msg.type==="mail_list"){
   const box=prune(peer.accountId,now);
   send(ws,{type:"mail_list",letters:box.map(m=>({id:m.id,from:m.from_handle,at:m.at,read:m.read,
    preview:m.text.length>60?m.text.slice(0,57)+"…":m.text}))});
   return true;
  }
  if(msg.type==="mail_read"||msg.type==="mail_delete"){
   const box=prune(peer.accountId,now);
   const index=box.findIndex(m=>m.id===msg.id);
   if(index<0){error("mail_not_found");return true}
   if(msg.type==="mail_delete"){
    box.splice(index,1);
    if(box.length)inboxes.set(peer.accountId,box);else inboxes.delete(peer.accountId);
    send(ws,{type:"mail_deleted",id:msg.id,remaining:box.length});
   }else{
    box[index].read=true;
    const m=box[index];
    send(ws,{type:"mail_letter",id:m.id,from:m.from_handle,text:m.text,at:m.at});
   }
   return true;
  }
  // mail_send: unknown/self/malformed refused before the cooldown is spent,
  // exactly like whisper_unavailable.
  const body=sanitizeMail(msg.text);
  if(!body){error("invalid_mail");return true}
  if(typeof msg.handle!=="string"||!HANDLE.test(msg.handle)){error("mail_target_unavailable");return true}
  const target=await directory.mailTarget(msg.handle,peer.accountId);
  if(!target||target.account_id===peer.accountId){error("mail_target_unavailable");return true}
  const dedupeChannel="mail:"+target.handle.toLowerCase();
  if(isDuplicateChat(peer.recentChats,dedupeChannel,body,now)){error("chat_duplicate");return true}
  if(now-(peer.lastChatAt||0)<COOLDOWN_MS){error("chat_cooldown");return true}
  // Mute/block: ack identically, store nothing, signal nothing.
  const filtered=typeof directory.mailFiltered==="function"&&await directory.mailFiltered(target.account_id,peer.accountId);
  if(!filtered){
   const box=prune(target.account_id,now);
   if(box.length>=MAX_INBOX){error("mail_inbox_full");return true}
   if(!inboxes.has(target.account_id)&&inboxes.size>=MAX_ACCOUNTS){error("mail_unavailable");return true}
   box.push({id:randomUUID(),from_handle:peer.name,text:body,at:now,read:false});
   inboxes.set(target.account_id,box);
   const entry=onlineEntry(target.account_id);
   if(entry&&entry[1].socialEnabled)send(entry[0],{type:"mail_notice",unread:box.filter(m=>!m.read).length});
  }
  peer.lastChatAt=now;
  rememberChat(peer.recentChats||=[],dedupeChannel,body,now);
  send(ws,{type:"mail_sent",handle:target.handle});
  return true;
 }
 return {handle,onJoin,onLeave,rosterView,
  inboxSize:accountId=>prune(accountId,clock()).length,
  lastSeenAt:accountId=>lastSeen.get(accountId)||null};
}
module.exports={createMailPresence,sanitizeMail,MAX_INBOX,MAX_BODY,EXPIRY_MS};
