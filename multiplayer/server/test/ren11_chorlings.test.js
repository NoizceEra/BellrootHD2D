"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const Ch=require("../world_chorlings");
const {createWorldEncounter,POSITION}=require("../world_encounter");
const {createTacticCooldowns}=require("../world_combat_resources");
const {createWorldProgression}=require("../world_progression");
const {createWorldRepository}=require("../world_repository");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const peer=(extra={})=>({id:"p",joined:true,mode:"input_v1",classId:"hammer",x:POSITION.x,z:POSITION.z,companionAuthority:true,companion:"drizzlet",...extra});
test("nine quest-earned companions, mastery thresholds, no local save or stale character entitlement",()=>{
 const p=peer({trialProgress:{quests:{}}});
 assert(!Ch.owned(p,["drizzlet"]));assert(!Ch.owned(p,{}));assert(!Ch.owned(p,"__proto__"));assert.equal(Ch.state(p).roster.length,9);assert.equal(Ch.state(p).roster.filter(r=>r.owned).length,1);
 p.companion="lilychime";p.save={companion:"lilychime",chorlings:["lilychime"]};assert.equal(Ch.ability(p),null);
 p.trialProgress.quests.fen_sluice_vigil=2;assert.equal(Ch.ability(p).power,18);
 p.trialProgress.quests.fen_sluice_vigil=5;assert.equal(Ch.ability(p).power,22);
 for(const [id,k]of Object.entries(Ch.KITS)){p.trialProgress.quests[k.quest]=5;p.companion=id;assert.equal(Ch.ability(p).rank,2)}
 p.accountId="account";p.characterId="character";assert(!Ch.ready(p));
 p.progressionCharacterId=p.characterId;p.progressionEpoch=0;assert(Ch.ready(p));
 p.selectionEpoch=1;assert(!Ch.ready(p));assert.equal(Ch.ability(p),null);
 p.companionAuthority=false;assert(!Ch.owned(p,"drizzlet"));
});
test("damage, ownership, range, payload validation, cross-encounter cooldown and no effect on solo flags",()=>{
 let now=10000;const p=peer(),out=[],peers=new Map([[1,p]]),cd=createTacticCooldowns(()=>now);
 const make=()=>createWorldEncounter({peers,clock:()=>now,chorlingCooldowns:cd,send:(_,m)=>out.push(m)});
 const a=make(),b=make(),cast={type:"encounter_support",action:"chorling"},strike={type:"encounter_strike",target_id:"grove_sentinel"};
 a.handle(1,p,cast);assert.equal(out.at(-1).code,"chorling_engage_first");
 a.handle(1,p,strike);now+=1200;const hp=a.state().hp;
 a.handle(1,p,{...cast,damage:10000});assert.equal(out.at(-1).code,"chorling_not_owned");
 p.companion="lilychime";a.handle(1,p,cast);assert.equal(out.at(-1).code,"chorling_not_owned");
 p.companion="drizzlet";p.x=999;a.handle(1,p,cast);assert.equal(out.at(-1).code,"encounter_out_of_range");
 // Leaving the leash abandons the encounter: contributor pruned, HP
 // reset, so the chorling gate needs a fresh engage on return.
 assert.equal(a.state().hp,180);assert.equal(a.state().contributor_count,0);
 p.x=POSITION.x;a.handle(1,p,cast);assert.equal(out.at(-1).code,"chorling_engage_first");
 now+=1200;a.handle(1,p,strike);const hp2=a.state().hp;assert(hp2<hp+17);
 now+=1200;a.handle(1,p,cast);assert.equal(a.state().hp,hp2-12);assert.equal(out.at(-1).type,"chorling_assist");
 b.handle(1,p,strike);now+=1200;b.handle(1,p,cast);assert.equal(out.at(-1).code,"chorling_cooldown");
 now+=6000;b.handle(1,p,cast);assert.equal(out.at(-1).type,"chorling_assist");
 assert.equal(p.trialProgress,undefined);
});
test("ward and mark use bounded server effects and reject redundant casts",()=>{
 let now=10000;const p=peer({companion:"puffernote",trialProgress:{quests:{harmony_vigil:5,cloudgrove_beacons:1}}}),out=[];
 const e=createWorldEncounter({peers:new Map([[1,p]]),clock:()=>now,send:(_,m)=>out.push(m)});
 e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});now+=1200;
 e.handle(1,p,{type:"encounter_support",action:"chorling"});assert.equal(out.at(-1).effect,"ward");
 assert.equal(out.filter(m=>m.type==="encounter_resources").at(-1).vitals.shield,22);
 now+=11000;p.companion="glimmermoth";e.handle(1,p,{type:"encounter_support",action:"chorling"});assert.equal(out.at(-1).effect,"mark");assert(e.state().marked_ms>0);
 now+=1200;const hp=e.state().hp;e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});assert(e.state().hp<hp);assert(!e.state().marked_ms);
});
test("verified quest-earned ownership persists and replay cannot inflate mastery",async()=>{
 const db=newDb();db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.none(fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,""));
 const {Pool}=db.adapters.createPg(),repo=createWorldRepository(new Pool());
 try{
  const accountId=await repo.ensureAccount("https://qa.test","ren11"),char=await repo.createCharacter(accountId,"MasterFrog","hammer");
  const p=peer({accountId,characterId:char.character_id,companion:"lilychime"}),peers=new Map([[1,p]]),out=[];
  const a=createWorldProgression({peers,repository:repo,send:(_,m)=>out.push(m)});
  await a.onCharacterSelected(1,p);assert(!Ch.owned(p,"lilychime"));
  const reward={source:"test",key:"one",xp:1,coins:1,item:"fog_amber",quest:"fen_sluice_vigil"};
  await a.awardLiving(1,p,reward);await a.awardLiving(1,p,reward);assert(!Ch.owned(p,"lilychime"));
  await a.awardLiving(1,p,{...reward,key:"two"});assert(Ch.owned(p,"lilychime"));
  const stranger=await repo.ensureAccount("https://qa.test","stranger");
  await assert.rejects(repo.equipCompanion(stranger,char.character_id,"drizzlet"),/character_not_found/);
  await assert.rejects(repo.equipCompanion(accountId,char.character_id,"thundersnoot"),/chorling_not_owned/);
  await assert.rejects(repo.equipCompanion(accountId,char.character_id,["lilychime"]),/chorling_not_owned/);
  await repo.equipCompanion(accountId,char.character_id,"lilychime");
  await assert.rejects(repo.setCompanionForm(accountId,char.character_id,"lilychime",true),/chorling_form_locked/);
  for(let n=3;n<=5;n++)await a.awardLiving(1,p,{...reward,key:"form"+n});
  await assert.rejects(repo.setCompanionForm(stranger,char.character_id,"lilychime",true),/character_not_found/);
  await assert.rejects(repo.setCompanionForm(accountId,char.character_id,"lilychime","true"),/chorling_form_invalid/);
  await assert.rejects(repo.setCompanionForm(accountId,char.character_id,"drizzlet",true),/chorling_form_invalid/);
  const beforeForm=await repo.progressionForAccount(accountId,char.character_id);
  await repo.setCompanionForm(accountId,char.character_id,"lilychime",true);
  const chosenForm=await repo.progressionForAccount(accountId,char.character_id);
  assert.deepEqual(chosenForm.companionForms,["lilychime"]);
  assert.equal(chosenForm.coins,beforeForm.coins);assert.deepEqual(chosenForm.inventory,beforeForm.inventory);
  assert(!Object.hasOwn(chosenForm.quests,"_server_chorling_form_lilychime"));
  await repo.setCompanionForm(accountId,char.character_id,"lilychime",true);
  assert.equal((await repo.progressionForAccount(accountId,char.character_id)).revision,chosenForm.revision);
  const reconnect=peer({accountId,characterId:char.character_id,companion:"",chorlingForms:true}),b=createWorldProgression({peers:new Map([[2,reconnect]]),repository:repo,send:()=>{}});
  await b.onCharacterSelected(2,reconnect);assert(Ch.owned(reconnect,"lilychime"));assert.equal(Ch.state(reconnect).active,"lilychime");
  assert(!Object.hasOwn(reconnect.trialProgress.quests,"_server_companion_selection"));
  assert.equal(Ch.state(reconnect).roster.find(r=>r.id==="lilychime").awakening_preview.selected,true);
  const activeAbility=Ch.ability(reconnect);
  await repo.setCompanionForm(accountId,char.character_id,"lilychime",false);
  await b.onCharacterSelected(2,reconnect);
  assert.equal(Ch.state(reconnect).roster.find(r=>r.id==="lilychime").awakening_preview.selected,false);
  assert.deepEqual(Ch.ability(reconnect),activeAbility);
  assert.equal(b.stateOf(reconnect,true).collection.ready,true);
  assert(b.stateOf(reconnect,true).collection.companions.some(x=>x.id==="lilychime"));
  assert(!Object.hasOwn(b.stateOf(peer(),false),"collection"));
  const alternate=await repo.createCharacter(accountId,"OtherFrog","bow");
  reconnect.characterId=alternate.character_id;reconnect.selectionEpoch=1;
  await b.onCharacterSelected(2,reconnect);assert.equal(Ch.state(reconnect).active,"");
  reconnect.characterId=char.character_id;reconnect.selectionEpoch=2;
  await b.onCharacterSelected(2,reconnect);assert.equal(Ch.state(reconnect).active,"lilychime");
  await repo.equipCompanion(accountId,char.character_id,"");
  await b.onCharacterSelected(2,reconnect);assert.equal(Ch.state(reconnect).active,"");
  assert.equal(Ch.state(reconnect).roster.find(r=>r.id==="lilychime").progress,5);
  assert(out.some(m=>m.chorlings?.roster.find(r=>r.id==="lilychime").owned));
 }finally{await repo.close()}
});

test("Hushcap delays a real telegraph; all offensive friends use their own bounded strength",()=>{
 for(const id of ["drizzlet","cindersong","thundersnoot"]){
  let now=10000;const p=peer({companion:id,trialProgress:{quests:{[Ch.KITS[id].quest]:5}}}),out=[];
  const e=createWorldEncounter({peers:new Map([[1,p]]),clock:()=>now,send:(_,m)=>out.push(m)});
  e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});now+=1200;
  const hp=e.state().hp;e.handle(1,p,{type:"encounter_support",action:"chorling"});
  assert.equal(hp-e.state().hp,Math.round(Ch.KITS[id].power*1.2));assert.equal(out.at(-1).companion,id);
 }
 let now=10000;const p=peer({companion:"hushcap",trialProgress:{quests:{research_pealbud:1}},x:POSITION.x+4}),out=[];
 const e=createWorldEncounter({peers:new Map([[1,p]]),clock:()=>now,send:(_,m)=>out.push(m)});
 for(let i=0;i<8&&!e.state().pulse;i++){e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});now+=1200;e.update()}
 const before=e.state().pulse;assert(before);e.handle(1,p,{type:"encounter_support",action:"chorling"});
 assert.equal(e.state().pulse.resolve_in_ms,before.resolve_in_ms+1200);assert.equal(out.at(-1).effect,"delay");
});
test("Mossbell mends real participants and Lilychime restores spent energy",()=>{
 for(const id of ["mossbell","lilychime"]){
  let now=10000;const p=peer({companion:id,trialProgress:{quests:{[Ch.KITS[id].quest]:5}}}),out=[];
  const e=createWorldEncounter({peers:new Map([[1,p]]),clock:()=>now,send:(_,m)=>out.push(m)});
  const res=()=>out.filter(m=>m.type==="encounter_resources").at(-1);
  e.onJoin(1);e.handle(1,p,{type:"encounter_skill",slot:2,target_id:"grove_sentinel"});
  now+=1200;e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});
  for(let i=0;i<5&&!e.state().pulse;i++){now+=1200;e.handle(1,p,{type:"encounter_strike",target_id:"grove_sentinel"});e.update()}
  const pulse=e.state().pulse;assert(pulse);
  now+=pulse.resolve_in_ms;e.update();
  const before=res();assert(before.vitals.hp<100);
  if(id==="lilychime"&&before.energy>70){
   now+=1200;e.handle(1,p,{type:"encounter_skill",slot:1,target_id:"grove_sentinel"});now+=1200;e.update();
  }
  const spent=res();e.handle(1,p,{type:"encounter_support",action:"chorling"});
  assert.equal(out.at(-1).effect,id==="mossbell"?"mend":"energy");
  if(id==="mossbell")assert(res().vitals.hp>spent.vitals.hp);
  else assert(res().energy>spent.energy);
 }
});
