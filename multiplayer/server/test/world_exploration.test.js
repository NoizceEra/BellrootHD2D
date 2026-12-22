"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {LANDMARKS,DISCOVERY_RADIUS,discoveriesAt}=require("../world_exploration");
const {mapConfig,standable}=require("../world_movement");
const {createWorldProgression,rewardId}=require("../world_progression");

test("every landmark is standable-or-approachable and away from its map spawn",()=>{
 for(const [map,list] of Object.entries(LANDMARKS)){
  const cfg=mapConfig(map);
  assert(list.length>=1,map);
  for(const l of list){
   assert(l.xp>0&&l.xp<=30,l.id);
   // No join-and-collect: spawn must be outside discovery radius.
   assert(Math.hypot(cfg.spawn.x-l.x,cfg.spawn.z-l.z)>DISCOVERY_RADIUS,
    l.id+" too close to spawn");
   // Reachable: some standable point inside the discovery radius.
   let reachable=false;
   for(let dx=-DISCOVERY_RADIUS;dx<=DISCOVERY_RADIUS&&!reachable;dx+=1)
    for(let dz=-DISCOVERY_RADIUS;dz<=DISCOVERY_RADIUS;dz+=1)
     if(Math.hypot(dx,dz)<=DISCOVERY_RADIUS&&standable(cfg,l.x+dx,l.z+dz)){reachable=true;break}
   assert(reachable,l.id+" unreachable");
  }
 }
});

test("discoveriesAt fails closed and only matches its own map",()=>{
 assert.deepEqual(discoveriesAt("chimecross",NaN,0),[]);
 assert.deepEqual(discoveriesAt("nope",28,28),[]);
 assert.deepEqual(discoveriesAt("chimecross",0.6,1.8),[]); // spawn
 const hit=discoveriesAt("chimecross",28,27);
 assert.equal(hit.length,1);assert.equal(hit[0].id,"chimecross_far_rise_ne");
 assert.deepEqual(discoveriesAt("cloudgrove",28,27),[]);
});

test("guest discovery pays XP once per session, never twice",async()=>{
 const ws={},out=[];
 const peer={id:"g",joined:true,mode:"input_v1",x:28,z:28};
 const prog=createWorldProgression({send:(w,m)=>out.push(m),peers:new Map([[ws,peer]])});
 const [landmark]=discoveriesAt("chimecross",28,28);
 assert.equal(await prog.awardExploration(ws,peer,landmark),true);
 assert.equal(peer.trialProgress.xp,landmark.xp);
 const reward=out.find(m=>m.type==="progression_reward");
 assert.equal(reward.source,"exploration:"+landmark.id);
 assert.equal(reward.name,landmark.name);
 assert.equal(reward.earned.coins,0);
 assert.equal(await prog.awardExploration(ws,peer,landmark),false);
 assert.equal(peer.trialProgress.xp,landmark.xp);
});

test("verified discovery uses deterministic once-ever receipt; duplicate stays silent",async()=>{
 const ws={},out=[];let calls=0,duplicate=false;
 const peer={id:"v",joined:true,mode:"input_v1",accountId:"owner",characterId:"char",x:-28,z:-28};
 const repo={
  progressionForAccount:async()=>({level:1,xp:24,coins:0,inventory:{},quests:{}}),
  applyEarnedReward:async args=>{calls++;
   assert.equal(args.mutationId,rewardId("explore:chimecross_far_hollow_sw",0,"char"));
   assert.equal(args.xp,24);assert.equal(args.coins,0);
   assert.deepEqual(args.items,{});assert.deepEqual(args.quests,{});
   return {duplicate}},
 };
 const prog=createWorldProgression({send:(w,m)=>out.push(m),peers:new Map([[ws,peer]]),repository:repo});
 const [landmark]=discoveriesAt("chimecross",-28,-28);
 assert.equal(await prog.awardExploration(ws,peer,landmark),true);
 assert.equal(out.filter(m=>m.type==="progression_reward").length,1);
 // Reconnect (fresh peer, same character): repository says duplicate.
 duplicate=true;out.length=0;
 const peer2={...peer};delete peer2.explorationSeen;
 const prog2=createWorldProgression({send:(w,m)=>out.push(m),peers:new Map([[ws,peer2]]),repository:repo});
 assert.equal(await prog2.awardExploration(ws,peer2,landmark),false);
 assert.equal(out.filter(m=>m.type==="progression_reward").length,0);
 assert.equal(calls,2);
});

test("verified save failure un-marks for retry and never pays as guest",async()=>{
 const ws={},out=[];let fail=true;
 const peer={id:"v",joined:true,mode:"input_v1",accountId:"owner",characterId:"char",x:28,z:-28};
 const repo={
  progressionForAccount:async()=>({level:1,xp:24,coins:0,inventory:{},quests:{}}),
  applyEarnedReward:async()=>{if(fail)throw Error("db down");return {duplicate:false}},
 };
 const prog=createWorldProgression({send:(w,m)=>out.push(m),peers:new Map([[ws,peer]]),repository:repo});
 const [landmark]=discoveriesAt("chimecross",28,-28);
 assert.equal(await prog.awardExploration(ws,peer,landmark),false);
 assert.equal(peer.trialProgress,undefined);
 assert(out.some(m=>m.type==="error"&&m.code==="progression_save_unavailable"));
 fail=false;
 // Backoff: immediate re-tick does not hammer the DB or re-error.
 assert.equal(await prog.awardExploration(ws,peer,landmark),false);
 peer.explorationRetryAt=0; // simulate backoff elapsed
 assert.equal(await prog.awardExploration(ws,peer,landmark),true);
});

test("material hints name a real catalog material that spawns at that site",()=>{
 const {items}=require("../world_economy_catalog");
 const world=require("../content/world.json");
 const sites={};
 for(const [map,region] of Object.entries(world.regions))
  for(const [id,,x,z,material] of region.sites||[])sites[map+":"+x+","+z]=material;
 let hinted=0;
 for(const [map,list] of Object.entries(LANDMARKS))for(const l of list){
  if(!l.hint){assert.equal(l.material,undefined,l.id);continue}
  hinted++;
  assert(items[l.material]&&items[l.material].kind==="material",l.id+" material");
  assert(l.hint.includes(items[l.material].name),l.id+" hint names material");
  // Truthful: a gather site at the landmark's own coordinates yields it.
  assert.equal(sites[map+":"+l.x+","+l.z],l.material,l.id+" site material");
 }
 assert.equal(hinted,6);
});

test("signature-material hints state the tier they teach",()=>{
 // Mirrors world_economy_catalog SIGNATURES: driftglass T2, fog_amber T4.
 const byId={};
 for(const list of Object.values(LANDMARKS))for(const l of list)byId[l.id]=l;
 assert.match(byId.cloudgrove_sky_glass.hint,/tier 2 recipes/);
 assert.match(byId.fen_east_sluice.hint,/tier 4 recipes/);
 for(const l of Object.values(byId))
  if(l.material&&!["driftglass","fog_amber"].includes(l.material))
   assert(!/teaches tier/.test(l.hint),l.id+" must not claim recipe teaching");
});

test("discovery packet carries the hint exactly once; plain landmarks omit it",async()=>{
 const ws={},out=[];
 const peer={id:"g",joined:true,mode:"input_v1",x:33,z:-175};
 const prog=createWorldProgression({send:(w,m)=>out.push(m),peers:new Map([[ws,peer]])});
 const [glass]=discoveriesAt("cloudgrove",33,-175);
 assert.equal(await prog.awardExploration(ws,peer,glass),true);
 const reward=out.find(m=>m.type==="progression_reward");
 assert.equal(reward.material,"driftglass");
 assert.match(reward.hint,/Driftglass/);
 assert.equal(await prog.awardExploration(ws,peer,glass),false);
 assert.equal(out.filter(m=>m.type==="progression_reward").length,1);
 const [rise]=discoveriesAt("chimecross",28,28);
 out.length=0;
 assert.equal(await prog.awardExploration(ws,peer,rise),true);
 const plain=out.find(m=>m.type==="progression_reward");
 assert(!("hint" in plain)&&!("material" in plain));
});

test("cloudgrove landmark parity: authored isles, unique ids, no spawn collect",()=>{
 // Cloudgrove is the largest server map; it held one landmark while
 // chimecross held six. Island-centre landmarks bring it to parity
 // without a client claim path (server position only, as ever).
 assert.equal(LANDMARKS.cloudgrove.length,6);
 const ids=new Set();
 for(const list of Object.values(LANDMARKS))for(const l of list){
  assert(!ids.has(l.id),"duplicate landmark id "+l.id);ids.add(l.id);
 }
 assert.equal(ids.size,22);
 for(const [x,z,id] of [[-20,-174,"cloudgrove_dewdrift"],[30,-138,"cloudgrove_kitefen"],
  [78,-172,"cloudgrove_cloudbell"],[129,-173,"cloudgrove_silverwind"],[59,-232,"cloudgrove_galecrest"]]){
  const hit=discoveriesAt("cloudgrove",x,z);
  assert.equal(hit.length,1,id);assert.equal(hit[0].id,id);
  assert.deepEqual(discoveriesAt("chimecross",x,z),[],id+" must not leak across maps");
 }
 // Spawn (30,-155) and the sky_fibre site beside it collect nothing.
 assert.deepEqual(discoveriesAt("cloudgrove",30,-155),[]);
 assert.deepEqual(discoveriesAt("cloudgrove",27,-154),[]);
});
