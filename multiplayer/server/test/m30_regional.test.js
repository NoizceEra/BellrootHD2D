"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createEnemyAI,SKY_WARDEN}=require("../world_enemy_ai");
const {createWorldEncounter}=require("../world_encounter");
const {createWorldProgression}=require("../world_progression");
const {mapConfig,standable}=require("../world_movement");
const {createWorldRepository}=require("../world_repository");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path");
const {startWorldPresence}=require("../world_presence");
const http=require("node:http"),{WebSocket}=require("ws");
const peer=(id,x=30,z=-197)=>({id,name:id,x,z,joined:true,mode:"input_v1",classId:"hammer",regionalCombat:true});
test("Sky Warden patrols on walkable ground and chooses highest valid threat",()=>{
 const ai=createEnemyAI(SKY_WARDEN),a=peer("a",33),b=peer("b",26),peers=new Map([[1,a],[2,b]]),cs=new Map();
 let now=10000;
 for(let i=0;i<20;i++)ai.tick(now+=50,peers,cs,()=>true,false);
 assert.notEqual(ai.pos.x,30);assert.equal(ai.state().mode,"patrol");
 cs.set("a",{damage:10});cs.set("b",{damage:50});
 ai.tick(now+=50,peers,cs,()=>true,false);assert.equal(ai.state().target_id,"b");
 ai.tick(now+=50,peers,cs,p=>p.id!=="b",false);assert.equal(ai.state().target_id,"a");
 const x=ai.pos.x,z=ai.pos.z;
 ai.tick(now+=50,peers,cs,()=>true,true);assert.deepEqual(ai.pos,{x,z});assert.equal(ai.state().mode,"casting");
 for(let i=0;i<400;i++){ai.tick(now+=50,peers,cs,()=>true,false);assert(standable(mapConfig("cloudgrove"),ai.pos.x,ai.pos.z,.4));assert(Math.hypot(ai.pos.x-30,ai.pos.z+197)<=5.5)}
});
test("regional encounter rejects legacy and cross-region target, resets when abandoned",()=>{
 let now=10000;const a={},b={},p=peer("a"),q={...peer("b"),regionalCombat:false},out=[];
 const enc=createWorldEncounter({config:SKY_WARDEN,peers:new Map([[a,p],[b,q]]),send:(ws,msg)=>out.push({ws,msg}),clock:()=>now});
 enc.onJoin(b);assert.equal(out.length,0);
 enc.handle(a,p,{type:"encounter_strike",target_id:"grove_sentinel"});assert.equal(out.at(-1).msg.code,"invalid_encounter_action");
 enc.handle(a,p,{type:"encounter_strike",target_id:"sky_warden"});assert.equal(enc.state().hp,223);
 p.x=100;now+=200;enc.update();assert.equal(enc.state().hp,240);assert.equal(enc.state().contributor_count,0);
 assert(!out.some(e=>e.ws===b&&e.msg.type==="encounter_state"));
});
function repo(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
test("regional reward ledger is durable, per-source replay safe and owner isolated",async()=>{
 const repository=repo();
 try{
 const account=await repository.ensureAccount("https://id.test","a");
 const other=await repository.ensureAccount("https://id.test","b");
 const char=await repository.createCharacter(account,"SkyFrog","hammer");
 const a={},p={...peer("a"),accountId:account,characterId:char.character_id},out=[];
 const progress=createWorldProgression({peers:new Map([[a,p]]),repository,send:(_,m)=>out.push(m)});
 const c=new Map([[p.id,{damage:50,lastHit:10000,accountId:account,characterId:char.character_id}]]);
 await progress.awardDefeat(c,1,"sky_warden",{x:30,z:-197,at:10000});await progress.awardDefeat(c,1,"sky_warden",{x:30,z:-197,at:10000});
 await progress.awardDefeat(c,1,"grove_sentinel",{x:30,z:-197,at:10000});
 const state=await repository.progressionForAccount(account,char.character_id);
 assert.equal(state.xp,78);assert.equal(state.coins,16);
 assert.deepEqual(state.inventory,{driftglass:1,sentinel_leaf:1});
 assert.deepEqual(state.quests,{sky_warden_vigil:1,grove_vigil:1});
 assert.equal(await repository.progressionForAccount(other,char.character_id),null);
 assert(out.some(m=>m.duplicate&&m.source==="sky_warden"));
 await assert.rejects(progress.awardDefeat(c,2,"forged",{x:30,z:-197,at:10000}),/invalid_reward_source/);
 }finally{await repository.close()}
});
function open(url){return new Promise((res,rej)=>{const w=new WebSocket(url);w.events=[];w.on("message",r=>w.events.push(JSON.parse(String(r))));w.once("open",()=>res(w));w.once("error",rej)})}
async function wait(w,p,ms=4000){const end=Date.now()+ms;while(Date.now()<end){const m=w.events.find(p);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("missing event")}
test("real sockets: opt-in regional combat and patrol snapshots are instance scoped",async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,instanceCap:2});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 const join=async(opt,map="cloudgrove")=>{const w=await open(url);all.push(w);w.send(JSON.stringify({type:"join",name:"Frog"+all.length,class_id:"bow",map,regional_combat:opt,movement_protocol:"input_v1"}));return [w,await wait(w,m=>m.type==="welcome")]};
 try{
 const [a,aw]=await join(true),[b,bw]=await join(true),[c,cw]=await join(false),[d,dw]=await join(true,"chimecross");
 assert.equal(aw.instance,bw.instance);assert.notEqual(cw.instance,aw.instance);
 assert.deepEqual(aw.spawn,{x:30,z:-155});
 assert(aw.features.includes("regional_combat_v1"));assert(!cw.features.includes("regional_combat_v1"));
 const s=await wait(a,m=>m.type==="encounter_state"&&m.id==="sky_warden");
 await wait(b,m=>m.type==="encounter_state"&&m.id==="sky_warden");
 // AOI (2026-12-21): spawn is 42u from the Warden, outside the 34u exit
 // radius, so the join snapshot is not followed by a 5Hz patrol stream.
 await new Promise(r=>setTimeout(r,1200));
 assert(!a.events.some(m=>m.type==="encounter_state"&&m.revision>s.revision),
  "far spawn receives no patrol snapshots");
 a.send(JSON.stringify({type:"encounter_strike",target_id:"sky_warden"}));await wait(a,m=>m.code==="encounter_out_of_range");
 assert(!c.events.some(m=>m.type==="encounter_state"));assert(!d.events.some(m=>m.id==="sky_warden"));
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});
