"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {content,compile}=require("../world_content"),{createWorldEncounter,POSITION}=require("../world_encounter"),{createLivingWorld}=require("../world_living");
function fixture(cls,level=1){
 let now=10000;const a={},b={},out=[];
 const p={id:"p",name:"P",joined:true,mode:"input_v1",classId:cls,tacticsEnabled:true,x:POSITION.x,z:POSITION.z,trialProgress:{level}};
 const q={id:"q",name:"Q",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z};
 const enc=createWorldEncounter({peers:new Map([[a,p],[b,q]]),clock:()=>now,send:(ws,m)=>out.push({ws,m})});
 const hit=(ws=a,peer=p)=>enc.handle(ws,peer,{type:"encounter_strike",target_id:"grove_sentinel"});
 const art=(extra={})=>enc.handle(a,p,{type:"encounter_support",action:"tactic",...extra});
 const advance=n=>{now+=n;enc.update()};
 const res=()=>out.filter(x=>x.ws===a&&x.m.type==="encounter_resources").at(-1).m;
 const last=()=>out.at(-1).m;
 enc.onJoin(a);enc.onJoin(b);return {a,b,p,q,out,enc,hit,art,advance,res,last};
}
test("Echo Ward requires real contribution, rejects forged amounts and consumes server energy",()=>{
 const f=fixture("bellstaff",10);
 assert.equal(f.res().tactic.mastery,2);assert.equal(f.res().tactic.cost,19);
 assert.equal(f.out.find(x=>x.ws===f.b&&x.m.type==="encounter_resources").m.tactic,undefined);
 f.art();assert.equal(f.last().code,"tactic_not_ready");
 f.hit();f.advance(1200);f.art({amount:999});assert.equal(f.last().code,"invalid_support_action");
 f.art();assert.equal(f.res().vitals.shield,18);assert.equal(f.res().energy,81);
 assert.equal(f.res().tactic.remaining_ms,11000);
 f.advance(1200);f.art();assert.equal(f.last().code,"tactic_not_ready");
});
test("Briar Mark buffs exactly one following strike, Twinstep requires a recent strike",()=>{
 const bow=fixture("bow");bow.hit();bow.advance(1200);bow.art();assert(bow.enc.state().marked_ms>0);
 const hp=bow.enc.state().hp;bow.hit(bow.b,bow.q);assert.equal(hp-bow.enc.state().hp,21);
 const hp2=bow.enc.state().hp;bow.advance(1200);bow.hit(bow.b,bow.q);assert.equal(hp2-bow.enc.state().hp,17);
 const blades=fixture("blades");blades.hit();blades.advance(5100);blades.art();assert.equal(blades.last().code,"tactic_not_ready");
 blades.hit();blades.advance(1200);const before=blades.enc.state().hp;blades.art();assert.equal(before-blades.enc.state().hp,18);
});
test("Rootbreak delays a real pulse and Gale Anchor narrows a real pulse",()=>{
 for(const cls of ["hammer","windhook"]){
  const f=fixture(cls);f.p.x+=4;let i=0;
  while(!f.enc.state().pulse&&i++<10){f.hit();f.advance(1200)}
  const before=f.enc.state().pulse;assert(before);
  f.art();const after=f.enc.state().pulse;
  if(cls==="hammer")assert.equal(after.resolve_in_ms,before.resolve_in_ms+1500);
  else assert(Math.abs(after.radius-(before.radius-.8))<.001);
 }
});
test("tactics not negotiated are rejected and balance contracts fail closed",()=>{
 const f=fixture("hammer");f.p.tacticsEnabled=false;f.art();assert.equal(f.last().code,"invalid_support_action");
 const d=structuredClone(content.data);d.combat.callings.hammer.tactic.strength=99999;assert.throws(()=>compile(d),/invalid tactical art/);
});
test("region guide provides deterministic time/weather and nearby lore without reward authority",async()=>{
 let now=10000;const w={},events=[],p={id:"p",joined:true,mode:"input_v1",classId:"hammer",livingWorld:true,regionalCombat:true,fieldGuideEnabled:true,x:.6,z:1.8};
 const l=createLivingWorld({map:"chimecross",peers:new Map([[w,p]]),clock:()=>now,send:(ws,m)=>events.push(m),onReward:()=>{throw Error("Guide cannot award")}});l.onJoin(w,p);
 const s=events.find(m=>m.type==="living_state");assert.equal(s.field_guide.period,"dawn");assert.equal(s.field_guide.creatures.length,3);assert(s.field_guide.nearby);
 await l.handle(w,p,{type:"living_guide",topic:"lore"});assert.equal(events.at(-1).text,content.regions.chimecross.fieldGuide.lore);
 p.x=30;p.z=30;await l.handle(w,p,{type:"living_guide",topic:"tip"});assert.equal(events.at(-1).code,"guide_unavailable");
 now+=180000;l.update();assert.equal(events.filter(m=>m.type==="living_state").at(-1).field_guide.period,"day");
 const d=structuredClone(content.data);d.regions.chimecross.fieldGuide.weather=[];assert.throws(()=>compile(d),/invalid field guide/);
});

test("tactic cooldown remains bound to authenticated account across encounters and reconnect",()=>{
 const {createTacticCooldowns}=require("../world_combat_resources");let now=10000;
 const cooldowns=createTacticCooldowns(()=>now),p={id:"one",accountId:"owner"},q={id:"two",accountId:"owner"};
 cooldowns.start(p,10000);assert.equal(cooldowns.remaining(q),10000);
 assert.equal(cooldowns.remaining({id:"one",accountId:"other"}),0);
 now+=10001;assert.equal(cooldowns.remaining(q),0);
});
test("research and stewardship titles require all three authoritative progress records",()=>{
 const {earnedTitles,questJournal}=require("../world_quests");
 const q={research_pealbud:3,research_starspool:3,research_fogwarden:2,chimecross_beacons:3,cloudgrove_beacons:3,reedmarsh_vigil:3};
 assert.deepEqual(earnedTitles({quests:q}),["Keeper of the Waystones"]);
 q.research_fogwarden=3;
 assert.deepEqual(earnedTitles({quests:q}),["Far Reaches Researcher","Keeper of the Waystones"]);
 assert(questJournal({quests:q}).find(x=>x.id==="research_fogwarden_trail").complete);
 assert.deepEqual(earnedTitles({quests:{research_pealbud:"3",research_starspool:3,research_fogwarden:3}}),[]);
});
