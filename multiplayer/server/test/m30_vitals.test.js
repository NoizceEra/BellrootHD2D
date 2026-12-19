"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createVitals,SUPPORT,REVIVE}=require("../world_combat_vitals");
const {createCombatResources}=require("../world_combat_resources");
const {createWorldEncounter,POSITION}=require("../world_encounter");
const {createWorldProgression}=require("../world_progression");
const {startWorldPresence}=require("../world_presence");
const http=require("node:http"),{WebSocket}=require("ws");
test("server health, shield absorption, expiry, downed state and recovery",()=>{
 let now=10000;const v=createVitals(()=>now),a={id:"a"};
 assert.equal(v.guard(a),25);assert.equal(v.guard(a),0);
 assert.equal(v.damage(a,30),5);assert.equal(v.snapshot(a).hp,95);
 assert.equal(v.mend(a),5);assert.equal(v.mend(a),0);
 v.guard(a);now+=8001;assert.equal(v.snapshot(a).shield,0);
 v.damage(a,100);assert(v.snapshot(a).downed);assert.equal(v.mend(a),0);
 assert.equal(v.revive(a),50);assert.equal(v.revive(a),0);
 v.damage(a,50);now+=20001;assert.equal(v.snapshot({id:"a"}).hp,100);
});
test("support cooldown and energy share the normal global recovery",()=>{
 let now=10000;const r=createCombatResources(()=>now),a={id:"a"};
 assert.equal(r.consumeSupport(a,SUPPORT.bellstaff),null);
 assert.equal(r.snapshot(a).energy,76);assert.equal(r.consume(a,0,1100),"encounter_cooldown");
 now+=1200;assert.equal(r.consumeSupport(a,SUPPORT.bellstaff),"encounter_cooldown");
 assert.equal(r.consumeSupport(a,REVIVE),null);
 assert.equal(r.snapshot(a).support_ms.revive,15000);
});
function fixture(){
 let now=10000;const a={},b={},c={},out=[];
 const mk=(id,classId)=>({id,name:id,joined:true,mode:"input_v1",classId,x:POSITION.x,z:POSITION.z});
 const p=mk("a","hammer"),q=mk("b","bellstaff"),w=mk("c","bow");
 const peers=new Map([[a,p],[b,q],[c,w]]);
 const progress=createWorldProgression({peers,send:(ws,msg)=>out.push({ws,msg})});
 const enc=createWorldEncounter({peers,send:(ws,msg)=>out.push({ws,msg}),clock:()=>now,onDefeat:(cs,rev,source,defeat)=>progress.awardDefeat(cs,rev,source,defeat)});
 const hit=(ws,peer)=>enc.handle(ws,peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 const support=(ws,peer,action)=>enc.handle(ws,peer,{type:"encounter_support",action});
 const tick=ms=>{now+=ms;enc.update()};
 const state=ws=>out.filter(e=>e.ws===ws&&e.msg.type==="encounter_resources").at(-1)?.msg;
 return {a,b,c,p,q,w,out,peers,enc,hit,support,tick,state};
}
test("actual pulse injures contributors, heals and guard cannot be forged, support earns credit",async()=>{
 const f=fixture(),{a,b,c,p,q,w,out,enc,hit,support,tick,state}=f;
 for(let i=0;i<4;i++){hit(a,p);tick(1200)}
 assert.equal(enc.state().hp,112);
 tick(2000);
 assert.equal(state(a).vitals.hp,70);assert.equal(state(c),undefined);
 enc.handle(b,q,{type:"encounter_support",action:"mend",amount:999});
 assert.equal(out.at(-1).msg.code,"invalid_support_action");
 support(b,q,"guard");assert.equal(out.at(-1).msg.code,"invalid_support_action");
 support(b,q,"mend");assert.equal(state(a).vitals.hp,100);
 assert.equal(state(b).energy,76);assert.equal(enc.state().contributor_count,2);
 support(b,q,"mend");assert.equal(out.at(-1).msg.code,"support_no_target");
 tick(1200);support(a,p,"guard");assert.equal(state(a).vitals.shield,25);
 // Avoid subsequent pulses while finishing the encounter.
 p.x=POSITION.x+4;q.x=POSITION.x+4;
 for(let i=0;i<12&&enc.state().hp>0;i++){tick(1200);hit(a,p)}
 await new Promise(r=>setTimeout(r,15));
 assert.equal(enc.state().hp,0);assert.equal(p.trialProgress.inventory.sentinel_leaf,1);
 assert.equal(q.trialProgress.inventory.sentinel_leaf,1);assert.equal(w.trialProgress,undefined);
});
test("downed contributors cannot attack and a nearby ally can revive them",()=>{
 const {a,b,p,q,out,enc,hit,support,tick,state}=fixture();
 for(let i=0;i<7;i++){hit(a,p);tick(1200)}
 // Repeated pulses while the boss is alive; keep the helper out of the attack.
 for(let i=0;i<10&&!state(a).vitals.downed;i++)tick(8000);
 assert.equal(state(a).vitals.hp,0);
 const hp=enc.state().hp;hit(a,p);assert.equal(out.at(-1).msg.code,"encounter_downed");assert.equal(enc.state().hp,hp);
 q.x=99;support(b,q,"revive");assert.equal(out.at(-1).msg.code,"encounter_out_of_range");
 q.x=POSITION.x;support(b,q,"revive");assert.equal(state(a).vitals.hp,50);
 assert.equal(state(b).energy,65);
 assert(out.some(e=>e.msg.type==="encounter_support_event"&&e.msg.action==="revive"));
});
function open(url){return new Promise((res,rej)=>{const w=new WebSocket(url);w.events=[];w.on("message",r=>w.events.push(JSON.parse(String(r))));w.once("open",()=>res(w));w.once("error",rej)})}
async function until(w,p){const end=Date.now()+3000;while(Date.now()<end){const m=w.events.find(p);if(m)return m;await new Promise(r=>setTimeout(r,15))}throw Error("missing event")}
test("real sockets advertise vitals only in Chimecross and reject remote-region support",async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 try{
  for(const map of ["chimecross","cloudgrove"]){
   const w=await open(url);all.push(w);w.send(JSON.stringify({type:"join",name:"Frog",class_id:"bellstaff",map,movement_protocol:"input_v1"}));
   const welcome=await until(w,m=>m.type==="welcome");
   assert.equal(welcome.features.includes("encounter_vitals_v1"),map==="chimecross");
   if(map==="chimecross"){const r=await until(w,m=>m.type==="encounter_resources");assert.equal(r.vitals.hp,100);assert.deepEqual(r.support.map(a=>a.id),["mend","revive"])}
   else {w.send(JSON.stringify({type:"encounter_support",action:"mend"}));await until(w,m=>m.code==="event_not_in_region");assert(!w.events.some(m=>m.type==="encounter_resources"))}
  }
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});
