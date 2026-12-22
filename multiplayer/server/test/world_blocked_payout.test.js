"use strict";
// Dungeon-locked / home-phase peers are not standing in the overworld:
// their frozen x/z sits at the gate/entry coords, so proximity payout
// paths must neither anchor on them nor pay them shared EXP/loot.
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {createWorldProgression,blockedFromOverworld}=require("../world_progression");
const {createLivingWorld}=require("../world_living");
const {createBossBridge}=require("../world_lw_boss_bridge"),B=require("../world_colossus_schedule");
const DEFEAT={x:5,z:4,at:100000};
const tick=()=>new Promise(r=>setImmediate(r));
function guest(id,x,z,partyId=null){return {id,joined:true,mode:"input_v1",name:id,classId:"bow",x,z,partyId}}
const locked=peer=>{peer.inst={dungeons:{locked:p=>p===peer}};return peer};
function setup(peers){
 const map=new Map(peers.map((p,i)=>[i+1,p])),out=[];
 const prog=createWorldProgression({send:(ws,msg)=>out.push({ws,msg}),peers:map});
 return {prog,out,map};
}

test("blockedFromOverworld: home phase and dungeon lock block, plain peer does not",()=>{
 assert.equal(blockedFromOverworld(guest("a",0,0)),false);
 assert.equal(blockedFromOverworld({...guest("b",0,0),homePhase:"inside"}),true);
 assert.equal(blockedFromOverworld(locked(guest("c",0,0))),true);
 assert.equal(blockedFromOverworld({...guest("d",0,0),inst:{dungeons:{locked:()=>false}}}),false);
});

test("awardDefeat: locked/home party mates at the gate collect no shared payout",async()=>{
 const fighter=guest("fighter",5,4,"party1");
 const mate=guest("mate",6,4,"party1");
 const dungeonMate=locked(guest("dungeon",5,4,"party1")); // frozen at gate coords
 const homeMate={...guest("home",5,4,"party1"),homePhase:"inside"};
 const {prog}=setup([fighter,mate,dungeonMate,homeMate]);
 const results=await prog.awardDefeat(
  new Map([["fighter",{damage:10,lastHit:DEFEAT.at-100}]]),
  1,"grove_sentinel",DEFEAT);
 assert.deepEqual(results.map(r=>r.id).sort(),["fighter","mate"]);
 assert.equal(dungeonMate.trialProgress,undefined,"dungeon-locked mate must not leech shared EXP/loot");
 assert.equal(homeMate.trialProgress,undefined,"home-phase mate must not leech shared EXP/loot");
});

test("awardDefeat: a contributor who entered a dungeon/home cannot anchor or collect",async()=>{
 for(const block of [p=>locked(p),p=>{p.homePhase="inside";return p}]){
  const fighter=block(guest("fighter",5,4,"party1"));
  const mate=guest("mate",5,4,"party1");
  const {prog}=setup([fighter,mate]);
  const results=await prog.awardDefeat(
   new Map([["fighter",{damage:10,lastHit:DEFEAT.at-100}]]),
   1,"grove_sentinel",DEFEAT);
  assert.deepEqual(results,[],"blocked contributor anchors nothing and collects nothing");
  assert.equal(mate.trialProgress,undefined);
 }
});

test("awardBellActivation: ringers now inside a dungeon/home are not paid",async()=>{
 const present=guest("present",5,4);
 const dungeon=locked(guest("dungeon",5,4));
 const home={...guest("home",5,4),homePhase:"inside"};
 const {prog}=setup([present,dungeon,home]);
 const participants=new Map(["present","dungeon","home"].map(id=>[id,{accountId:null,characterId:null}]));
 const results=await prog.awardBellActivation(participants,1,DEFEAT);
 assert.deepEqual(results.map(r=>r.id),["present"]);
 assert.equal(dungeon.trialProgress,undefined);
 assert.equal(home.trialProgress,undefined);
});

test("awardExploration: party share skips locked/home mates at the landmark",async()=>{
 const finder=guest("finder",10,10,"party1");
 const mate=guest("mate",11,10,"party1");
 const dungeonMate=locked(guest("dungeon",10,10,"party1"));
 const homeMate={...guest("home",10,10,"party1"),homePhase:"inside"};
 const {prog,map}=setup([finder,mate,dungeonMate,homeMate]);
 const landmark={id:"test_landmark",name:"Test Landmark",x:10,z:10,xp:12};
 assert.equal(await prog.awardExploration(1,finder,landmark),true);
 assert.equal(finder.trialProgress.xp,12);
 assert.equal(mate.trialProgress.xp,12,"present party mate shares the discovery");
 assert.equal(dungeonMate.trialProgress,undefined,"dungeon-locked mate gets no exploration share");
 assert.equal(homeMate.trialProgress,undefined,"home-phase mate gets no exploration share");
 // A locked discoverer earns nothing even standing on the landmark.
 const solo=locked(guest("solo",10,10));
 const second=setup([solo]);
 assert.equal(await second.prog.awardExploration(1,solo,{...landmark,id:"other_landmark"}),false);
 assert.equal(solo.trialProgress,undefined);
 assert(map.size===4);
});

test("living mob: home-phase party mate at the enemy gets no shared reward",async()=>{
 let now=100000;const rewards=[];
 const mk=(id,partyId=null)=>({id,name:id,joined:true,mode:"input_v1",classId:"hammer",
  regionalCombat:true,livingWorld:true,x:135,z:-34,partyId});
 const fighter=mk("fighter","party1"),mate=mk("mate","party1"),homeMate={...mk("home","party1"),homePhase:"inside"};
 const peers=new Map([[1,fighter],[2,mate],[3,homeMate]]);
 const living=createLivingWorld({map:"reedmarsh",peers,clock:()=>now,send:()=>{},
  onReward:async(ws,p,reward)=>rewards.push(p.id)});
 for(const [ws,p]of peers)living.onJoin(ws,p);
 const enc=living.enemies.get("marsh_snail").enc;
 const atEnemy=p=>{const s=enc.state();p.x=s.x;p.z=s.z};
 for(let n=0;n<20&&enc.state().hp>0;n++){
  atEnemy(mate);atEnemy(homeMate);atEnemy(fighter);now+=1200;
  await living.handle(1,fighter,{type:"living_strike",target_id:"marsh_snail"});
 }
 assert.equal(enc.state().hp,0,"mob defeated");
 await tick();
 assert.deepEqual(rewards.sort(),["fighter","mate"],
  "home-phase mate inside a cottage collects no living-mob share");
});

test("colossus: dungeon-locked/home peers cannot strike the boss",()=>{
 let now=1000;
 const mk=id=>{const characterId=randomUUID();return {id,name:id,joined:true,livingWorld:true,
  regionalCombat:true,mode:"input_v1",classId:"hammer",accountId:randomUUID(),characterId,
  progressionCharacterId:characterId,progressionEpoch:0,selectionEpoch:0,x:B.HOME.x,z:B.HOME.z}};
 const dungeon=locked(mk("dungeon")),home={...mk("home"),homePhase:"inside"},present=mk("present");
 const peers=new Map([[1,dungeon],[2,home],[3,present]]);
 const out=[];
 const boss=createBossBridge({peers,clock:()=>now,enabled:true,
  send:(ws,m)=>out.push({ws,m}),onReward:async()=>{}});
 for(const [ws,p]of peers)boss.onJoin(ws,p);
 for(const [ws,p]of [[1,dungeon],[2,home]]){
  assert.equal(boss.handle(ws,p,{type:"living_strike",target_id:B.ID}),true);
  assert(out.some(e=>e.ws===ws&&e.m.code==="boss_character_required"),
   `${p.id} peer must be refused at the boss gate`);
 }
 out.length=0;
 boss.handle(3,present,{type:"living_strike",target_id:B.ID});
 assert(!out.some(e=>e.m.code==="boss_character_required"),"present peer may fight");
});
