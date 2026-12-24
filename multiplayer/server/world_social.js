"use strict";
// World/nearby/party/whisper chat with recipient-side moderation: each peer carries
// directional blockedAccounts/mutedAccounts sets (accounts THIS peer blocked
// or muted, loaded from durable social records at join and refreshed after
// block/unblock/mute actions). A one-way block stops the blocker receiving
// the blocked account; it never silences the blocker for anyone else and
// does not signal the blocked party. Session peer-id mute remains as the
// guest fallback. Reports live in one shared in-memory store (below);
// no durable moderation evidence or moderation dashboard yet.
const {isDuplicateChat,rememberChat}=require("./chat_dedupe");
const {filtered}=require("./recipient_filter");
const {cleanText,PHRASES}=require("./safety_filter");
const CHANNELS=new Set(["world","nearby","party","whisper"]);
// Proximity emotes: fixed allowlist, server-authored verb phrase (clients
// send only the id, never text, so nothing can be injected). Delivered to
// peers within nearby range (22) plus the sender echo; never in history.
const EMOTES={wave:"waves",bow:"bows",cheer:"cheers",clap:"claps",laugh:"laughs",dance:"dances among the roots",sit:"sits down to rest",thank:"offers thanks"};
const REASONS=new Set(["spam","harassment","abuse","other"]);
// Reports: one server-wide in-memory store injected by presence (like
// lfgBoard/worldHistory), so a report filed from any map/instance lands
// in the same bounded list instead of fragmenting per instance, and the
// session_reports metric reads it once. Identity is account-keyed when
// signed in (guest peer id otherwise), so the 5-per-10-minutes rate cap
// and the same-reporter/target dedupe survive reconnects and
// instance hops instead of resetting with each new peer object. Each
// record carries server-captured context only (names, regions, nearby
// flag, the target's last world/nearby/party/guild lines, plus
// whispers the reporter personally received); account
// ids stay server-side and never go on the wire, and the target is never
// notified. Nothing is persisted: a restart clears reports and windows.
const REPORT_CAP=100, REPORT_MAX=5, REPORT_WINDOW_MS=600000;
const REPORT_DEDUPE_MS=600000, REPORT_CONTEXT_LINES=3, REPORT_CONTEXT_MS=600000, REPORT_WINDOWS_MAX=10000;
const REPORT_LOOKUP_COOLDOWN_MS=1000; // offline handle lookups per peer
function createReportStore(){return {reports:[],windows:new Map()}}
// Shared filing for every report surface (chat here, mail in
// world_mail.js): same-reporter/target dedupe inside REPORT_DEDUPE_MS
// (any reason; cycling reasons must not multiply reports) stores
// nothing and spends no rate budget, so repeat clicks cannot evict
// other reports; then the per-reporter window cap; then the record
// (built lazily, so context capture is skipped on dedupe/rate-limit)
// joins the bounded store, evicting fairly: the oldest report from
// whichever source holds the most retained reports goes first, so one
// prolific reporter cannot flush everyone else's evidence. Returns
// "filed" | "duplicate" | "rate_limited"; callers ack filed and
// duplicate identically so the ack leaks no dedupe/store state.
function fileReport(store,{sourceKey,targetKey,targetAccount=null,mailId=null},now,buildRecord){
 // Dedupe matches on target account when both sides know it: a chat
 // report keys an OIDC peer as peer:acct_<hmac> while an offline mail
 // report can only key acct:<uuid>, and the same person must not be
 // double-filed across channels. A mail report also dedupes per
 // letter with no time expiry while retained (one letter = one
 // report per reporter), so it cannot be re-filed every window.
 if(store.reports.some(r=>r.source_key===sourceKey&&(
   (mailId&&r.mail_id===mailId)||
   (now-r.at<REPORT_DEDUPE_MS&&(r.target_key===targetKey||
     (targetAccount&&r.target_account===targetAccount))))))
  return "duplicate";
 let win=store.windows.get(sourceKey);
 if(!win||now-win.start>REPORT_WINDOW_MS){
  if(!win&&store.windows.size>=REPORT_WINDOWS_MAX){
   for(const [k,w]of store.windows)if(now-w.start>REPORT_WINDOW_MS)store.windows.delete(k);
   if(store.windows.size>=REPORT_WINDOWS_MAX)store.windows.delete(store.windows.keys().next().value);
  }
  win={start:now,count:0};store.windows.set(sourceKey,win);
 }
 if(win.count>=REPORT_MAX)return "rate_limited";
 win.count++;
 store.reports.push(buildRecord());
 while(store.reports.length>REPORT_CAP){
  const counts=new Map();
  for(const r of store.reports)counts.set(r.source_key,(counts.get(r.source_key)||0)+1);
  const most=Math.max(...counts.values());
  store.reports.splice(store.reports.findIndex(r=>counts.get(r.source_key)===most),1);
 }
 return "filed";
}
// Nearby/party/guild context retention: those channels have no join
// history, so without this a report about their abuse captured no lines
// at all. One shared server-wide ring (injected like the report store,
// since nearby/party delivery is per-instance but a report may be filed
// from any map) holds recent nearby/party lines for report context
// ONLY: never sent on the wire, never in join history, pruned to the
// same 10-minute context window and hard-capped. Capture is audience-
// gated: each retained line records the identity keys it was actually
// delivered to (mute/block-filtered peers are not audience), and a
// report attaches it only when the reporter was in that audience, so
// a stranger cannot extract party/nearby lines they never saw into
// the report store. World lines stay ungated (public). Whisper
// joins the ring with an audience of exactly one — the recipient it
// was actually delivered to — so only that recipient's report can
// attach it (the harassment a whisper report is about finally
// carries its evidence); the sender, bystanders and later reporters
// get nothing, and a mute/block-filtered whisper is never retained
// at all. Whisper lines hold at most a third of the ring, so a
// whisper flood cannot evict nearby/party/guild evidence. Nothing
// is persisted; a restart clears the ring with the reports.
const CONTEXT_CAP=300, CONTEXT_WHISPER_CAP=100;
function createChatContextStore(){return {lines:[]}}
// Shared by world_social (nearby/party/whisper) and the social
// controller (guild chat, which bypasses world_social): one ring,
// one cap/TTL, audience = identity keys actually delivered to,
// sender excluded.
function retainContextLine(context,line){
 if(line.channel==="whisper"){
  let whispers=context.lines.filter(l=>l.channel==="whisper");
  while(whispers.length>=CONTEXT_WHISPER_CAP){
   context.lines.splice(context.lines.indexOf(whispers[0]),1);
   whispers=whispers.slice(1);
  }
 }
 context.lines.push(line);
 while(context.lines.length&&(line.at-context.lines[0].at>REPORT_CONTEXT_MS||context.lines.length>CONTEXT_CAP))
  context.lines.shift();
}
// acct_ peer ids are a stable HMAC of the verified identity (present
// whenever OIDC verifies, repository or not); accountId is next, then
// the guest session id (stable while the guest token resumes).
function reportIdentity(p){
 if(typeof p.id==="string"&&p.id.startsWith("acct_"))return "peer:"+p.id;
 return p.accountId?"acct:"+p.accountId:"peer:"+p.id;
}
const DEED_RANGE=34, DEED_COOLDOWN_MS=250;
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
// Chat mute toggle: a state-changing toggle also fires a durable
// account-mute DB write in presence, so toggles cool down like the
// other social writes; a no-op toggle (already in the desired state)
// acks free and writes nothing, like chat dedupe.
const MUTE_COOLDOWN_MS=500;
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
// Hidden-presence broadcast warning: showPresence=false hides a player
// from /who, inspect, LFG and invites, but speaking in world/guild
// chat voluntarily discloses their name to the whole channel (world
// also lands in join history). Speech is never blocked -- it is the
// sender's own disclosure -- but the sender gets one social_notice
// per window so the opt-out is not silently defeated by a stray line.
// Nearby/party/untargeted-emote stay local (avatar already visible /
// party already shares presence), so they never warn. One throttle
// field on the peer is shared by world (here) and guild (controller),
// so alternating channels cannot double-warn.
const HIDDEN_BROADCAST_WARN_MS=600000;
function warnHiddenBroadcast(send,ws,peer,channel,now){
 if(peer.showPresence!==false)return;
 if(now-(peer.hiddenBroadcastWarnedAt??-Infinity)<HIDDEN_BROADCAST_WARN_MS)return;
 peer.hiddenBroadcastWarnedAt=now;
 send(ws,{type:"social_notice",notice:"Your presence is hidden, but speaking in "+channel+
  " chat shows your name to everyone there"+(channel==="world"?" and in recent history":"")+
  ". Nearby and party chat stay local."});
}
function awayState(p){return p.awayMessage?{away:true,away_message:p.awayMessage}:{away:false,away_message:""}}
function levelOf(p){return Number.isInteger(p.trialProgress?.level)?Math.min(999,Math.max(1,p.trialProgress.level)):0}
function titleLabel(p){const t=TITLES.find(t=>t.id===p.titleId);return t?t.label:""}
const INSPECT_COMPANIONS=new Set(["drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime"]);
function sanitizeMessage(input){
 if(typeof input!=="string"||input.length>500)return null;
 const content=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
 if(content.length<1||content.length>MAX_MESSAGE||/https?:\/\/|www\./i.test(content))return null;
 return cleanText(content);
}
function createWorldSocial({send,peers,near,clock=Date.now,canReceive=p=>p.joined,inOverworld=()=>true,everyone=null,lfgBoard=null,worldHistory=null,reportStore=null,contextStore=null,directory=null,safeChat=false}){
 // All-ages default: with safeChat on, typed text is only sent by and shown to
 // players who opted in; everyone else uses the set phrases.
 const sees=(other,event)=>!safeChat||!!event.phrase||other.freeChat===true;
 const world=everyone||peers; // server-wide view for /who + whisper reach
 // Shared across instances when presence injects one board, so the LFG
 // list is server-wide like /who instead of fragmenting per instance.
 const lfg=lfgBoard||new Map(); // peer id -> {note,expiresAt}
 // World chat is server-wide like /who, whisper and LFG: presence
 // injects one shared history so the channel and its join backlog span
 // every map and overflow instance instead of fragmenting per instance.
 // Nearby (22u) and party stay instance-scoped (parties are per
 // instance by construction). Reports use the shared store above.
 const history=worldHistory||[];
 const store=reportStore||createReportStore();
 const context=contextStore||createChatContextStore();
 // Mute target resolves server-wide like report/whisper: world chat
 // spans maps/instances, so its offenders must be mutable from any
 // map, not just the sender's instance. Hidden/home phase does not
 // shield the target; ack goes only to the muter.
 function findPeer(id){return [...world.values()].find(p=>p.joined&&canReceive(p)&&p.id===id)||null}
 // Recipient-side filter: shared recipient_filter.filtered (mute/block).
 // Nameplate events (title/away) only matter to viewers who can see
 // the actor: presence maintains each peer's AOI visible set (enter
 // 28u, exit 34u) and player_join summaries already carry the current
 // title/away, so a viewer gaining visibility is seeded then and a
 // far viewer needs no live update. Gating here also stops a title/
 // away toggle from fanning out to the whole instance. Harnesses
 // without visible sets fall back to the AOI exit radius by distance.
 function nameplateVisible(other,sender){
  if(other.visible instanceof Set)return other.visible.has(sender.id);
  return near(sender,other,34);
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
      (!self&&!sameParty&&(!nearby||!inOverworld(target)||!inOverworld(peer)))||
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
    // Visible nameplates update now (AOI-gated, see nameplateVisible);
    // muted/blocked viewers are skipped silently. Name + title only.
    const event={type:"title_event",id:peer.id,name:peer.name,title:titleLabel(peer)};
    for(const [otherWs,other]of peers){
     if(other===peer||!canReceive(other)||filtered(other,peer)||!nameplateVisible(other,peer))continue;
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
    // Visible nameplates update now (AOI-gated, see nameplateVisible);
    // muted/blocked viewers are skipped silently. Flag only, no note.
    const event={type:"away_event",id:peer.id,name:peer.name,away:!!next};
    for(const [otherWs,other]of peers){
     if(other===peer||!canReceive(other)||filtered(other,peer)||!nameplateVisible(other,peer))continue;
     send(otherWs,event);
    }
    return true;
   }
   send(ws,{type:"error",code:"invalid_away"});
   return true;
  }
  if(msg.type==="chat_mute"){
   // Uniform ack (moderation ack oracle, queued by #753): peer ids are
   // a stable HMAC, so ack-vs-invalid_target was a free online test for
   // anyone holding an id, hidden players included. Every well-formed
   // id now acks identically — visible, hidden, home, offline,
   // fabricated, self/alt — and the session mute set records the id
   // either way (bounded by the same 100 cap; truthful if they log in
   // later this session), so cooldown/limit behaviour matches across
   // classes too. The account/durable mute lands only when the target
   // actually resolves to another account; self/alt never persist and
   // filtered() exempts same-account senders, so the shadow entry
   // cannot suppress your own echo. invalid_target is shape-only.
   if(typeof msg.target_id!=="string"||!msg.target_id||msg.target_id.length>128){
    send(ws,{type:"error",code:"invalid_target"});return true;
   }
   const found=findPeer(msg.target_id);
   // Snapshot residual: account/durable landing only for a target
   // the caller could legitimately see (presence shown, not home,
   // character selected); hidden/home targets session-mute exactly
   // like fabricated ids, or the ignore list relocates the oracle.
   const target=found&&found.showPresence!==false&&!found.homePhase&&found.characterId&&
    !(found.accountId&&peer.accountId&&found.accountId===peer.accountId)?found:null;
   if(!peer.muted)peer.muted=new Set();
   if(!peer.mutedAccounts)peer.mutedAccounts=new Set();
   const want=msg.muted!==false;
   // No-op toggle: ack the current state free — no cooldown spent and
   // presence persists nothing (it keys the DB write on a real change).
   // Both sets must already agree: after a reconnect the durable
   // account mute is loaded while the session set is empty, and an
   // unmute then is a real change, not a no-op.
   const accountMuted=target?.accountId?peer.mutedAccounts.has(target.accountId):want;
   if(peer.muted.has(msg.target_id)===want&&accountMuted===want){
    send(ws,{type:"chat_mute_ack",id:msg.target_id,muted:want});return true;
   }
   if(want&&!(peer.muted.size<100&&peer.mutedAccounts.size<100)){
    send(ws,{type:"error",code:"mute_limit"});return true;
   }
   const now=clock();
   if(now-(peer.lastMuteAt??-Infinity)<MUTE_COOLDOWN_MS){
    send(ws,{type:"error",code:"mute_cooldown"});return true;
   }
   peer.lastMuteAt=now;
   if(!want){
    peer.muted.delete(msg.target_id);
    if(target?.accountId)peer.mutedAccounts.delete(target.accountId);
   }else{
    peer.muted.add(msg.target_id);
    if(target?.accountId)peer.mutedAccounts.add(target.accountId);
   }
   send(ws,{type:"chat_mute_ack",id:msg.target_id,muted:peer.muted.has(msg.target_id)});
   return true;
  }
  if(msg.type==="chat_report"){
   // Target resolves server-wide (world chat spans maps, so its
   // offenders must be reportable from any map), not just this
   // instance. Hidden presence / mute / block never shield a target:
   // reporting is exactly how a hidden or blocked offender is flagged.
   // Uniform ack (moderation ack oracle, queued by #753): ack-vs-
   // invalid_report was a free online test for a stable peer id, and
   // report_rate_limited a second one once the budget filled. Every
   // well-formed attempt now acks identically — filed, duplicate,
   // over-cap (silently not filed, like dedupe), offline, fabricated,
   // self/alt (nothing filed) — and the handle path acks immediately,
   // before its directory lookup, so timing tells nothing either.
   // invalid_report is shape-only: bad reason, malformed id/handle,
   // or no directory on this server. An offender
   // who logged off first stays reportable by handle: when no online
   // peer resolves, msg.handle goes through the mail directory
   // (existing character handles only, so guest offenders with no
   // character row stay unreportable) and files into the same shared
   // store/dedupe/rate cap, keyed acct:<uuid> so it dedupes against
   // an online or mail report of the same account. Self, nonexistent
   // and guest handles ack the same and file nothing.
   // Context still attaches by account, so their recent
   // world/audience-gated lines survive the logoff as evidence.
   const sourceKey=reportIdentity(peer);
   // Shared filing for an online peer or a synthetic offline target
   // {id:null,name:canonicalHandle,accountId,inst:null,offline:true}.
   const fileChatReport=(target)=>{
    const targetKey=target.offline?"acct:"+target.accountId:reportIdentity(target);
    if(targetKey===sourceKey)return; // self/alt: acked by caller, never filed
    const now=clock();
    const filed=fileReport(store,{sourceKey,targetKey,targetAccount:target.accountId||null},now,()=>{
     // Server-captured context: who/where from server state, plus the
     // target's recent lines across world (shared history) and nearby/
     // party/guild/whisper (context ring, audience-gated so a whisper
     // attaches only for its recipient), matched by account when known
     // so a reconnect (or a logoff) keeps the evidence, merged
     // chronologically. Client sends only target_id/handle + reason;
     // nothing here is client-authored.
     const mine=(accountId,id,key)=>key===targetKey||
      (target.accountId?accountId===target.accountId:id===target.id);
     const recentLines=[
      ...history.filter(m=>mine(m.accountId,m.event.id,m.key)&&now-m.event.at<=REPORT_CONTEXT_MS)
       .map(m=>({channel:"world",text:m.event.text,at:m.event.at})),
      ...context.lines.filter(l=>mine(l.accountId,l.id,l.key)&&now-l.at<=REPORT_CONTEXT_MS&&
        Array.isArray(l.audience)&&l.audience.includes(sourceKey))
       .map(l=>({channel:l.channel,text:l.text,at:l.at,region:l.region})),
     ].sort((a,b)=>a.at-b.at).slice(-REPORT_CONTEXT_LINES);
     const sameInstance=!peer.inst||!target.inst||peer.inst===target.inst;
     return {source_id:peer.id,source_key:sourceKey,source_name:peer.name,source_account:peer.accountId||null,
      source_region:typeof peer.inst?.map==="string"?peer.inst.map:null,
      target_id:target.id,target_key:targetKey,target_name:target.name,target_account:target.accountId||null,
      target_region:typeof target.inst?.map==="string"?target.inst.map:null,
      nearby:!target.offline&&sameInstance&&near(peer,target,22),
      ...(target.offline?{offline:true}:{}),reason:msg.reason,at:now,recent_lines:recentLines};
    });
    void filed; // filed / duplicate / rate_limited all ack identically
   };
   if(!REASONS.has(msg.reason)){
    send(ws,{type:"error",code:"invalid_report"});return true;
   }
   // A well-formed target_id is exact targeting: it acks uniformly and
   // never falls back to a handle, which could blame the wrong account
   // (mirrors resolveTargetAccount in the social controller).
   if(typeof msg.target_id==="string"&&msg.target_id&&msg.target_id.length<=128){
    let target=null;
    for(const other of world.values())if(other.joined&&canReceive(other)&&other.id===msg.target_id){target=other;break}
    if(target)fileChatReport(target);
    send(ws,{type:"chat_report_ack",target_id:msg.target_id});
    return true;
   }
   if(typeof msg.handle!=="string"||!msg.handle||!directory||typeof directory.mailTarget!=="function"){
    send(ws,{type:"error",code:"invalid_report"});return true;
   }
   // Ack before the lookup: sync-vs-DB timing must not distinguish a
   // real handle from a fabricated one. The offline branch costs a
   // directory lookup, so space lookups per peer; an over-spaced
   // attempt acks and drops, spending no report budget.
   send(ws,{type:"chat_report_ack",target_id:null});
   const lookupAt=clock();
   if(lookupAt-(peer.lastReportLookupAt??-Infinity)<REPORT_LOOKUP_COOLDOWN_MS)return true;
   peer.lastReportLookupAt=lookupAt;
   void (async()=>{
    let row=null;
    try{row=await directory.mailTarget(msg.handle,peer.accountId||null)}catch{row=null}
    // Reporter left (or switched character) during the lookup: the
    // uniform ack already went out; file nothing.
    if(!peer.joined||![...world.values()].includes(peer))return;
    if(!row||!row.account_id||row.account_id===peer.accountId)return;
    // Misattribution guard: a guest (or another account) online under
    // the same display name makes the handle ambiguous — the abuse
    // the reporter saw may be theirs, not the account holder's.
    // File nothing; if the resolved account itself is online, file
    // against that peer exactly like the online path.
    const wanted=(typeof row.handle==="string"?row.handle:msg.handle).toLowerCase();
    let online=null;
    for(const other of world.values()){
     if(!other.joined||other===peer||typeof other.name!=="string"||other.name.toLowerCase()!==wanted)continue;
     if(other.accountId===row.account_id){if(canReceive(other))online=other}
     else return;
    }
    fileChatReport(online||{id:null,name:typeof row.handle==="string"?row.handle:msg.handle,
     accountId:row.account_id,inst:null,offline:true});
   })();
   return true;
  }
  if(msg.type==="emote"){
   const verb=typeof msg.emote==="string"&&Object.hasOwn(EMOTES,msg.emote)?EMOTES[msg.emote]:undefined;
   if(!verb){send(ws,{type:"error",code:"invalid_emote"});return true}
   // Optional target must be online, in nearby range and receivable;
   // refused before the cooldown is spent, like whisper_unavailable.
   // Presence parity (inspect gate): a hidden target, a hidden sender,
   // or mute/block in either direction refuses with the same generic
   // code -- otherwise the sender echo and every bystander would get
   // target_id/target_name for a hidden or blocking player, an online
   // oracle that also publicly names them. No same-party exemption
   // (unlike whisper): the broadcast names the target to bystanders
   // outside the party too. Untargeted emotes stay voluntary speech.
   let target=null;
   if(msg.target_id!==undefined){
    if(typeof msg.target_id!=="string"||msg.target_id===peer.id){send(ws,{type:"error",code:"emote_target_unavailable"});return true}
    for(const other of peers.values())if(other.joined&&other.id===msg.target_id){target=other;break}
    if(!target||!canReceive(target)||target.homePhase||peer.homePhase||!inOverworld(target)||!inOverworld(peer)||!near(peer,target,22)||target.showPresence===false||peer.showPresence===false||filtered(target,peer)||filtered(peer,target)){send(ws,{type:"error",code:"emote_target_unavailable"});return true}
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
    if(other!==peer&&(!canReceive(other)||other.homePhase||peer.homePhase||!inOverworld(other)||!inOverworld(peer)||filtered(other,peer)||!near(peer,other,22)))continue;
    send(otherWs,event);
   }
   return true;
  }
  if(msg.type==="party_deed"){
   // A defeat by one party member, passed to nearby party members. Story and
   // quest state stay on each player's device: the receiver counts it only for
   // quests it already has open, so nobody is pulled ahead or changed back.
   const now=clock();
   if(!peer.partyId||typeof msg.kind!=="string"||!/^[a-z0-9_]{1,40}$/.test(msg.kind)||now-(peer.lastDeedAt||0)<DEED_COOLDOWN_MS)return true;
   peer.lastDeedAt=now;
   const event={type:"party_deed",id:peer.id,kind:msg.kind,discord:msg.discord===true,aloft:msg.aloft===true};
   for(const [otherWs,other]of peers){
    if(other===peer||other.partyId!==peer.partyId||!canReceive(other)||other.homePhase||filtered(other,peer)||!near(peer,other,DEED_RANGE))continue;
    send(otherWs,event);
   }
   return true;
  }
  if(msg.type==="chat_mode"){
   peer.freeChat=msg.free===true;
   send(ws,{type:"chat_mode",free:!safeChat||peer.freeChat,phrases:PHRASES});return true;
  }
  if(msg.type!=="chat")return false;
  const phrase=typeof msg.phrase==="string"&&Object.hasOwn(PHRASES,msg.phrase)?msg.phrase:null;
  if(!phrase&&msg.phrase===undefined&&safeChat&&peer.freeChat!==true){send(ws,{type:"error",code:"chat_phrases_only"});return true}
  const content=msg.phrase!==undefined?(phrase?PHRASES[phrase]:null):sanitizeMessage(msg.text),channel=msg.channel;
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
   // Home is do-not-disturb: world/guild chat already skip homePhase
   // peers, and inside a cottage the recipient cannot reply, mute or
   // report (presence gates non-home messages), so whisper refuses
   // generically like offline -- mail is the async route home.
   // Dungeon-locked peers stay reachable (party coordination).
   // Presence opt-out mirrors duel/trade/party/meet invites: hidden
   // peers are absent from /who, inspect and LFG, so a delivered
   // whisper (echo carries target_name) would be an online oracle
   // for anyone holding their peer id, and a hidden sender would
   // disclose themselves into a line they cannot be replied on.
   // Either direction hidden refuses generically like offline,
   // before cooldown/dedupe -- except same-party, whose roster and
   // party chat already share presence. Mail is the async route.
   const sameParty=!!(whisperTarget&&peer.partyId&&whisperTarget.partyId===peer.partyId);
   if(!whisperTarget||!canReceive(whisperTarget)||whisperTarget.homePhase||peer.homePhase||
      (!sameParty&&(whisperTarget.showPresence===false||peer.showPresence===false))){send(ws,{type:"error",code:"whisper_unavailable"});return true}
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
  if(phrase)event.phrase=phrase;
  if(channel==="whisper"){
   // Never enters world history; only sender echo + recipient (unless the
   // recipient muted/blocked the sender, which stays silent both ways).
   event.target_id=whisperTarget.id;event.target_name=whisperTarget.name;
   send(ws,event);
   if(!filtered(whisperTarget,peer)&&sees(whisperTarget,event)){
    send(whisperWs,event);
    // Retain for report context only, audience = the recipient alone
    // (see createChatContextStore): their report can attach the line
    // they actually received; nobody else's can. Filtered whispers
    // above never reach here, so a blocked sender cannot seed the
    // ring or manufacture evidence the recipient never saw.
    retainContextLine(context,{channel,text:content,at:now,id:peer.id,accountId:peer.accountId||null,
     key:reportIdentity(peer),audience:[reportIdentity(whisperTarget)],
     region:typeof peer.inst?.map==="string"?peer.inst.map:null});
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
  if(channel==="world"){history.push({event,accountId:peer.accountId||null,key:reportIdentity(peer)});if(history.length>HISTORY)history.shift()}
  // World iterates the server-wide map; homePhase peers sit in it but
  // are hidden from their instance (hideForHome), so skip them here to
  // preserve that exclusion. canReceive already drops unjoined,
  // underroot-exclusive and character-less peers.
  const audience=[];
  for(const [otherWs,other]of channel==="world"||channel==="party"?world:peers){
   if(!canReceive(other) || filtered(other,peer)||(other!==peer&&!sees(other,event)))continue;
   if(channel==="world"&&other.homePhase)continue;
   if(channel==="nearby"&&(other!==peer&&(other.homePhase||peer.homePhase||!inOverworld(other)||!inOverworld(peer))||!near(peer,other,22)))continue;
   if(channel==="party"&&other.partyId!==peer.partyId)continue;
   send(otherWs,event);
   if(other!==peer)audience.push(reportIdentity(other));
  }
  if(channel==="world")warnHiddenBroadcast(send,ws,peer,"world",now);
  if(channel==="nearby"||channel==="party"){
   // Retain for report context only (see createChatContextStore):
   // bounded ring, aged out with the context window, audience-gated
   // at capture. Retention grants nobody a new audience.
   retainContextLine(context,{channel,text:content,at:now,id:peer.id,accountId:peer.accountId||null,
    key:reportIdentity(peer),audience,
    region:typeof peer.inst?.map==="string"?peer.inst.map:null});
  }
  return true;
 }
 function onJoin(ws,peer){
  send(ws,{type:"chat_history",messages:history.filter(m=>sees(peer,m.event)&&!peer.muted?.has(m.event.id)&&!peer.blockedIds?.has(m.event.id)&&!(m.accountId&&(peer.blockedAccounts?.has(m.accountId)||peer.mutedAccounts?.has(m.accountId)))).slice(-15).map(m=>m.event)});
 }
 return {handle,onJoin,reportCount:()=>store.reports.length,
  reportSnapshot:()=>store.reports.map(r=>({...r,recent_lines:r.recent_lines.map(l=>({...l}))})),sanitizeMessage};
}
module.exports={createWorldSocial,createReportStore,fileReport,REPORT_REASONS:REASONS,createChatContextStore,retainContextLine,reportIdentity,CONTEXT_CAP,CONTEXT_WHISPER_CAP,REPORT_CAP,REPORT_MAX,REPORT_WINDOW_MS,REPORT_DEDUPE_MS,REPORT_LOOKUP_COOLDOWN_MS,REPORT_CONTEXT_LINES,REPORT_CONTEXT_MS,sanitizeMessage,EMOTES,WHO_CAP,LFG_CAP,LFG_NOTE_MAX,LFG_TTL_MS,INSPECT_RANGE,INSPECT_COOLDOWN_MS,TITLES,TITLE_COOLDOWN_MS,MUTE_COOLDOWN_MS,titleLabel,AWAY_NOTE_MAX,AWAY_COOLDOWN_MS,AWAY_NOTICE_MS,AWAY_DEFAULT,awayState,HIDDEN_BROADCAST_WARN_MS,warnHiddenBroadcast};
