"use strict";
// Offline mail + guild presence (mail_v1 / guild_presence_v1, additive).
//
// Mail: a letter to a KNOWN player (a character handle that exists in
// durable social storage, resolved by the repository directory) who may be
// offline. Letters are bounded per recipient account: at most MAX_INBOX,
// MAX_BODY characters each, expiring after EXPIRY_MS, pruned on access.
// When the durable social_mail table (schema 013) is applied, letters are
// stored there and survive a server restart; until then the repository
// probe reports not-ready and the original bounded in-memory store is
// used unchanged (a restart loses undelivered letters, as before). The
// two stores merge on read, so letters written in-memory just before the
// schema lands stay deliverable. No protocol or save-format change.
// Delivery is a
// mail_notice (unread count) on character select plus /mail list|read|
// delete; letters never enter world chat history. A recipient who blocked
// or muted the sender is respected silently: the sender gets the same
// mail_sent ack as a real delivery and nothing is stored, exactly like
// whisper mute/block. Anti-spam reuses the shared chat cooldown
// (peer.lastChatAt) and per-recipient duplicate suppression.
//
// Mail reports (mail_report {id,reason}): the recipient reports a
// letter in their OWN inbox, so an offline sender is reportable —
// chat_report alone resolves only online peers. The server resolves
// the sender account from the stored letter (in-memory `sender`, or
// the durable row's sender, both server-internal) and captures the
// letter text itself as the report context; the client sends only
// the letter id + reason, never text. Filing shares the chat report
// store/dedupe/rate cap via fileReport, and one generic
// invalid_report covers unknown id, bad reason and self-mail alike,
// so probing reveals nothing. The sender is never notified.
//
// Guild presence: roster online/offline + last-seen (in-memory, since
// server start; null when never seen this run) and a login/logout
// broadcast to online guildmates only. A member who turned show_presence
// off is never broadcast and reads as offline with no last-seen to
// everyone but themselves (same privacy rule as friend presence).
// Guildmates who blocked/muted the subject do not receive the broadcast,
// matching guild chat delivery. Account ids never leave the server.
const {randomUUID}=require("node:crypto");
const {cleanText}=require("./safety_filter");
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
const {fileReport,reportIdentity,REPORT_REASONS}=require("./world_social");
const {filtered}=require("./recipient_filter");
const MAX_INBOX=20,MAX_BODY=280,EXPIRY_MS=14*86400000,COOLDOWN_MS=1800;
// One sender may hold at most this many UNREAD letters in a recipient's
// inbox, so a single account cannot fill all MAX_INBOX slots (~36s at
// the shared cooldown) and lock out everyone else. Reading a letter
// frees the sender's slot: engagement is the recipient's consent signal.
const MAX_UNREAD_PER_SENDER=5;
const MAX_ACCOUNTS=2000,MAX_LAST_SEEN=5000;
const HANDLE=/^[a-zA-Z0-9_]{2,20}$/;
function sanitizeMail(input){
 if(typeof input!=="string"||input.length>1000)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_BODY||/https?:\/\/|www\./i.test(content))return null;
 return cleanText(content);
}
// directory (repository.social): async mailTarget(handle,actorAccount)
//   -> {account_id,handle}|null; async mailFiltered(recipient,sender)
//   -> bool; async guildRoster(account)
//   -> {name,members:[{account_id,handle,role,show_presence}]}|null.
// Optional durable store on the same directory: mailReady() -> bool
// (schema 013 probe), mailInbox(account,cutoffMs) -> letters pruned of
// expiry, mailInsert(letter,cutoffMs,limit) -> bool (false = inbox full),
// mailMarkRead(account,id,cutoffMs) -> letter|null,
// mailDelete(account,id,cutoffMs) -> remaining|null. A directory without
// the store (or with the schema unapplied) gets in-memory mail exactly
// as before; a store that errors after probing ready propagates, so the
// sender gets social_storage_unavailable instead of a false mail_sent.
function createMailPresence({send,everyone,clock=Date.now,directory=null,reportStore=null}){
 const inboxes=new Map(); // accountId -> [{id,from_handle,text,at,read}]
 const lastSeen=new Map(); // accountId -> {at,revision} for visible presence
 let presenceRevision=0; // no per-account tombstones; cache remains bounded
 const onlineEntry=accountId=>[...everyone].find(([,p])=>p.joined&&p.characterId&&p.accountId===accountId)||null;
 function prune(accountId,now){
  const box=inboxes.get(accountId);if(!box)return [];
  const kept=box.filter(m=>now-m.at<EXPIRY_MS);
  if(kept.length)inboxes.set(accountId,kept);else inboxes.delete(accountId);
  return kept;
 }
 const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
 const hasStore=()=>!!directory&&["mailReady","mailInbox","mailInsert","mailMarkRead","mailDelete"]
  .every(k=>typeof directory[k]==="function");
 async function durable(){
  if(!hasStore())return false;
  try{return await directory.mailReady()}catch{return false}
 }
 // Merged view: durable letters plus any still in memory, oldest first.
 async function loadBox(accountId,now){
  const memory=prune(accountId,now).map(m=>({...m,durable:false}));
  if(!await durable())return memory;
  const stored=(await directory.mailInbox(accountId,now-EXPIRY_MS)).map(m=>({...m,durable:true}));
  const ids=new Set(stored.map(m=>m.id));
  return [...stored,...memory.filter(m=>!ids.has(m.id))]
   .sort((a,b)=>a.at-b.at||String(a.id).localeCompare(String(b.id)));
 }
 function noteSeen(peer,now){
  const revision=++presenceRevision;
  lastSeen.delete(peer.accountId);
  // Hidden login/logout must never become a timestamp, even if an
  // earlier policy read reported Show or an older visible stamp exists.
  if(peer.showPresence!==false)lastSeen.set(peer.accountId,{at:now,revision});
  while(lastSeen.size>MAX_LAST_SEEN)lastSeen.delete(lastSeen.keys().next().value);
 }
 function invalidateSeen(account,hide=false){
  const revision=++presenceRevision,seen=lastSeen.get(account);
  if(hide)lastSeen.delete(account);
  else if(seen)lastSeen.set(account,{...seen,revision});
 }
 function lastSeenAt(account,maxRevision=Infinity){
  const seen=lastSeen.get(account);
  // A parallel policy read for another member may finish much later.
  // Do not attach a logout or shield-changed stamp to a policy view that
  // was sampled before that transition. Fresh pulls recover normal stamps.
  return seen&&seen.revision<=maxRevision?seen.at:null;
 }
 // Pull-view parity with the push broadcast below: a viewer who
 // muted/blocked/ignored a member reads them as offline with no
 // last-seen (their own shield), and a member whose live session
 // muted/blocked the viewer is likewise not exposed to that viewer.
 // Offline members carry no live shield sets, so the reverse check
 // applies only while they are online; the viewer's durable account
 // sets cover the offline case for their own shields.
 function rosterView(roster,viewerAccount,viewerPeer=null,policy=null){
  return {name:roster.name,members:roster.members.map(m=>{
   const self=m.account_id===viewerAccount;
   const entry=onlineEntry(m.account_id);
   const subject=entry?entry[1]:{accountId:m.account_id};
   const shielded=!self&&(
    !!(policy&&policy.accounts.has(m.account_id))||
    !!viewerPeer&&(
    filtered(viewerPeer,subject)||
    !!(viewerPeer.ignoreHandles&&viewerPeer.ignoreHandles.has(m.account_id))||
    !!(entry&&filtered(entry[1],viewerPeer))));
   // The live peer cache changes as soon as the Hide mutation commits.
   // A roster loaded earlier must not override that current policy.
   const visible=self||(m.show_presence!==false&&entry?.[1].showPresence!==false&&!shielded);
   const online=visible&&!!entry;
   return {handle:m.handle,role:m.role,online,
    last_seen:!online&&visible?lastSeenAt(m.account_id,policy?.revision):null};
  })};
 }
 // Refresh durable reverse shields and presence opt-outs immediately before
 // rendering either guild pull surface. Storage errors must not disclose a
 // member's online/last-seen state. Missing optional methods preserve legacy
 // directory compatibility; real repositories implement both queries.
 async function reverseShielded(roster,viewerAccount){
  const out=new Set(),revision=presenceRevision;
  if(!directory)return {accounts:out,revision};
  await Promise.all(roster.members.map(async m=>{
   if(m.account_id===viewerAccount)return;
   if(typeof directory.mailFiltered==="function"&&
      await directory.mailFiltered(m.account_id,viewerAccount).catch(()=>true)){
    out.add(m.account_id);return;
   }
   if(typeof directory.showPresence==="function"&&
      !await directory.showPresence(m.account_id).catch(()=>false))
    out.add(m.account_id);
  }));
  return {accounts:out,revision};
 }
 async function broadcastPresence(peer,online){
  if(!directory||typeof directory.guildRoster!=="function"||!peer.accountId)return;
  let roster;try{roster=await directory.guildRoster(peer.accountId)}catch{return}
  if(!roster)return;
  const me=roster.members.find(m=>m.account_id===peer.accountId);
  if(!me||me.show_presence===false||peer.showPresence===false)return; // opted out: never broadcast
  const event={type:"guild_presence_event",handle:me.handle,online,at:clock()};
  for(const m of roster.members){
   if(m.account_id===peer.accountId)continue;
   const entry=onlineEntry(m.account_id);if(!entry)continue;
   const [ws,other]=entry;
   if(!other.socialEnabled)continue;
   // Same recipient-side filter as chat/guild broadcasts: session
   // mute + blockedIds shield + durable account sets.
   if(filtered(other,peer))continue;
   send(ws,event);
  }
 }
 // Character selected (login): mark present, tell guildmates, deliver the
 // unread-mail notice once per socket.
 async function onJoin(ws,peer){
  if(!peer.accountId||!peer.characterId)return;
  noteSeen(peer,clock());
  if(!peer.mailNoticed){
   peer.mailNoticed=true;
   let unread;
   try{unread=(await loadBox(peer.accountId,clock())).filter(m=>!m.read).length}
   catch{unread=prune(peer.accountId,clock()).filter(m=>!m.read).length}
   if(unread>0)send(ws,{type:"mail_notice",unread});
  }
  if(!peer.presenceAnnounced){peer.presenceAnnounced=true;await broadcastPresence(peer,true)}
 }
 // Socket closing (logout): last-seen stamp + guildmate broadcast. Call
 // before the peer leaves `everyone` so recipients resolve normally; the
 // subject is excluded from recipients either way.
 async function onLeave(peer){
  if(!peer.accountId)return;
  if(peer.showPresence===false)invalidateSeen(peer.accountId,true);
  if(!peer.characterId||(!peer.socialEnabled&&!peer.presenceAnnounced))return;
  noteSeen(peer,clock());
  if(!peer.presenceAnnounced)return;
  peer.presenceAnnounced=false;
  await broadcastPresence(peer,false);
 }
 async function handle(ws,peer,msg){
  if(!["mail_send","mail_list","mail_read","mail_delete","mail_report","guild_presence"].includes(msg.type))return false;
  const error=code=>send(ws,{type:"error",code});
  if(!directory||typeof directory.mailTarget!=="function"){error("mail_unavailable");return true}
  const now=clock();
  if(msg.type==="guild_presence"){
   const roster=typeof directory.guildRoster==="function"?await directory.guildRoster(peer.accountId):null;
   if(!roster){error("guild_required");return true}
   send(ws,{type:"guild_presence",...rosterView(roster,peer.accountId,peer,await reverseShielded(roster,peer.accountId))});
   return true;
  }
  if(msg.type==="mail_list"){
   const box=await loadBox(peer.accountId,now);
   send(ws,{type:"mail_list",unread:box.filter(m=>!m.read).length,
    letters:box.map(m=>({id:m.id,from:m.from_handle,at:m.at,read:m.read,
    preview:m.text.length>60?m.text.slice(0,57)+"…":m.text}))});
   return true;
  }
  if(msg.type==="mail_report"){
   if(!reportStore||typeof msg.id!=="string"||!UUID.test(msg.id)||!REPORT_REASONS.has(msg.reason)){
    error("invalid_report");return true}
   const box=await loadBox(peer.accountId,now);
   const letter=box.find(m=>m.id===msg.id);
   // Only a letter actually in the reporter's inbox, from someone
   // else, is reportable; the sender account comes from the stored
   // letter, never from the client.
   if(!letter||!letter.sender||letter.sender===peer.accountId){error("invalid_report");return true}
   const sourceKey=reportIdentity(peer);
   // Prefer the online peer's identity key when the sender is online,
   // so a mail report dedupes against a chat report of the same
   // person (acct_ peer ids differ from the raw account key).
   const onlineSender=onlineEntry(letter.sender);
   const targetKey=onlineSender?reportIdentity(onlineSender[1]):"acct:"+letter.sender;
   if(targetKey===sourceKey){error("invalid_report");return true}
   const filed=fileReport(reportStore,{sourceKey,targetKey,targetAccount:letter.sender,mailId:letter.id},now,()=>({
    source_id:peer.id,source_key:sourceKey,source_name:peer.name,source_account:peer.accountId||null,
    source_region:typeof peer.inst?.map==="string"?peer.inst.map:null,
    target_id:onlineSender?onlineSender[1].id:null,target_key:targetKey,
    target_name:letter.from_handle,target_account:letter.sender,
    target_region:null,nearby:false,reason:msg.reason,at:now,channel:"mail",mail_id:letter.id,
    recent_lines:[{channel:"mail",text:letter.text,at:letter.at}]}));
   if(filed==="rate_limited"){error("report_rate_limited");return true}
   send(ws,{type:"mail_report_ack",id:msg.id});
   return true;
  }
  if(msg.type==="mail_read"||msg.type==="mail_delete"){
   if(typeof msg.id!=="string"||!UUID.test(msg.id)){error("mail_not_found");return true}
   const box=await loadBox(peer.accountId,now);
   const found=box.find(m=>m.id===msg.id);
   if(!found){error("mail_not_found");return true}
   if(msg.type==="mail_delete"){
    let remaining;
    if(found.durable){
     const left=await directory.mailDelete(peer.accountId,msg.id,now-EXPIRY_MS);
     if(left===null){error("mail_not_found");return true}
     remaining=left+box.filter(m=>!m.durable).length;
    }else{
     const memory=prune(peer.accountId,now).filter(m=>m.id!==msg.id);
     if(memory.length)inboxes.set(peer.accountId,memory);else inboxes.delete(peer.accountId);
     remaining=box.length-1;
    }
    send(ws,{type:"mail_deleted",id:msg.id,remaining,
     unread:box.filter(m=>!m.read).length-(found.read?0:1)});
   }else{
    let m=found;
    if(found.durable){
     m=await directory.mailMarkRead(peer.accountId,msg.id,now-EXPIRY_MS);
     if(!m){error("mail_not_found");return true}
    }else{
     const memory=prune(peer.accountId,now),entry=memory.find(x=>x.id===msg.id);
     if(entry)entry.read=true;
    }
    send(ws,{type:"mail_letter",id:m.id,from:m.from_handle,text:m.text,at:m.at,
     unread:box.filter(x=>!x.read).length-(found.read?0:1)});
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
  // Durable recipient block/mute via the directory, plus the online
  // recipient's session shields (session mute / blockedIds from an
  // unresolved picked-id block, #758) via recipient_filter -- a
  // session-only shield must swallow mail exactly like chat, or the
  // letter (and its notice) leaks past it. Directional: only the
  // recipient's shields silence delivery.
  // Scan every session of the recipient account (the inbox is
  // account-shared; a shield on any session protects it), not just
  // the first onlineEntry match.
  const sessionShielded=[...everyone.values()].some(other=>
   other.joined&&other.characterId&&other.accountId===target.account_id&&filtered(other,peer));
  const silenced=(typeof directory.mailFiltered==="function"&&await directory.mailFiltered(target.account_id,peer.accountId))
   ||sessionShielded;
  if(!silenced){
   // Per-sender unread cap is checked before the total cap and, like
   // mute/block, swallowed silently: an explicit refusal would let the
   // sender probe whether the recipient has read their letters.
   let unread=null;
   if(await durable()){
    // Caps count both stores; the repository enforces its share inside
    // the insert transaction so concurrent senders cannot overfill.
    const memory=prune(target.account_id,now);
    const mine=memory.filter(m=>!m.read&&m.sender===peer.accountId).length;
    if(mine<MAX_UNREAD_PER_SENDER){
     // No total pre-check here: the repository checks the sender cap
     // first, so a capped sender stays silent even when memory is full.
     const stored=await directory.mailInsert(
      {id:randomUUID(),recipient:target.account_id,sender:peer.accountId,
       from_handle:peer.name,text:body,at:now},
      now-EXPIRY_MS,MAX_INBOX-memory.length,MAX_UNREAD_PER_SENDER-mine);
     if(stored==="sender_cap")unread=null;
     else if(!stored){error("mail_inbox_full");return true}
     else unread=(await loadBox(target.account_id,now)).filter(m=>!m.read).length;
    }
   }else{
    // Re-prune after the awaits above so the check and push are atomic
    // against a concurrent send from the same account.
    const memory=prune(target.account_id,now);
    const mine=memory.filter(m=>!m.read&&m.sender===peer.accountId).length;
    if(mine<MAX_UNREAD_PER_SENDER){
     if(memory.length>=MAX_INBOX){error("mail_inbox_full");return true}
     if(!inboxes.has(target.account_id)&&inboxes.size>=MAX_ACCOUNTS){error("mail_unavailable");return true}
     // sender is server-internal (per-sender cap); never sent to clients.
     memory.push({id:randomUUID(),sender:peer.accountId,from_handle:peer.name,text:body,at:now,read:false});
     inboxes.set(target.account_id,memory);
     unread=memory.filter(m=>!m.read).length;
    }
   }
   if(unread!==null){
    const entry=onlineEntry(target.account_id);
    if(entry&&entry[1].socialEnabled)send(entry[0],{type:"mail_notice",unread});
   }
  }
  peer.lastChatAt=now;
  rememberChat(peer.recentChats||=[],dedupeChannel,body,now);
  send(ws,{type:"mail_sent",handle:target.handle});
  return true;
 }
 return {handle,onJoin,onLeave,rosterView,reverseShielded,
  inboxSize:accountId=>prune(accountId,clock()).length,
  lastSeenAt,seenRevision:()=>presenceRevision,invalidateSeen};
}
module.exports={createMailPresence,sanitizeMail,MAX_INBOX,MAX_BODY,EXPIRY_MS,MAX_UNREAD_PER_SENDER};
