"use strict";
// Living-mob + Colossus payout gate: proximity (22u) + recency (30s) at the
// defeat moment, same rule as awardDefeat (#204). No AFK-in-leash, no
// hit-and-leave; nearby party members share living-mob rewards.
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {createLivingWorld}=require("../world_living");
const {createBossBridge}=require("../world_lw_boss_bridge"),B=require("../world_colossus_schedule");
const {defeatEligible,CONTRIBUTION_WINDOW_MS}=require("../world_progression");
const tick=()=>new Promise(r=>setImmediate(r));

test("defeatEligible fails closed without defeat context",()=>{
 assert.equal(defeatEligible({damage:10,lastHit:900},0,0,null),false);
 assert.equal(defeatEligible({damage:10,lastHit:900},0,0,{x:0,z:0}),false);
 assert.equal(defeatEligible({damage:0,support:0,lastHit:900},0,0,{x:0,z:0,at:1000}),false);
 assert.equal(defeatEligible({support:5,lastSupport:900},0,0,{x:0,z:0,at:1000}),true);
});

test("living mob: recent nearby contributor + nearby party mate paid; stale, far, bystander not",async()=>{
 let now=100000;const rewards=[];
 const mk=(id,partyId=null)=>({id,name:id,joined:true,mode:"input_v1",classId:"hammer",
  regionalCombat:true,livingWorld:true,x:135,z:-34,partyId});
 const fighter=mk("fighter","party1"),mate=mk("mate","party1"),stale=mk("stale"),
  far=mk("far"),bystander=mk("bystander");
 const peers=new Map([[1,fighter],[2,mate],[3,stale],[4,far],[5,bystander]]);
 const living=createLivingWorld({map:"reedmarsh",peers,clock:()=>now,send:()=>{},
  onReward:async(ws,p,reward)=>rewards.push({id:p.id,reward})});
 for(const [ws,p]of peers)living.onJoin(ws,p);
 const enc=living.enemies.get("marsh_snail").enc;
 const atEnemy=p=>{const s=enc.state();p.x=s.x;p.z=s.z};
 const strike=async(ws,p)=>{atEnemy(p);now+=1200;await living.handle(ws,p,{type:"living_strike",target_id:"marsh_snail"})};
 await strike(3,stale);            // one hit, then AFK in the leash
 await strike(4,far);              // one hit, then leaves before the kill
 now+=CONTRIBUTION_WINDOW_MS+5000; // stale contribution ages out
 far.x+=200;                       // far contributor across the map at defeat
 for(let n=0;n<20&&enc.state().hp>0;n++){atEnemy(mate);atEnemy(bystander);await strike(1,fighter)}
 assert.equal(enc.state().hp,0,"mob defeated");
 await tick();
 assert.deepEqual(rewards.map(r=>r.id).sort(),["fighter","mate"],
  "only recent nearby contributor and nearby party mate collect");
 assert(rewards.every(r=>r.reward.key.startsWith("mob:reedmarsh:marsh_snail:")));
});

test("colossus: stale and far contributors get no reward and no durable claim",async()=>{
 let now=1000;const recorded=[],earned=[];
 const mk=id=>{const characterId=randomUUID();return {id,name:id,joined:true,livingWorld:true,
  regionalCombat:true,mode:"input_v1",classId:"hammer",accountId:randomUUID(),characterId,
  progressionCharacterId:characterId,progressionEpoch:0,selectionEpoch:0,x:B.HOME.x,z:B.HOME.z}};
 const fighter=mk("fighter"),stale=mk("stale"),far=mk("far");
 const peers=new Map([[1,fighter],[2,stale],[3,far]]);
 const claimRepository={record:async(eventId,targets)=>recorded.push({eventId,targets}),
  pending:async()=>[],markPaid:async()=>{}};
 const boss=createBossBridge({peers,clock:()=>now,enabled:true,claimRepository,send:()=>{},
  onReward:async(ws,p,reward)=>earned.push(p.id)});
 for(const [ws,p]of peers)boss.onJoin(ws,p);
 // stale + far each pass the 20-damage threshold early, then stop fighting.
 for(let n=0;n<3;n++){boss.handle(2,stale,{type:"living_strike",target_id:B.ID});
  boss.handle(3,far,{type:"living_strike",target_id:B.ID});now+=1200;boss.update()}
 now+=CONTRIBUTION_WINDOW_MS+5000; // their contributions age out
 far.x+=200;                        // far leaves the arena before the kill
 for(let n=0;n<80&&!boss.info().defeated;n++){
  boss.handle(1,fighter,{type:"living_strike",target_id:B.ID});now+=1200;boss.update()}
 await tick();await tick();
 assert.equal(boss.info().defeated,true);
 assert.equal(recorded.length,1);
 assert.deepEqual(recorded[0].targets.map(t=>t.characterId),[fighter.characterId],
  "only the recent nearby contributor earns a claim");
});
