"use strict";
// Living-mob re-kill payout: mobs respawn in 25s, so keying the reward
// receipt by wall-clock minute silently paid 0 XP/loot for a legit
// re-kill inside the same minute (level grinding, party share included),
// while kills straddling a minute boundary paid twice. The receipt key
// is now the defeat event (revision + defeat time): distinct defeats
// pay, a replayed defeat still dedupes.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createLivingWorld}=require("../world_living");
const {createWorldProgression}=require("../world_progression");
const tick=()=>new Promise(r=>setImmediate(r));

test("re-kill after respawn inside the same minute pays again; same defeat replays once",async()=>{
 let now=1000;const sent=[],keys=[];
 const fighter={id:"fighter",name:"Fighter",joined:true,mode:"input_v1",classId:"hammer",
  regionalCombat:true,livingWorld:true,x:135,z:-34,partyId:null};
 const peers=new Map([[1,fighter]]);
 const prog=createWorldProgression({send:(ws,m)=>sent.push(m),peers});
 const living=createLivingWorld({map:"reedmarsh",peers,clock:()=>now,send:()=>{},
  onReward:async(ws,p,reward)=>{keys.push(reward.key);await prog.awardLiving(ws,p,reward)}});
 living.onJoin(1,fighter);
 const enc=living.enemies.get("marsh_snail").enc;
 const kill=async()=>{
  for(let n=0;n<30&&enc.state().hp>0;n++){
   const s=enc.state();fighter.x=s.x;fighter.z=s.z;now+=1200;
   await living.handle(1,fighter,{type:"living_strike",target_id:"marsh_snail"});
  }
  assert.equal(enc.state().hp,0,"mob defeated");
  await tick();await tick();
 };
 const rewards=()=>sent.filter(m=>m.type==="progression_reward");
 await kill();
 assert.equal(rewards().length,1,"first kill pays");
 const firstXp=fighter.trialProgress.xp,firstCoins=fighter.trialProgress.coins;
 assert(firstXp>0);
 // Respawn is 25s: the re-kill lands inside the same wall-clock minute
 // the old bucket key would have deduped.
 now+=26000;living.update();
 assert(enc.state().hp>0,"mob respawned");
 assert(Math.floor(now/60000)===0,"still the same minute bucket as kill one");
 await kill();
 assert.equal(rewards().length,2,"re-kill in the same minute pays again");
 assert.equal(fighter.trialProgress.xp,firstXp*2,"XP doubled, not deduped");
 assert.equal(fighter.trialProgress.coins,firstCoins*2,"coins doubled");
 assert.equal(keys.length,2);
 assert.notEqual(keys[0],keys[1],"distinct defeats, distinct receipt keys");
 assert(keys.every(k=>k.startsWith("mob:reedmarsh:marsh_snail:")));
 // Replaying the exact same defeat receipt still pays only once.
 await prog.awardLiving(1,fighter,{source:"marsh_snail",key:keys[1],
  xp:rewards()[1].earned.xp,coins:rewards()[1].earned.coins,item:"root_fibre"});
 assert.equal(rewards().length,2,"replayed defeat dedupes");
 assert.equal(fighter.trialProgress.xp,firstXp*2);
});
