"use strict";
// Ephemeral invitation-only groups (max 4). Authored for shared-world social
// play; membership alone grants nothing — rewards additionally require
// server-validated proximity + recent contribution (world_progression.js).
//
// Reconnect grace: an abnormal disconnect (network drop, tab close, heartbeat
// terminate) holds the member's seat for PARTY_GRACE_MS instead of removing
// them, so a client auto-reconnect (backoff caps at 60s) rejoins its party
// without a fresh invite. The held seat still counts toward the cap of 4 and
// the invite budget; an offline member receives no chat and no rewards (both
// route through live peers only) and cannot anchor a shared payout. Explicit
// party_leave and clean/abuse closes never create a seat.
//
// Ready check (ready_check_v1): the effective leader asks every online
// member "ready?"; in-memory on the party, 30s to answer, starter counts
// ready, away seats and members who muted/blocked the starter are left
// out silently (never signalled, never named not-ready). One active check
// per party, 10s start cooldown per leader, answers may flip until the
// check finishes (all answered, expiry via tick, or the roster shrinks).
// Payloads carry names + ready flags only — no coordinates/account ids.
//
// Party markers (party_markers_v1): the effective leader tags online
// members with one cozy marker each (bell/leaf/star/moon/acorn/feather,
// each marker unique in the party — reassigning moves it) so a group can
// say "follow the bell" without coordinates. In-memory on the party, no
// schema/save change. Anyone may clear their own marker; only the leader
// sets or clears others'. A member who muted/blocked the setter is not
// sent that marker (broadcast or /marks list) and is never told why.
// Markers die with membership and on disconnect (away seats unmarked).
// Payloads carry names + marker ids only — no coordinates/account ids.
//
// Party loot rules (loot_rules_v1): the effective leader sets the party's
// sharing agreement — free_for_all (default), round_robin (a turn pointer
// for the next pick, advanced by the turn holder or leader with /loot
// next), or need_greed (members /roll need|greed|pass, server rolls
// 1-100). This is a social agreement layer only: it never changes server
// payouts (eligible nearby members still each receive shared rewards),
// moves no items, and touches no economy/save state, so it cannot dup or
// lose anything. In-memory on the party, no schema change. A member who
// muted/blocked the setter sees the default free-for-all view and is not
// sent that setter's rolls; nobody is told why. Payloads carry names,
// rule ids and roll numbers only — no coordinates/account ids.
//
// Party ping (party_ping_v1): any online member rings a cozy preset signal
// (here/help/look/ready/wait/go — allowlisted kinds, never free text) to the
// rest of the party: a chat notice plus a brief nameplate flash client-side.
// Session-only, nothing stored on the party beyond the sender's last-ping
// stamp; no schema/save change. 3s cooldown per sender; repeating the same
// kind inside 5s echoes to the sender only (dedupe). A member who
// muted/blocked the sender is skipped silently, and a sender who turned
// show_presence off is never broadcast (self echo only) — nobody is told
// why. Away seats receive nothing. Payloads carry name + kind only — no
// coordinates, peer/account ids, or emails.
//
// Party banner (party_banner_v1): the effective leader pins a short goal
// line ("Rootside errands, slow pace") the whole party can re-read with
// /banner; it rides every roster sync so a joiner sees what the group is
// up to. Session-only in-memory on the party, no schema/save change, and
// it grants nothing. Same text rules as guild MOTD (sanitized, no links,
// <=80 chars). A member who muted/blocked the setter sees an empty banner
// silently, and a setter who turned show_presence off is never shown to
// others (self view only) — nobody is told why. Payloads carry text +
// setter name only — no coordinates, peer/account ids, or emails.
//
// Kick/decline: only the effective leader (the acting leader while the
// original's seat is held away, same rule as invites) may kick, including
// an away member — kicking a held seat drops it, so a later reconnect does
// not restore. Declining deletes the invite at once, freeing the inviter's
// anti-spam slot immediately instead of at TTL expiry.
//
// Invite anti-grief (mirrors world_duel.js / trade): mute/block (session
// peer ids + cached durable account sets) and hidden presence in either
// direction refuse with the generic party_target_unavailable and the
// target is never notified; accept re-validates the same filter. A
// recipient decline rests the pair for DECLINE_COOLDOWN_MS both
// directions, so a decline cannot be answered with a fresh invite every
// 3s; the freed slot still serves other targets at once.
const {randomUUID}=require("node:crypto");
const {cleanText}=require("./safety_filter");
const {filtered}=require("./recipient_filter");
const MAX_MEMBERS=4, INVITE_TTL_MS=30000, PARTY_GRACE_MS=120000;
// Walking to another map closes the connection too. Story chapters played away
// from the shared maps take a while, so that seat is held much longer.
const TRAVEL_GRACE_MS=3600000;
const READY_TTL_MS=30000, READY_COOLDOWN_MS=10000;
const MARKERS=["bell","leaf","star","moon","acorn","feather"], MARKER_COOLDOWN_MS=1000;
const PING_KINDS=["here","help","look","ready","wait","go"], PING_COOLDOWN_MS=3000, PING_DEDUPE_MS=5000;
const BANNER_MAX=80, BANNER_COOLDOWN_MS=2000;
const LOOT_RULES=["free_for_all","round_robin","need_greed"], LOOT_COOLDOWN_MS=2000, LOOT_NEXT_COOLDOWN_MS=1000, ROLL_COOLDOWN_MS=3000;
const DECLINE_COOLDOWN_MS=30000;
function createWorldParties({peers,send,near,canReceive=p=>p.joined,clock=Date.now,rng=Math.random}){
 const parties=new Map(),invites=new Map();
 const pairCooldowns=new Map(); // sorted peer-id pair -> until; decline anti-spam
 function pairKey(a,b){return a<b?a+"\0"+b:b+"\0"+a}
 function peerById(id){for(const [ws,p]of peers)if(canReceive(p)&&p.id===id)return {ws,p};return null}
 function members(party){return [...party.members].map(id=>{
  // The departing peer is still in the peers map when the away roster
  // broadcasts, so a held seat wins over a live lookup.
  const seat=party.offline.get(id);
  if(seat)return {id,name:seat.name,online:false};
  const live=peerById(id)?.p;
  return live?{id,name:live.name,online:true}:null;
 }).filter(Boolean)}
 // While the leader's seat is held offline, the first online member acts as
 // leader for invite/accept so the party is not invite-locked; the original
 // leader resumes on return, promotion only happens when a seat expires.
 function effectiveLeader(party){
  if(!party.offline.has(party.leader))return party.leader;
  for(const id of party.members)if(!party.offline.has(id))return id;
  return party.leader;
 }
 function broadcastParty(party){for(const id of party.members){const entry=peerById(id);if(entry){sendBanner(entry.ws,entry.p,party,false);send(entry.ws,{type:"party_state",id:party.id,leader:effectiveLeader(party),members:members(party)});sendMarkers(entry.ws,entry.p,party);sendLoot(entry.ws,entry.p,party,false)}}}
 function markerRows(party,viewer){const rows=[];
  for(const [id,m] of party.markers||[]){const live=peerById(id)?.p;if(!live||party.offline.has(id))continue;
   const setter=peerById(m.by)?.p;
   // Offline setter (away seat / left): fall back to the stored
   // account id, mirroring bannerView, so a durable mute/block of
   // the setter still hides their marker rows.
   if(viewer.id!==m.by&&filtered(viewer,setter||{id:m.by,accountId:m.byAccountId}))continue;
   rows.push({id,name:live.name,marker:m.marker});}
  return rows}
 function sendMarkers(ws,viewer,party){send(ws,{type:"party_markers",markers:markerRows(party,viewer)})}
 function broadcastMarkers(party){for(const id of party.members){const entry=peerById(id);if(entry)sendMarkers(entry.ws,entry.p,party)}}
 function lootOf(party){return party.loot??={rule:"free_for_all",by:null,byName:"",byAccountId:null,turnId:null}}
 function onlineIds(party){return [...party.members].filter(id=>!party.offline.has(id)&&peerById(id))}
 // Turn pointer only ever names an online member; when its holder leaves
 // or disconnects it advances to the next online member in join order.
 function advanceTurn(party,fromId){
  const order=[...party.members],start=order.indexOf(fromId);
  for(let step=1;step<=order.length;step++){
   const id=order[(start+step)%order.length];
   if(id!==fromId&&!party.offline.has(id)&&peerById(id)){lootOf(party).turnId=id;return}
  }
  lootOf(party).turnId=onlineIds(party)[0]||null;
 }
 function lootView(party,viewer){
  const loot=lootOf(party);
  // Mute/block of the setter: silently show the default agreement.
  if(loot.by&&viewer.id!==loot.by&&filtered(viewer,{id:loot.by,accountId:loot.byAccountId}))
   return {rule:"free_for_all",by_name:"",turn:null};
  let turn=null;
  if(loot.rule==="round_robin"){
   if(!loot.turnId||party.offline.has(loot.turnId)||!peerById(loot.turnId))
    loot.turnId=onlineIds(party)[0]||null;
   const holder=loot.turnId?peerById(loot.turnId)?.p:null;
   if(holder)turn={id:holder.id,name:holder.name};
  }
  return {rule:loot.rule,by_name:loot.byName,turn};
 }
 function sendLoot(ws,viewer,party,announce){send(ws,{type:"party_loot_rule",...lootView(party,viewer),announce:!!announce})}
 function broadcastLoot(party){for(const id of party.members){const entry=peerById(id);if(entry)sendLoot(entry.ws,entry.p,party,true)}}
 function handleLoot(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  const unavailable=()=>send(ws,{type:"error",code:"party_loot_unavailable"});
  if(!party||!party.members.has(p.id))return unavailable();
  const loot=lootOf(party),leader=effectiveLeader(party)===p.id;
  if(msg.action==="list"){sendLoot(ws,p,party,true);return}
  if(msg.action==="set"){
   if(!leader||!LOOT_RULES.includes(msg.rule))return unavailable();
   // Dedupe: re-setting the current rule echoes state to the sender only.
   if(loot.rule===msg.rule){sendLoot(ws,p,party,true);return}
   if(clock()-(p.lastLootRuleAt||0)<LOOT_COOLDOWN_MS)
    return send(ws,{type:"error",code:"party_loot_cooldown"});
   p.lastLootRuleAt=clock();
   loot.rule=msg.rule;loot.by=p.id;loot.byName=p.name;loot.byAccountId=p.accountId||null;
   loot.turnId=msg.rule==="round_robin"?(onlineIds(party).includes(p.id)?p.id:onlineIds(party)[0]||null):null;
   broadcastLoot(party);return;
  }
  if(msg.action==="next"){
   if(loot.rule!=="round_robin")return unavailable();
   lootView(party,p); // settle a stale turn pointer before judging
   if(!leader&&loot.turnId!==p.id)return unavailable();
   if(onlineIds(party).length<2){sendLoot(ws,p,party,true);return}
   if(clock()-(p.lastLootNextAt||0)<LOOT_NEXT_COOLDOWN_MS)
    return send(ws,{type:"error",code:"party_loot_cooldown"});
   p.lastLootNextAt=clock();
   advanceTurn(party,loot.turnId);
   broadcastLoot(party);return;
  }
  if(msg.action==="roll"){
   if(loot.rule!=="need_greed"||!["need","greed","pass"].includes(msg.choice))
    return unavailable();
   if(clock()-(p.lastLootRollAt||0)<ROLL_COOLDOWN_MS)
    return send(ws,{type:"error",code:"party_roll_cooldown"});
   p.lastLootRollAt=clock();
   const roll=msg.choice==="pass"?0:1+Math.floor(rng()*100);
   for(const id of party.members){const entry=peerById(id);
    if(entry&&(id===p.id||!filtered(entry.p,p)))
     send(entry.ws,{type:"party_loot_roll",id:p.id,name:p.name,choice:msg.choice,roll});}
   return;
  }
  return unavailable();
 }
 function handlePing(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  const unavailable=()=>send(ws,{type:"error",code:"party_ping_unavailable"});
  if(!party||!party.members.has(p.id)||!PING_KINDS.includes(msg.kind))return unavailable();
  const others=onlineIds(party).filter(id=>id!==p.id);
  if(others.length===0)return unavailable();
  const echo=()=>send(ws,{type:"party_ping",name:p.name,kind:msg.kind});
  // Dedupe: the same kind again inside the window echoes to self only —
  // no re-broadcast, no cooldown error, and the window does not extend.
  if(p.lastPingKind===msg.kind&&clock()-(p.lastPingAt||0)<PING_DEDUPE_MS){echo();return}
  if(clock()-(p.lastPingAt||0)<PING_COOLDOWN_MS)
   return send(ws,{type:"error",code:"party_ping_cooldown"});
  p.lastPingAt=clock();p.lastPingKind=msg.kind;
  echo();
  // Presence opt-out: an opted-out sender is never broadcast, silently.
  if(p.showPresence===false)return;
  for(const id of others){const entry=peerById(id);
   if(entry&&!filtered(entry.p,p))send(entry.ws,{type:"party_ping",name:p.name,kind:msg.kind});}
 }
 function bannerOf(party){return party.banner??={text:"",by:null,byName:"",byAccountId:null,byPresence:true}}
 function cleanBanner(input){
  if(typeof input!=="string"||input.length>500)return null;
  const text=input.normalize("NFKC").replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u202a-\u202e\u2060]/g," ").trim().replace(/\s+/g," ");
  if(text.length>BANNER_MAX||/https?:\/\/|www\./i.test(text))return null;
  return cleanText(text);
 }
 function bannerView(party,viewer){
  const banner=bannerOf(party);
  if(!banner.text)return {text:"",by_name:""};
  if(viewer.id!==banner.by){
   const setter=peerById(banner.by)?.p;
   const presenceOff=setter?setter.showPresence===false:banner.byPresence===false;
   if(presenceOff||filtered(viewer,{id:banner.by,accountId:banner.byAccountId}))
    return {text:"",by_name:""};
  }
  return {text:banner.text,by_name:banner.byName};
 }
 function sendBanner(ws,viewer,party,announce){send(ws,{type:"party_banner",...bannerView(party,viewer),announce:!!announce})}
 function broadcastBanner(party){for(const id of party.members){const entry=peerById(id);if(entry)sendBanner(entry.ws,entry.p,party,true)}}
 function handleBanner(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  const unavailable=()=>send(ws,{type:"error",code:"party_banner_unavailable"});
  if(!party||!party.members.has(p.id))return unavailable();
  const banner=bannerOf(party);
  if(msg.action==="list"){sendBanner(ws,p,party,true);return}
  if(msg.action!=="set"&&msg.action!=="clear")return unavailable();
  if(effectiveLeader(party)!==p.id)return unavailable();
  const text=msg.action==="clear"?"":cleanBanner(msg.text);
  if(text===null)return unavailable();
  if(banner.text===text){sendBanner(ws,p,party,true);return}
  if(clock()-(p.lastPartyBannerAt||0)<BANNER_COOLDOWN_MS)
   return send(ws,{type:"error",code:"party_banner_cooldown"});
  p.lastPartyBannerAt=clock();
  banner.text=text;banner.by=text?p.id:null;banner.byName=text?p.name:"";
  banner.byAccountId=text?(p.accountId||null):null;banner.byPresence=p.showPresence!==false;
  broadcastBanner(party);
 }
 function handleMarker(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  const unavailable=()=>send(ws,{type:"error",code:"party_marker_unavailable"});
  if(!party||!party.members.has(p.id))return unavailable();
  party.markers??=new Map();
  if(msg.action==="list"){sendMarkers(ws,p,party);return}
  const leader=effectiveLeader(party)===p.id;
  if(msg.action==="clear_all"){
   if(!leader)return unavailable();
   if(party.markers.size===0){sendMarkers(ws,p,party);return}
   if(clock()-(p.lastPartyMarkerAt||0)<MARKER_COOLDOWN_MS)
    return send(ws,{type:"error",code:"party_marker_cooldown"});
   p.lastPartyMarkerAt=clock();party.markers.clear();broadcastMarkers(party);return;
  }
  if(msg.action!=="set"&&msg.action!=="clear")return unavailable();
  if(typeof msg.target_id!=="string"||!party.members.has(msg.target_id)||party.offline.has(msg.target_id)||!peerById(msg.target_id))
   return unavailable();
  // Leader sets/clears anyone; a member may only clear their own marker.
  if(!leader&&!(msg.action==="clear"&&msg.target_id===p.id))return unavailable();
  if(msg.action==="set"&&!MARKERS.includes(msg.marker))return unavailable();
  const current=party.markers.get(msg.target_id);
  // Dedupe: repeating the same assignment (or clearing nothing) echoes
  // state to the sender only — no broadcast, no cooldown spent.
  if(msg.action==="set"&&current?.marker===msg.marker){sendMarkers(ws,p,party);return}
  if(msg.action==="clear"&&!current){sendMarkers(ws,p,party);return}
  if(clock()-(p.lastPartyMarkerAt||0)<MARKER_COOLDOWN_MS)
   return send(ws,{type:"error",code:"party_marker_cooldown"});
  p.lastPartyMarkerAt=clock();
  if(msg.action==="clear")party.markers.delete(msg.target_id);
  else{for(const [id,m] of party.markers)if(m.marker===msg.marker)party.markers.delete(id);
   party.markers.set(msg.target_id,{marker:msg.marker,by:p.id,byAccountId:p.accountId||null});}
  broadcastMarkers(party);
 }
 // Dead invites must not hold anti-spam slots: purge every pending invite
 // touching a peer who disconnects/switches character or who just joined a
 // party (their other invites can no longer be accepted).
 function purgeInvitesFor(id){for(const [inviteId,pending]of invites)if(pending.source===id||pending.target===id)invites.delete(inviteId)}
 // A partyId naming no live party (defensive: partial teardown) or a party
 // the peer no longer belongs to must not wedge the peer out of
 // inviting/accepting forever, nor share rewards with a party they left.
 function normalize(p){if(p.partyId&&!parties.get(p.partyId)?.members.has(p.id))p.partyId=null}
 // Recipient filtering is the shared recipient_filter.filtered (session
 // mute + blockedIds shield + durable account sets); the hand-rolled
 // copy omitted blockedIds, so banner/loot/ping/invite leaked past a
 // session block shield.
 // Invite privacy, both directions (like duel): either side muting/
 // blocking the other or hiding presence makes the pair unavailable,
 // with no signal about which rule fired.
 function inviteFiltered(a,b){
  return a.showPresence===false||b.showPresence===false||filtered(a,b)||filtered(b,a);
 }
 function readyRows(party,check){return [...check.required].map(id=>{
  const live=peerById(id)?.p;
  return live?{id,name:live.name,ready:check.responses.has(id)?check.responses.get(id):null}:null;
 }).filter(Boolean)}
 function broadcastReady(party){
  const check=party.readyCheck;if(!check)return;
  const payload={type:"party_ready_check",check_id:check.id,from:check.from,
   name:check.fromName,expires_at:check.expiresAt,members:readyRows(party,check)};
  for(const id of check.required){const entry=peerById(id);if(entry)send(entry.ws,payload)}
 }
 function finishReady(party,expired){
  const check=party.readyCheck;if(!check)return;
  party.readyCheck=null;
  const rows=readyRows(party,check);
  const notReady=rows.filter(r=>r.ready!==true).map(r=>r.name);
  const payload={type:"party_ready_result",check_id:check.id,
   all_ready:notReady.length===0&&rows.length>0,
   ready_count:rows.filter(r=>r.ready===true).length,total:rows.length,
   not_ready:notReady,expired:!!expired};
  for(const id of check.required){const entry=peerById(id);if(entry)send(entry.ws,payload)}
 }
 function maybeFinishReady(party){
  const check=party.readyCheck;if(!check)return;
  if(check.required.size===0){party.readyCheck=null;return}
  if([...check.required].every(id=>check.responses.has(id)))finishReady(party,false);
  else broadcastReady(party);
 }
 function startReady(ws,p){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  // One refusal for not-in-party / not-leader / nobody to ask, like kick:
  // probing reveals nothing, and a member who muted/blocked the leader is
  // simply not asked (their absence is never explained to anyone).
  const required=new Set();
  if(party&&party.members.has(p.id)&&effectiveLeader(party)===p.id){
   required.add(p.id);
   for(const id of party.members){
    if(id===p.id||party.offline.has(id))continue;
    const entry=peerById(id);
    if(entry&&!filtered(entry.p,p))required.add(id);
   }
  }
  if(required.size<2){send(ws,{type:"error",code:"ready_check_unavailable"});return}
  if(party.readyCheck){send(ws,{type:"error",code:"ready_check_active"});return}
  if(clock()-(p.lastReadyCheckAt||0)<READY_COOLDOWN_MS){
   send(ws,{type:"error",code:"ready_check_cooldown"});return}
  p.lastReadyCheckAt=clock();
  party.readyCheck={id:randomUUID(),from:p.id,fromName:p.name,required,
   responses:new Map([[p.id,true]]),expiresAt:clock()+READY_TTL_MS};
  broadcastReady(party);
 }
 function respondReady(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  const check=party?.readyCheck;
  if(typeof msg.ready!=="boolean"||!check||!check.required.has(p.id)){
   send(ws,{type:"error",code:"ready_check_unavailable"});return}
  if(check.responses.get(p.id)===msg.ready){ // repeat answer: echo state to self only
   send(ws,{type:"party_ready_check",check_id:check.id,from:check.from,
    name:check.fromName,expires_at:check.expiresAt,members:readyRows(party,check)});
   return;
  }
  check.responses.set(p.id,msg.ready);
  maybeFinishReady(party);
 }
 function removeMember(party,id){
  if(party.loot?.rule==="round_robin"&&party.loot.turnId===id)advanceTurn(party,id);
  party.members.delete(id);party.offline.delete(id);party.markers?.delete(id);
  if(party.members.size===0){parties.delete(party.id);return}
  if(party.leader===id)party.leader=party.members.values().next().value;
  broadcastParty(party);
  if(party.readyCheck){party.readyCheck.required.delete(id);
   party.readyCheck.responses.delete(id);maybeFinishReady(party)}
 }
 // Expired grace seats leave exactly like an explicit leave. Called from the
 // presence ticker and lazily before seat lookups, so a stale seat never
 // restores and never blocks the cap past its window.
 function tick(){
  const now=clock();
  for(const [key,until]of [...pairCooldowns])if(until<=now)pairCooldowns.delete(key);
  for(const party of [...parties.values()]){
   for(const [id,seat]of [...party.offline])
    if(seat.expiresAt<=now&&parties.has(party.id))removeMember(party,id);
   if(party.readyCheck&&party.readyCheck.expiresAt<=now)finishReady(party,true);
  }
 }
 function invite(ws,p,msg,blockedAccounts){
  tick();normalize(p);
  const target=peerById(msg.target_id);
  if(target)normalize(target.p);
  if(typeof msg.target_id!=="string"||!target||target.p.id===p.id||target.p.partyId||
     blockedAccounts.has(target.p.accountId)||inviteFiltered(p,target.p)||
     !near(p,target.p,20)||p.partyId&&effectiveLeader(parties.get(p.partyId))!==p.id){
   send(ws,{type:"error",code:"party_target_unavailable"});return;
  }
  const party=p.partyId?parties.get(p.partyId):null;
  if(party&&party.members.size>=MAX_MEMBERS){send(ws,{type:"error",code:"party_full"});return}
  // Anti-spam: prune first so rejections below never consume the cooldown.
  // One pending invite per source+target (the original stays acceptable),
  // and a source may hold at most its party's open slots in pending invites,
  // so a few inviters cannot fill the instance-wide cap for everyone.
  for(const [id,pending] of invites)if(pending.expires<clock())invites.delete(id);
  let pendingFromSource=0;
  for(const pending of invites.values()){
   if(pending.source!==p.id)continue;
   if(pending.target===target.p.id){send(ws,{type:"error",code:"party_invite_cooldown"});return}
   pendingFromSource++;
  }
  if((pairCooldowns.get(pairKey(p.id,target.p.id))||0)>clock()){
   send(ws,{type:"error",code:"party_invite_cooldown"});return;
  }
  if(pendingFromSource>=MAX_MEMBERS-(party?party.members.size:1)||invites.size>=100){
   send(ws,{type:"error",code:"party_invites_busy"});return;
  }
  if(clock()-(p.lastPartyInvite||0)<3000){send(ws,{type:"error",code:"party_invite_cooldown"});return}
  p.lastPartyInvite=clock();
  const inviteId=randomUUID();invites.set(inviteId,{source:p.id,target:target.p.id,expires:clock()+INVITE_TTL_MS});
  send(target.ws,{type:"party_invite",invite_id:inviteId,from:p.id,name:p.name,expires_at:clock()+INVITE_TTL_MS});
  send(ws,{type:"party_invite_sent",target:target.p.id});
 }
 function accept(ws,p,msg,blockedAccounts){
  tick();
  if(typeof msg.invite_id!=="string")return send(ws,{type:"error",code:"invalid_party_invite"});
  const inv=invites.get(msg.invite_id);
  if(!inv || inv.target!==p.id){send(ws,{type:"error",code:"invalid_party_invite"});return}
  invites.delete(msg.invite_id);
  normalize(p);
  const sender=peerById(inv.source);
  if(sender)normalize(sender.p);
  if(inv.expires<clock()||!sender||blockedAccounts.has(sender.p.accountId)||inviteFiltered(sender.p,p)||p.partyId||!near(sender.p,p,20)){
   send(ws,{type:"error",code:"invalid_party_invite"});return;
  }
  let party=sender.p.partyId?parties.get(sender.p.partyId):null;
  if(party && (effectiveLeader(party)!==sender.p.id||party.members.size>=MAX_MEMBERS)){
   send(ws,{type:"error",code:"party_full"});return;
  }
  if(!party){party={id:randomUUID(),leader:sender.p.id,members:new Set([sender.p.id]),offline:new Map()};
   sender.p.partyId=party.id;parties.set(party.id,party);}
  party.members.add(p.id);p.partyId=party.id;purgeInvitesFor(p.id);broadcastParty(party);
 }
 function decline(ws,p,msg){
  tick();
  if(typeof msg.invite_id!=="string")return send(ws,{type:"error",code:"invalid_party_invite"});
  const inv=invites.get(msg.invite_id);
  // Stale/foreign decline is harmless: same refusal as a stale accept, and
  // it never deletes or reveals another peer's pending invite.
  if(!inv||inv.target!==p.id){send(ws,{type:"error",code:"invalid_party_invite"});return}
  invites.delete(msg.invite_id);
  if(inv.expires<clock()){send(ws,{type:"error",code:"invalid_party_invite"});return}
  // The pair rests a while so a decline cannot be answered with a fresh
  // invite every few seconds (slot still frees for other targets).
  pairCooldowns.set(pairKey(inv.source,p.id),clock()+DECLINE_COOLDOWN_MS);
  const sender=peerById(inv.source);
  if(sender)send(sender.ws,{type:"party_invite_declined",by:p.id,name:p.name});
 }
 function kick(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  // One refusal code for every failure (not leader, target not a member,
  // self-kick, malformed id) so probing reveals nothing about the roster.
  if(typeof msg.target_id!=="string"||!party||!party.members.has(p.id)||
     effectiveLeader(party)!==p.id||msg.target_id===p.id||!party.members.has(msg.target_id)){
   send(ws,{type:"error",code:"party_kick_unavailable"});return;
  }
  const targetId=msg.target_id;
  const seat=party.offline.get(targetId);
  const entry=peerById(targetId);
  const targetName=seat?seat.name:(entry?entry.p.name:"Adventurer");
  // Pending invites touching the kicked peer die with the membership, so a
  // later accept cannot resurrect them into a party via a stale invite.
  purgeInvitesFor(targetId);
  if(entry&&entry.p.partyId===party.id){
   entry.p.partyId=null;
   send(entry.ws,{type:"party_kicked",by:p.id,name:p.name});
  }
  // removeMember drops any held seat and broadcasts the new roster (and
  // promotes a new leader when the away original leader is kicked).
  removeMember(party,targetId);
  send(ws,{type:"party_kick_sent",target:targetId,name:targetName});
 }
 function promote(ws,p,msg){
  tick();normalize(p);
  const party=p.partyId?parties.get(p.partyId):null;
  // One refusal code for every failure, like kick. Only the sitting leader
  // may hand over leadership: an acting leader covering an away seat cannot
  // promote (least of all themselves), and the target must be an online
  // member who can actually lead invites.
  if(typeof msg.target_id!=="string"||!party||party.leader!==p.id||party.offline.has(p.id)||
     msg.target_id===p.id||!party.members.has(msg.target_id)||party.offline.has(msg.target_id)){
   send(ws,{type:"error",code:"party_promote_unavailable"});return;
  }
  const target=peerById(msg.target_id);
  if(!target){send(ws,{type:"error",code:"party_promote_unavailable"});return}
  // The outgoing leader's pending invites can no longer be accepted (accept
  // requires the sender to lead), so they die here instead of holding
  // anti-spam slots until their TTL.
  for(const [inviteId,pending]of invites)if(pending.source===p.id)invites.delete(inviteId);
  party.leader=msg.target_id;
  broadcastParty(party);
  send(ws,{type:"party_promote_sent",target:msg.target_id,name:target.p.name});
 }
 function leave(ws,p){
  // A departure withdraws outstanding party consent, including invites
  // sent from a solo/no-party state. Otherwise accepting an old invitation
  // after the inviter has left silently puts that character in a new party.
  // The epoch also invalidates consent lookups already waiting on storage.
  p.partyConsentEpoch=(p.partyConsentEpoch||0)+1;
  purgeInvitesFor(p.id);
  if(!p.partyId)return;
  if(!parties.has(p.partyId)){p.partyId=null;if(ws)send(ws,{type:"party_left"});return}
  const party=parties.get(p.partyId);p.partyId=null;
  if(ws)send(ws,{type:"party_left"});
  removeMember(party,p.id);
 }
 function onDisconnect(ws,p,{grace=true,graceMs=PARTY_GRACE_MS}={}){
  purgeInvitesFor(p.id);
  const party=p.partyId?parties.get(p.partyId):null;
  // A seat is only worth holding when someone remains to return to; a solo
  // party dissolves immediately either way.
  if(!grace||!party||party.members.size<2||!party.members.has(p.id)){leave(ws,p);return}
  party.markers?.delete(p.id);
  if(party.loot?.rule==="round_robin"&&party.loot.turnId===p.id)advanceTurn(party,p.id);
  party.offline.set(p.id,{name:p.name,characterId:p.characterId||null,expiresAt:clock()+graceMs});
  p.partyId=null;
  broadcastParty(party);
  if(party.readyCheck){party.readyCheck.required.delete(p.id);
   party.readyCheck.responses.delete(p.id);maybeFinishReady(party)}
 }
 // Seat lookup for placement: presence prefers the instance holding the
 // returner's seat so restore lands where the party actually is.
 function heldSeatFor(id){
  if(!id)return null;
  tick();
  for(const party of parties.values()){
   const seat=party.offline.get(id);
   if(seat)return {partyId:party.id,characterId:seat.characterId,expiresAt:seat.expiresAt};
  }
  return null;
 }
 // Ids sharing a party with this returner, so placement can put friends together.
 function seatMates(id){
  if(!id)return [];
  tick();
  for(const party of parties.values())if(party.offline.has(id))return [...party.members].filter(m=>m!==id&&!party.offline.has(m));
  return [];
 }
 // Reclaim a held seat on (re)join with the same identity. Returns the seat
 // record (characterId the seat was held for) or null. Consumed exactly
 // once; concurrent duplicate identities are rejected before join.
 function restore(ws,p){
  const held=heldSeatFor(p.id);
  if(!held||p.partyId)return null;
  const party=parties.get(held.partyId);
  // Authenticated seats belong to the selected hero, not merely the account.
  if(held.characterId && held.characterId!==p.characterId){
   if(!p.characterId)return null;
   purgeInvitesFor(p.id);removeMember(party,p.id);return null;
  }
  party.offline.delete(p.id);p.partyId=party.id;purgeInvitesFor(p.id);
  broadcastParty(party);
  return held;
 }
 function onCharacterSwitch(ws,p){
  // A pending invitation is consent for the old character, even when the
  // character has not joined a party yet.
  purgeInvitesFor(p.id);leave(ws,p);
 }
 function handle(ws,p,msg,blockedAccounts=new Set()){
  if(!["party_invite","party_accept","party_decline","party_kick","party_promote","party_leave","party_ready_check","party_marker","party_loot","party_ping","party_banner"].includes(msg.type))return false;
  if(!p.joined)return true;
  if(msg.type==="party_invite")invite(ws,p,msg,blockedAccounts);
  else if(msg.type==="party_accept")accept(ws,p,msg,blockedAccounts);
  else if(msg.type==="party_decline")decline(ws,p,msg);
  else if(msg.type==="party_kick")kick(ws,p,msg);
  else if(msg.type==="party_promote")promote(ws,p,msg);
  else if(msg.type==="party_ready_check"){
   if(msg.action==="start")startReady(ws,p);
   else if(msg.action==="respond")respondReady(ws,p,msg);
   else send(ws,{type:"error",code:"ready_check_unavailable"});
  }
  else if(msg.type==="party_marker")handleMarker(ws,p,msg);
  else if(msg.type==="party_loot")handleLoot(ws,p,msg);
  else if(msg.type==="party_ping")handlePing(ws,p,msg);
  else if(msg.type==="party_banner")handleBanner(ws,p,msg);
  else leave(ws,p);
  return true;
 }
 function memberPeers(peer){const party=peer?.partyId?parties.get(peer.partyId):null;
  return party&&party.members.has(peer.id)?[...party.members].map(id=>peerById(id)?.p).filter(Boolean):[]}
 return {handle,onDisconnect,onCharacterSwitch,leave,restore,heldSeatFor,seatMates,tick,partyCount:()=>parties.size,memberPeers};
}
module.exports={createWorldParties,MAX_MEMBERS,DECLINE_COOLDOWN_MS,PARTY_GRACE_MS,TRAVEL_GRACE_MS,READY_TTL_MS,READY_COOLDOWN_MS,MARKERS,MARKER_COOLDOWN_MS,LOOT_RULES,LOOT_COOLDOWN_MS,ROLL_COOLDOWN_MS,PING_KINDS,PING_COOLDOWN_MS,PING_DEDUPE_MS,BANNER_MAX,BANNER_COOLDOWN_MS};
