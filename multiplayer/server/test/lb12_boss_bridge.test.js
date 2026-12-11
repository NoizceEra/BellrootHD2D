"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto");
const {createBossBridge}=require("../world_lw_boss_bridge"),B=require("../world_colossus_schedule");
const {createLivingWorld}=require("../world_living");
function makePeer(){
 const characterId=randomUUID();
 return {id:"fighter",name:"Fighter",joined:true,livingWorld:true,regionalCombat:true,mode:"input_v1",
 classId:"hammer",accountId:randomUUID(),characterId,progressionCharacterId:characterId,
 progressionEpoch:0,selectionEpoch:0,x:B.HOME.x,z:B.HOME.z,fieldGuideEnabled:true};
}
test("LB12 disabled boss never grants combat or reveals an encounter",()=>{
 const p=makePeer(),out=[],peers=new Map([[1,p]]);
 const boss=createBossBridge({peers,send:(ws,m)=>out.push(m)});
 assert.equal(boss.info(),null);assert.equal(boss.handle(1,p,{type:"living_strike",target_id:B.ID}),false);
 boss.onJoin(1,p);boss.update();assert.equal(out.length,0);
});
test("LB12 gated Colossus uses authoritative strikes, rejects forged damage and despawns on window close",async()=>{
 let now=1000;const out=[],p=makePeer(),peers=new Map([[1,p]]),rewards=[];
 const boss=createBossBridge({peers,clock:()=>now,enabled:true,
  send:(ws,m)=>out.push({ws,m}),onReward:async(...args)=>rewards.push(args)});
 boss.onJoin(1,p);
 assert(out.some(x=>x.m.type==="living_encounter_state"&&x.m.hp===B.HP&&x.m.id===B.ID));
 assert.equal(boss.info().active,true);
 assert(boss.handle(1,p,{type:"living_strike",target_id:B.ID,damage:999999}));
 assert.equal(out.at(-1).m.code,"boss_request");
 assert(boss.handle(1,p,{type:"living_strike",target_id:B.ID}));
 const hits=out.filter(x=>x.m.type==="living_encounter_hit");
 assert.equal(hits.length,1);assert(hits[0].m.damage>0&&hits[0].m.damage<100);
 assert.equal(rewards.length,0);
 now=B.DURATION+1;
 boss.update();
 assert(out.some(x=>x.m.type==="living_encounter_state"&&x.m.hp===0));
 assert.equal(boss.info().active,false);
 assert(boss.handle(1,p,{type:"living_strike",target_id:B.ID}));
 assert.equal(out.at(-1).m.code,"boss_window_closed");
 now=B.PERIOD+1000;boss.update();
 assert.equal(boss.info().active,true);
 assert(out.filter(x=>x.m.type==="living_encounter_state"&&x.m.hp===B.HP).length>=2);
});
test("LB12 living world adapter routes selected-character combat only when opted in",async()=>{
 let now=1000;const p=makePeer(),peers=new Map([[1,p]]),out=[];
 const world=createLivingWorld({map:"chimecross",peers,clock:()=>now,send:(ws,m)=>out.push(m),bossEnabled:true});
 world.onJoin(1,p);assert(out.some(x=>x.type==="living_encounter_state"&&x.id===B.ID));
 await world.handle(1,p,{type:"living_strike",target_id:B.ID,damage:1000000});
 assert(out.some(x=>x.type==="error"&&(x.code==="boss_request"||x.code==="living_cooldown")));
 now+=1500;
 await world.handle(1,p,{type:"living_strike",target_id:B.ID});
 assert(out.some(x=>x.type==="living_encounter_hit"&&x.id===B.ID));
});

test("LB12 coordinated verified players defeat once per scheduled window and receive stable replay-safe reward keys",async()=>{
 let now=1000;const peers=new Map(),earned=[];
 for(let i=0;i<3;i++){const p=makePeer();p.id="fighter_"+i;p.name=p.id;peers.set(i+1,p)}
 const boss=createBossBridge({peers,clock:()=>now,enabled:true,send:()=>{},
  onReward:async(ws,p,reward)=>{earned.push({ws,character:p.characterId,reward})}});
 for(const [ws,p]of peers)boss.onJoin(ws,p);
 for(let n=0;n<70&&!boss.info().defeated;n++){
  for(const [ws,p]of peers)boss.handle(ws,p,{type:"living_strike",target_id:B.ID});
  now+=1000;boss.update();
 }
 await new Promise(r=>setImmediate(r));
 assert.equal(boss.info().defeated,true);
 assert.equal(earned.length,3);
 const keys=new Set(earned.map(x=>x.reward.key));
 assert.equal(keys.size,1);
 assert.equal([...keys][0],"boss:mossbound_colossus:0");
 assert(earned.every(x=>x.reward.coins===12&&x.reward.xp===60&&x.reward.item==="root_fibre"));
 const before=earned.length;boss.handle(1,peers.get(1),{type:"living_strike",target_id:B.ID});
 await new Promise(r=>setImmediate(r));
 assert.equal(earned.length,before);
});
