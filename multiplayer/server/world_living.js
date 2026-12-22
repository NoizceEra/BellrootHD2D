"use strict";
const {createWorldEncounter}=require("./world_encounter");
const {mapConfig,standable}=require("./world_movement");
const {loadoutFor}=require("./world_loadout");
const CYCLE=300000,ACTIVE=180000,GATHER_MS=60000;
const {content}=require("./world_content");
const REGIONS=content.regions,BEHAVIOURS=content.behaviours;
const {board:caravanBoard}=require("./world_lw_caravan");
const {festivalAt}=require("./world_lw_festival");
const {createFestivalTrail}=require("./world_lw_festival_activity");
const {createBossBridge}=require("./world_lw_boss_bridge");
const {defeatEligible,nearDefeat,PARTY_SHARE_RADIUS}=require("./world_progression");
function createLivingWorld({map,peers,send,clock=Date.now,onReward=async()=>{},locked=()=>false,tacticCooldowns,chorlingCooldowns,festivalEnabled=false,festivalRepository=null,bossClaimRepository=null,bossEnabled=false,caravanBoardingEnabled=false}){
 const region=REGIONS[map],enemies=new Map(),participants=new Map(),claims=new Map();
 const active=p=>p?.joined&&p.livingWorld&&p.regionalCombat&&p.mode==="input_v1"&&(!p.accountId||p.characterId)&&!locked(p)&&!p.homePhase;
 const identity=p=>p.accountId?"account:"+p.accountId:"guest:"+p.id;
 const near=(p,s,r)=>Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.hypot(p.x-s.x,p.z-s.z)<=r;
 const config=mapConfig(map);
 function safe(x,z){
  // Find a standable site near the authored landmark, never in water or a collider.
  for(let radius=0;radius<=5;radius+=.5)for(let angle=0;angle<8;angle++){
   const p={x:x+radius*Math.cos(angle*Math.PI/4),z:z+radius*Math.sin(angle*Math.PI/4)};
   if(standable(config,p.x,p.z,.5))return p;
  }
  throw Error("No safe living-world site: "+map);
 }
 const sites=region.sites.map(([id,name,x,z,item])=>({id,name,...safe(x,z),item}));
 const festivalTrail=createFestivalTrail({clock,repository:festivalRepository,enabled:festivalEnabled&&map==="chimecross",stops:[{id:"welcome",name:"Wayfarer welcome",...config.spawn},...sites.slice(0,2).map(s=>({id:s.id,name:s.name,x:s.x,z:s.z}))]});
 const bossBridge=createBossBridge({clock,peers,send,onReward,claimRepository:bossClaimRepository,enabled:bossEnabled&&map==="chimecross",tacticCooldowns,chorlingCooldowns});
 const period=()=>Math.floor(clock()/CYCLE);
 let cycle=period(),complete=false,lastPacket=0,failed=new Map();
 function phase(){return complete?"complete":clock()%CYCLE<region.eventActiveMs?"active":"resting"}
 function fieldGuide(p){
  const tick=clock(),phase=["dawn","day","dusk","night"][Math.floor(tick/180000)%4],g=region.fieldGuide,timetable=caravanBoard(map,tick);
  return {theme:g.theme,period:phase,weather:g.weather[(Math.floor(tick/240000)+Object.keys(REGIONS).indexOf(map))%3],guide:g.guide,
   nearby:near(p,config.spawn,3),calendar:{server_ms:tick,festival:festivalAt(tick),caravan:timetable?{...timetable,boarding_enabled:caravanBoardingEnabled&&["chimecross","reedmarsh"].includes(map)}:null,...(festivalTrail.enabled()?{activity:festivalTrail.view(p)}:{}),...(bossBridge.enabled()?{colossus:bossBridge.info()}:{})},creatures:region.enemies.map(([id,name,art,x,z,hp])=>({id,name,hp,pattern:BEHAVIOURS[id].pattern,material:BEHAVIOURS[id].reward?.item||"root_fibre"}))};
 }
 function state(p){return {type:"living_state",region:map,name:region.name,event:region.event,phase:phase(),cycle,remaining_ms:phase()==="active"?region.eventActiveMs-clock()%CYCLE:CYCLE-clock()%CYCLE,
  contributions:participants.size,goal:2,...(p.fieldGuideEnabled?{field_guide:fieldGuide(p)}:{}),sites:sites.map(s=>({...s,claimed:claims.get(identity(p)+":"+s.id)===Math.floor(clock()/GATHER_MS)})),attuned:participants.has(identity(p)),reward_retry:failed.has(identity(p)),route:region.route===null?null:{target:region.route,...config.spawn}}}
 function broadcast(){for(const [ws,p]of peers)if(active(p))send(ws,state(p))}
 function sync(){
  if(cycle!==period()){cycle=period();participants.clear();failed.clear();complete=false;broadcast()}
  if(clock()-lastPacket>=2000){lastPacket=clock();for(const [k,v]of claims)if(v<Math.floor(clock()/GATHER_MS)-1)claims.delete(k);broadcast()}
 }
 for(const [id,name,art,x,z,hp]of region.enemies){
  const enemyPeers=new Map();
  const enc=createWorldEncounter({peers:enemyPeers,clock,tacticCooldowns,chorlingCooldowns,config:{id,name,art,map,home:safe(x,z),hp,...BEHAVIOURS[id]},
   send:(ws,m)=>send(ws,{...m,type:"living_"+m.type,enemy_id:id}),
   onDefeat:async(cs,rev,enemyId,defeat)=>{
    const payouts=[],reward=BEHAVIOURS[id].reward||{xp:12,coins:2,item:"root_fibre"};
    // Receipt key is the defeat event, not a wall-clock minute: mobs
    // respawn in 25s, so a minute bucket silently deduped a legit
    // re-kill (0 XP/loot, party share included) while kills straddling
    // a minute boundary paid twice. Revision+defeat time is stable for
    // a replayed onDefeat (still dedupes in awardLiving) and unique
    // across restarts, where the revision counter resets but the
    // durable receipt does not. Gather keeps its minute bucket: that
    // cooldown is intentional and signalled (living_already_gathered).
    const defeatKey=rev+":"+(defeat&&Number.isFinite(defeat.at)?defeat.at:0);
    // Proximity + recency gate (owner mandate 2026-12-18, same rule as
    // awardDefeat): snapshot positions synchronously; only recent nearby
    // contributors collect, and their nearby party members (max 4) share.
    // One hit then AFK in the leash, or leaving before the kill, pays nothing.
    const snap=new Map([...enemyPeers].map(([ws,p])=>[ws,{x:p.x,z:p.z,partyId:p.partyId||null}]));
    const anchors=new Set(),eligible=new Set();
    for(const [ws,p]of enemyPeers){
     const c=cs.get(p.id),s=snap.get(ws);
     if(!c||c.characterId!==(p.characterId||null)||c.accountId!==(p.accountId||null)||!active(p))continue;
     if(!defeatEligible(c,s.x,s.z,defeat))continue;
     eligible.add(ws);if(s.partyId)anchors.add(s.partyId);
    }
    for(const [ws,p]of enemyPeers){
     const s=snap.get(ws);
     if(!eligible.has(ws)&&!(s.partyId&&anchors.has(s.partyId)&&active(p)&&nearDefeat(s.x,s.z,defeat)))continue;
     payouts.push(onReward(ws,p,{source:id,key:"mob:"+map+":"+id+":"+defeatKey,xp:reward.xp,coins:reward.coins,item:reward.item,quest:reward.quest}));
    }
    await Promise.allSettled(payouts);
   }});
  enemies.set(id,{enc,enemyPeers});
 }
 function refreshPeers(entry){
  for(const [ws,p]of entry.enemyPeers)if(!active(p)||peers.get(ws)!==p){entry.enemyPeers.delete(ws);entry.enc.onDisconnect(p)}
  for(const [ws,p]of peers)if(active(p)&&!entry.enemyPeers.has(ws)){entry.enemyPeers.set(ws,p);entry.enc.onJoin(ws)}
 }
 function update(){
  if(![...peers.values()].some(active)){for(const entry of enemies.values())refreshPeers(entry);bossBridge.update();return}
  sync();bossBridge.update();for(const entry of enemies.values()){refreshPeers(entry);entry.enc.update()}
 }
 function onJoin(ws,p){if(!active(p))return;send(ws,state(p));if(festivalTrail.enabled()&&festivalRepository)festivalTrail.hydrate(p).then(()=>{if(peers.get(ws)===p&&active(p))send(ws,state(p))}).catch(()=>send(ws,{type:"error",code:"festival_storage_unavailable"}));bossBridge.onJoin(ws,p);for(const entry of enemies.values())refreshPeers(entry)}
 function remove(p){bossBridge.remove(p);for(const entry of enemies.values())entry.enc.onCharacterSwitch(p);if(participants.get(identity(p))?.p===p)participants.delete(identity(p))}
 function nowTravel(p){const now=clock();if(now-(p.lastLivingTravel||0)<3000)return true;p.lastLivingTravel=now;return false}
 async function handle(ws,p,msg){
  if(!["living_get","living_gather","living_attune","living_strike","living_skill","living_support","living_travel","living_guide","living_festival","living_caravan_board"].includes(msg.type))return false;
  const fail=code=>{send(ws,{type:"error",code});return true};
  if(!active(p)||p.economyBusy||p.pendingCharacter||p.accountId&&!loadoutFor(p).ready)return fail("living_unavailable");
  sync();
  if(msg.type==="living_get"){if(festivalTrail.enabled()&&festivalRepository)try{await festivalTrail.hydrate(p)}catch{return fail("festival_storage_unavailable")};send(ws,state(p));return true}
  if(msg.type==="living_festival"){
   if(!p.fieldGuideEnabled||!festivalTrail.enabled()||p.livingBusy||peers.get(ws)!==p)return fail("festival_unavailable");
   const now=clock();if(p.lastFestivalAt!==undefined&&now-p.lastFestivalAt<750)return fail("festival_cooldown");
   if(festivalRepository)try{await festivalTrail.hydrate(p)}catch{return fail("festival_storage_unavailable")};
   const result=await festivalTrail.submit(p,msg);if(!result.ok)return fail(result.code);
   p.lastFestivalAt=now;send(ws,{type:"living_festival_result",...result});broadcast();return true;
  }
  if(msg.type==="living_guide"){
   if(!p.fieldGuideEnabled||!near(p,config.spawn,3)||!["lore","tip"].includes(msg.topic)||Object.keys(msg).some(k=>!["type","topic"].includes(k)))return fail("guide_unavailable");
   const now=clock();if(now-(p.lastGuideAt||0)<1000)return fail("living_cooldown");p.lastGuideAt=now;
   send(ws,{type:"living_guide",name:region.fieldGuide.guide,text:region.fieldGuide[msg.topic]});return true;
  }
  if(msg.type==="living_caravan_board"){
   if(!caravanBoardingEnabled||Object.keys(msg).sort().join(",")!=="type")return fail("caravan_unavailable");
   const timetable=caravanBoard(map,clock());
   if(!timetable?.boarding||timetable.from!==map||region.route!==timetable.to||!near(p,timetable.anchor,3))return fail("caravan_not_boarding");
   if(nowTravel(p))return fail("living_cooldown");
   send(ws,{type:"living_travel",region:timetable.to,spawn:mapConfig(timetable.to).spawn});return true;
  }
  if(msg.type==="living_travel"){
   const destination=region.route;
   if(!destination||msg.region!==destination||!near(p,config.spawn,3))return fail("living_route_unavailable");
   if(nowTravel(p))return fail("living_cooldown");
   send(ws,{type:"living_travel",region:destination,spawn:mapConfig(destination).spawn});return true;
  }
  if(p.livingBusy)return fail("living_busy");
  const now=clock();if(now-(p.lastLivingAction||0)<500)return fail("living_cooldown");p.lastLivingAction=now;
  if(["living_strike","living_skill","living_support"].includes(msg.type)){
   if(msg.target_id==="mossbound_colossus"&&bossBridge.enabled()){
    if(now-(p.lastLivingStrike||0)<content.combat.globalMs)return fail("living_cooldown");
    p.lastLivingStrike=now;
    return bossBridge.handle(ws,p,msg);
   }
   const entry=enemies.get(msg.target_id);if(!entry||msg.damage!==undefined||msg.ability!==undefined||(["tactic","chorling"].includes(msg.action)&&Object.keys(msg).some(k=>!["type","target_id","action"].includes(k))))return fail("living_invalid_target");
   refreshPeers(entry);
   // Cross-creature global cooldown; each encounter retains its own vitals.
   if(now-(p.lastLivingStrike||0)<content.combat.globalMs)return fail("living_cooldown");
   p.lastLivingStrike=now;
   return entry.enc.handle(ws,p,msg.type==="living_support"?{type:"encounter_support",action:msg.action}:{type:msg.type==="living_skill"?"encounter_skill":"encounter_strike",target_id:msg.target_id,...(msg.type==="living_skill"?{slot:msg.slot}:{})});
  }
  const site=sites.find(s=>s.id===msg.site_id);
  if(!site||!near(p,site,3))return fail("living_out_of_range");
  p.livingBusy=true;
  try{
   if(msg.type==="living_gather"){
    const bucket=Math.floor(now/GATHER_MS),key=identity(p)+":"+site.id;
    if(claims.get(key)===bucket)return fail("living_already_gathered");
    claims.set(key,bucket);
    try{await onReward(ws,p,{source:"gather_"+site.id,key:"gather:"+map+":"+site.id+":"+bucket,xp:4,coins:0,item:site.item,profession:"gathering"})}
    catch(e){claims.delete(key);throw e}
    send(ws,state(p));return true;
   }
   for(const [id,x]of participants)if(peers.get(x.ws)!==x.p||!active(x.p)||!near(x.p,sites.find(s=>s.id===x.site),3))participants.delete(id);
   const pending=failed.get(identity(p));
   if(complete&&pending&&pending.character===(p.characterId||null)&&pending.account===(p.accountId||null)){
    await onReward(ws,p,pending.reward);failed.delete(identity(p));send(ws,state(p));return true;
   }
   if(phase()!=="active")return fail("living_event_unavailable");
   // Distinct accounts and distinct beacons; do not count the same character twice.
   participants.set(identity(p),{site:site.id,ws,p,character:p.characterId||null,account:p.accountId||null});
   const eligible=[...participants.values()].filter(x=>peers.get(x.ws)===x.p&&active(x.p)&&x.character===(x.p.characterId||null)&&x.account===(x.p.accountId||null)&&near(x.p,sites.find(s=>s.id===x.site),3));
   if(new Set(eligible.map(x=>x.site)).size>=2){
    complete=true;
    const reward={source:"regional_"+map,key:"event:"+map+":"+cycle,xp:region.eventReward.xp,coins:region.eventReward.coins,item:region.eventReward.item,quest:region.eventReward.quest};
    // Party sharing (same radius as defeat sharing): snapshot every peer's
    // position/party synchronously at completion, before any payout await,
    // so movement during payout cannot gain or lose eligibility. Active
    // party members within PARTY_SHARE_RADIUS of an eligible attuner share
    // the reward through the same awardLiving path; the event:<map>:<cycle>
    // receipt key keeps it exactly-once per character. Far, offline (not in
    // peers), inactive/locked and non-party peers are excluded, and an
    // attuner is never paid twice. Failed shared payouts join the same
    // failed-retry map as attuners.
    const snap=new Map([...peers].map(([ws,p])=>[ws,{x:p.x,z:p.z,partyId:p.partyId||null}]));
    const anchors=eligible.map(x=>snap.get(x.ws)).filter(s=>s?.partyId&&Number.isFinite(s.x)&&Number.isFinite(s.z));
    const paid=new Set(eligible.map(x=>identity(x.p)));
    const payouts=eligible.map(x=>({ws:x.ws,p:x.p,account:x.account,character:x.character}));
    for(const [ws,p]of peers){
     const s=snap.get(ws),id=identity(p);
     if(paid.has(id)||!s.partyId||!active(p)||!Number.isFinite(s.x)||!Number.isFinite(s.z))continue;
     if(!anchors.some(a=>a.partyId===s.partyId&&Math.hypot(s.x-a.x,s.z-a.z)<=PARTY_SHARE_RADIUS))continue;
     paid.add(id);
     payouts.push({ws,p,account:p.accountId||null,character:p.characterId||null});
    }
    const done=await Promise.allSettled(payouts.map(x=>onReward(x.ws,x.p,reward)));
    for(let i=0;i<done.length;i++)if(done[i].status==="rejected"){
     const x=payouts[i];failed.set(identity(x.p),{account:x.account,character:x.character,reward});
     send(x.ws,{type:"error",code:"living_reward_retry"});
    }
   }
   broadcast();return true;
  }catch{return fail("living_reward_unavailable")}finally{p.livingBusy=false}
 }
 return {update,onJoin,remove,handle,sites,enemies};
}
module.exports={createLivingWorld,REGIONS,BEHAVIOURS,CYCLE,ACTIVE,GATHER_MS};
