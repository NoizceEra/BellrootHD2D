"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {randomUUID}=require("node:crypto");
const {loadoutFor,damageWithLoadout,pulseDrainWithLoadout}=require("../world_loadout");
const {createWorldEncounter,POSITION}=require("../world_encounter");
const {createWorldProgression}=require("../world_progression");
const {createWorldRepository}=require("../world_repository");
const {createApp}=require("../index");
const {newDb,DataType}=require("pg-mem"),{WebSocket}=require("ws");
const fs=require("node:fs"),path=require("node:path");
function verified(leaves,calling="bow"){
 return {id:"a",accountId:"owner",characterId:"char",selectionEpoch:1,
 progressionCharacterId:"char",progressionEpoch:1,classId:calling,joined:true,mode:"input_v1",
 trialProgress:{inventory:{sentinel_leaf:leaves}},x:POSITION.x,z:POSITION.z};
}
test("all five callings earn the correct bounded weapon and armour tiers",()=>{
 for(const [calling,weapon,armour] of [["bellstaff","staff","light"],["bow","bow","medium"],["blades","sword","medium"],["hammer","hammer","heavy"],["windhook","hook","medium"]]){
  for(const [leaves,w,a,next] of [[0,0,0,1],[1,1,0,3],[3,1,1,5],[5,2,2,null],[999999,2,2,null]]){
   const p=verified(leaves,calling),kit=loadoutFor(p);
   assert.equal(kit.weapon.id,"w_"+weapon+w);assert.equal(kit.armour.id,"a_"+armour+a);
   assert.equal(kit.next_unlock,next);assert.equal(kit.power_percent,w*10);assert.equal(kit.pulse_ward_percent,a*10);
  }
 }
});
test("unloaded or switched character never inherits previous kit or cosmetic stats",()=>{
 const p=verified(5);assert.equal(damageWithLoadout(p,15),18);
 p.look="look:leather2.none.bow3";p.loadout={power_percent:9999};
 p.characterId="new";p.selectionEpoch=2;
 assert.equal(loadoutFor(p).ready,false);assert.equal(damageWithLoadout(p,15),15);
 assert.equal(pulseDrainWithLoadout(p,35),35);
 p.progressionCharacterId="new";p.progressionEpoch=1;
 assert.equal(loadoutFor(p).ready,false);
 p.progressionEpoch=2;p.trialProgress={inventory:{sentinel_leaf:0}};
 assert.equal(loadoutFor(p).ready,true);assert.equal(loadoutFor(p).weapon.tier,0);
 for(const n of [-1,Infinity,"5",NaN,1.5])assert.equal(loadoutFor(verified(n)).weapon.tier,0);
});
test("server-owned loadout modifies actual encounter damage and pulse drain",()=>{
 const p=verified(5,"hammer"),a={},events=[];let now=10000;
 const enc=createWorldEncounter({peers:new Map([[a,p]]),send:(_,m)=>events.push(m),clock:()=>now});
 enc.handle(a,p,{type:"encounter_strike",target_id:"grove_sentinel",damage:999});
 assert.equal(enc.state().hp,180);
 for(let i=0;i<3;i++){enc.handle(a,p,{type:"encounter_strike",target_id:"grove_sentinel"});now+=1200;}
 assert.equal(enc.state().hp,120);enc.update();assert.equal(enc.state().pulse.radius,2.8);
 now+=2000;enc.update();
 assert.equal(events.filter(m=>m.type==="encounter_resources").at(-1).energy,84);
 assert.equal(pulseDrainWithLoadout(p,35),28);
});
test("earned session leaf unlocks gear; duplicate callbacks cannot advance it",async()=>{
 const p={id:"guest",classId:"bow",joined:true,mode:"input_v1",x:5,z:4},a={},out=[];
 const progression=createWorldProgression({peers:new Map([[a,p]]),send:(_,m)=>out.push(m)});
 const c=new Map([[p.id,{damage:1,lastHit:10000}]]);
 await progression.awardDefeat(c,1,"grove_sentinel",{x:5,z:4,at:10000});await progression.awardDefeat(c,1,"grove_sentinel",{x:5,z:4,at:10000});
 assert.equal(out.at(-1).loadout.weapon.id,"w_bow1");
 assert.equal(out.at(-1).loadout.leaves,1);
 assert.equal(loadoutFor(p).scope,"session_only");
 assert.equal(loadoutFor({...p,trialProgress:null}).weapon.tier,0);
});
function repository(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","002_character_saves.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
function open(url){return new Promise((resolve,reject)=>{const w=new WebSocket(url);w.events=[];w.on("message",r=>w.events.push(JSON.parse(String(r))));w.once("open",()=>resolve(w));w.once("error",reject)})}
async function wait(w,p){const end=Date.now()+4000;while(Date.now()<end){const m=w.events.find(p);if(m)return m;await new Promise(r=>setTimeout(r,15))}throw Error("missing event "+w.events.slice(-4).map(x=>x.type))}
test("real socket and repository: earned gear survives reconnect and cannot be imported from cloud save or another character",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();let app,a,b;
 try{
  const owner=await repo.ensureAccount("https://id.test","owner"),stranger=await repo.ensureAccount("https://id.test","other");
  const rich=await repo.createCharacter(owner,"ChorusFrog","bow"),plain=await repo.createCharacter(owner,"NewFrog","hammer");
  await repo.applyEarnedReward({accountId:owner,characterId:rich.character_id,mutationId:randomUUID(),items:{sentinel_leaf:5}});
  assert.equal(await repo.characterForAccount(stranger,rich.character_id),null);
  const verifier={verifyToken:async token=>({issuer:"https://id.test",subject:token,expiresAt:Math.floor(Date.now()/1000)+60})};
  app=createApp({port:0,host:"127.0.0.1",signingKey:"test-key-for-loadout-not-production",oidcVerifier:verifier,worldRepository:repo});
  const url="ws://127.0.0.1:"+(await app.start()).port+"/world";
  async function join(token){
   const w=await open(url);w.send(JSON.stringify({type:"join",name:"Frog",class_id:"hammer",oidc_token:token,look:"look:plate2.helm.hammer3"}));
   const ready=await wait(w,m=>m.type==="account_ready");return w;
  }
  async function select(w,id){w.events=[];w.send(JSON.stringify({type:"character_select",character_id:id}));return wait(w,m=>m.type==="progression_state")}
  a=await join("owner");let state=await select(a,rich.character_id);
  assert.equal(state.loadout.weapon.id,"w_bow2");assert.equal(state.loadout.power_percent,20);
  state=await select(a,plain.character_id);assert.equal(state.loadout.weapon.id,"w_hammer0");
  const fake=JSON.stringify({class:"hammer",level:50,xp:0,flags:{coins:99999},inventory:{sentinel_leaf:99999}});
  a.send(JSON.stringify({type:"save_put",data:fake,base_revision:0}));await wait(a,m=>m.type==="save_ok");
  state=await select(a,plain.character_id);assert.equal(state.loadout.leaves,0);
  await new Promise(r=>{a.once("close",r);a.close()});
  a=await join("owner");state=await select(a,rich.character_id);assert.equal(state.loadout.armour.id,"a_medium2");
  b=await join("other");b.send(JSON.stringify({type:"character_select",character_id:rich.character_id}));
  await wait(b,m=>m.code==="character_not_found");assert(!b.events.some(m=>m.type==="progression_state"));
 }finally{for(const w of [a,b])if(w)w.terminate();if(app)await app.close();await repo.close();if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before}
});

test("private shared skill list is derived from the server calling and reports slot cooldowns",()=>{
 const a={},b={},out=[];let now=10000;
 const p=verified(1,"bow"),q=verified(0,"bellstaff");q.id="b";
 const enc=createWorldEncounter({peers:new Map([[a,p],[b,q]]),send:(ws,msg)=>out.push({ws,msg}),clock:()=>now});
 enc.onJoin(a);enc.onJoin(b);
 const ra=out.find(e=>e.ws===a&&e.msg.type==="encounter_resources").msg;
 const rb=out.find(e=>e.ws===b&&e.msg.type==="encounter_resources").msg;
 assert.deepEqual(ra.skills.map(s=>s.slot),[0,1,2]);
 assert.deepEqual(rb.skills.map(s=>s.slot),[0,2]);
 assert.equal(ra.skills[1].cost,26);
 enc.handle(a,p,{type:"encounter_skill",target_id:"grove_sentinel",slot:1});
 const latest=out.filter(e=>e.ws===a&&e.msg.type==="encounter_resources").at(-1).msg;
 assert.equal(latest.energy,74);assert.equal(latest.slot_ms[1],9000);
 assert.equal(out.filter(e=>e.ws===b&&e.msg.type==="encounter_resources").length,1);
});

test("extended shared arts are opt-in, level gated and server priced for all callings",()=>{
 for(const calling of ["bellstaff","bow","blades","hammer","windhook","sage"]){
  const a={},out=[];let now=10000;
  const p=verified(0,calling);p.extendedSkills=true;p.trialProgress.level=4;
  const enc=createWorldEncounter({peers:new Map([[a,p]]),send:(_,m)=>out.push(m),clock:()=>now});
  const state=()=>out.filter(m=>m.type==="encounter_resources").at(-1);
  const cast=slot=>enc.handle(a,p,{type:"encounter_skill",target_id:"grove_sentinel",slot});
  enc.onJoin(a);assert(!state().skills.some(s=>s.slot>=4));cast(4);assert.equal(out.at(-1).code,"invalid_encounter_action");
  p.trialProgress.level=5;enc.onJoin(a);assert(state().skills.some(s=>s.slot===4));assert(!state().skills.some(s=>s.slot===5));
  p.trialProgress.level=10;enc.onJoin(a);assert.equal(state().slot_ms.length,6);assert(state().skills.some(s=>s.slot===5));
  cast(4);assert.equal(state().energy,76);assert.equal(state().slot_ms[4],8500);
  now+=1200;cast(5);assert.equal(state().slot_ms[5],15000);
  p.extendedSkills=false;enc.onJoin(a);assert.equal(state().slot_ms.length,4);cast(5);assert.equal(out.at(-1).code,"invalid_encounter_action");
 }
});
