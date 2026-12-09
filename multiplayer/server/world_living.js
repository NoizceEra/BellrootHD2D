"use strict";
const {createWorldEncounter}=require("./world_encounter");
const {mapConfig,standable}=require("./world_movement");
const {loadoutFor}=require("./world_loadout");
const CYCLE=300000,ACTIVE=180000,GATHER_MS=60000;
const BEHAVIOURS=Object.freeze({
 mossbell:{speed:.85,leash:5.5,pattern:"bastion",pulse:{windup:2500,radius:2.1,damage:16,cost:12,interval:7000}},
 knockroot:{speed:1.2,leash:5.5,pattern:"bruiser",pulse:{windup:2000,radius:2.8,damage:24,cost:18,interval:6500}},
 cloudray:{speed:1.65,leash:5.5,pattern:"glider",pulse:{windup:1800,radius:2.7,damage:20,cost:15,interval:5200}},
 glimmermoth:{speed:1.9,leash:5.5,pattern:"skirmisher",pulse:{windup:1400,radius:1.9,damage:14,cost:10,interval:4600}},
 marsh_snail:{speed:.65,leash:5.5,pattern:"bastion",pulse:{windup:2800,radius:3.2,damage:22,cost:15,interval:7500}},
 marsh_wick:{speed:1.35,leash:5.5,pattern:"caster",pulse:{windup:2200,radius:3.6,damage:25,cost:20,interval:6200}}
});
const REGIONS={
 chimecross:{name:"Chimecross",event:"Lantern-Mending Circle",enemies:[["mossbell","Mossbell","mossbell",9,2,54],["knockroot","Knockroot","knockroot",-5,6,72]],sites:[["root_patch","Root Fibre",2.8,-2.5,"root_fibre"],["iron_patch","Iron Bloom",7,5,"iron_bloom"]]},
 cloudgrove:{name:"Cloudgrove",event:"Sky-Kite Gathering",enemies:[["cloudray","Cloudray","cloudray",25,-175,68],["glimmermoth","Glimmermoth","glimmermoth",35,-175,52]],sites:[["sky_fibre","Windwoven Fibre",27,-154,"root_fibre"],["sky_glass","Driftglass",33,-175,"driftglass"]]},
 reedmarsh:{name:"Reedmarsh",event:"Lanterns of the Marsh",enemies:[["marsh_snail","Lanternsnail","lanternsnail",135,-34,70],["marsh_wick","Rainwick","rainwick",150,-35,84]],sites:[["reed_fibre","Marsh Fibre",138,-36,"root_fibre"],["reed_iron","Iron Bloom",145,-34,"iron_bloom"]]}
};
function createLivingWorld({map,peers,send,clock=Date.now,onReward=async()=>{},locked=()=>false}){
 const region=REGIONS[map],enemies=new Map(),participants=new Map(),claims=new Map();
 const active=p=>p?.joined&&p.livingWorld&&p.regionalCombat&&p.mode==="input_v1"&&(!p.accountId||p.characterId)&&!locked(p);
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
 const period=()=>Math.floor(clock()/CYCLE);
 let cycle=period(),complete=false,lastPacket=0,failed=new Map();
 function phase(){return complete?"complete":clock()%CYCLE<ACTIVE?"active":"resting"}
 function state(p){return {type:"living_state",region:map,name:region.name,event:region.event,phase:phase(),cycle,remaining_ms:phase()==="active"?ACTIVE-clock()%CYCLE:CYCLE-clock()%CYCLE,
  contributions:participants.size,goal:2,sites:sites.map(s=>({...s,claimed:claims.get(identity(p)+":"+s.id)===Math.floor(clock()/GATHER_MS)})),attuned:participants.has(identity(p)),reward_retry:failed.has(identity(p)),route:map==="cloudgrove"?null:{target:map==="chimecross"?"reedmarsh":"chimecross",...config.spawn}}}
 function broadcast(){for(const [ws,p]of peers)if(active(p))send(ws,state(p))}
 function sync(){
  if(cycle!==period()){cycle=period();participants.clear();failed.clear();complete=false;broadcast()}
  if(clock()-lastPacket>=2000){lastPacket=clock();for(const [k,v]of claims)if(v<Math.floor(clock()/GATHER_MS)-1)claims.delete(k);broadcast()}
 }
 for(const [id,name,art,x,z,hp]of region.enemies){
  const enemyPeers=new Map();
  const enc=createWorldEncounter({peers:enemyPeers,clock,config:{id,name,art,map,home:safe(x,z),hp,...BEHAVIOURS[id]},
   send:(ws,m)=>send(ws,{...m,type:"living_"+m.type,enemy_id:id}),
   onDefeat:async(cs,rev)=>{
    const bucket=Math.floor(clock()/GATHER_MS),payouts=[];
    for(const [ws,p]of enemyPeers){
     const c=cs.get(p.id);
     if(!c||c.characterId!==(p.characterId||null)||c.accountId!==(p.accountId||null)||!active(p))continue;
     payouts.push(onReward(ws,p,{source:id,key:"mob:"+map+":"+id+":"+bucket,xp:12,coins:2,item:"root_fibre"}));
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
  if(![...peers.values()].some(active)){for(const entry of enemies.values())refreshPeers(entry);return}
  sync();for(const entry of enemies.values()){refreshPeers(entry);entry.enc.update()}
 }
 function onJoin(ws,p){if(!active(p))return;send(ws,state(p));for(const entry of enemies.values())refreshPeers(entry)}
 function remove(p){for(const entry of enemies.values())entry.enc.onCharacterSwitch(p);if(participants.get(identity(p))?.p===p)participants.delete(identity(p))}
 function nowTravel(p){const now=clock();if(now-(p.lastLivingTravel||0)<3000)return true;p.lastLivingTravel=now;return false}
 async function handle(ws,p,msg){
  if(!["living_get","living_gather","living_attune","living_strike","living_skill","living_support","living_travel"].includes(msg.type))return false;
  const fail=code=>{send(ws,{type:"error",code});return true};
  if(!active(p)||p.economyBusy||p.pendingCharacter||p.accountId&&!loadoutFor(p).ready)return fail("living_unavailable");
  sync();
  if(msg.type==="living_get"){send(ws,state(p));return true}
  if(msg.type==="living_travel"){
   const destination=map==="chimecross"?"reedmarsh":map==="reedmarsh"?"chimecross":null;
   if(!destination||msg.region!==destination||!near(p,config.spawn,3))return fail("living_route_unavailable");
   if(nowTravel(p))return fail("living_cooldown");
   send(ws,{type:"living_travel",region:destination,spawn:mapConfig(destination).spawn});return true;
  }
  if(p.livingBusy)return fail("living_busy");
  const now=clock();if(now-(p.lastLivingAction||0)<500)return fail("living_cooldown");p.lastLivingAction=now;
  if(["living_strike","living_skill","living_support"].includes(msg.type)){
   const entry=enemies.get(msg.target_id);if(!entry||msg.damage!==undefined||msg.ability!==undefined)return fail("living_invalid_target");
   refreshPeers(entry);
   // Cross-creature global cooldown; each encounter retains its own vitals.
   if(now-(p.lastLivingStrike||0)<1100)return fail("living_cooldown");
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
    try{await onReward(ws,p,{source:"gather_"+site.id,key:"gather:"+map+":"+site.id+":"+bucket,xp:4,coins:0,item:site.item})}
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
    const reward={source:"regional_"+map,key:"event:"+map+":"+cycle,xp:22,coins:5,item:map==="cloudgrove"?"driftglass":"root_fibre",quest:map==="reedmarsh"?"reedmarsh_vigil":undefined};
    const done=await Promise.allSettled(eligible.map(x=>onReward(x.ws,x.p,reward)));
    for(let i=0;i<done.length;i++)if(done[i].status==="rejected"){
     const x=eligible[i];failed.set(x.account?"account:"+x.account:"guest:"+x.p.id,{account:x.account,character:x.character,reward});
     send(x.ws,{type:"error",code:"living_reward_retry"});
    }
   }
   broadcast();return true;
  }catch{return fail("living_reward_unavailable")}finally{p.livingBusy=false}
 }
 return {update,onJoin,remove,handle,sites,enemies};
}
module.exports={createLivingWorld,REGIONS,BEHAVIOURS,CYCLE,ACTIVE,GATHER_MS};
