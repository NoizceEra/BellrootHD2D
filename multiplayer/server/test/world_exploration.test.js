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
