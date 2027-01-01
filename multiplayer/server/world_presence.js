"use strict";
// Bellroot shared world: opt-in server-owned locomotion, compatible with
// older client position packets until the web release is verified.
// Authoritative only for explicitly defined movement, Sentinel and Harmony Bell
// event slices. Full RPG combat, loadout, inventory and economy remain separate.
const { randomUUID,createHmac }=require("node:crypto");
const { WebSocketServer,WebSocket }=require("ws");
const { issueGuest,resumeGuest }=require("./guest_identity");
const { TICK_MS,SPAWN,normalizeIntent,advance,mapConfig,standable,STORY_MAPS }=require("./world_movement");
const { createWorldSocial,createReportStore,createChatContextStore,titleLabel,awayState }=require("./world_social");
const { createWorldEncounter }=require("./world_encounter");
const {SKY_WARDEN}=require("./world_enemy_ai");
const {createDungeons}=require("./world_dungeons");
const {createLivingWorld}=require("./world_living");
const {createCapitalCivic}=require("./world_capital_civic");
const {createTransport,PER_MESSAGE_DEFLATE}=require("./world_transport");
const {createHomeRooms}=require("./world_home_rooms");
const {createSocialController}=require("./world_social_controller");
const {isCleanName}=require("./safety_filter");
const {createEconomyController}=require("./world_economy_controller");
const {createSettlementController}=require("./world_settlement_controller");
const {createMarketplaceController}=require("./world_lw_market_controller");
const {sanitizeLook,appearanceFor,authorizedLook}=require("./world_appearance");
const {loadoutFor}=require("./world_loadout");
const Chorlings=require("./world_chorlings");
const { createWorldParties,TRAVEL_GRACE_MS }=require("./world_parties");
const { createWorldDuel }=require("./world_duel");
const { createWorldProgression,createRewardFence }=require("./world_progression");
const { createWorldInteractables }=require("./world_interactables");
const { discoveriesAt }=require("./world_exploration");
const INSTANCE_CAP=Math.max(2,Number(process.env.BELLROOT_WORLD_INSTANCE_CAP)||30);
// Conservative cap for an uncalibrated hosted alpha; override only after capacity testing.
const MAX_TOTAL=Math.max(INSTANCE_CAP,Number(process.env.BELLROOT_WORLD_MAX_PLAYERS)||(process.env.NODE_ENV==="production"?30:240));
const {content}=require("./world_content");
const MAPS=new Set(Object.keys(content.regions));
const DEFAULT_MAP="chimecross";
const isStory=map=>Object.hasOwn(STORY_MAPS,map);
const NO_LIVING=Object.freeze({update(){},onJoin(){},remove(){},handle(){return false}});
const COMPANIONS=new Set(["","drizzlet","puffernote","mossbell","hushcap","cindersong","knockroot","thundersnoot","glimmermoth","lilychime"]);
const companionLook=v=>typeof v==="string"&&COMPANIONS.has(v)?v:"";
// The repository permits 200k-character checkpoints. Allow their encoded
// envelope while retaining the old small limit for ordinary actions.
const MAX_ACTION_PAYLOAD=9216, MAX_SAVE_PAYLOAD=640*1024, MAX_COORD=5000, MAX_SPEED=24;
const CLASSES=new Set(Object.keys(content.callings));
const AOI_RADIUS=28, AOI_EXIT=34;
function validCoord(v){return typeof v==="number"&&Number.isFinite(v)&&Math.abs(v)<=MAX_COORD}
function normalizeName(value){if(typeof value!=="string")return null;const name=value.trim();if(/^(admin|administrator|mod|moderator|staff|system|bellroot|grove)$/i.test(name))return null;return /^[a-zA-Z0-9 _-]{2,20}$/.test(name)&&isCleanName(name)?name:null}
function startWorldPresence({server,allowedOrigins=new Set(),enabled=false,signingKey="",oidcVerifier=null,repository=null,instanceCap=INSTANCE_CAP,maxTotal=MAX_TOTAL,marketplaceEnabled=false,lebelliaEnabled=false,marketMaintenanceEnabled=false,underrootCandidate=null,requireAccount=false,safeChat=false,persistentRealm=false}){
 if(underrootCandidate!==null&&typeof underrootCandidate.handle!=="function")throw Error("invalid private Underroot candidate");
 const {MODE,createPersistentReadiness}=require("./persistent_realm");
 const realmReadiness=persistentRealm===true?createPersistentReadiness({enabled,signingKey,allowedOrigins,oidcVerifier,repository,underrootCandidate}):null;
 // Persistent alpha is deliberately Chimecross-only and no player trading.
 // Legacy preview and private co-op paths keep their existing flags.
 if(realmReadiness){requireAccount=true;marketplaceEnabled=false;marketMaintenanceEnabled=false;}
 const everyone=new Map(); // ws -> peer, every open connection (joined or not)
 const lfgBoard=new Map(); // lfg_v1: one server-wide in-memory board (never persisted)
 const worldChatHistory=[]; // world chat: one server-wide history across maps/instances
 const reportStore=createReportStore(); // reports: one server-wide store across maps/instances
 const chatContextStore=createChatContextStore(); // nearby/party/guild/whisper lines retained for report context only (whisper: recipient-only audience)
 const transport=createTransport();
 const tacticCooldowns=require("./world_combat_resources").createTacticCooldowns();
 const chorlingCooldowns=require("./world_combat_resources").createTacticCooldowns();
 // Persistent Chimecross instances are alternative shards of the same region,
 // not a way to replenish combat energy, cooldowns or recovery health. Keep
 // the account-scoped player budget for the lifetime of this realm process,
 // including reconnects and instance retirement. The enemy, contributions
 // and rewards remain separate per instance. Legacy preview is unchanged.
 const persistentEncounterBudget=realmReadiness?{
  resources:require("./world_combat_resources").createCombatResources(),
  vitals:require("./world_combat_vitals").createVitals()
 }:null;
 const reservations=new Map();
 const positionWrites=new Map();
 // Strict-realm recovery only: keep the latest authoritative checkpoint
 // when a disconnected actor's database write fails. In-process retry,
 // not a crash-durable queue; never publish known stale saved coordinates.
 const failedPositions=new Map();
 const rewardFence=createRewardFence();
 const muteFence=realmReadiness?require("./world_mute_fence").createMuteFence((account,target,want)=>repository.social.setMute(account,target,want)):null;
 const ops={heartbeat_disconnects:0,position_writes:0,position_failures:0,position_idle_skips:0};
 const socialController=createSocialController({safeChat,repository,everyone,send:emit,contextStore:chatContextStore,reportStore,onMutate:(p,action,result)=>{
  // A committed restrictive policy must take effect before a full refresh:
  // an unrelated, blocked PostgreSQL read must not expose a hidden actor
  // or deliver chat from a now-blocked account. Only repository-resolved
  // committed deltas apply here; never trust a client target_account.
  // Cover the replacement socket too if the mutation outlived its sender.
  // Relaxations still wait for the complete authoritative policy read.
  if(action==="block"||action==="unblock"||action==="privacy"){
   if(realmReadiness){
    for(const live of everyone.values())if(live.accountId===p.accountId){
     if(action==="privacy"&&result?.policy?.showPresence===false)live.showPresence=false;
     if(action==="block"&&typeof result?.policy?.blockedAccount==="string"){
      if(!live.blockedAccounts)live.blockedAccounts=new Set();
      live.blockedAccounts.add(result.policy.blockedAccount);
     }
     // The synchronous start increments the generation, invalidating any
     // older refresh that might otherwise overwrite the restrictive delta.
     void refreshSocialFilters(live).catch(()=>{});
    }
   }else void refreshSocialFilters(p).catch(()=>{});
  }
 }});
 const economyController=createEconomyController({repository,everyone,send:emit});
 const settlementController=createSettlementController({repository,everyone,send:emit});
 const marketplaceController=createMarketplaceController({repository,everyone,send:emit,enabled:marketplaceEnabled});
 const marketMaintenance=require("./world_lw_market_maintenance").createMarketMaintenance({market:repository?.marketplace,enabled:enabled===true&&marketplaceEnabled===true&&marketMaintenanceEnabled===true});
 const homes=typeof repository?.social?.homeAccess==="function"?createHomeRooms({social:repository.social,isCurrent:(ws,p)=>everyone.get(ws)===p&&ws.readyState===WebSocket.OPEN}):null;
 let homeRefresh=null,lastHomeRefresh=0;
 const instances=new Map(); // key "map#n" -> instance
 const canResume=typeof signingKey==="string"&&signingKey.length>=32;
 let closing=false;
 const wss=new WebSocketServer({noServer:true,maxPayload:MAX_SAVE_PAYLOAD,perMessageDeflate:PER_MESSAGE_DEFLATE,verifyClient(info,done){
  if(closing||!enabled)return done(false,503,"Shared world unavailable");
  if(everyone.size>=maxTotal)return done(false,503,"Shared world capacity");
  if(allowedOrigins.size&&(!info.origin||!allowedOrigins.has(info.origin)))return done(false,403,"Origin not allowed");
  if(realmReadiness){void realmReadiness.check().then(ok=>!closing&&ok&&everyone.size<maxTotal?done(true):done(false,503,"Shared world unavailable"));return;}
  done(true);
 }});
 function emit(ws,msg){transport.send(ws,msg)}
 // Mutual set for party invites (rare action, fresh query is fine there).
 async function socialBlocks(p){
  return p.accountId&&repository?.social&&await repository.social.ready()?repository.social.blockedAccounts(p.accountId):new Set();
 }
 // Recipient-side chat filters cached on the peer: directional blocks plus
 // durable account mutes, loaded at join/character-select and refreshed
 // after block/unblock so delivery needs no per-message DB query and never
 // depends on the sender's lookup succeeding.
 async function refreshSocialFilters(p,required=false){
  // Do not clear a live recipient's moderation/presence policy before an
  // asynchronous database read. A blocked/stalled query used to expose hidden
  // characters in /who and deliver blocked chat during a character refresh.
  const account=p.accountId,social=repository?.social;
  const version=(p.socialFiltersVersion||0)+1;p.socialFiltersVersion=version;
  if(!account||!social||!await social.ready())return !required;
  if(required&&["showPresence","blockedBy","mutedAccounts"].some(k=>typeof social[k]!=="function"))return false;
  if(muteFence&&!await muteFence.settle(account))return false;
  const showPresence=typeof social.showPresence==="function"?await social.showPresence(account):true;
  const blocked=typeof social.blockedBy==="function"?await social.blockedBy(account):new Set();
  const muted=typeof social.mutedAccounts==="function"?await social.mutedAccounts(account):new Set();
  if(p.accountId!==account||p.socialFiltersVersion!==version)return false;
  // Session ignores (schema 012 unapplied) survive a block/privacy refresh.
  if(p.ignoreHandles)for(const id of p.ignoreHandles.keys())muted.add(id);
  p.blockedAccounts=blocked;p.mutedAccounts=muted;p.showPresence=showPresence;
  return true;
 }
 function activeWorld(p){return (!realmReadiness||realmReadiness.available()&&p.realmExpiry>Date.now()/1000)&&p.joined&&!p.underrootExclusive&&!(p.accountId&&repository&&!p.characterId)}
 // Dungeon-locked peers are inside the run, not standing at their frozen
 // gate coords: like home-phase peers they leave overworld presence/AOI
 // (party/world/whisper chat still reach them; nearby/emote/inspect/duel
 // do not). Home-inside peers also leave inst.peers (hideForHome), but
 // the async "entering" window still sits in the instance at the door
 // coords, so homePhase belongs in this predicate too. p.inst is the
 // peer's own instance, so cross-instance inspect resolves the target's
 // lock correctly.
 function inOverworld(p){return !p.homePhase&&!p.inst?.dungeons?.locked(p)}
 function presentInOverworld(p){return activeWorld(p)&&inOverworld(p)}
 function summary(p,viewer=p){return {id:p.id,name:p.name,title:titleLabel(p),away:awayState(p).away,class_id:p.classId,x:p.x,z:p.z,look:appearanceFor(p.look,viewer.fieldWardrobe),...(viewer.companionVisual?{companion:companionLook(p.companion)}:{})}}
 function near(a,b,radius=AOI_RADIUS){return Math.hypot(a.x-b.x,a.z-b.z)<=radius}
 function occupants(of){return [...of.inst.peers.values()].filter(p=>presentInOverworld(p)&&p!==of&&near(of,p)).map(p=>summary(p,of))}
 // One party list for the whole server: a group stays together across maps.
 // Invites still need both players near each other in the same overworld.
 const parties=createWorldParties({send:emit,peers:everyone,canReceive:activeWorld,near:(a,b,radius)=>a.inst===b.inst&&!a.homePhase&&!b.homePhase&&!a.pendingCharacter&&!b.pendingCharacter&&near(a,b,radius)});
 function makeInstance(map,n){
  const peers=new Map();
  const inst={key:map+"#"+n,map,n,peers};
  inst.social=createWorldSocial({send:emit,peers,near,canReceive:activeWorld,inOverworld,everyone,lfgBoard,worldHistory:worldChatHistory,reportStore,contextStore:chatContextStore,directory:repository?.social||null,safeChat});
  inst.progression=createWorldProgression({send:emit,peers,repository,rewardFence});
  inst.encounter=createWorldEncounter({send:emit,peers,tacticCooldowns,chorlingCooldowns,
   config:map==="cloudgrove"?SKY_WARDEN:null,
   sharedBudget:map===DEFAULT_MAP?persistentEncounterBudget:null,
   onDefeat:(contributors,revision,source,defeat)=>inst.progression.awardDefeat(contributors,revision,source,defeat)});
  inst.parties=parties;
  inst.duel=createWorldDuel({send:emit,peers,near,canReceive:activeWorld,inOverworld});
  inst.dungeons=createDungeons({send:emit,peers,region:map,chorlingCooldowns,onClear:(id,entries)=>map==="willowmere_fen"?inst.progression.awardFenVault(id,entries):inst.progression.awardDungeon(id,entries),onEnter:p=>{inst.duel.onLeave(p);inst.encounter.onCharacterSwitch(p);inst.interactables.onCharacterSwitch(p);inst.living.remove(p);hideForDungeon(p)},
   onExit:p=>{const entry=[...inst.peers].find(([,q])=>q===p);if(entry&&!p.pendingCharacter&&entry[0].readyState===WebSocket.OPEN)syncAOI(entry[0],p)}});
  inst.interactables=createWorldInteractables({send:emit,peers,
   onComplete:(participants,revision,context)=>inst.progression.awardBellActivation(participants,revision,context)});
  // Capital has no ecology/combat/harvest rewards.
  inst.living=isStory(map)?NO_LIVING:map==="lebellia"?createCapitalCivic({peers,send:emit,repository:repository?.festival||null,enabled:process.env.BELLROOT_CAPITAL_FESTIVAL_ENABLED==="1"}):createLivingWorld({map,peers,send:emit,tacticCooldowns,chorlingCooldowns,festivalEnabled:process.env.BELLROOT_SHARED_FESTIVAL_ENABLED==="1"&&!!repository?.festival,festivalRepository:repository?.festival||null,bossEnabled:process.env.BELLROOT_SHARED_COLOSSUS_ENABLED==="1"&&!!repository?.boss,bossClaimRepository:repository?.boss||null,caravanBoardingEnabled:process.env.BELLROOT_CARAVAN_BOARDING_ENABLED==="1",locked:p=>inst.dungeons.locked(p),onReward:(ws,p,reward)=>inst.progression.awardLiving(ws,p,reward)});
  instances.set(inst.key,inst);
  return inst;
 }
 // Fullest instance with room keeps maps lively; a requested instance (party/friend) wins when it has room.
 function place(map,wanted){
  if(typeof wanted==="string"){const w=instances.get(wanted);if(w&&w.map===map&&w.peers.size<instanceCap)return w}
  let best=null,highest=0;
  for(const inst of instances.values()){
   highest=Math.max(highest,inst.map===map?inst.n:0);
   if(inst.map!==map||inst.peers.size>=instanceCap)continue;
   if(!best||inst.peers.size>best.peers.size||(inst.peers.size===best.peers.size&&inst.n<best.n))best=inst;
  }
  return best||makeInstance(map,highest+1);
 }
 function retire(inst){if(inst.n>1&&inst.peers.size===0&&inst.dungeons.count()===0)instances.delete(inst.key)}
 for(const m of MAPS)makeInstance(m,1);
 if(lebelliaEnabled===true)makeInstance("lebellia",1);
 for(const m of Object.keys(STORY_MAPS))makeInstance(m,1);
 // Entering a run hides the peer from overworld AOI both ways, mirroring
 // hideForHome's visible-set clearing but keeping inst.peers membership
 // (party/dungeon state lives there). onEnter fires before phase leaves
 // "invite", so this cannot rely on locked() yet; syncAOI's predicate
 // keeps them hidden for the whole run and onExit re-syncs on return.
 function hideForDungeon(p){
  for(const [otherWs,other]of p.inst.peers){
   if(other===p)continue;
   if(other.visible.delete(p.id))emit(otherWs,{type:"player_leave",id:p.id});
  }
  const entry=[...p.inst.peers].find(([,q])=>q===p);
  if(entry)for(const id of p.visible)emit(entry[0],{type:"player_leave",id});
  p.visible.clear();
 }
 function syncAOI(ws,peer){
  if(!presentInOverworld(peer)){if(activeWorld(peer))hideForDungeon(peer);return}
  for(const [otherWs,other] of peer.inst.peers){
   if(other===peer)continue;
   if(!presentInOverworld(other)){
    if(peer.visible.delete(other.id))emit(ws,{type:"player_leave",id:other.id});
    if(other.visible.delete(peer.id))emit(otherWs,{type:"player_leave",id:peer.id});
    continue;
   }
   const otherVisible=other.visible.has(peer.id);
   const peerVisible=peer.visible.has(other.id);
   const dx=peer.x-other.x,dz=peer.z-other.z,radius=peerVisible?AOI_EXIT:AOI_RADIUS;
   const showOther=dx*dx+dz*dz<=radius*radius;
   if(showOther&&!peerVisible){peer.visible.add(other.id);emit(ws,{type:"player_join",player:summary(other,peer)})}
   else if(!showOther&&peerVisible){peer.visible.delete(other.id);emit(ws,{type:"player_leave",id:other.id})}
   if(showOther&&!otherVisible){other.visible.add(peer.id);emit(otherWs,{type:"player_join",player:summary(peer,other)})}
   else if(!showOther&&otherVisible){other.visible.delete(peer.id);emit(otherWs,{type:"player_leave",id:peer.id})}
  }
 }
 function moveNotice(ws,peer){
  syncAOI(ws,peer);
  const move={type:"player_move",id:peer.id,x:peer.x,z:peer.z};
  const packet=JSON.stringify(move);
  for(const [otherWs,other]of peer.inst.peers)if(presentInOverworld(other)&&other!==peer&&other.visible.has(peer.id)&&
      otherWs.readyState===WebSocket.OPEN){
   transport.movement(otherWs,other,move,packet);
  }
 }
 // A cottage is a separate simulation, not an overworld coordinate or dungeon.
 function hideForHome(ws,p){
  const inst=p.inst;
  economyController.disconnect(p);inst.parties.onDisconnect(ws,p,{grace:false});inst.duel.onLeave(p);inst.dungeons.onSwitch(p);
  inst.interactables.onCharacterSwitch(p);inst.encounter.onDisconnect(p);inst.living.remove(p);
  checkpoint(ws,p,inst,true);
  inst.peers.delete(ws);transport.remove(ws);
  for(const [otherWs,other]of inst.peers)if(other.visible.delete(p.id))emit(otherWs,{type:"player_leave",id:p.id});
  for(const id of p.visible)emit(ws,{type:"player_leave",id});
  p.visible.clear();p.dx=0;p.dz=0;p.lastIntentAt=0;p.moveDirty=false;
  retire(inst);
 }
 async function returnHome(ws,p,reason){
  if(p.homePhase!=="inside")return;
  p.homePhase="leaving";
  await homes.leave(ws);
  if(everyone.get(ws)!==p||ws.readyState!==WebSocket.OPEN)return;
  const prev=p.inst,inst=place(prev.map,prev.key);
  p.inst=inst;inst.peers.set(ws,p);
  p.dx=0;p.dz=0;p.lastIntentAt=0;p.moveDirty=false;p.lastAckAt=0;
  p.homePhase=null;
  emit(ws,{type:"home_left",reason,map:inst.map,instance:inst.key,x:p.x,z:p.z,seq:p.seq});
  syncAOI(ws,p);
  if(inst.map===DEFAULT_MAP||(inst.map==="cloudgrove"&&p.regionalCombat))inst.encounter.onJoin(ws);
  if(inst.map===DEFAULT_MAP)inst.interactables.onJoin(ws);
  inst.dungeons.onJoin(ws,p);inst.living.onJoin(ws,p);
 }
 async function handleHome(ws,p,msg,now){
  if(p.homePhase==="entering"||p.homePhase==="leaving"){
   emit(ws,{type:"error",code:"social_home_busy"});return;
  }
  if(p.homePhase==="inside"){
   if(msg.type==="home_leave"){if(Object.keys(msg).length===1)await returnHome(ws,p,"left");return}
   if(msg.type==="home_input"){
    if(Object.keys(msg).some(k=>!["type","seq","dx","dz"].includes(k))||!homes.input(ws,msg))emit(ws,{type:"error",code:"invalid_input"});
    return;
   }
   // No world combat, rewards, trade, character selection, save uploads or travel
   // while inside. Furniture/privacy can be changed using the existing outdoor UI.
   emit(ws,{type:"error",code:"social_home_active"});return;
  }
  if(!["home_enter","guild_hall_enter"].includes(msg.type)){emit(ws,{type:"error",code:"social_home_unavailable"});return}
  const guild=msg.type==="guild_hall_enter",entryMap=guild?"cloudgrove":DEFAULT_MAP;
  const doorDistance=guild?Math.hypot(p.x-21,p.z+177.4):Math.hypot(p.x+9,p.z-12);
  if(!homes||!(guild?p.guildHallEnabled:p.housingEnabled)||!p.characterId||p.pendingCharacter||p.pendingSave||p.economyBusy||p.socialBusy||p.companionWrite||p.worldRequests||p.partyId||p.inst.dungeons.locked(p)||p.inst.map!==entryMap||
     doorDistance>3||Object.keys(msg).some(k=>!(guild?["type"]:["type","handle"]).includes(k))||now-(p.lastHomeEnter||0)<1000){
   emit(ws,{type:"error",code:"social_home_unavailable"});return;
  }
  p.homePhase="entering";p.lastHomeEnter=now;p.dx=0;p.dz=0;p.lastIntentAt=0;
  try{
   const view=await homes.enter(ws,p,msg.handle,guild?"guild":"home");
   if(everyone.get(ws)!==p||ws.readyState!==WebSocket.OPEN||p.partyId||p.inst.dungeons.locked(p)||p.inst.map!==entryMap){
    await homes.leave(ws);throw Error("social_home_unavailable");
   }
   hideForHome(ws,p);p.homePhase="inside";p.homeVisit=(p.homeVisit||0)+1;
   emit(ws,{type:"home_entered",...view});
  }catch(e){
   await homes.leave(ws);p.homePhase=null;
   emit(ws,{type:"error",code:e.message==="social_home_capacity"?"social_home_capacity":"social_home_unavailable"});
  }
 }
 function queueStrictPosition(account,character,next){
  const prior=positionWrites.get(character);
  let task;
  task=Promise.resolve(prior).catch(()=>{}).then(async()=>{
   let ok=false;
   try{if(realmReadiness.available())ok=await repository.persistPosition(account,character,next)===true}catch{}
   if(!ok)ops.position_failures++;
   // A queued newer checkpoint supersedes the old one regardless of its
   // result. Publish recovery state before the promise settles so a
   // selecting socket cannot observe the old row between failure and retry.
   if(positionWrites.get(character)===task){
    if(ok)failedPositions.delete(character);
    else failedPositions.set(character,{account,next});
   }
   return ok;
  }).finally(()=>{if(positionWrites.get(character)===task)positionWrites.delete(character)});
  positionWrites.set(character,task);ops.position_writes++;
  return task;
 }
 function checkpoint(ws,peer,inst,force=false,reportError=true){
  // Story maps are not saved: the character keeps its last walked-map position.
  if(peer.underrootExclusive||!repository||!peer.accountId||!peer.characterId||!inst||isStory(inst.map))return false;
  const character=peer.characterId,account=peer.accountId,epoch=peer.selectionEpoch;
  const next={x:peer.x,z:peer.z,regionId:inst.map},previous=peer.lastPosition;
  if(!force&&peer.positionWrite)return false;
  if(!peer.positionWrite&&!failedPositions.has(character)&&previous&&previous.x===next.x&&previous.z===next.z&&previous.regionId===next.regionId){ops.position_idle_skips++;return true;}
  const pending=positionWrites.get(character);
  // Close/reconnect uses one serial queue per selected character; no stale
  // writes from the previous socket may land after its replacement selects.
  if(peer.positionWrite&&!force)return false;
  const task=realmReadiness?queueStrictPosition(account,character,next):Promise.resolve(pending).catch(()=>{}).then(()=>repository.persistPosition(account,character,next));
  peer.lastSaved=Date.now();peer.positionWrite=task;
  if(!realmReadiness){positionWrites.set(character,task);ops.position_writes++}
  return task.then(ok=>{
   if(ok&&peer.accountId===account&&peer.characterId===character&&peer.selectionEpoch===epoch)peer.lastPosition=next;
   if(realmReadiness&&!ok&&reportError)emit(ws,{type:"error",code:"character_save_unavailable"});
   return ok===true;
  }).catch(()=>{
   ops.position_failures++;if(reportError)emit(ws,{type:"error",code:"character_save_unavailable"});
   return false;
  }).finally(()=>{if(peer.positionWrite===task)peer.positionWrite=null;if(positionWrites.get(character)===task)positionWrites.delete(character);});
 }
 let lastTick=Date.now(),lastHeartbeat=lastTick;
 const ticker=setInterval(()=>{
  if(realmReadiness){
   // Every simulation cycle is fenced by fresh readiness. Drop the realm
   // connection instead of accepting/falling back to ephemeral progress.
   if(!realmReadiness.available()){
    for(const ws of everyone.keys())ws.terminate();
    lastTick=Date.now();return;
   }
   let expired=false;
   for(const [ws,p] of everyone)if(p.joined&&p.realmExpiry<=Date.now()/1000){expired=true;ws.terminate()}
   if(expired){lastTick=Date.now();return}

  }
  marketMaintenance.tick();
  underrootCandidate?.tick?.();
  const now=Date.now(),elapsed=Math.min(150,now-lastTick);lastTick=now;
  economyController.update();
  settlementController.update();
  if(homes){
   homes.tick(elapsed,now);
   if(!homeRefresh&&[...everyone.values()].some(p=>p.homePhase==="inside")&&now-lastHomeRefresh>=750){
    lastHomeRefresh=now;
    const occupants=new Map([...everyone].filter(([,p])=>p.homePhase==="inside").map(([ws,p])=>[ws,p.homeVisit]));
    homeRefresh=homes.snapshots().then(async views=>{
     for(const [ws,p]of everyone)if(p.homePhase==="inside"&&occupants.get(ws)===p.homeVisit){
      const view=views.get(ws);
      // The generation guard excludes rooms entered after this snapshot was queued.
      if(view)emit(ws,{type:"home_state",...view});
      else await returnHome(ws,p,"access_revoked");
     }
    }).catch(()=>{}).finally(()=>{homeRefresh=null});
   }
  }
  if(now-lastHeartbeat>=15000){
   lastHeartbeat=now;
   for(const [ws,p] of everyone){
    if(!p.heartbeat){ops.heartbeat_disconnects++;ws.terminate();continue}
    p.heartbeat=false;
    if(ws.readyState===WebSocket.OPEN){try{ws.ping()}catch{ws.terminate()}}
   }
  }
  for(const inst of instances.values()){
  inst.parties.tick();inst.duel.tick();
  if(inst.map===DEFAULT_MAP||inst.map==="cloudgrove")inst.encounter.update();inst.living.update();if(inst.map===DEFAULT_MAP)inst.interactables.update();if(inst.map===DEFAULT_MAP||inst.map==="willowmere_fen")inst.dungeons.update();retire(inst);
  for(const [ws,peer] of inst.peers){
   if(peer.homePhase==="entering"||!peer.joined||peer.mode!=="input_v1"||(peer.pendingCharacter&&!peer.selectionCommitted)||peer.accountId&&repository&&!peer.characterId)continue;
   if(!inst.dungeons.locked(peer)&&advance(peer,elapsed,now,mapConfig(inst.map)))peer.moveDirty=true;
   // Exploration discovery: server position only (input_v1 peers here;
   // legacy client-claimed positions never reach this loop), throttled,
   // never while dungeon-locked or inside a home. Award is once per
   // character via deterministic receipt; see world_exploration.js.
   if(!inst.dungeons.locked(peer)&&!peer.homePhase&&now-(peer.lastDiscoveryCheck||0)>=500){
    peer.lastDiscoveryCheck=now;
    for(const landmark of discoveriesAt(inst.map,peer.x,peer.z))
     void inst.progression.awardExploration(ws,peer,landmark).catch(()=>{});
   }
   // Simulate at 20 Hz, send coalesced remote positions at 10 Hz. A final dirty
   // position flushes even after movement stops, so the last step is not lost.
   if(peer.moveDirty&&now-(peer.lastMoveBroadcast||0)>=100){
    peer.moveDirty=false;peer.lastMoveBroadcast=now;moveNotice(ws,peer);
   }
   // Acks describe the authoritative position but must never flood a client
   // that is unable to keep up (background tab, slow phone, flaky connection).
   if(ws.readyState===WebSocket.OPEN&&ws.bufferedAmount<65536&&
      (peer.seq!==peer.lastAckSeq||now-(peer.lastAckAt||0)>=500)){
     emit(ws,{type:"position_ack",seq:peer.seq,x:peer.x,z:peer.z,input_age_ms:peer.lastIntentAt?Math.max(0,now-peer.lastIntentAt):0});
     peer.lastAckSeq=peer.seq;peer.lastAckAt=now;
   }
   if(repository&&peer.accountId&&peer.characterId&&now-peer.lastSaved>3500){
    if(!peer.positionWrite)peer.lastSaved=now;
    checkpoint(ws,peer,inst);
   }
   if(peer.batchMovement&&now-(peer.lastFullMovement||0)>=2500){
    peer.lastFullMovement=now;
    // Recover a final dropped update after congestion, without replaying stale queues.
    for(const other of inst.peers.values())if(other!==peer&&presentInOverworld(other)&&peer.visible.has(other.id)){
     const move={type:"player_move",id:other.id,x:other.x,z:other.z};
     transport.movement(ws,peer,move,"");
    }
   }
  }
  }
  transport.flush();
 },TICK_MS);
 ticker.unref();
 wss.on("connection",ws=>{
  const peer={id:null,joined:false,name:"",classId:"bellstaff",x:SPAWN.x,z:SPAWN.z,
   mode:"legacy",seq:-1,dx:0,dz:0,lastIntentAt:0,lastMove:0,lastMessage:0,lastAckSeq:null,lastAckAt:0,
   inst:null,rate:0,rateStart:Date.now(),visible:new Set(),joining:false,lastChatAt:0,accountId:null,characterId:null,pendingCharacter:false,lastSaved:0};
  peer.heartbeat=true;ws.on("pong",()=>{peer.heartbeat=true});
  everyone.set(ws,peer);
  const timeout=setTimeout(()=>{if(!peer.joined)ws.close(1008,"Join timeout")},10000);
  timeout.unref();
  ws.on("message",async raw=>{
   let worldRequest=false;
   try {
   const now=Date.now();
   if(now-peer.rateStart>=1000){peer.rate=0;peer.rateStart=now}
   if(++peer.rate>15){ws.close(1008,"Rate limited");return}
   const large=raw.length>MAX_ACTION_PAYLOAD;
   if(large){
    if(!peer.joined||!peer.accountId||!peer.characterId||!repository){ws.close(1009,"Oversized action");return}
    if(peer.pendingSave||now-(peer.lastLargePayload||0)<4000){emit(ws,{type:"error",code:"save_rate_limited"});return}
    peer.lastLargePayload=now;
   }
   let msg;try{msg=JSON.parse(String(raw))}catch{if(large)ws.close(1009,"Oversized action");return}
   if(large&&msg?.type!=="save_put"){ws.close(1009,"Oversized action");return}
   if(!msg||typeof msg!=="object"||Array.isArray(msg))return;
   if(realmReadiness&&(!realmReadiness.available()||peer.joined&&peer.realmExpiry<=Date.now()/1000)){
    emit(ws,{type:"error",code:"realm_unavailable"});ws.close(1013,"Realm unavailable");return;
   }
   if(!peer.joined){
    if(msg.type!=="join"||peer.joining)return;
    peer.joining=true;peer.accountId=null;
    let reserved=null;
    try {
    let authenticatedId=null,realmCharacters=null;
    if(!realmReadiness&&msg.realm_mode!==undefined){emit(ws,{type:"error",code:"realm_unavailable"});return}
    if(realmReadiness){
     if(msg.realm_mode!==MODE){emit(ws,{type:"error",code:"realm_mode_required"});return}
     if(msg.map!==undefined&&msg.map!==DEFAULT_MAP){emit(ws,{type:"error",code:"realm_region_unavailable"});return}
     if(msg.save_peek===true){emit(ws,{type:"error",code:"legacy_save_unavailable"});return}
    }
    // Opt-in (online test): no anonymous guests or guest resumes, account token only.
    if(requireAccount&&msg.oidc_token===undefined){emit(ws,{type:"error",code:"account_required"});return;}
    if(msg.oidc_token!==undefined){
     if(msg.session || !oidcVerifier || typeof msg.oidc_token!=="string"){
      emit(ws,{type:"error",code:"unauthorized"});return;
     }
     try {
      const claims=await oidcVerifier.verifyToken(msg.oidc_token);
      if(ws.readyState!==WebSocket.OPEN || !everyone.has(ws))return;
      if(!canResume)throw Error("signing_key_unavailable");
      if(realmReadiness){
       if(!Number.isSafeInteger(claims?.expiresAt)||claims.expiresAt<=Date.now()/1000)throw Error("expired_token");
       peer.realmExpiry=claims.expiresAt;
       peer.accountId=await repository.ensureActiveAccount(claims.issuer,claims.subject);
       if(typeof peer.accountId!=="string"||!peer.accountId)throw Error("account_unavailable");
       realmCharacters=await repository.listCharacters(peer.accountId);
       if(!Array.isArray(realmCharacters))throw Error("account_storage_unavailable");
       if(!realmReadiness.available()||peer.realmExpiry<=Date.now()/1000)throw Error("realm_unavailable");
      }else if(repository) peer.accountId=await repository.ensureAccount(claims.issuer,claims.subject);
      // Title screen: hand back the saved hero and leave. No seat, no presence, no selection.
      if(msg.save_peek===true){
       let row=null;
       if(peer.accountId){
        // Same choice the client makes after joining: the named hero, else the first.
        const list=await repository.listCharacters(peer.accountId),wanted=String(msg.name||"").toLowerCase();
        const pick=list.find(c=>String(c.handle).toLowerCase()===wanted)||list[0];
        if(pick)row=await repository.getSave(peer.accountId,pick.character_id);
       }
       emit(ws,{type:"save_peek",data:row?row.data:null});ws.close(1000,"peek");return;
      }
      if(underrootCandidate)peer.underrootAuthExpiry=claims.expiresAt;
      authenticatedId="acct_"+createHmac("sha256",signingKey)
       .update("bellroot-oidc-sub-v1:").update(claims.issuer).update("\\0")
       .update(claims.subject).digest("hex").slice(0,32);
      if([...everyone.values()].some(p=>p!==peer&&p.joined&&p.id===authenticatedId)){
       emit(ws,{type:"error",code:"already_online"});return;
      }
     }catch(err){if(!realmReadiness)console.warn("oidc join rejected:",err&&err.message);emit(ws,{type:"error",code:"unauthorized"});return;}
    }
    let resumed=null;
    if(msg.session!==undefined&&msg.session!==null&&msg.session!==""){
     resumed=resumeGuest(msg.session,signingKey,now);
     if(!resumed){emit(ws,{type:"error",code:"invalid_session"});return}
     if([...everyone.values()].some(p=>p!==peer&&p.joined&&p.id===resumed.id)){
      emit(ws,{type:"error",code:"already_online"});return;
     }
    }
    if(msg.underroot_qa_exclusive===true&&(!underrootCandidate||!peer.accountId||msg.underroot_qa!=="underroot_travel_v1")){emit(ws,{type:"error",code:"unauthorized"});return;}
    const requestedIdentity=authenticatedId||resumed?.id;
    if(requestedIdentity){
     if(reservations.has(requestedIdentity)||[...everyone.values()].some(p=>p!==peer&&p.joined&&p.id===requestedIdentity)){
      emit(ws,{type:"error",code:"already_online"});return;
     }
     reservations.set(requestedIdentity,peer);reserved=requestedIdentity;peer.reserved=reserved;
    }
    const name=resumed?.name||normalizeName(msg.name),classId=resumed?.classId||msg.class_id;
    if(!name||!CLASSES.has(classId)){emit(ws,{type:"error",code:"invalid_identity"});return}
    const fenCap=msg.willowmere===true&&msg.living_world===true&&msg.regional_combat===true&&(msg.movement_protocol==="input_v1"||Boolean(peer.accountId&&repository));
    const cityCap=lebelliaEnabled===true&&msg.lebellia===true&&(msg.movement_protocol==="input_v1"||Boolean(peer.accountId&&repository));
    const map=typeof msg.map==="string"&&isStory(msg.map)?msg.map:msg.map==="lebellia"&&cityCap?"lebellia":typeof msg.map==="string"&&MAPS.has(msg.map)&&(msg.map!=="reedmarsh"||msg.living_world===true)&&(msg.map!=="willowmere_fen"||fenCap)?msg.map:DEFAULT_MAP;
    peer.socialEnabled=Boolean(peer.accountId&&repository?.social&&msg.social===true&&await repository.social.ready());
    if(ws.readyState!==WebSocket.OPEN||!everyone.has(ws))return;
    peer.economyEnabled=Boolean(peer.accountId&&repository?.economy&&msg.economy===true&&await repository.economy.ready());
    peer.settlementEnabled=Boolean(msg.settlements===true&&repository?.settlement&&await repository.settlement.ready());
    peer.marketplaceEnabled=Boolean(peer.economyEnabled&&msg.marketplace===true&&await marketplaceController.ready());
    peer.housingEnabled=Boolean(homes&&peer.socialEnabled&&msg.shared_housing===true&&await repository.social.housingReady());
    peer.guildHallEnabled=Boolean(homes&&peer.socialEnabled&&msg.guild_hall===true&&typeof repository.social.guildHallAccess==="function");
    if(realmReadiness&&((msg.social===true&&!peer.socialEnabled)||(msg.economy===true&&!peer.economyEnabled)||(msg.settlements===true&&!peer.settlementEnabled))){
     emit(ws,{type:"error",code:"realm_unavailable"});return;
    }
    const rendezvousInstance=peer.socialEnabled&&typeof msg.meet_ticket==="string"?await socialController.redeem(peer.accountId,msg.meet_ticket,map):null;
    if(ws.readyState!==WebSocket.OPEN||!everyone.has(ws))return;
    let heldInstance=null;
    const mates=requestedIdentity&&!rendezvousInstance?parties.seatMates(requestedIdentity):[];
    if(mates.length)for(const cand of instances.values())
     if(cand.map===map&&[...cand.peers.values()].some(p=>mates.includes(p.id))){heldInstance=cand.key;break}
    if(realmReadiness&&(!realmReadiness.available()||peer.realmExpiry<=Date.now()/1000)){
     emit(ws,{type:"error",code:"realm_unavailable"});ws.close(1013,"Realm unavailable");return;
    }
    const inst=place(map,rendezvousInstance||heldInstance||msg.instance);
    peer.inst=inst;inst.peers.set(ws,peer);peer.extendedSkills=msg.extended_skills===true;peer.batchMovement=msg.batch_movement===true;peer.fieldWardrobe=msg.field_wardrobe===true;peer.companionVisual=msg.companion_visual===true;peer.companionAuthority=msg.chorling_authority===true;peer.chorlingForms=Boolean(peer.companionAuthority&&peer.accountId&&msg.chorling_forms===true&&typeof repository?.setCompanionForm==="function");peer.companion=peer.companionVisual&&!peer.companionAuthority?companionLook(msg.companion):"";peer.tacticsEnabled=msg.tactics===true;peer.fieldGuideEnabled=msg.field_guide===true;peer.regionalCombat=map!=="lebellia"&&!isStory(map)&&msg.regional_combat===true;peer.livingWorld=map!=="lebellia"&&!isStory(map)&&msg.living_world===true;peer.spatialDungeon=msg.spatial_dungeon===true;peer.dungeonEnabled=(map===DEFAULT_MAP||map==="willowmere_fen"&&fenCap&&peer.spatialDungeon)&&msg.dungeons===true;
    const spawn=mapConfig(map).spawn;peer.x=spawn.x;peer.z=spawn.z;
    peer.underrootCandidate=Boolean(underrootCandidate&&peer.accountId&&msg.underroot_qa==="underroot_travel_v1");
    peer.underrootExclusive=Boolean(peer.underrootCandidate&&msg.underroot_qa_exclusive===true);
    if(peer.underrootExclusive)inst.peers.delete(ws);
    peer.freeChat=msg.free_chat===true;
    peer.joined=true;peer.id=authenticatedId||resumed?.id||randomUUID();peer.name=name;peer.classId=classId;peer.look=sanitizeLook(msg.look,classId,peer.fieldWardrobe);if(peer.accountId)peer.look=authorizedLook(peer.look,null);
    // Authenticated character data never accepts client-owned positions.
    peer.mode=isStory(map)?"legacy":peer.accountId&&repository?"input_v1":msg.movement_protocol==="input_v1"?"input_v1":"legacy";
    const token=canResume&&!authenticatedId?issueGuest({id:peer.id,name,classId,now},signingKey):null;
    const welcome={type:"welcome",id:peer.id,capacity:instanceCap,map:inst.map,instance:inst.key,players:[summary(peer),...occupants(peer)],
      features:[...(map==="lebellia"?["lebellia_v1"]:[]),...(peer.settlementEnabled?["settlements_v1"]:[]),...(peer.marketplaceEnabled?["marketplace_v1"]:[]),...(peer.batchMovement?["movement_batch_v1"]:[]),...(peer.livingWorld?["living_world_v1","reedmarsh_v1"]:[]),...(fenCap?["willowmere_fen_v1"]:[]),...(peer.spatialDungeon?["spatial_dungeon_v1"]:[]),...(peer.economyEnabled?["economy_v1","trade_v1","commission_v1"]:[]),...(peer.socialEnabled?["persistent_social_v1","guild_chat_v1","mail_v1","guild_presence_v1","friends_ignore_v1","guild_motd_v1","friend_notes_v1","guild_events_v1","guild_event_remind_v1"]:[]),...(peer.housingEnabled?["shared_housing_v1"]:[]),...(peer.guildHallEnabled?["guild_hall_v1"]:[]),...(peer.dungeonEnabled?["dungeons_v1","quest_journal_v1"]:["quest_journal_v1"]),"presence","input_movement_v1","motion_sample_v2","native_static_collision_v1","silverwind_v1","nearby_presence_v1","world_appearance_v1",...(peer.fieldGuideEnabled?["field_guide_v1"]:[]),...(peer.tacticsEnabled?["tactical_arts_v1"]:[]),...(peer.fieldWardrobe?["field_wardrobe_v1"]:[]),...(peer.companionVisual?["companion_visual_v1"]:[]),...(peer.companionAuthority?["chorling_authority_v1"]:[]),...(peer.chorlingForms?["chorling_forms_v1"]:[]),"world_chat_v1","party_chat_v1","emotes_v1","who_v1","lfg_v1","titles_v1","away_status_v1","parties_v1","ready_check_v1","duel_v1","inspect_v1","party_markers_v1","loot_rules_v1","party_ping_v1","party_banner_v1","exploration_discovery_v1","shared_progression_v1","shared_loadout_v1",...(inst.map===DEFAULT_MAP||(inst.map==="cloudgrove"&&peer.regionalCombat)?["shared_encounter_v1","encounter_hit_events_v1","shared_skill_cast_v1",...(peer.extendedSkills?["extended_skills_v1"]:[]),"encounter_resources_v1","encounter_vitals_v1"]:[]),...(inst.map===DEFAULT_MAP?["world_interactables_v1"]:[]),...(inst.map==="cloudgrove"&&peer.regionalCombat?["regional_combat_v1"]:[]),...(oidcVerifier?["oidc_identity_v1"]:[]),...(repository?["character_storage_v1","cloud_save_v1","large_cloud_save_v1"]:[])],
      movement_protocol:peer.mode,spawn:{x:peer.x,z:peer.z}};
    if(peer.underrootCandidate)welcome.features.push("underroot_qa_sidecar_v1");
    if(peer.underrootExclusive){welcome.features=["oidc_identity_v1","character_storage_v1","underroot_qa_exclusive_v1"];welcome.players=[];if(underrootCandidate.exchangeEnabled)welcome.features.push("underroot_qa_exchange_v1");if(underrootCandidate.economyEnabled)welcome.features.push("underroot_qa_economy_v1");if(underrootCandidate.encountersEnabled)welcome.features.push("underroot_qa_encounters_v1");if(underrootCandidate.companionsEnabled)welcome.features.push("underroot_qa_companions_v1");if(underrootCandidate.vaultEnabled)welcome.features.push("underroot_qa_vault_v1");}
    if(realmReadiness){
     welcome.realm_mode=MODE;
     welcome.features=welcome.features.filter(f=>!["cloud_save_v1","large_cloud_save_v1","trade_v1","commission_v1"].includes(f));
     welcome.features.push(MODE);
    }
    if(token)welcome.guest_session=token;
    welcome.features.push("safe_chat_v1");welcome.safe_chat=safeChat;
    if(msg.meet_ticket&&(!rendezvousInstance||inst.key!==rendezvousInstance))welcome.rendezvous_unavailable=true;
    emit(ws,welcome);
    if(peer.underrootExclusive){
     try{emit(ws,{type:"account_ready",characters:await repository.listCharacters(peer.accountId)})}catch{emit(ws,{type:"error",code:"account_storage_unavailable"})}
     return;
    }
    // Only nearby players are announced, and never their private session.
    syncAOI(ws,peer);
    if(activeWorld(peer)){
     try{await refreshSocialFilters(peer);inst.social.onJoin(ws,peer)}catch{emit(ws,{type:"error",code:"social_storage_unavailable"})}
     if(inst.map===DEFAULT_MAP||(inst.map==="cloudgrove"&&peer.regionalCombat))inst.encounter.onJoin(ws);if(inst.map===DEFAULT_MAP)inst.interactables.onJoin(ws);
    }
    // Guest identity has no character selection. For an authenticated
    // account, retain the away seat until an owned character is verified.
    if(!peer.accountId||!repository)inst.parties.restore(ws,peer);
    inst.progression.onJoin(ws,peer);if(activeWorld(peer)){inst.dungeons.onJoin(ws,peer);inst.living.onJoin(ws,peer);}
    if(peer.accountId && repository){
      try {emit(ws,{type:"account_ready",characters:realmReadiness?realmCharacters:await repository.listCharacters(peer.accountId)})}
      catch {emit(ws,{type:"error",code:"account_storage_unavailable"})}
    }
    return;
    } catch {emit(ws,{type:"error",code:"world_join_unavailable"});} finally {if(reserved&&reservations.get(reserved)===peer)reservations.delete(reserved);peer.reserved=null;peer.joining=false;}
   }
   if(realmReadiness){
    if(["save_get","save_put","save_peek"].includes(msg.type)){
     emit(ws,{type:"error",code:"legacy_save_unavailable"});return;
    }
    if(typeof msg.type==="string"&&/^(trade_|commission_|market_)/.test(msg.type)){
     emit(ws,{type:"error",code:"realm_feature_unavailable"});return;
    }
    // A selected character is required for all world actions, not a
    // growing blacklist that accidentally admits an unknown future action.
    if(peer.pendingCharacter&&!["character_create","character_select"].includes(msg.type)){emit(ws,{type:"error",code:"character_selection_required"});return}
    if(!peer.characterId&&!["character_create","character_select"].includes(msg.type)){
     emit(ws,{type:"error",code:"character_selection_required"});return;
    }
   }
   if(underrootCandidate&&typeof msg.type==="string"&&msg.type.startsWith("underroot_")){
    const result=await underrootCandidate.handle(peer,msg,()=>everyone.get(ws)===peer&&ws.readyState===WebSocket.OPEN,packet=>emit(ws,packet));
    if(result&&everyone.get(ws)===peer&&ws.readyState===WebSocket.OPEN)emit(ws,{type:"underroot_result",action:msg.type,...result});
    return;
   }
   if(peer.underrootBusy){emit(ws,{type:"error",code:"underroot_busy"});return;}
   if(peer.underrootExclusive&&msg.type!=="character_select"){emit(ws,{type:"error",code:"expedition_only"});return;}
   if(peer.homePhase||["home_enter","guild_hall_enter","home_input","home_leave"].includes(msg.type)){await handleHome(ws,peer,msg,now);return}
   peer.worldRequests=(peer.worldRequests||0)+1;worldRequest=true;
   if(peer.accountId&&repository&&!peer.characterId&&
      ["input","position","encounter_strike","encounter_skill","encounter_support","world_interact","chat","who","lfg","title","away","party_invite","party_accept","party_decline","party_kick","party_promote","party_leave","party_ready_check","party_marker","party_loot","party_ping","party_banner","commission_open","commission_accept","commission_terms","commission_confirm","commission_cancel","guild_motd","guild_events","chat_mute","chat_report","emote","duel","inspect","appearance","save_get","save_put"].includes(msg.type)){
    emit(ws,{type:"error",code:"character_selection_required"});return;
   }
   if(msg.type==="lebellia_get"){
    if(peer.inst.map!=="lebellia"||Object.keys(msg).some(k=>k!=="type")){emit(ws,{type:"error",code:"event_not_in_region"});return}
    if(now-(peer.lastCityCalendar??-Infinity)<1000)return;
    peer.lastCityCalendar=now;
    const festival=require("./world_lw_festival").festivalAt(now);
    const caravan=require("./world_lw_caravan").caravanAt(now);
    const boss=require("./world_colossus_schedule").windowAt(now);
    emit(ws,{type:"lebellia_state",server_ms:now,season:require("./world_season_calendar").seasonWindow(now).name,festival,caravan,boss_preview:{name:"Mossbound Colossus",next_ms:boss.next_ms,playable:false}});
    return;
   }
   if(typeof msg.type==="string"&&msg.type.startsWith("settlement_")){
    if(await settlementController.handle(ws,peer,msg))return;
   }
   if(typeof msg.type==="string"&&msg.type.startsWith("market_")){
    if(await marketplaceController.handle(ws,peer,msg))return;
   }
   if(typeof msg.type==="string"&&(msg.type.startsWith("economy_")||msg.type.startsWith("trade_")||msg.type.startsWith("commission_"))){
    if(await economyController.handle(ws,peer,msg))return;
   }
   if(typeof msg.type==="string"&&(msg.type.startsWith("social_")||msg.type.startsWith("mail_")||msg.type==="guild_presence"||msg.type==="guild_motd"||msg.type==="guild_events")){
    if(await socialController.handle(ws,peer,msg))return;
   }
   if(typeof msg.type==="string"&&msg.type.startsWith("living_")){
    if(await peer.inst.living.handle(ws,peer,msg))return;
   }
   if(typeof msg.type==="string"&&msg.type.startsWith("dungeon_")){
    if(peer.economyBusy){emit(ws,{type:"error",code:"economy_cooldown"});return;}
    if(peer.accountId&&repository&&!loadoutFor(peer).ready){emit(ws,{type:"error",code:"loadout_not_ready"});return;}
    if(peer.inst.dungeons.handle(ws,peer,msg))return;
   }
   if(peer.inst.dungeons.locked(peer)&&["encounter_strike","encounter_skill","encounter_support","world_interact","party_invite","party_accept","party_kick","party_promote","party_leave","duel"].includes(msg.type)){emit(ws,{type:"error",code:"dungeon_active"});return;}
   if(msg.type==="chorling_form"){
    if(!peer.chorlingForms||!Chorlings.ready(peer)||peer.pendingCharacter||peer.inst.dungeons.locked(peer)||peer.economyBusy||peer.companionWrite){emit(ws,{type:"error",code:"chorling_unavailable"});return}
    if(Object.keys(msg).some(k=>!["type","companion","awakened"].includes(k))||typeof msg.awakened!=="boolean"||typeof msg.companion!=="string"){emit(ws,{type:"error",code:"chorling_form_invalid"});return}
    if(now-(peer.lastCompanionAppearance||0)<750)return;
    peer.lastCompanionAppearance=now;peer.companionWrite=true;
    const selected=peer.characterId,epoch=peer.selectionEpoch||0;
    try{
     await repository.setCompanionForm(peer.accountId,selected,msg.companion,msg.awakened);
     if(!everyone.has(ws)||peer.characterId!==selected||(peer.selectionEpoch||0)!==epoch)return;
     await peer.inst.progression.onCharacterSelected(ws,peer);
     if(everyone.has(ws)&&peer.characterId===selected&&(peer.selectionEpoch||0)===epoch)emit(ws,Chorlings.state(peer));
    }catch(err){if(everyone.has(ws)&&peer.characterId===selected&&(peer.selectionEpoch||0)===epoch)emit(ws,{type:"error",code:["chorling_form_invalid","chorling_form_locked"].includes(err.message)?err.message:"chorling_storage_unavailable"})}
    finally{peer.companionWrite=false}
    return;
   }
   if(msg.type==="chorling_get"||msg.type==="chorling_equip"){
    if(!Chorlings.ready(peer)||peer.pendingCharacter||peer.inst.dungeons.locked(peer)||peer.economyBusy){emit(ws,{type:"error",code:"chorling_unavailable"});return}
    if(msg.type==="chorling_equip"){
     if(Object.keys(msg).some(k=>!["type","companion"].includes(k))||!(msg.companion===""||Chorlings.owned(peer,msg.companion))){emit(ws,{type:"error",code:"chorling_not_owned"});return}
     if(now-(peer.lastCompanionAppearance||0)<750)return;
     if(peer.companionWrite){emit(ws,{type:"error",code:"chorling_unavailable"});return}
     peer.lastCompanionAppearance=now;
     if(peer.accountId&&repository){
      const selected=peer.characterId,epoch=peer.selectionEpoch||0;
      peer.companionWrite=true;
      try{
       await repository.equipCompanion(peer.accountId,selected,msg.companion);
       if(!everyone.has(ws)||peer.characterId!==selected||(peer.selectionEpoch||0)!==epoch)return;
      }catch(err){emit(ws,{type:"error",code:err.message==="chorling_not_owned"?err.message:"chorling_storage_unavailable"});return}
      finally{peer.companionWrite=false}
     }
     peer.companion=msg.companion;
     for(const [otherWs,other]of peer.inst.peers)if(other!==peer&&other.companionVisual&&activeWorld(other)&&other.visible.has(peer.id))
      emit(otherWs,{type:"player_appearance",id:peer.id,companion:peer.companion,x:peer.x,z:peer.z});
    }
    emit(ws,Chorlings.state(peer));return;
   }
   if(msg.type==="companion_appearance"){
    if(peer.companionAuthority){emit(ws,{type:"error",code:"chorling_authority_required"});return}
    if(!peer.companionVisual||!COMPANIONS.has(msg.companion)||Object.keys(msg).some(k=>!["type","companion"].includes(k))){emit(ws,{type:"error",code:"invalid_companion_appearance"});return}
    if(now-(peer.lastCompanionAppearance||0)<750||peer.companion===msg.companion)return;
    peer.lastCompanionAppearance=now;peer.companion=msg.companion;
    for(const [otherWs,other]of peer.inst.peers)if(other!==peer&&other.companionVisual&&activeWorld(other)&&other.visible.has(peer.id))
     emit(otherWs,{type:"player_appearance",id:peer.id,companion:peer.companion,x:peer.x,z:peer.z});
    return;
   }
   if(msg.type==="appearance"){
    let look=sanitizeLook(msg.look,peer.classId,peer.fieldWardrobe);
    if(look!==msg.look){emit(ws,{type:"error",code:"invalid_appearance"});return}
    if(peer.accountId){const ready=loadoutFor(peer).ready;look=authorizedLook(look,ready?peer.trialProgress:null)}
    if(now-(peer.lastAppearance||0)<500||look===peer.look)return;
    peer.lastAppearance=now;peer.look=look;
    for(const [otherWs,other] of peer.inst.peers)if(other!==peer&&activeWorld(other)&&other.visible.has(peer.id))
     emit(otherWs,{type:"player_appearance",id:peer.id,look:appearanceFor(look,other.fieldWardrobe),x:peer.x,z:peer.z});
    return;
   }
   if(["chat","chat_mode","party_deed","chat_mute","chat_report","emote","who","lfg","inspect","title","away"].includes(msg.type)){
    // Resolve the mute target's account before the session handler runs so
    // the mute can also persist account-keyed (schema 012; best-effort
    // until applied, session mute applies either way).
    // Server-wide, matching world_social findPeer: a cross-map mute
    // must persist account-keyed + sync the ignore list exactly like
    // a same-instance one, not silently session-only.
    // Visible-target gate, mirroring world_social chat_mute: durable
    // landing + ignore-list sync only for a target the caller could
    // see, or the snapshot list confirms a hidden player's presence.
    const muteTarget=msg.type==="chat_mute"?[...everyone.values()].find(q=>q.joined&&activeWorld(q)&&q.id===msg.target_id&&q.showPresence!==false&&!q.homePhase&&q.characterId&&!(q.accountId&&peer.accountId&&q.accountId===peer.accountId)):null;
    const muteState=()=>[Boolean(peer.muted?.has(msg.target_id)),
     Boolean(muteTarget?.accountId&&peer.mutedAccounts?.has(muteTarget.accountId))];
    const muteWas=msg.type==="chat_mute"?muteState():null;
    try{if(peer.inst.social.handle(ws,peer,msg)){
     // Persist only a real toggle: a no-op ack must not fire a DB write.
     // Either set changing counts: session/account mismatch repair
     // (best-effort persist failed earlier) must still persist.
     const muteChanged=msg.type==="chat_mute"&&muteState().some((v,i)=>v!==muteWas[i]);
     if(muteChanged&&muteTarget?.accountId&&peer.accountId&&typeof repository?.social?.setMute==="function"){
      if(muteFence){
       // Do not let an earlier in-flight privacy refresh overwrite the
       // immediately acknowledged session mute. Strict selection waits
       // for the account-keyed durable write without altering the uniform ACK.
       peer.socialFiltersVersion=(peer.socialFiltersVersion||0)+1;
       const account=peer.accountId,want=msg.muted!==false;
       if(want)socialController.invalidateSeen(account);
       void muteFence.queue(account,muteTarget.accountId,want).then(ok=>{if(ok&&want)socialController.invalidateSeen(account)});
      }else{
       const account=peer.accountId,want=msg.muted!==false;
       if(want)socialController.invalidateSeen(account);
       void repository.social.setMute(account,muteTarget.accountId,want).then(ok=>{if(ok&&want)socialController.invalidateSeen(account)}).catch(()=>{});
      }
     }
     // Keep the panel ignore list in step with /mute and /unmute.
     if(muteChanged&&muteTarget?.accountId){
      if(!peer.ignoreHandles)peer.ignoreHandles=new Map();
      if(msg.muted!==false)peer.ignoreHandles.set(muteTarget.accountId,muteTarget.name);
      else peer.ignoreHandles.delete(muteTarget.accountId);
     }
     return}}
    catch{emit(ws,{type:"error",code:"social_storage_unavailable"});return}
   }
   if((isStory(peer.inst.map)||["reedmarsh","willowmere_fen","lebellia"].includes(peer.inst.map))&&["encounter_strike","encounter_skill","encounter_support"].includes(msg.type)){emit(ws,{type:"error",code:"event_not_in_region"});return;}
   if(peer.inst.map!==DEFAULT_MAP&&(msg.type==="world_interact"||(!peer.regionalCombat&&["encounter_strike","encounter_skill","encounter_support"].includes(msg.type)))){emit(ws,{type:"error",code:"event_not_in_region"});return;}
   if(["encounter_strike","encounter_skill","encounter_support","dungeon_action"].includes(msg.type)&&peer.economyBusy){emit(ws,{type:"error",code:"economy_cooldown"});return;}
   if(["encounter_strike","encounter_skill","encounter_support"].includes(msg.type)&&peer.accountId&&repository&&!loadoutFor(peer).ready){emit(ws,{type:"error",code:"loadout_not_ready"});return;}
   if(["encounter_strike","encounter_skill","encounter_support"].includes(msg.type) && peer.inst.encounter.handle(ws,peer,msg))return;
   if(msg.type==="world_interact" && peer.inst.interactables.handle(ws,peer,msg))return;
   if(["party_invite","party_accept","party_decline","party_kick","party_promote","party_leave","party_ready_check","party_marker","party_loot","party_ping","party_banner"].includes(msg.type)){
    try{
     const epoch=peer.selectionEpoch,consentEpoch=peer.partyConsentEpoch||0;
     const target=msg.type==="party_invite"?[...everyone.values()].find(p=>p.id===msg.target_id&&activeWorld(p)):null;
     const targetEpoch=target?.selectionEpoch,targetConsentEpoch=target?.partyConsentEpoch||0;
     const blocks=["party_invite","party_accept"].includes(msg.type)?await socialBlocks(peer):new Set();
     if(everyone.get(ws)!==peer||ws.readyState!==WebSocket.OPEN)return;
     if(peer.pendingCharacter||peer.selectionEpoch!==epoch){emit(ws,{type:"error",code:"character_selection_required"});return;}
     if((msg.type==="party_invite"||msg.type==="party_accept")&&(peer.partyConsentEpoch||0)!==consentEpoch){
      emit(ws,{type:"error",code:msg.type==="party_invite"?"party_target_unavailable":"invalid_party_invite"});return;
     }
     if(msg.type==="party_invite"&&(!target||!activeWorld(target)||target.pendingCharacter||target.selectionEpoch!==targetEpoch||(target.partyConsentEpoch||0)!==targetConsentEpoch||![...everyone.values()].includes(target))){
      emit(ws,{type:"error",code:"party_target_unavailable"});return;
     }
     if(peer.inst.parties.handle(ws,peer,msg,blocks)){
     if(peer.partyId)lfgBoard.delete(peer.id); // joining a party ends the search
     return}}
    catch{emit(ws,{type:"error",code:"social_storage_unavailable"});return}
   }
   if(msg.type==="duel"){peer.inst.duel.handle(ws,peer,msg);return;}
   if(msg.type==="save_get" || msg.type==="save_put"){
    if(!repository || !peer.accountId || !peer.characterId){emit(ws,{type:"error",code:"account_required"});return}
    if(peer.pendingSave)return;
    if(msg.type==="save_put"&&now-(peer.lastSavePut||0)<4000){emit(ws,{type:"error",code:"save_rate_limited"});return}
    // save_get parity: a sequential get loop is a DB read plus a
    // potentially large save_state per packet. 1s between reads; the
    // stamp clears on character select and on a completed save_put
    // (ok or conflict; put's own 4s gate bounds that cycle), the
    // moments the stock client legitimately re-reads, so it never
    // trips this (and it has no retry if it did).
    if(msg.type==="save_get"&&now-(peer.lastSaveGet??-Infinity)<1000){emit(ws,{type:"error",code:"save_rate_limited"});return}
    peer.pendingSave=true;
    const selected=peer.characterId;
    try{
     if(msg.type==="save_get"){
      peer.lastSaveGet=now;
      const row=await repository.getSave(peer.accountId,selected);
      if(selected===peer.characterId)emit(ws,{type:"save_state",data:row?row.data:null,revision:row?row.revision:0,updated_at:row?row.updated_at:0});
     }else{
      peer.lastSavePut=now;
      const out=await repository.putSave(peer.accountId,selected,msg.data,Number(msg.base_revision));
      if(selected!==peer.characterId)return;
      if(!out)emit(ws,{type:"error",code:"character_not_found"});
      else if(out.rejected){peer.lastSaveGet=-Infinity;emit(ws,{type:"save_rejected",reason:out.rejected,revision:out.revision})}
      else if(out.conflict){peer.lastSaveGet=-Infinity;emit(ws,{type:"save_conflict",revision:out.revision})}
      else {peer.lastSaveGet=-Infinity;emit(ws,{type:"save_ok",revision:out.revision})}
     }
    }catch(err){emit(ws,{type:"error",code:err.message==="invalid_save"?"invalid_save":"save_storage_unavailable"})}
    finally{peer.pendingSave=false}
    return;
   }
   if(msg.type==="character_create" || msg.type==="character_select"){
    if(!repository || !peer.accountId){emit(ws,{type:"error",code:"account_required"});return}
    if(peer.pendingCharacter)return;
    if(peer.settlementBusy||peer.economyBusy){emit(ws,{type:"error",code:"settlement_cooldown"});return;}
    if(peer.companionWrite){emit(ws,{type:"error",code:"chorling_unavailable"});return}
    // Cooldown parity: create is an insert + list, select is a full
    // progression/social/encounter re-init plus viewer leave/join.
    // Attempt window 8/30s covers the stock client's create retries
    // (max 4 on handle_taken) + select. No separate re-select rest:
    // same-character re-select is a legitimate refresh (m30 loadout
    // socket test), so the attempt window alone bounds re-init spam.
    peer.characterAttempts=(peer.characterAttempts||[]).filter(at=>now-at<30000);
    if(peer.characterAttempts.length>=8){emit(ws,{type:"error",code:"character_cooldown"});return}
    peer.characterAttempts.push(now);
    peer.pendingCharacter=true;peer.selectionCommitted=false;
    try {
      if(msg.type==="character_create"){
       const char=await repository.createCharacter(peer.accountId,msg.handle,msg.calling);
       emit(ws,{type:"character_created",character:char});
       emit(ws,{type:"account_ready",characters:await repository.listCharacters(peer.accountId)});
      }else{
       // Selection freezes movement above. Persist the outgoing character's
       // last authoritative position before reading any replacement row,
       // including a same-character refresh. A failed write leaves the
       // current selection intact instead of silently discarding movement.
       // The forced checkpoint queues behind any older in-flight write.
       if(realmReadiness&&peer.characterId&&!peer.underrootExclusive){
        if(!await checkpoint(ws,peer,peer.inst,true,false)){
         emit(ws,{type:"error",code:"character_save_unavailable"});return;
        }
       }else if(peer.positionWrite)await peer.positionWrite.catch(()=>{});
       const pending=positionWrites.get(msg.character_id);if(pending)await pending.catch(()=>{});
       let char=await repository.characterForAccount(peer.accountId,msg.character_id);
       if(!char){emit(ws,{type:"error",code:"character_not_found"});return}
       // The last acknowledged movement may belong to a socket whose final
       // UPDATE was canceled or failed. Retry that exact server-owned
       // checkpoint only after verifying ownership; an unrelated account
       // cannot trigger it. A second failure leaves the actor unselected.
       const recovery=realmReadiness&&!peer.underrootExclusive&&failedPositions.get(char.character_id);
       if(recovery){
        if(recovery.account!==peer.accountId||!await queueStrictPosition(recovery.account,char.character_id,recovery.next)){
         emit(ws,{type:"error",code:"character_save_unavailable"});return;
        }
        char=await repository.characterForAccount(peer.accountId,msg.character_id);
        if(!char){emit(ws,{type:"error",code:"character_not_found"});return}
       }
       if(realmReadiness&&char.region_id!==DEFAULT_MAP){emit(ws,{type:"error",code:"realm_region_unavailable"});return}
       let realmProgress=null;
       if(peer.underrootExclusive){
        if(ws.readyState!==WebSocket.OPEN||!everyone.has(ws))return;
        underrootCandidate.forget?.(peer);peer.selectionEpoch=(peer.selectionEpoch||0)+1;
        peer.characterId=char.character_id;peer.name=char.handle;peer.classId=char.calling;
        emit(ws,{type:"character_selected",character:char});return;
       }
       // A character saved in the other region arrives at this map's spawn (sky-ferry
       // travel); a saved position in this region must still be valid ground.
       const cfg=mapConfig(peer.inst.map);
       let savedX=Number(char.pos_x),savedZ=Number(char.pos_z);
       if(char.region_id!==peer.inst.map||isStory(peer.inst.map)){savedX=cfg.spawn.x;savedZ=cfg.spawn.z}
       else if(!standable(cfg,savedX,savedZ)){
        emit(ws,{type:"error",code:"character_region_unavailable"});return;
       }
       // For the strict persistent realm, establish the durable privacy policy
       // before committing/publishing a selected actor. A failed read cannot
       // replace a previous selection or expose a newly selected character.
       if(realmReadiness){
        try{if(!await refreshSocialFilters(peer,true))throw Error("social_storage_unavailable")}
        catch{emit(ws,{type:"error",code:"social_storage_unavailable"});return;}
        // A reconnect can overtake a queued party reward whose first recipient
        // is blocked in storage. Read the final progression only after this
        // character's already-earned writes settle, retrying if another begins
        // during the read. Do this after other asynchronous selection work.
        realmProgress=await rewardFence.snapshot(char.character_id,()=>repository.progressionForAccount(peer.accountId,char.character_id));
        if(!realmProgress||!realmReadiness.available()||peer.realmExpiry<=Date.now()/1000){emit(ws,{type:"error",code:"realm_unavailable"});return;}
       }
       if(ws.readyState!==WebSocket.OPEN||!everyone.has(ws))return;
       const inst=peer.inst;
       const previouslySelected=Boolean(peer.characterId);
       if(previouslySelected&&peer.characterId!==char.character_id)peer.inst.parties.onCharacterSwitch(ws,peer);
       lfgBoard.delete(peer.id);
       economyController.disconnect(peer);inst.duel.onCharacterSwitch(peer);
       inst.interactables.onCharacterSwitch(peer);
       inst.encounter.onCharacterSwitch(peer);inst.living.remove(peer);if(previouslySelected&&peer.characterId!==char.character_id)inst.dungeons.onSwitch(peer);
       underrootCandidate?.forget?.(peer);
       peer.selectionEpoch=(peer.selectionEpoch||0)+1;
       peer.trialProgress=null;peer.progressionCharacterId=null;peer.progressionEpoch=null;peer.titleId=null;peer.awayMessage=null;peer.lastAwayAt=0;
       peer.companion="";peer.lastCompanionAppearance=0;peer.characterId=char.character_id;peer.name=char.handle;peer.classId=char.calling;peer.look=sanitizeLook(null,char.calling);
       peer.mode=isStory(inst.map)?"legacy":"input_v1";peer.x=savedX;peer.z=savedZ;
       peer.dx=0;peer.dz=0;peer.seq=-1;peer.lastIntentAt=0;peer.lastSaved=Date.now();
       peer.lastAckSeq=null;peer.lastAckAt=0;peer.lastPosition=char.region_id===inst.map?{x:savedX,z:savedZ,regionId:inst.map}:null;
       // Report where the server actually placed the player on THIS map, not the stale
       // stored row: clients teleport to this position and pick their map from it.
       peer.selectionCommitted=true;peer.lastSaveGet=-Infinity;
       emit(ws,{type:"character_selected",character:{...char,...(realmProgress?{level:realmProgress.level,xp:String(realmProgress.xp),coins:String(realmProgress.coins),revision:realmProgress.revision??char.revision}:{}),region_id:inst.map,pos_x:savedX,pos_z:savedZ}});
       await inst.progression.onCharacterSelected(ws,peer,realmProgress);
       inst.dungeons.onJoin(ws,peer);inst.living.onJoin(ws,peer);
       try{if(!realmReadiness)await refreshSocialFilters(peer);inst.social.onJoin(ws,peer)}catch{emit(ws,{type:"error",code:"social_storage_unavailable"})}
       if(everyone.get(ws)!==peer||ws.readyState!==WebSocket.OPEN)return;
       if(!previouslySelected)inst.parties.restore(ws,peer);
       if(inst.map===DEFAULT_MAP||(inst.map==="cloudgrove"&&peer.regionalCombat))inst.encounter.onJoin(ws);if(inst.map===DEFAULT_MAP)inst.interactables.onJoin(ws);
       socialController.presenceJoin(ws,peer);
       peer.settlementRevision=-1;
       moveNotice(ws,peer);
       // Existing viewers need an avatar refresh only when switching characters;
       // initial selection already generated player_join in syncAOI().
       if(previouslySelected)for(const [otherWs,other] of inst.peers)if(other!==peer && activeWorld(other) && other.visible.has(peer.id)){
        emit(otherWs,{type:"player_leave",id:peer.id});
        emit(otherWs,{type:"player_join",player:summary(peer,other)});
       }
      }
    }catch(err){emit(ws,{type:"error",code:["character_limit","invalid_character","handle_taken"].includes(err.message)?err.message:"character_storage_unavailable"})}
    finally{peer.pendingCharacter=false;peer.selectionCommitted=false}
    return;
   }
   if(peer.mode==="input_v1"){
    if(peer.pendingCharacter&&!peer.selectionCommitted)return;
    if(msg.type==="position"){emit(ws,{type:"error",code:"input_required"});return}
    if(msg.type==="input"){
     if(peer.inst.dungeons.locked(peer)){peer.dx=0;peer.dz=0;return;}
     const input=normalizeIntent(msg);
     if(!input){emit(ws,{type:"error",code:"invalid_input"});return}
     if(input.seq<=peer.seq)return;
     peer.seq=input.seq;peer.dx=input.dx;peer.dz=input.dz;peer.lastIntentAt=now;
    }
    return;
   }
   if(msg.type==="position"){
    if(now-peer.lastMessage<90)return;
    peer.lastMessage=now;
    if(!validCoord(msg.x)||!validCoord(msg.z))return;
    // Legacy packets are client-claimed, so bound them to real ground on
    // this map (incl. the first packet, which stays distance-free for
    // compat with a saved position elsewhere on the map) and cap the
    // speed credit at 1s so idle time cannot bank a teleport.
    if(!standable(mapConfig(peer.inst.map),msg.x,msg.z)){
     emit(ws,{type:"error",code:"movement_out_of_bounds"});return;
    }
    if(peer.lastMove&&!isStory(peer.inst.map)){
     const distance=Math.hypot(msg.x-peer.x,msg.z-peer.z);
     const credit=Math.min(1,Math.max(.1,(now-peer.lastMove)/1000));
     if(distance>MAX_SPEED*credit+2){
      emit(ws,{type:"error",code:"movement_out_of_bounds"});return;
     }
    }
    peer.x=msg.x;peer.z=msg.z;peer.lastMove=now;moveNotice(ws,peer);
   }
   }catch{emit(ws,{type:"error",code:"world_request_unavailable"});}
   finally{if(worldRequest)peer.worldRequests--}
  });
  ws.on("close",(code,reason)=>{
   const travelling=/^(map change|solo region|stale region|Fen mode|friend rendezvous)/.test(String(reason||""));
   if(peer.id)lfgBoard.delete(peer.id); // listings never outlive the session
   socialController.presenceLeave(peer);
   underrootCandidate?.forget?.(peer);
   if(homes&&peer.homePhase)void homes.leave(ws);
   transport.remove(ws);if(peer.reserved&&reservations.get(peer.reserved)===peer)reservations.delete(peer.reserved);
   economyController.disconnect(peer);
   const inst=peer.inst;
   if(inst&&peer.joined)checkpoint(ws,peer,inst,true);
   if(inst&&inst.peers.has(ws)){inst.parties.onDisconnect(ws,peer,travelling?{graceMs:TRAVEL_GRACE_MS}:{grace:![1000,1005,1008,1009].includes(code)});inst.duel.onDisconnect(peer);inst.interactables.onDisconnect(ws,peer);inst.encounter.onDisconnect(peer);inst.dungeons.onDisconnect(peer);inst.living.remove(peer)}
   clearTimeout(timeout);everyone.delete(ws);
   if(inst){
    inst.peers.delete(ws);
    if(peer.joined)for(const [otherWs,other]of inst.peers)if(other.visible.delete(peer.id))
     emit(otherWs,{type:"player_leave",id:peer.id});
    retire(inst);
   }
  });
  ws.on("error",()=>{});
 });
 function stats(){
  const byInstance={};for(const i of instances.values())byInstance[i.key]=i.peers.size;
  return {players:[...instances.values()].reduce((a,i)=>a+i.peers.size,0)+(homes?.size()||0),housing_rooms:homes?.roomCount()||0,connections:everyone.size,instanceCap,maxTotal,instances:byInstance,transport:transport.stats(),ops:{...ops,session_reports:reportStore.reports.length},pending_position_writes:positionWrites.size,market_maintenance:marketMaintenance.stats()};
 }
 return {wss,stats,realmReadiness,close:async()=>{closing=true;clearInterval(ticker);await marketMaintenance.stop();for(const ws of wss.clients)ws.terminate();await new Promise(resolve=>wss.close(resolve));await Promise.allSettled([...positionWrites.values()]);realmReadiness?.close()}};
}
module.exports={startWorldPresence,normalizeName};
