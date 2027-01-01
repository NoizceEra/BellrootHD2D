"use strict";
const {randomUUID}=require("node:crypto");
const {sanitizeMessage,retainContextLine,reportIdentity,warnHiddenBroadcast}=require("./world_social");
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
const {createMailPresence}=require("./world_mail");
const {filtered}=require("./recipient_filter");
function createSocialController({repository,everyone,send,clock=Date.now,onMutate=null,contextStore=null,reportStore=null,safeChat=false}){
 const social=repository?.social, rendezvous=new Map(),travel=new Map();
 // Meet-invite anti-grief (mirrors party #575 / trade #557): mute/block
 // (session peer ids + cached durable account sets) and hidden presence
 // in either direction refuse generically and the target is never
 // notified; one pending invite per source+target, at most 3 pending
 // per source; a recipient decline rests the account pair 30s both
 // directions so Dismiss cannot be answered with a fresh popup.
 const meetCooldowns=new Map(); // sorted account pair -> until
 const MEET_DECLINE_COOLDOWN_MS=30000, MEET_PENDING_PER_SOURCE=3;
 const meetPairKey=(a,b)=>a<b?a+"\0"+b:b+"\0"+a;
 // Shared recipient_filter, both directions (was a hand-rolled copy).
 const meetFiltered=(a,b)=>a.showPresence===false||b.showPresence===false||filtered(a,b)||filtered(b,a);
 const mailPresence=createMailPresence({send,everyone,clock,directory:social||null,reportStore});
 const online=id=>[...everyone].find(([ws,p])=>p.joined&&!p.homePhase&&p.characterId&&p.accountId===id);
 const usable=p=>p.joined&&p.accountId&&p.characterId&&p.socialEnabled;
 // Rendezvous consent belongs to the selected actors, not whichever
 // socket/character happens to represent an account when a DB read returns.
 const meetActor=(ws,p)=>({ws,p,account:p.accountId,character:p.characterId,epoch:p.selectionEpoch||0,inst:p.inst});
 const meetActorCurrent=a=>!!a&&everyone.get(a.ws)===a.p&&usable(a.p)&&
  !a.p.pendingCharacter&&!a.p.homePhase&&a.p.accountId===a.account&&a.p.characterId===a.character&&
  (a.p.selectionEpoch||0)===a.epoch&&a.p.inst===a.inst&&!a.p.inst.dungeons.locked(a.p);
 const meetInviteCurrent=r=>meetActorCurrent(r.sourceActor)&&meetActorCurrent(r.targetActor)&&!meetFiltered(r.sourceActor.p,r.targetActor.p);
 // Exact social targeting: block/unblock/mute/unmute, friend and
 // guild invites and friend_meet may carry the
 // picked online peer's session id; the account behind it is resolved
 // here, server-side, so a duplicate display name (guest sharing an
 // account holder's handle) can never redirect the action. A supplied
 // target_id never falls back to the handle, which could hit the
 // wrong account. Moderation ack oracle (queued by #753): peer ids
 // are a stable HMAC, so success-vs-social_target_unavailable was an
 // online test, hidden players included. #758 made the ack uniform
 // while still landing durably on hidden targets, but the snapshot
 // mutes/blocks list (and the block-limit error at cap) then
 // relocated the oracle: a landed hidden mute/block gains a named
 // list entry, a fabricated id gains none, reconnect included.
 // Durable landing + a user-visible list is inherently an oracle,
 // so id-based moderation resolves durably only for a target the
 // caller could legitimately see (presence shown, not home,
 // character selected); hidden/home/fabricated/offline ids are
 // indistinguishable session-only shields (mute set / blockedIds),
 // and the handle path stays the durable route to a player whose
 // name the caller already holds. The ack must not confirm presence — unresolved ids get the same generic
 // success and apply session-only/nothing; solicitation (friend/
 // guild invite) treats hidden/home/filtered exactly like offline.
 // Returns null when no target_id was supplied (handle path).
 function findTargetPeer(p,msg){
  if(typeof msg.target_id!=="string"||!msg.target_id)return undefined;
  for(const other of everyone.values())
   if(other!==p&&other.joined&&other.id===msg.target_id&&other.accountId&&other.accountId!==p.accountId)return other;
  return null;
 }
 // Visible-target gate for id-based moderation (see above): returns
 // the peer only when durable resolution discloses nothing new.
 function findVisibleTargetPeer(p,msg){
  const other=findTargetPeer(p,msg);
  if(other===undefined)return undefined;
  if(!other||other.homePhase||!other.characterId||other.showPresence===false)return null;
  return other;
 }
 function resolveTargetAccount(p,msg){
  const other=findTargetPeer(p,msg);
  if(other===undefined)return null;
  if(!other)throw Error("social_target_unavailable");
  return other.accountId;
 }
 // Solicitation gate: a friend/guild invite by picked peer id only
 // resolves a peer the caller could legitimately see — presence
 // shown, not home, character selected, no mute/block/hidden either
 // direction (meetFiltered). Hidden/home/offline/fabricated/guest
 // all refuse identically and no invite is delivered; the handle
 // path stays the async route to offline/hidden players.
 function resolveSolicitationAccount(p,msg){
  const other=findTargetPeer(p,msg);
  if(other===undefined)return null;
  if(!other||other.homePhase||!other.characterId||meetFiltered(p,other))
   throw Error("social_target_unavailable");
  return other.accountId;
 }
 async function snapshot(ws,p){
  const account=p.accountId,character=p.characterId,epoch=p.selectionEpoch||0;
  const state=await social.state(account);
  // Ignore list: durable handles union this session's ignores (schema 012
  // may be unapplied, and /mute records here too). Handles only, bounded.
  const mutes=[...new Set([...(state.mutes||[]),...(p.ignoreHandles?[...p.ignoreHandles.values()]:[])])]
   .sort((a,b)=>a.toLowerCase().localeCompare(b.toLowerCase())).slice(0,100);
  const ignored=new Set(mutes.map(h=>h.toLowerCase()));
  // Account UUIDs stay on the server; the UI uses public character handles.
  // Finish all storage waits before rendering live friend presence.
  // A target can commit Hide or disconnect while this snapshot is in flight.
  // A stale true preference must never override a currently hidden actor.
  const housing=typeof social.homeState==="function"?await social.homeState(account,character):{available:false};
  let guild=state.guild;
  const roster=guild&&typeof social.guildRoster==="function"?await social.guildRoster(account):null;
  const friendRevision=mailPresence.seenRevision();
  const friendPolicy=await Promise.all(state.friends.map(async f=>{
   if(f.status!=="friend"||!f.share_presence)return false;
   if(typeof social.mailFiltered==="function"&&await social.mailFiltered(f.account_id,account).catch(()=>true))return false;
   // Re-read the durable opt-out after the earlier snapshot queries; an
   // offline friend may have hidden and left since state() read their row.
   return typeof social.showPresence!=="function"||await social.showPresence(f.account_id).catch(()=>false);
  }));
  // Finish all guild policy queries before rendering either live view.
  // In particular, a later friend lookup must not leave a pre-Hide guild
  // view waiting in memory until the final social_state packet.
  if(roster)guild={...guild,members:mailPresence.rosterView(roster,account,p,await mailPresence.reverseShielded(roster,account)).members};
  const friends=state.friends.map((f,i)=>{
   const live=friendPolicy[i]?online(f.account_id):null;
   // A late local policy delta is authoritative even if the durable read
   // above began before Hide committed. Fail closed for reverse shields.
   const shielded=ignored.has(f.handle.toLowerCase())||
    !!(p.ignoreHandles&&p.ignoreHandles.has(f.account_id))||
    filtered(p,live?live[1]:{accountId:f.account_id})||
    !!(live&&(live[1].showPresence===false||filtered(live[1],p)));
   const entry=shielded?null:live;
   const last_seen=!entry&&!shielded&&friendPolicy[i]?mailPresence.lastSeenAt(f.account_id,friendRevision):null;
   const note=f.status==="friend"&&!ignored.has(f.handle.toLowerCase())?(f.note||""):"";
   return {handle:f.handle,status:f.status,online:!!entry,region:entry?.[1].inst.map||null,last_seen,note};
  });
  if(everyone.get(ws)!==p||p.accountId!==account||p.characterId!==character||(p.selectionEpoch||0)!==epoch)return;
  send(ws,{type:"social_state",...state,friends,mutes,housing,guild});
 }
 function error(ws,code){send(ws,{type:"error",code})}
 async function handle(ws,p,msg){
  if(!["social_get","social_action","social_guild_chat","mail_send","mail_list","mail_read","mail_delete","mail_report","guild_presence","guild_motd","guild_events"].includes(msg.type))return false;
  if(!social||!usable(p)){error(ws,"social_account_required");return true}
  if(p.socialBusy||clock()-(p.lastSocial||0)<600){error(ws,"social_cooldown");return true}
  p.socialBusy=true;p.lastSocial=clock();
  try{
   if(msg.type==="social_get"){await snapshot(ws,p);return true}
   if(msg.type.startsWith("mail_")||msg.type==="guild_presence"){await mailPresence.handle(ws,p,msg);return true}
   if(msg.type==="guild_motd"){
    // /motd read: the guild's message of the day, or a friendly empty
    // notice. guildMotd() already hides it when the reader muted or
    // blocked whoever set it, so that case reads as "none set".
    if(typeof social.guildMotd!=="function")throw Error("guild_motd_unavailable");
    const motd=await social.guildMotd(p.accountId);
    if(everyone.get(ws)!==p)return true;
    if(motd)send(ws,{type:"guild_motd_event",name:motd.name,text:motd.text,by:motd.by,at:motd.at});
    else send(ws,{type:"social_notice",notice:"Your guild has no message of the day yet. Officers can set one with /motd your message."});
    return true;
   }
   if(msg.type==="guild_events"){
    // Guild event board (guild_events_v1): list/post/cancel/rsvp over
    // the in-memory board. The view is already filtered for this
    // reader (mute/block/presence) and carries handles only.
    if(typeof social.guildEvents!=="function")throw Error("guild_event_unavailable");
    const action=["list","post","cancel","rsvp","remind"].includes(msg.action)?msg.action:null;
    if(!action)throw Error("guild_event_invalid");
    const view=await social.guildEvents(p.accountId,action,msg,clock());
    if(everyone.get(ws)!==p)return true;
    const posted=view.posted;delete view.posted;
    const remind=view.remind;delete view.remind;
    send(ws,{type:"guild_events",action,...view});
    if(action==="post"&&posted){
     send(ws,{type:"social_notice",notice:posted.hidden
      ?"Event posted — but your presence is hidden, so guildmates will not see it until you show presence again."
      :posted.announce===false
       ?"Event posted quietly to the guild board — guildmates were just notified of another event, /events lists yours."
       :"Event posted to the guild board — /events lists it, guildmates can /event rsvp it."});
     // Tell online guildmates now, same recipient-side mute/block
     // filter as guild chat/MOTD (recipient_filter: session mute +
     // blockedIds shield + durable account sets); a hidden-presence poster is never
     // announced. Title/when/handle only.
     if(!posted.hidden&&posted.announce!==false){
      const recipients=await social.guildRecipients(p.accountId).catch(()=>[]);
      for(const id of recipients){
       if(id===p.accountId)continue;
       const entry=online(id);
       if(entry&&entry[1].socialEnabled&&!filtered(entry[1],p))
        send(entry[0],{type:"guild_event_notice",title:posted.title,when:posted.when,by:posted.by});
      }
     }
    }
    if(action==="cancel")send(ws,{type:"social_notice",notice:"Event removed from the guild board."});
    if(action==="remind"&&remind){
     // Reminder (guild_event_remind_v1): online signed-up guildmates
     // only, same recipient-side mute/block filter as the post
     // announcement; the repository already dropped anyone hidden
     // from / hiding the sender. Title/when/handle only.
     let told=0;
     for(const id of remind.recipients){
      const entry=online(id);
      if(entry&&entry[1].socialEnabled&&!filtered(entry[1],p)){
       send(entry[0],{type:"guild_event_reminder",title:remind.title,when:remind.when,by:remind.by});told++;
      }
     }
     send(ws,{type:"social_notice",notice:told
      ?"Reminder sent to "+told+" signed-up guildmate"+(told===1?"":"s")+" online."
      :"Nobody signed up is online right now — the board still shows it under /events."});
    }
    if(action==="rsvp"){
     const mine=view.events.find(e=>e.id===msg.id);
     send(ws,{type:"social_notice",notice:mine?.rsvped?"You are signed up — see /events.":"RSVP withdrawn."});
    }
    return true;
   }
   if(msg.type==="social_guild_chat"){
    if(safeChat&&p.freeChat!==true)throw Error("chat_phrases_only");
    const content=sanitizeMessage(msg.text);
    if(!content)throw Error("invalid_chat");
    if(isDuplicateChat(p.recentChats,"guild",content,clock()))throw Error("chat_duplicate");
    if(clock()-(p.lastChatAt||0)<1800)throw Error("chat_cooldown");
    const recipients=await social.guildRecipients(p.accountId);if(everyone.get(ws)!==p)return true;const now=clock();p.lastChatAt=now;rememberChat(p.recentChats||=[], "guild",content,now);
    const audience=[];
    for(const id of recipients){
     const entry=online(id);
     if(entry&&entry[1].socialEnabled&&(!safeChat||entry[1]===p||entry[1].freeChat===true)&&!filtered(entry[1],p)){
      send(entry[0],{type:"chat",channel:"guild",id:p.id,name:p.name,text:content,at:now});
      if(entry[1]!==p)audience.push(reportIdentity(entry[1]));
     }
    }
    // Retain for report context only, audience-gated exactly like
    // nearby/party (#616): guild chat has no join history, so without
    // this a guild-abuse report captured no guild lines. Never on the
    // wire beyond the delivery above. (Whisper retains in
    // world_social with a recipient-only audience.)
    warnHiddenBroadcast(send,ws,p,"guild",now);
    if(contextStore)retainContextLine(contextStore,{channel:"guild",text:content,at:now,id:p.id,
     accountId:p.accountId||null,key:reportIdentity(p),audience,
     region:typeof p.inst?.map==="string"?p.inst.map:null});
    return true;
   }
   const {action}=msg;
   if(["home_claim","home_privacy","home_decor","home_view"].includes(action)){
    if(p.pendingCharacter||p.inst.dungeons.locked(p)||p.mode!=="input_v1")throw Error("social_housing_unavailable");
    if(action==="home_view"){const account=p.accountId,character=p.characterId,epoch=p.selectionEpoch||0;const view=await social.homeView(account,msg.handle);if(everyone.get(ws)===p&&p.accountId===account&&p.characterId===character&&(p.selectionEpoch||0)===epoch)send(ws,{type:"social_home_view",...view});return true}
    await social.homeAction(p.accountId,p.characterId,action,msg);await snapshot(ws,p);return true;
   }
   if(action==="friend_meet"){
    // Picked-peer target_id resolves the exact friend account (a guest
    // sharing their display name cannot redirect the rendezvous);
    // stale target_id refuses, handle stays the friends-panel path.
    const sourceActor=meetActor(ws,p);
    const picked=findTargetPeer(p,msg);
    const pickedActor=picked?meetActor(online(picked.accountId)?.[0],picked):null;
    const meetAccount=resolveTargetAccount(p,msg);
    const id=meetAccount&&typeof social.canMeetAccount==="function"
     ?await social.canMeetAccount(p.accountId,meetAccount)
     :await social.canMeet(p.accountId,msg.handle),entry=online(id);
    if(!meetActorCurrent(sourceActor)||!entry||
      (pickedActor&&(!meetActorCurrent(pickedActor)||entry[1]!==pickedActor.p)))throw Error("social_target_unavailable");
    const targetActor=meetActor(entry[0],entry[1]);
    if(!meetActorCurrent(targetActor)||meetFiltered(p,entry[1]))throw Error("social_target_unavailable");
    // Consent is an ephemeral, expiring invitation, not a teleport.
    for(const [key,r]of rendezvous)if(r.expires<=clock()||!meetInviteCurrent(r))rendezvous.delete(key);
    for(const [key,until]of meetCooldowns)if(until<=clock())meetCooldowns.delete(key);
    let pendingFromSource=0;
    for(const r of rendezvous.values()){
     if(r.source!==p.accountId)continue;
     if(r.target===id)throw Error("social_meet_cooldown");
     pendingFromSource++;
    }
    if((meetCooldowns.get(meetPairKey(p.accountId,id))||0)>clock())throw Error("social_meet_cooldown");
    if(pendingFromSource>=MEET_PENDING_PER_SOURCE||rendezvous.size>=200)throw Error("social_busy");
    const token=randomUUID();rendezvous.set(token,{source:p.accountId,target:id,expires:clock()+30000,sourceActor,targetActor});
    send(entry[0],{type:"social_meet_invite",invite_id:token,handle:p.name});send(ws,{type:"social_notice",notice:"Rendezvous request sent."});return true;
   }
   if(action==="meet_decline"){
    const r=rendezvous.get(msg.invite_id);
    // Stale/foreign decline is harmless: same refusal as a stale
    // accept, and it never deletes another peer's pending invite.
    if(!r||r.target!==p.accountId||r.expires<=clock()||r.targetActor.ws!==ws||!meetInviteCurrent(r))throw Error("social_target_unavailable");
    rendezvous.delete(msg.invite_id);
    meetCooldowns.set(meetPairKey(r.source,p.accountId),clock()+MEET_DECLINE_COOLDOWN_MS);
    const src=online(r.source);
    if(src)send(src[0],{type:"social_notice",notice:p.name+" declined the rendezvous — give them a little while before asking again."});
    return true;
   }
   if(action==="meet_accept"){
    const r=rendezvous.get(msg.invite_id);
    if(!r||r.target!==p.accountId||r.expires<=clock()||r.targetActor.ws!==ws||!meetInviteCurrent(r))throw Error("social_target_unavailable");
    rendezvous.delete(msg.invite_id);
    const src=[r.sourceActor.ws,r.sourceActor.p];
    if(typeof social.canMeetAccount==="function"){
     await social.canMeetAccount(r.source,p.accountId);
     await social.canMeetAccount(p.accountId,r.source);
    }else{
     await social.canMeet(r.source,p.name);
     await social.canMeet(p.accountId,src[1].name);
    }
    // A second endpoint may disconnect, switch or revoke consent while
    // either durable friendship/presence validation is blocked.
    if(!meetInviteCurrent(r)||r.expires<=clock())throw Error("social_target_unavailable");
    for(const [key,t]of travel)if(t.expires<=clock()||!meetActorCurrent(t.targetActor))travel.delete(key);
    if(travel.size>=200)throw Error("social_busy");
    const ticket=randomUUID();travel.set(ticket,{source:r.source,target:p.accountId,targetActor:r.targetActor,sourcePeerId:r.sourceActor.p.id,expires:clock()+120000});
    send(src[0],{type:"social_rendezvous",handle:p.name,region:p.inst.map,instance:p.inst.key,ticket});
    return true;
   }
   if(action==="mute"||action==="unmute"){
    // Ignore = the existing account mute, by name, online or offline.
    // Silent for the ignored player exactly like chat_mute; the peer's
    // recipient-side filter updates now, durable row when schema allows.
    if(typeof social.setMuteByHandle!=="function")throw Error("social_mute_unavailable");
    if(!p.ignoreHandles)p.ignoreHandles=new Map();
    if(action==="mute"&&p.ignoreHandles.size>=100)throw Error("social_mute_limit");
    // Parity with chat_mute: both paths write the same durable row,
    // so they share the 500ms toggle stamp (alternating /mute and
    // /ignore must not double the write rate), and a repeat ignore
    // of someone already ignored this session writes nothing.
    // By picked peer id the ack is uniform (see findTargetPeer): a
    // resolved target mutes durably, an unresolved one session-mutes
    // by id, and the notice never names a handle the caller did not
    // supply. The handle path keeps its named notice — the caller
    // already holds that handle.
    const targetPeer=findVisibleTargetPeer(p,msg);
    const targetAccount=targetPeer?targetPeer.accountId:null;
    if(!p.muted)p.muted=new Set();
    const known=targetAccount?p.ignoreHandles.get(targetAccount)
     :targetPeer!==undefined?(p.muted.has(msg.target_id)?"that player":null)
     :[...p.ignoreHandles.values()].find(h=>typeof msg.handle==="string"&&h.toLowerCase()===msg.handle.toLowerCase());
    if(action==="mute"&&known){
     await snapshot(ws,p);
     send(ws,{type:"social_notice",notice:"Ignoring "+known+" — their chat, whispers, letters and presence are hidden from you."});
     return true;
    }
    if(action==="mute"&&targetPeer===null&&p.muted.size>=100)throw Error("social_mute_limit");
    if(clock()-(p.lastMuteAt??-Infinity)<500)throw Error("social_cooldown");
    p.lastMuteAt=clock();
    if(targetPeer===null){
     // Unresolved picked id: session mute/unmute by id only, same
     // generic success as a resolved target. No handle fallback.
     if(action==="mute")p.muted.add(msg.target_id);else p.muted.delete(msg.target_id);
     await snapshot(ws,p);
     send(ws,{type:"social_notice",notice:action==="mute"
      ?"Ignoring that player — their chat, whispers, letters and presence are hidden from you."
      :"No longer ignoring that player."});
     return true;
    }
    const result=targetAccount&&typeof social.setMuteByAccount==="function"
     ?await social.setMuteByAccount(p.accountId,targetAccount,action==="mute")
     :await social.setMuteByHandle(p.accountId,msg.handle,action==="mute");
    if(!p.mutedAccounts)p.mutedAccounts=new Set();
    if(!p.muted)p.muted=new Set();
    const entry=online(result.account_id);
    if(action==="mute"){
     mailPresence.invalidateSeen(p.accountId);
     p.mutedAccounts.add(result.account_id);p.ignoreHandles.set(result.account_id,result.handle);
     if(entry)p.muted.add(entry[1].id);
    }else{
     p.mutedAccounts.delete(result.account_id);p.ignoreHandles.delete(result.account_id);
     if(entry)p.muted.delete(entry[1].id);
    }
    await snapshot(ws,p);
    const shown=targetPeer!==undefined?"that player":result.handle;
    send(ws,{type:"social_notice",notice:action==="mute"
     ?"Ignoring "+shown+" — their chat, whispers, letters and presence are hidden from you."
     :"No longer ignoring "+shown+"."});
    return true;
   }
   if(action==="friend_note"){
    // Private per-friend note: saved for the owner only, the friend is
    // never told. Empty text clears it. Snapshot carries it back.
    if(typeof social.setFriendNote!=="function")throw Error("social_note_unavailable");
    const result=await social.setFriendNote(p.accountId,msg.handle,msg.text);
    await snapshot(ws,p);
    send(ws,{type:"social_notice",notice:result.note
     ?"Note for "+result.handle+" saved — only you can see it."
     :"Note for "+result.handle+" cleared."});
    return true;
   }
   // target_account is controller-only: strip any client-supplied
   // value, then set it solely from a resolved online peer id.
   const data={...msg};delete data.target_account;
   if(action==="block"||action==="unblock"){
    // Moderation: uniform generic success for a picked peer id.
    // Only a visible target resolves durably (see
    // findVisibleTargetPeer); hidden/home/fabricated/offline ids
    // take the same session-only shield (blockedIds, filtered like
    // the session mute set) and never fall back to the handle, so
    // snapshot list, limit error and reconnect disclose nothing.
    const targetPeer=findVisibleTargetPeer(p,msg);
    if(targetPeer===null){
     if(!p.blockedIds)p.blockedIds=new Set();
     if(action==="block"&&!p.blockedIds.has(msg.target_id)&&p.blockedIds.size>=100)
      throw Error("social_block_limit");
     if(action==="block")p.blockedIds.add(msg.target_id);else p.blockedIds.delete(msg.target_id);
     await snapshot(ws,p);
     send(ws,{type:"social_notice",notice:"Social records updated."});
     return true;
    }
    if(targetPeer)data.target_account=targetPeer.accountId;
   }
   if(action==="friend_request"||action==="guild_invite"){
    const targetAccount=resolveSolicitationAccount(p,msg);
    if(targetAccount)data.target_account=targetAccount;
   }
   const account=p.accountId;
   const result=await social.mutate(account,action,data);
   // A restrictive mutation may complete after the sender disconnected.
   // Invalidate any earlier offline timestamp authorization even then.
   if(action==="privacy"&&result?.policy?.showPresence===false)mailPresence.invalidateSeen(account,true);
   if(action==="block"&&typeof result?.policy?.blockedAccount==="string")mailPresence.invalidateSeen(account);
   if(onMutate)onMutate(p,action,result);
   await snapshot(ws,p);
   if(action==="guild_motd"&&result){
    send(ws,{type:"social_notice",notice:result.motd
     ?"Guild message of the day updated."+(p.showPresence===false&&result.announce!==false
       ?" Your presence is hidden, so it is announced without your name.":"")
     :"Guild message of the day cleared."});
    // Tell online guildmates now (login shows it to the rest). Same
    // recipient-side mute/block filter as guild chat; names + text
    // only, never account ids or coordinates.
    // Identical re-set is a repository no-op (announce:false):
    // nothing changed, so guildmates are not re-notified.
    if(result.announce!==false){
     const recipients=await social.guildRecipients(p.accountId).catch(()=>[]);
     for(const id of recipients){
      if(id===p.accountId)continue;
      const entry=online(id);
      if(entry&&entry[1].socialEnabled&&!filtered(entry[1],p))
       send(entry[0],{type:"guild_motd_event",text:result.motd,by:result.motd_by,at:result.motd_at});
     }
    }
   }else send(ws,{type:"social_notice",notice:"Social records updated."});
  }catch(e){error(ws,/^(social_|guild_|mail_|invalid_chat$|invalid_mail$|chat_cooldown$|chat_duplicate$)/.test(e.message)?e.message:"social_storage_unavailable")}
  finally{p.socialBusy=false}
  return true;
 }
 async function redeem(account,ticket,map){
  const t=travel.get(ticket);
  if(!t||t.source!==account||t.expires<=clock())return null;
  // Source must reconnect to use the ticket, but consent from the original
  // target actor must still exist; a replacement target cannot inherit it.
  const targetCurrent=()=>meetActorCurrent(t.targetActor)&&t.targetActor.inst.map===map&&
   t.targetActor.p.showPresence!==false&&!filtered(t.targetActor.p,{accountId:account,id:t.sourcePeerId});
  if(!targetCurrent())return null;
  try{
   if(typeof social.canMeetAccount==="function")await social.canMeetAccount(account,t.target);
   else await social.canMeet(account,t.targetActor.p.name);
  }catch{return null}
  if(travel.get(ticket)!==t||t.expires<=clock()||!targetCurrent())return null;
  travel.delete(ticket);return t.targetActor.inst.key;
 }
 // Login/logout hooks for mail delivery + guild presence broadcast;
 // fire-and-forget from world_presence, never block join/close on them.
 const presenceJoin=(ws,p)=>{
  if(!p.socialEnabled)return;
  void mailPresence.onJoin(ws,p).catch(()=>{});
  // Classic MOTD on login, fire-and-forget like mail/presence. Silent
  // when guildless, unset, or the setter is muted/blocked by this peer.
  if(typeof social?.guildMotd==="function")void social.guildMotd(p.accountId).then(motd=>{
   if(motd&&everyone.get(ws)===p)send(ws,{type:"guild_motd_event",name:motd.name,text:motd.text,by:motd.by,at:motd.at,login:true});
  }).catch(()=>{});
 };
 const presenceLeave=p=>{void mailPresence.onLeave(p).catch(()=>{})};
 return {handle,snapshot,redeem,presenceJoin,presenceLeave,invalidateSeen:mailPresence.invalidateSeen};
}
module.exports={createSocialController};
