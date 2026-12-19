"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {mapConfig,standable,advance}=require("../world_movement");
const {createLivingWorld,CYCLE}=require("../world_living");
const {createDungeons}=require("../world_dungeons");
const {createWorldRepository}=require("../world_repository");
const {createWorldProgression}=require("../world_progression");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const mk=(id,x,z)=>({id,name:id,joined:true,mode:"input_v1",classId:"hammer",regionalCombat:true,livingWorld:true,x,z});
test("Reedmarsh exported geometry contains valid landing, blocks ponds and clamps travel",()=>{
 const cfg=mapConfig("reedmarsh");assert.equal(cfg.blockers.length,require("../native_static_collision.json").reedmarsh.length+4+require("../settlement_collision.json").reedmarsh.length);assert(standable(cfg,cfg.spawn.x,cfg.spawn.z));assert(!standable(cfg,125,-14));assert(!standable(cfg,162,-15));assert(!standable(cfg,105,-35));
 const p={...mk("a",cfg.spawn.x,cfg.spawn.z),dx:1,dz:0,lastIntentAt:1000};
 for(let i=0;i<500;i++){p.lastIntentAt=1000+i*50;advance(p,50,p.lastIntentAt,cfg);assert(standable(cfg,p.x,p.z))}
});
test("three region ecologies have safe spawns and separate roaming states",()=>{
 for(const map of ["chimecross","cloudgrove","reedmarsh"]){
  let now=10000;const p=mk("a",0,0),peers=new Map([[1,p]]),events=[];
  const living=createLivingWorld({map,peers,clock:()=>now,send:(_,m)=>events.push(m)});
  assert.equal(living.enemies.size,3);assert.equal(living.sites.length,2);
  for(const s of living.sites)assert(standable(mapConfig(map),s.x,s.z,.5));
  living.onJoin(1,p);
  const before=[...living.enemies.values()].map(e=>e.enc.state());
  for(let i=0;i<80;i++){now+=50;living.update()}
  const after=[...living.enemies.values()].map(e=>e.enc.state());
  assert(after.some((s,i)=>s.x!==before[i].x||s.z!==before[i].z));
  assert(after.every(s=>standable(mapConfig(map),s.x,s.z,.4)));
  assert(events.some(m=>m.type==="living_encounter_state"));
 }
});
test("gather, two distinct sites and accounts, scheduled reset, route range",async()=>{
 let now=10000;const p=mk("a",0,0),q=mk("b",0,0),r=mk("c",0,0),out=[],rewards=[];
 const peers=new Map([[1,p],[2,q],[3,r]]);
 const living=createLivingWorld({map:"reedmarsh",peers,clock:()=>now,send:(ws,m)=>out.push({ws,m}),onReward:async(ws,p,reward)=>rewards.push({ws,reward})});
 const [a,b]=living.sites;Object.assign(p,{x:a.x,z:a.z});Object.assign(q,{x:b.x,z:b.z});Object.assign(r,{x:a.x,z:a.z});
 const send=async(ws,p,type,extra={})=>{now+=600;return living.handle(ws,p,{type,...extra})};
 await send(1,p,"living_gather",{site_id:a.id});assert.equal(rewards.length,1);
 await send(1,p,"living_gather",{site_id:a.id});assert.equal(out.at(-1).m.code,"living_already_gathered");
 await send(1,p,"living_gather",{site_id:b.id});assert.equal(out.at(-1).m.code,"living_out_of_range");
 await send(1,p,"living_attune",{site_id:a.id});await send(3,r,"living_attune",{site_id:a.id});
 assert.equal(rewards.length,1);
 await send(2,q,"living_attune",{site_id:b.id});assert.equal(rewards.length,4);
 assert(rewards.slice(1).every(x=>x.reward.key==="event:reedmarsh:0"));
 now=CYCLE+1000;living.update();
 await send(1,p,"living_get");assert.equal(out.at(-1).m.phase,"active");assert.equal(out.at(-1).m.contributions,0);
 await send(2,q,"living_travel",{region:"chimecross"});assert.equal(out.at(-1).m.code,"living_route_unavailable");
 Object.assign(p,mapConfig("reedmarsh").spawn);await send(1,p,"living_travel",{region:"chimecross"});assert.equal(out.at(-1).m.region,"chimecross");
});
test("regional event shares reward with nearby party members only, exactly once, with retry",async()=>{
 let now=10000;
 const a1={...mk("a1",0,0),partyId:"party-a"},b1={...mk("b1",0,0),partyId:"party-b"};
 const nearMate={...mk("near",0,0),partyId:"party-a"},farMate={...mk("far",0,0),partyId:"party-a"};
 const bystander=mk("bystander",0,0),otherParty={...mk("other",0,0),partyId:"party-c"};
 const inactive={...mk("inactive",0,0),partyId:"party-a",joined:false};
 const peers=new Map([[1,a1],[2,b1],[3,nearMate],[4,farMate],[5,bystander],[6,otherParty],[7,inactive]]);
 const out=[],paid=[],attempts=new Map();
 const living=createLivingWorld({map:"reedmarsh",peers,clock:()=>now,send:(ws,m)=>out.push({ws,m}),
  onReward:async(ws,p,reward)=>{
   attempts.set(p.id,(attempts.get(p.id)||0)+1);
   if(p.id==="near"&&attempts.get(p.id)===1)throw Error("transient");
   paid.push({id:p.id,reward});
  }});
 const [siteA,siteB]=living.sites;
 Object.assign(a1,{x:siteA.x,z:siteA.z});Object.assign(b1,{x:siteB.x,z:siteB.z});
 Object.assign(nearMate,{x:siteA.x+22,z:siteA.z}); // exactly at the share radius
 Object.assign(farMate,{x:siteA.x+23,z:siteA.z});
 Object.assign(bystander,{x:siteA.x+2,z:siteA.z});Object.assign(otherParty,{x:siteA.x+2,z:siteA.z});
 Object.assign(inactive,{x:siteA.x+2,z:siteA.z});
 const send=async(ws,p,type,extra={})=>{now+=600;return living.handle(ws,p,{type,...extra})};
 await send(1,a1,"living_attune",{site_id:siteA.id});
 assert.equal(paid.length,0);
 await send(2,b1,"living_attune",{site_id:siteB.id});
 // Both attuners paid once; near party mate attempted (and failed) once;
 // far mate, bystander, other party and inactive mate never attempted.
 assert.deepEqual(paid.map(x=>x.id).sort(),["a1","b1"]);
 assert.equal(attempts.get("near"),1);
 for(const id of ["far","bystander","other","inactive"])assert(!attempts.has(id),id+" must not be paid");
 assert(paid.every(x=>x.reward.key==="event:reedmarsh:0"));
 assert(out.some(e=>e.ws===3&&e.m.code==="living_reward_retry"));
 // Failed shared payout retries through the existing failed map on attune.
 Object.assign(nearMate,{x:siteA.x,z:siteA.z});
 await send(3,nearMate,"living_attune",{site_id:siteA.id});
 assert.equal(attempts.get("near"),2);
 assert.deepEqual(paid.map(x=>x.id).sort(),["a1","b1","near"]);
 assert(paid.every(x=>x.reward.key==="event:reedmarsh:0"));
 // No double-pay: attuner and shared mate attuning again after completion
 // (and after the retry drained) pays nothing more.
 await send(1,a1,"living_attune",{site_id:siteA.id});
 await send(3,nearMate,"living_attune",{site_id:siteA.id});
 assert.equal(paid.length,3);
 assert.equal(attempts.get("a1"),1);assert.equal(attempts.get("near"),2);
});
test("living rewards use durable per-character replay receipts and regional quest ledger",async()=>{
 const db=newDb();db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 try{
  const accountId=await repository.ensureAccount("https://qa.test","marsh"),char=await repository.createCharacter(accountId,"MarshFrog","hammer");
  const p={...mk("a",136,-38),accountId,characterId:char.character_id},peers=new Map([[1,p]]),events=[];
  const a=createWorldProgression({peers,repository,send:(_,m)=>events.push(m)}),b=createWorldProgression({peers,repository,send:()=>{}});
  const reward={source:"regional_reedmarsh",key:"event:reedmarsh:42",xp:22,coins:5,item:"root_fibre",quest:"reedmarsh_vigil"};
  await a.awardLiving(1,p,reward);await b.awardLiving(1,p,reward);
  const s=await repository.progressionForAccount(accountId,char.character_id);
  assert.equal(s.coins,5);assert.equal(s.inventory.root_fibre,1);assert.equal(s.quests.reedmarsh_vigil,1);
  assert(events.some(m=>m.type==="progression_state"&&m.journal.some(q=>q.id==="marsh_lanterns")));
  assert(await repository.persistPosition(accountId,char.character_id,{x:136,z:-38,regionId:"reedmarsh"}));
 }finally{await repository.close()}
});
test("spatial vault validates movement, unique runes, attack range and both clears",async()=>{
 let now=10000;const p={...mk("a",.6,1.8),partyId:"party",dungeonEnabled:true,spatialDungeon:true},q={...mk("b",.6,1.8),partyId:"party",dungeonEnabled:true,spatialDungeon:true};
 const peers=new Map([[1,p],[2,q]]),out=[],clears=[];
 const d=createDungeons({peers,clock:()=>now,send:(ws,m)=>out.push({ws,m}),onClear:(id,m)=>clears.push(m)});
 const state=ws=>out.filter(e=>e.ws===ws&&e.m.type==="dungeon_state").at(-1)?.m;
 const send=(ws,p,type,action)=>{now+=350;d.handle(ws,p,{type,...(type==="dungeon_move"?{direction:action}:action?{action}:{})})};
 const move=(ws,p,...directions)=>directions.forEach(dir=>send(ws,p,"dungeon_move",dir));
 send(1,p,"dungeon_open");send(2,q,"dungeon_accept");
 assert(state(1).space);send(1,p,"dungeon_move","constructor");assert.equal(out.at(-1).m.code,"dungeon_invalid_move");send(1,p,"dungeon_move","south");assert.equal(out.at(-1).m.code,"dungeon_wall");send(1,p,"dungeon_action","attune");assert.equal(out.at(-1).m.code,"dungeon_rune_out_of_range");
 move(1,p,"west","north");move(2,q,"east","north");
 send(1,p,"dungeon_action","attune");send(2,q,"dungeon_action","attune");
 assert.equal(state(1).phase,"combat");
 send(1,p,"dungeon_action","strike");assert.equal(out.at(-1).m.code,"dungeon_enemy_out_of_range");
 move(1,p,"east","north","north");move(2,q,"west","north","north");
 // Both are within strike range; leave the pulse radius if the telegraph fires.
 for(let i=0;i<7&&state(1).phase==="combat";i++){now+=1200;send(1,p,"dungeon_action","strike");send(2,q,"dungeon_action","strike")}
 assert.equal(state(1).phase,"checkpoint");
 move(1,p,"east","north","north");
 send(1,p,"dungeon_action","rally");assert.equal(state(1).wave,1);assert.equal(state(1).phase,"combat");
 move(2,q,"west","north","north");
 for(let i=0;i<10&&state(1).phase==="combat";i++){now+=1200;send(1,p,"dungeon_action","strike");send(2,q,"dungeon_action","strike")}
 assert.equal(state(1).phase,"complete");assert.equal(clears.length,1);
});
test("real sockets: Reedmarsh population, independent ecologies and legacy feature gating",async()=>{
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,signingKey:"m34-local-test-only-signing-key-safe"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
 const all=[],url="ws://127.0.0.1:"+server.address().port;
 async function join(map,opt){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("missing "+events.slice(-5).map(m=>m.type))};
  send({type:"join",name:"Frog"+all.length,class_id:"hammer",map,movement_protocol:"input_v1",regional_combat:opt,living_world:opt});
  return {w,send,wait,events,welcome:await wait(m=>m.type==="welcome")};
 }
 try{
  const a=await join("reedmarsh",true),b=await join("reedmarsh",true),c=await join("cloudgrove",true),old=await join("reedmarsh",false);
  assert.equal(a.welcome.map,"reedmarsh");assert.equal(a.welcome.instance,b.welcome.instance);assert.equal(old.welcome.map,"chimecross");assert(!old.welcome.features.includes("living_world_v1"));
  assert(!a.welcome.features.includes("shared_encounter_v1"));
  await a.wait(m=>m.type==="living_encounter_state"&&m.id==="marsh_snail");await b.wait(m=>m.type==="living_encounter_state"&&m.id==="marsh_wick");await c.wait(m=>m.type==="living_encounter_state"&&m.id==="cloudray");
  assert(!c.events.some(m=>m.id==="marsh_snail"));assert(!old.events.some(m=>m.type==="living_state"));
  a.send({type:"living_travel",region:"chimecross"});await a.wait(m=>m.type==="living_travel"&&m.region==="chimecross");
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(m=>m.code==="event_not_in_region");
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});
