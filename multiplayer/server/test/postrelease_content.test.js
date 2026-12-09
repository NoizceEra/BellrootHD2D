"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {content,compile,baseline,active}=require("../world_content");
const {createCatalog}=require("../world_economy_catalog");
const {extendLock,projection,diff}=require("../../../tools/bellroot_content");
const copy=()=>structuredClone(content.data);
test("shipped catalog parity and deeply immutable runtime",()=>{
 assert.equal(Object.keys(content.items).length,48);assert.equal(Object.keys(content.recipes).length,32);
 assert.equal(content.quests.length,10);assert.equal(content.questSteps.length,14);
 assert.equal(content.regions.willowmere_fen.eventReward.quest,"fen_sluice_vigil");
 assert.equal(content.regions.reedmarsh.eventReward.quest,"reedmarsh_vigil");
 assert.equal(content.items.root_fibre.buy,4);assert.equal(content.items.w_hammer3.tier,3);
 assert.equal(content.behaviours.marsh_snail.pulse.windup,2800);
 assert.throws(()=>{content.recipes.w_hammer3.materials.iron_bloom=99},TypeError);
 assert.throws(()=>{content.regions.chimecross.enemies.push([])},TypeError);
 assert.match(projection(content.data),/lanternsnail/);
 assert.deepEqual(extendLock(content.data),baseline);
});
test("rejects duplicate IDs, broken ingredient/reward/geometry links and unsupported client routes",()=>{
 for(const edit of [
  d=>d.items.push({...d.items[0]}),
  d=>d.recipes[0].materials.nonexistent=1,
  d=>d.regions.chimecross.eventReward.item="w_hammer3",
  d=>d.regions.reedmarsh.sites[0][2]=5000,
  d=>d.regions.cloudgrove.route="chimecross",
  d=>d.behaviours.mossbell.pulse.radius=Infinity,
  d=>d.quests[0].steps[0].goal=6
 ]){const d=copy();edit(d);assert.throws(()=>compile(d),/Content validation failed/)}
});
test("stable identities cannot disappear or silently change ownership",()=>{
 for(const edit of [
  d=>d.items=d.items.filter(i=>i.id!=="w_hammer3"),
  d=>d.items.find(i=>i.id==="root_fibre").kind="weapon",
  d=>d.quests.pop(),
  d=>d.regions.chimecross.enemies.shift(),
  d=>d.regions.reedmarsh.sites.pop(),
  d=>d.callings.hammer.weapon="bow",
  d=>d.items.find(i=>i.id==="w_hammer2").status="retired"
 ]){const d=copy();edit(d);assert.throws(()=>compile(d),/Content validation failed/)}
});
test("content retirement and creature disable keep IDs, not acquisition or spawning",()=>{
 const d=copy();d.items.find(i=>i.id==="w_hammer3").status="retired";
 d.regions.chimecross.disabledEnemies=["mossbell"];
 const c=compile(d),catalog=createCatalog(c);
 assert(!active(c.items.w_hammer3));assert(!c.recipes.w_hammer3);
 assert(catalog.compatible("hammer","w_hammer3","weapon"));
 assert.equal(c.items.w_hammer3.sell,36);
 assert.equal(c.regions.chimecross.enemies.length,2);
 assert(c.data.regions.chimecross.enemies.some(e=>e[0]==="mossbell"));
 assert(diff(content.data,d).some(x=>x.id==="item/w_hammer3"));
 d.regions.chimecross.disabledSites=["root_patch"];assert.throws(()=>compile(d),/two active sites/);
});
test("new material can be added and becomes a stable ID on adoption",()=>{
 const d=copy();d.items.push({id:"qa_new_material",name:"QA Material",kind:"material",sell:2});
 const c=compile(d),l=extendLock(c.data);assert.equal(c.items.qa_new_material.name,"QA Material");
 assert(l.items.includes("qa_new_material"));d.items.pop();assert.throws(()=>compile(d,l),/saved ID removed/);
 const art=copy();art.regions.chimecross.enemies[0][2]="does_not_exist";assert.throws(()=>projection(art),/Missing sprite/);
});
test("retired owned equipment is equipable and sellable, but cannot be crafted or traded",async()=>{
 const {newDb,DataType}=require("pg-mem"),{randomUUID}=require("node:crypto"),fs=require("node:fs"),path=require("node:path");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 for(const f of ["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"]){
  db.public.none(fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,""));
 }
 const {Pool}=db.adapters.createPg(),pool=new Pool(),r=require("../world_repository").createWorldRepository(pool);
 try{
  const accountId=await r.ensureAccount("https://qa.test","retired"),character=await r.createCharacter(accountId,"RetiredQA","hammer"),identity={accountId,characterId:character.character_id};
  await r.applyEarnedReward({...identity,mutationId:randomUUID(),coins:1000,items:{driftglass:2,vault_shard:1,iron_bloom:2}});
  assert(await r.economy.ready());
  await r.economy.mutate(identity,"craft",{item_id:"w_hammer3"},randomUUID());
  const draft=copy();draft.items.find(i=>i.id==="w_hammer3").status="retired";
  const tx=async fn=>{const c=await pool.connect();try{await c.query("BEGIN");const v=await fn(c);await c.query("COMMIT");return v}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
  const e=require("../world_economy_repository").createEconomyRepository(pool,tx,r.social,createCatalog(compile(draft)));
  assert.equal((await e.snapshot(identity)).inventory.w_hammer3,1);
  await assert.rejects(e.mutate(identity,"craft",{item_id:"w_hammer3"},randomUUID()),/economy_invalid_recipe/);
  assert.throws(()=>e.validateOffer({coins:0,items:{w_hammer3:1}}),/economy_invalid_offer/);
  await e.mutate(identity,"equip",{item_id:"w_hammer3"},randomUUID());
  assert.equal((await e.snapshot(identity)).equipment.weapon,"w_hammer3");
  await e.mutate(identity,"unequip",{slot:"weapon"},randomUUID());
  await e.mutate(identity,"sell",{item_id:"w_hammer3",quantity:1},randomUUID());
  assert.equal((await e.snapshot(identity)).inventory.w_hammer3,undefined);
 }finally{await r.close()}
});

test("combat and event tuning preserves engine contracts, rejects bad balance and exposes field changes",()=>{
 const d=copy();
 assert.equal(d.combat.energy,100);assert.equal(d.combat.callings.hammer.damage,17);
 assert.equal(require("../world_combat_resources").MAX_ENERGY,100);
 assert.equal(require("../world_encounter").CLASS_DAMAGE.hammer,17);
 assert.equal(require("../world_combat_vitals").SUPPORT.hammer.id,"guard");
 d.combat.energy=120;d.combat.callings.hammer.damage=18;
 d.regions.chimecross.eventActiveMs=200000;d.regions.chimecross.eventReward.coins=6;
 const c=compile(d);assert.equal(c.combat.energy,120);assert.equal(c.regions.chimecross.eventReward.coins,6);
 const changes=diff(content.data,d);assert(changes.find(x=>x.id==="combat/shared").fields.some(x=>x.path==="energy"&&x.before===100&&x.after===120));
 for(const edit of [
  x=>x.combat.energy=0,
  x=>x.combat.callings.hammer.cooldowns[0]=100,
  x=>{x.combat.callings.hammer.names[3]="Forged slot";x.combat.callings.hammer.cooldowns[3]=1100},
  x=>x.combat.callings.hammer.support.id="mend",
  x=>x.regions.chimecross.eventActiveMs=300001,
  x=>x.regions.chimecross.eventReward.coins=51
 ]){const draft=copy();edit(draft);assert.throws(()=>compile(draft),/Content validation failed/)}
});
