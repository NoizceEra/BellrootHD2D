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
// Looking-for-group board (lfg_v1): server-wide, in-memory only (a restart
// or disconnect clears every listing; nothing is persisted). One listing
// per peer, bounded note, 30-minute expiry, auto-cleared on party join /
// disconnect / character switch (presence hooks) and lazily pruned here
// when the seeker is gone, in a party, home, or expired. Listing shares
// the chat cooldown + dedupe; browsing has its own 2s cooldown like /who.
// Rows carry name/calling/region/level/note only — never coordinates,
// account ids, or emails — and honour show_presence opt-out plus
// mute/block in either direction silently, exactly like /who.
const LFG_CAP=50, LFG_BOARD_MAX=200, LFG_NOTE_MAX=80;
const LFG_TTL_MS=30*60*1000, LFG_LIST_COOLDOWN_MS=2000;
// Player inspect / profile card (inspect_v1): read-only card for a nearby
// player, a party member at any distance, or yourself. In-memory only,
// nothing persisted, target is never notified. Card carries name/calling/
// level/region/companion/party+LFG status only — never coordinates,
// account ids, or emails. Hidden presence and mute/block in either
// direction refuse with one generic inspect_unavailable (same as far,
// offline, home, or unknown), so probing reveals nothing. 2s cooldown
// like /who; refusals never spend it.
const INSPECT_RANGE=28, INSPECT_COOLDOWN_MS=2000;
// Player titles (titles_v1): small cozy set, server-authored labels only
// (clients send an id, never text, so nothing can be injected). Earned
// from signals already server-side: level (trialProgress), an equipped
// companion, or being in a party when chosen. Session-only like the LFG
// board: nothing persisted, disconnect/character switch clears it, no
// economy or rewards attached. Shown on nameplates (summary/title_event)
// and in /who, /inspect and LFG rows; those surfaces already honour
// show_presence opt-out and mute/block, and the change broadcast skips
// anyone who muted/blocked the wearer.
const TITLES=[
 {id:"sprout",label:"Sprout",requirement:"everyone starts as a sprout",earned:()=>true},
 {id:"root_wanderer",label:"Root Wanderer",requirement:"reach level 5",earned:p=>levelOf(p)>=5},
 {id:"bell_friend",label:"Bell Friend",requirement:"reach level 10",earned:p=>levelOf(p)>=10},
 {id:"rootkeeper",label:"Rootkeeper",requirement:"reach level 20",earned:p=>levelOf(p)>=20},
 {id:"chorling_friend",label:"Chorling Friend",requirement:"travel with a chorling companion",earned:p=>INSPECT_COMPANIONS.has(p.companion)},
 {id:"good_company",label:"Good Company",requirement:"choose it while in a party",earned:p=>!!p.partyId},
];
const TITLE_COOLDOWN_MS=2000;
// Away status (away_status_v1): /away [note] + /back. Session-only like
// titles/LFG: nothing persisted, disconnect/character switch clears it,
// no schema. Note goes through the chat sanitizer (control/bidi stripped,
// links refused) with an 80-char bound like the LFG note; empty note gets
// a cozy server default. Shown as a flag on nameplates (summary/
// away_event, no note text there) and with the note in /who + /inspect;
// those surfaces already honour show_presence opt-out and mute/block,
// and the change broadcast skips anyone who muted/blocked the player.
// Whispering an away player earns the sender one away_notice with the
// note, at most once a minute per sender/target pair — never when the
// target muted/blocked the sender or hid their presence, so the notice
// can never leak what those settings hide. Names + note only on the
// wire: never coordinates, account ids, or emails.
const AWAY_NOTE_MAX=80, AWAY_COOLDOWN_MS=2000, AWAY_NOTICE_MS=60000;
const AWAY_DEFAULT="resting a moment";
function awayState(p){return p.awayMessage?{away:true,away_message:p.awayMessage}:{away:false,away_message:""}}
function levelOf(p){return Number.isInteger(p.trialProgress?.level)?Math.min(999,Math.max(1,p.trialProgress.level)):0}
function titleLabel(p){const t=TITLES.find(t=>t.id===p.titleId);return t?t.label:""}
const INSPECT_COMPANIONS=new Set(["drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime"]);
function sanitizeMessage(input){
 if(typeof input!=="string"||input.length>500)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_MESSAGE||/https?:\/\/|www\./i.test(content))return null;
 return content;
}
function createWorldSocial({send,peers,near,clock=Date.now,canReceive=p=>p.joined,everyone=null,lfgBoard=null,worldHistory=null}){
 const world=everyone||peers; // server-wide view for /who + whisper reach
 // Shared across instances when presence injects one board, so the LFG
 // list is server-wide like /who instead of fragmenting per instance.
 const lfg=lfgBoard||new Map(); // peer id -> {note,expiresAt}
 // World chat is server-wide like /who, whisper and LFG: presence
 // injects one shared history so the channel and its join backlog span
 // every map and overflow instance instead of fragmenting per instance.
 // Nearby (22u) and party stay instance-scoped (parties are per
 // instance by construction). Reports stay per-instance.
 const history=worldHistory||[],reports=[];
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
    rows.push({id:other.id,name:other.name,title:titleLabel(other),...awayState(other),class_id:typeof other.classId==="string"?other.classId:null,region,in_party:!!other.partyId,self});
   }
   rows.sort((a,b)=>(b.self-a.self)||String(a.region).localeCompare(String(b.region))||a.name.toLowerCase().localeCompare(b.name.toLowerCase()));
   send(ws,{type:"who",total:rows.length,truncated:rows.length>WHO_CAP,players:rows.slice(0,WHO_CAP)});
   return true;
  }
  if(msg.type==="lfg"){
   const now=clock();
   // Resolve a listing to its live seeker, pruning anything stale: expired,
   // disconnected, already in a party (joining auto-clears), home, or not
   // receivable. Returns the peer or null.
   const liveSeeker=(id,entry)=>{
    if(entry.expiresAt<=now){lfg.delete(id);return null}
    let seeker=null;
    for(const other of world.values())if(other.joined&&other.id===id){seeker=other;break}
    if(!seeker||seeker.partyId||seeker.homePhase||seeker.underrootExclusive||!canReceive(seeker)){
     lfg.delete(id);return null;
    }
    return seeker;
   };
   if(msg.action==="clear"){
    const had=lfg.delete(peer.id);
    send(ws,{type:"lfg_ack",listed:false,was_listed:had});
    return true;
   }
   if(msg.action==="set"){
    // Note is optional (empty = generic looking-for-party); when present it
    // goes through the chat sanitizer (control/bidi stripped, links
    // refused) and a tighter length bound. Clients render it as plain
    // text (bbcode off), so a note can never inject markup.
    let note="";
    if(msg.note!==undefined&&msg.note!==""){
     note=typeof msg.note==="string"?sanitizeMessage(msg.note):null;
     if(!note||note.length>LFG_NOTE_MAX){send(ws,{type:"error",code:"invalid_lfg"});return true}
    }
    if(peer.partyId){lfg.delete(peer.id);send(ws,{type:"error",code:"lfg_in_party"});return true}
    if(!lfg.has(peer.id)&&lfg.size>=LFG_BOARD_MAX){send(ws,{type:"error",code:"lfg_busy"});return true}
    // Shared chat cooldown + dedupe: re-listing is a social broadcast, so
    // it neither bypasses nor resets chat pacing. Refusals spend neither.
    if(isDuplicateChat(peer.recentChats,"lfg",note||"(looking)",now)){send(ws,{type:"error",code:"chat_duplicate"});return true}
    if(now-(peer.lastChatAt||0)<COOLDOWN_MS){send(ws,{type:"error",code:"chat_cooldown"});return true}
    peer.lastChatAt=now;
    rememberChat(peer.recentChats||=[], "lfg",note||"(looking)",now);
    const expiresAt=now+LFG_TTL_MS;
    lfg.set(peer.id,{note,expiresAt});
    send(ws,{type:"lfg_ack",listed:true,note,expires_at:expiresAt,
     minutes_left:Math.round(LFG_TTL_MS/60000),hidden:peer.showPresence===false});
    return true;
   }
   if(msg.action==="list"){
    const filter=msg.filter===undefined?"":msg.filter;
    if(typeof filter!=="string"||(filter&&!WHO_FILTER.test(filter))){send(ws,{type:"error",code:"invalid_lfg"});return true}
    if(now-(peer.lastLfgListAt||0)<LFG_LIST_COOLDOWN_MS){send(ws,{type:"error",code:"lfg_cooldown"});return true}
    peer.lastLfgListAt=now;
    const needle=filter.trim().toLowerCase(),rows=[];
    for(const [id,entry]of [...lfg]){
     const seeker=liveSeeker(id,entry);
     if(!seeker)continue;
     const self=seeker===peer;
     if(!self&&(seeker.showPresence===false||filtered(seeker,peer)||filtered(peer,seeker)))continue;
     const region=typeof seeker.inst?.map==="string"?seeker.inst.map:null;
     if(needle&&!seeker.name.toLowerCase().includes(needle)&&!(region||"").toLowerCase().includes(needle)
        &&!entry.note.toLowerCase().includes(needle))continue;
     const level=Number.isInteger(seeker.trialProgress?.level)
      ?Math.min(999,Math.max(1,seeker.trialProgress.level)):null;
     rows.push({id:seeker.id,name:seeker.name,title:titleLabel(seeker),
      class_id:typeof seeker.classId==="string"?seeker.classId:null,
      region,level,note:entry.note,self,
      minutes_left:Math.max(1,Math.ceil((entry.expiresAt-now)/60000))});
    }
    rows.sort((a,b)=>(b.self-a.self)||a.minutes_left-b.minutes_left
     ||a.name.toLowerCase().localeCompare(b.name.toLowerCase()));
    send(ws,{type:"lfg",total:rows.length,truncated:rows.length>LFG_CAP,
     players:rows.slice(0,LFG_CAP),self_listed:lfg.has(peer.id)});
    return true;
   }
   send(ws,{type:"error",code:"invalid_lfg"});
   return true;
  }
  if(msg.type==="inspect"){
   const now=clock();
   let target=null;
   if(typeof msg.target_id==="string")
    for(const other of world.values())if(other.joined&&other.id===msg.target_id){target=other;break}
   const self=target===peer;
   const sameParty=!!(target&&peer.partyId&&target.partyId===peer.partyId);
   const nearby=!!(target&&[...peers.values()].includes(target)&&near(peer,target,INSPECT_RANGE));
   if(!target||!canReceive(target)||target.homePhase||target.underrootExclusive||
      (!self&&!sameParty&&!nearby)||
      (!self&&(target.showPresence===false||filtered(target,peer)||filtered(peer,target)))){
    send(ws,{type:"error",code:"inspect_unavailable"});return true;
   }
   if(now-(peer.lastInspectAt||0)<INSPECT_COOLDOWN_MS){
    send(ws,{type:"error",code:"inspect_cooldown"});return true;
   }
   peer.lastInspectAt=now;peer.lastInspectTargetId=target.id;
   const level=Number.isInteger(target.trialProgress?.level)
    ?Math.min(999,Math.max(1,target.trialProgress.level)):null;
   const listing=lfg.get(target.id);
   send(ws,{type:"inspect",name:target.name,title:titleLabel(target),...awayState(target),
    class_id:typeof target.classId==="string"?target.classId:null,
    level,region:typeof target.inst?.map==="string"?target.inst.map:null,
    companion:INSPECT_COMPANIONS.has(target.companion)?target.companion:"",
    in_party:!!target.partyId,same_party:sameParty,
    looking_for_group:!!(listing&&listing.expiresAt>now),self});
   return true;
  }
  if(msg.type==="title"){
   const now=clock();
   const view=()=>({type:"title",selected:peer.titleId||null,title:titleLabel(peer),
    titles:TITLES.map(t=>({id:t.id,label:t.label,requirement:t.requirement,earned:t.earned(peer)}))});
   if(msg.action==="list"){
    if(now-(peer.lastTitleAt||0)<TITLE_COOLDOWN_MS){send(ws,{type:"error",code:"title_cooldown"});return true}
    peer.lastTitleAt=now;send(ws,view());return true;
   }
   if(msg.action==="clear"||msg.action==="set"){
    let next=null;
    if(msg.action==="set"){
     const t=typeof msg.title==="string"?TITLES.find(t=>t.id===msg.title):undefined;
     if(!t){send(ws,{type:"error",code:"invalid_title"});return true}
     if(!t.earned(peer)){send(ws,{type:"error",code:"title_not_earned"});return true}
     next=t.id;
    }
    if(now-(peer.lastTitleAt||0)<TITLE_COOLDOWN_MS){send(ws,{type:"error",code:"title_cooldown"});return true}
    peer.lastTitleAt=now;peer.titleId=next;send(ws,view());
    // Nearby nameplates update now; muted/blocked viewers are skipped
    // silently, exactly like chat/emotes. Name + title only.
    const event={type:"title_event",id:peer.id,name:peer.name,title:titleLabel(peer)};
    for(const [otherWs,other]of peers){
     if(other===peer||!canReceive(other)||filtered(other,peer))continue;
     send(otherWs,event);
    }
    return true;
   }
   send(ws,{type:"error",code:"invalid_title"});
   return true;
  }
  if(msg.type==="away"){
   const now=clock();
   const view=()=>({type:"away",...awayState(peer),hidden:peer.showPresence===false});
   if(msg.action==="list"){send(ws,view());return true}
   if(msg.action==="clear"||msg.action==="set"){
    let next=null;
    if(msg.action==="set"){
     if(msg.note===undefined||msg.note==="")next=AWAY_DEFAULT;
     else{
      next=typeof msg.note==="string"?sanitizeMessage(msg.note):null;
      if(!next||next.length>AWAY_NOTE_MAX){send(ws,{type:"error",code:"invalid_away"});return true}
     }
     // Re-setting the identical note is a duplicate broadcast, refused
     // before the cooldown is spent, like chat dedupe.
     if(peer.awayMessage===next){send(ws,{type:"error",code:"chat_duplicate"});return true}
    }else if(!peer.awayMessage){send(ws,view());return true}
    if(now-(peer.lastAwayAt||0)<AWAY_COOLDOWN_MS){send(ws,{type:"error",code:"away_cooldown"});return true}
    peer.lastAwayAt=now;peer.awayMessage=next;send(ws,view());
    // Nearby nameplates update now; muted/blocked viewers are skipped
    // silently, exactly like chat/emotes/titles. Flag only, no note.
    const event={type:"away_event",id:peer.id,name:peer.name,away:!!next};
    for(const [otherWs,other]of peers){
     if(other===peer||!canReceive(other)||filtered(other,peer))continue;
     send(otherWs,event);
    }
    return true;
   }
   send(ws,{type:"error",code:"invalid_away"});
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
   if(!filtered(whisperTarget,peer)){
    send(whisperWs,event);
    // Away auto-notice: once a minute per pair, and only when presence
    // is not hidden (mute/block already excluded above), so it never
    // reveals more than /who would.
    if(whisperTarget.awayMessage&&whisperTarget.showPresence!==false){
     const seen=peer.awayNoticeAt||(peer.awayNoticeAt=new Map());
     if(now-(seen.get(whisperTarget.id)||0)>=AWAY_NOTICE_MS){
      seen.set(whisperTarget.id,now);
      if(seen.size>50)seen.delete(seen.keys().next().value);
      send(ws,{type:"away_notice",name:whisperTarget.name,message:whisperTarget.awayMessage});
     }
    }
   }
   return true;
  }
  if(channel==="world"){history.push({event,accountId:peer.accountId||null});if(history.length>HISTORY)history.shift()}
  // World iterates the server-wide map; homePhase peers sit in it but
  // are hidden from their instance (hideForHome), so skip them here to
  // preserve that exclusion. canReceive already drops unjoined,
  // underroot-exclusive and character-less peers.
  for(const [otherWs,other]of channel==="world"?world:peers){
   if(!canReceive(other) || filtered(other,peer))continue;
   if(channel==="world"&&other.homePhase)continue;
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
module.exports={createWorldSocial,sanitizeMessage,EMOTES,WHO_CAP,LFG_CAP,LFG_NOTE_MAX,LFG_TTL_MS,INSPECT_RANGE,INSPECT_COOLDOWN_MS,TITLES,TITLE_COOLDOWN_MS,titleLabel,AWAY_NOTE_MAX,AWAY_COOLDOWN_MS,AWAY_NOTICE_MS,AWAY_DEFAULT,awayState};
