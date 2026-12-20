"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldProgression,rewardId,REWARD}=require("../world_progression");
const {createWorldEncounter,POSITION}=require("../world_encounter");
test("defeat credits contributors with session-only XP, coins and leaf without trusting client rewards",async()=>{
 let now=10000;
 const a={},b={},legacy={};
 const earned=[];
 const p1={id:"one",joined:true,mode:"input_v1",name:"One",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const p2={id:"two",joined:true,mode:"input_v1",name:"Two",classId:"bow",x:POSITION.x,z:POSITION.z};
 const guest={id:"legacy",joined:true,mode:"legacy",name:"Legacy",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const peers=new Map([[a,p1],[b,p2],[legacy,guest]]);
 const send=(ws,msg)=>earned.push({ws,msg});
 const progress=createWorldProgression({send,peers});
 progress.onJoin(a,p1);
 assert.equal(earned.at(-1).msg.scope,"session_only");
 const encounter=createWorldEncounter({send,peers,clock:()=>now,
  onDefeat:(contributors,revision,source,defeat)=>progress.awardDefeat(contributors,revision,source,defeat)});
 const strike=(ws,p)=>{now+=1200;encounter.handle(ws,p,{type:"encounter_strike",target_id:"grove_sentinel"})};
 strike(a,p1);strike(b,p2);
 for(let i=0;i<10&&encounter.state().hp>0;i++)strike(a,p1);
 await new Promise(resolve=>setTimeout(resolve,15));
 assert.equal(encounter.state().hp,0);
 assert.equal(p1.trialProgress.xp,REWARD.xp);
 assert.equal(p2.trialProgress.xp,REWARD.xp);
 assert.equal(p1.trialProgress.inventory.sentinel_leaf,1);
 assert.equal(p1.trialProgress.quests.grove_vigil,1);
 assert.equal(guest.trialProgress,undefined);
 assert(earned.some(e=>e.ws===a&&e.msg.type==="progression_reward"));
 assert(!earned.some(e=>e.ws===legacy&&e.msg.type==="progression_reward"));
 const p3={id:"newguest",joined:true,mode:"input_v1",name:"New",classId:"sage",x:0,z:0};
 const c={};peers.set(c,p3);progress.onJoin(c,p3);
 assert.equal(earned.at(-1).msg.xp,0,"new connection starts without durable guest XP");
});
test("verified progression uses server-minted replay-safe receipt and rejects stale selected character",async()=>{
 const ws={},out=[];
 const peer={id:"verified",joined:true,mode:"input_v1",accountId:"owner",characterId:"character",
  name:"Moss",classId:"bow",x:5,z:4};
 let calls=0;
 const repo={
  progressionForAccount:async()=>({level:2,xp:31,coins:6,inventory:{sentinel_leaf:1},quests:{grove_vigil:1}}),
  applyEarnedReward:async args=>{calls++;assert.match(args.mutationId,/^[a-f0-9-]{36}$/);
   assert.equal(args.characterId,"character");assert.equal(args.items.sentinel_leaf,1);
   assert.equal(args.quests.grove_vigil,1);
   return {level:2,xp:"31",coins:"6",revision:"1",inventory:{sentinel_leaf:1}}},
 };
 const prog=createWorldProgression({send:(who,msg)=>out.push(msg),peers:new Map([[ws,peer]]),repository:repo});
 await prog.onCharacterSelected(ws,peer);
 assert.equal(out.at(-1).scope,"verified_character");
 const result=await prog.awardDefeat(new Map([[peer.id,{damage:17,lastHit:10000,accountId:"owner",characterId:"character"}]]),13,"grove_sentinel",{x:5,z:4,at:10000});
 assert.equal(result.length,1);assert.equal(calls,1);
 assert(out.some(m=>m.type==="progression_reward"&&m.scope==="verified_character"));
 assert.equal(rewardId("instance",3,"char"),rewardId("instance",3,"char"));
 assert.notEqual(rewardId("instance",3,"char"),rewardId("instance",4,"char"));
});
test("failed durable transaction never turns into guest rewards",async()=>{
 const ws={},out=[],peer={id:"a",joined:true,mode:"input_v1",accountId:"owner",characterId:"char",x:5,z:4};
 const repo={applyEarnedReward:async()=>{throw Error("database down")}};
 const prog=createWorldProgression({repository:repo,send:(who,msg)=>out.push(msg),peers:new Map([[ws,peer]])});
 const result=await prog.awardDefeat(new Map([[peer.id,{damage:30,lastHit:10000,accountId:"owner",characterId:"char"}]]),1,"grove_sentinel",{x:5,z:4,at:10000});
 assert.deepEqual(result,[]);
 assert(out.some(m=>m.type==="error"&&m.code==="progression_save_unavailable"));
 assert(!out.some(m=>m.type==="progression_reward"));
});

test("Harmony Bell verified-character reward is server-issued, atomic and isolated from Sentinel quest",async()=>{
 const socket={},out=[],calls=[];
 const peer={id:"verified",joined:true,mode:"input_v1",accountId:"owner",characterId:"char",
  name:"Moss",classId:"bow",x:2.2,z:1.8};
 const repository={
  applyEarnedReward:async args=>{calls.push(args);return {duplicate:false}},
  progressionForAccount:async()=>({level:1,xp:12,coins:3,inventory:{},quests:{}})
 };
 const progression=createWorldProgression({send:(ws,msg)=>out.push(msg),peers:new Map([[socket,peer]]),repository});
 const reward=await progression.awardBellActivation(new Map([[peer.id,{accountId:"owner",characterId:"char"}]]),17,{x:2.2,z:1.8,at:10000});
 assert.equal(reward.length,1);
 assert.equal(calls.length,1);
 assert.equal(calls[0].xp,12);
 assert.equal(calls[0].coins,3);
 assert.deepEqual(calls[0].items,{});
 assert.deepEqual(calls[0].quests,{harmony_vigil:1});
 assert.match(calls[0].mutationId,/^[a-f0-9-]{36}$/);
 assert(out.some(m=>m.type==="progression_reward"&&m.source==="chimecross_harmony_bell"&&m.scope==="verified_character"));
 const before=calls.length;
 const stale=await progression.awardBellActivation(new Map([[peer.id,{accountId:"owner",characterId:"old_char"}]]),18,{x:2.2,z:1.8,at:10000});
 assert.deepEqual(stale,[]);
 assert.equal(calls.length,before);
});

test("Harmony Bell pays only ringers still near the bell at completion, fail-closed without context",async()=>{
 const nearWs={},farWs={},out=[];
 const near={id:"near",joined:true,mode:"input_v1",x:2.2,z:1.8};
 const far={id:"far",joined:true,mode:"input_v1",x:80,z:80};
 const progression=createWorldProgression({send:(ws,msg)=>out.push(msg),
  peers:new Map([[nearWs,near],[farWs,far]])});
 const who=new Map([["near",{}],["far",{}]]);
 await assert.rejects(()=>progression.awardBellActivation(who,1),/invalid_bell_context/);
 const paid=await progression.awardBellActivation(who,2,{x:2.2,z:1.8,at:10000});
 assert.deepEqual(paid.map(r=>r.id),["near"]);
 assert.equal(near.trialProgress.xp,12);
 assert.equal(far.trialProgress,undefined);
});
