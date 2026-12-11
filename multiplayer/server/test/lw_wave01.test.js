"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {quote,validateQuote}=require("../world_regional_market");
const C=require("../world_colossus_schedule");
const {recognition}=require("../world_faction_reputation");
const {seasonWindow,EPOCH,WEEK}=require("../world_season_calendar");
const {festivalWindow}=require("../world_social_repository");
const {createEconomyController}=require("../world_economy_controller");
test("LW02 scarcity quotes bounded, revision and rollover invalidate purchase, no resale profit",()=>{
 const now=1000,expiry=2000;
 for(const item of ["root_fibre","iron_bloom"]){
  const stock=item==="root_fibre"?100:60;
  const full=quote("chimecross",item,stock,expiry,now,0);
  const low=quote("chimecross",item,1,expiry,now,1);
  assert(low.unit_price>=full.unit_price&&low.unit_price<=Math.ceil(full.unit_price*1.25));
  assert(low.unit_price>low.sell_price);
  assert.equal(validateQuote(low,{...low,quantity:1}),low.unit_price);
  assert.throws(()=>validateQuote(low,{...full,quantity:1}),/stale/);
  assert.throws(()=>validateQuote(low,{...low,quantity:2}),/stale/);
  assert.throws(()=>validateQuote(low,{...low,quantity:-1}),/stale/);
  assert.throws(()=>quote("chimecross",item,stock,expiry,expiry,0),/invalid/);
 }
 assert.throws(()=>quote("garden","iron_bloom",10,expiry,now,0),/invalid/);
 assert.throws(()=>quote("constructor","root_fibre",10,expiry,now,0),/invalid/);
});
test("LW03 30-minute UTC event windows, three phase telegraphs and safe escapes",()=>{
 assert(C.windowAt(0).active);assert(C.windowAt(C.DURATION-1).active);
 assert(!C.windowAt(C.DURATION).active);assert.equal(C.windowAt(C.PERIOD).epoch,1);
 assert.equal(C.phase(600),"rooted");assert.equal(C.phase(400),"armor_open");assert.equal(C.phase(200),"resonance");assert.equal(C.phase(0),"defeated");
 const {x,z}=C.HOME;
 const lane=C.telegraph(600,0,1000);assert(C.hits(lane,x+2,z));assert(!C.hits(lane,x,z+2));
 const ring=C.telegraph(400,1,1000);assert(C.hits(ring,x+2,z));assert(!C.hits(ring,x,z));assert(!C.hits(ring,x+3,z));
 const pulse=C.telegraph(200,2,1000);assert(C.hits(pulse,x,z));assert(!C.hits(pulse,x+2,z));
 for(const t of [lane,ring,pulse]){assert(t.impact_ms>1000&&t.recovery_ms>t.impact_ms);assert(!C.hits(t,NaN,z));}
 assert.throws(()=>C.telegraph(0,0,0),/invalid/);assert.throws(()=>C.phase(-1),/invalid/);
});
test("LW04 contribution rank thresholds and strict bound",()=>{
 assert.equal(recognition(0).rank,"Visitor");assert.equal(recognition(9).rank,"Visitor");assert.equal(recognition(10).rank,"Ally");assert.equal(recognition(25).rank,"Steward");assert.equal(recognition(60).next,null);assert.throws(()=>recognition(61),/invalid/);assert.throws(()=>recognition(2.5),/invalid/);
});
test("LW05 calendar rotates at Monday UTC, guild windows align, downtime is stateless",()=>{
 for(let i=0;i<12;i++){
  const start=EPOCH+i*WEEK,a=seasonWindow(start),b=seasonWindow(start+WEEK-1),next=seasonWindow(start+WEEK);
  assert.deepEqual(a,b);assert.equal(a.end_ms,next.start_ms);assert.equal(a.next_name,next.name);assert.equal(a.guild_week_id,festivalWindow(start).id);assert.notEqual(a.id,next.id);
 }
 assert.equal(seasonWindow(EPOCH+4*WEEK).name,seasonWindow(EPOCH).name);
});
test("LW01 stage three opens garden cooking only for nearby compatible selected characters",async()=>{
 let done=false,now=10000,mutations=0;const events=[],everyone=new Map();
 const p={id:"test",joined:true,accountId:"a",characterId:"c",progressionCharacterId:"c",settlementEnabled:true,economyEnabled:true,mode:"input_v1",x:14,z:8,inst:{map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}}};
 everyone.set("ws",p);
 const repo={settlement:{snapshot:async()=>({state:{complete:done}})},economy:{mutate:async()=>{mutations++},snapshot:async()=>({calling:"hammer",professions:{cooking:{xp:0}}}),market:async()=>[]}};
 const c=createEconomyController({repository:repo,everyone,send:(_ws,m)=>events.push(m),clock:()=>now});
 const action=(item="rootleaf_broth")=>c.handle("ws",p,{type:"economy_action",action:"craft",item_id:item});
 await action();assert.equal(events.at(-1).code,"economy_cooking_station_required");assert.equal(mutations,0);
 now+=500;done=true;await action();assert.equal(mutations,1);assert(events.some(m=>m.type==="economy_state"&&m.crafting_location==="Resting Garden Kitchen"));
 now+=500;await action("w_hammer1");assert.equal(mutations,1);
 now+=500;p.x=25;await action();assert.equal(mutations,1);
 now+=500;p.x=14;p.settlementEnabled=false;await action();assert.equal(mutations,1);
});
