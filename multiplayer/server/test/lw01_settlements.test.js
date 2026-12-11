"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto"),{newDb,DataType}=require("pg-mem");
const {createWorldRepository}=require("../world_repository");
const {createSettlementRepository,ID,ANCHOR}=require("../world_settlement_repository");
const {createSettlementController}=require("../world_settlement_controller");
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 let sql=["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n");
 const lw=fs.readFileSync(path.join(__dirname,"../schema/008_settlements.sql"),"utf8").split("DO $$")[0];
 sql=(sql+lw).replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),pool=new Pool(),r=createWorldRepository(pool);
 let now=Date.parse("2026-12-10T23:59:00Z");
 const tx=async fn=>{const c=await pool.connect();try{await c.query("BEGIN");const x=await fn(c);await c.query("COMMIT");return x}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
 const s=createSettlementRepository(pool,tx,{clock:()=>now});
 const ids=[];
 for(const n of ["Moss","Fern","Reed"]){
  const accountId=await r.ensureAccount("https://qa.test",n);
  const c=await r.createCharacter(accountId,n,"hammer");
  const id={accountId,characterId:c.character_id};ids.push(id);
  await pool.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,'root_fibre',30),($1,'iron_bloom',20)",[id.characterId]);
 }
 const alt=await r.createCharacter(ids[0].accountId,"MossAlt","bow");
 const extra={accountId:ids[0].accountId,characterId:alt.character_id};
 await pool.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,'root_fibre',30)",[extra.characterId]);
 return {s,r,pool,ids,extra,nextDay:()=>{now+=120000}};
}
const packet=(rev,n=10,item="root_fibre",nonce=randomUUID())=>({type:"settlement_contribute",project_id:ID,item_id:item,quantity:n,expected_revision:rev,request_id:nonce});
test("settlement ledger progresses through three stages, private daily limit is account-wide and resets at UTC midnight",async()=>{
 const {s,r,ids:[a,b,c],extra,nextDay}=await fixture();
 try{
  assert(await s.ready());assert.equal((await s.snapshot()).state.stage,0);
  const p=packet(0);let x=await s.contribute(a,p);
  assert.equal(x.state.points,10);assert.equal(x.personal.inventory.root_fibre,20);assert.equal(x.personal.daily_remaining,0);assert.equal(x.personal.faction.rank,"Ally");assert.equal(x.personal.faction.points,10);
  x=await s.contribute(a,p);assert(x.duplicate);assert.equal(x.state.points,10);assert.equal(x.personal.inventory.root_fibre,20);
  await assert.rejects(s.contribute(a,{...p,quantity:9}),/settlement_receipt_conflict/);
  await assert.rejects(s.contribute(extra,packet(1,1)),/settlement_daily_limit/);
  await assert.rejects(s.contribute(b,packet(0,1)),/settlement_stale/);
  assert.equal((await s.snapshot(b)).personal.inventory.root_fibre,30);
  x=await s.contribute(b,packet(1));assert.equal(x.state.stage,1);
  x=await s.contribute(c,packet(2));assert.equal(x.state.stage,1);
  nextDay();x=await s.contribute(extra,packet(3));assert.equal(x.state.stage,2);assert.equal(x.personal.faction.points,20);
  x=await s.contribute(b,packet(4,10,"iron_bloom"));assert.equal(x.state.points,50);
  x=await s.contribute(c,packet(5));assert.equal(x.state.stage,3);assert(x.state.complete);
  await assert.rejects(s.contribute(a,packet(6,1)),/settlement_goal_limit/);
  assert.deepEqual(Object.keys(await s.snapshot()),["state"]);
  assert.equal((await s.snapshot()).state.points,60);
 }finally{await r.close()}
});
test("invalid identity, item, quantity, request, insufficient resources and suspended account never debit",async()=>{
 const {s,r,pool,ids:[a,b]}=await fixture();
 try{
  const before=await s.snapshot(a);
  for(const bad of [{quantity:0},{quantity:1.5},{quantity:11},{item_id:"w_hammer0"},{item_id:"constructor"},{project_id:"orchard_marker"},{request_id:"bad"},{request_id:[randomUUID()]},{expected_revision:-1}])
   await assert.rejects(s.contribute(a,{...packet(0),...bad}),/settlement_invalid_request/);
  await assert.rejects(s.contribute({...a,characterId:b.characterId},packet(0)),/settlement_account_required/);
  await assert.rejects(s.contribute({...a,accountId:[a.accountId]},packet(0)),/settlement_account_required/);
  await pool.query("UPDATE character_inventory SET quantity=1 WHERE character_id=$1 AND item_id='iron_bloom'",[a.characterId]);
  await assert.rejects(s.contribute(a,packet(0,2,"iron_bloom")),/settlement_missing_material/);
  assert.equal((await s.snapshot(a)).personal.inventory.root_fibre,before.personal.inventory.root_fibre);
  await pool.query("UPDATE player_accounts SET status='suspended' WHERE account_id=$1",[a.accountId]);
  await assert.rejects(s.contribute(a,packet(0)),/settlement_account_required/);
  assert.equal((await s.snapshot()).state.points,0);
 }finally{await r.close()}
});
test("controller denies guests, out-of-range, homes and old clients; broadcasts only public state across instances",async()=>{
 const {s,r,ids:[a,b]}=await fixture();
 const out=[],everyone=new Map(),inst=()=>({map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}});
 let now=10000;
 const p=(id,flags={})=>({...id,joined:true,settlementEnabled:true,economyEnabled:true,mode:"input_v1",progressionCharacterId:id.characterId,inst:inst(),...ANCHOR,...flags});
 const one=p(a),two=p(b),guest=p({}),legacy=p({},{settlementEnabled:false}),home=p({},{homePhase:"inside"});
 for(const [name,peer]of Object.entries({one,two,guest,legacy,home}))everyone.set(name,peer);
 const ctl=createSettlementController({repository:{settlement:s},everyone,send:(ws,m)=>out.push({ws,...m}),clock:()=>now});
 try{
  await ctl.handle("guest",guest,packet(0));assert.equal(out.at(-1).code,"settlement_account_required");
  one.selectionEpoch=1;await ctl.handle("one",one,packet(0));assert.equal(out.at(-1).code,"settlement_account_required");one.selectionEpoch=0;
  one.x=0;await ctl.handle("one",one,packet(0));assert.equal(out.at(-1).code,"settlement_out_of_range");one.x=ANCHOR.x;
  await ctl.handle("home",home,packet(0));assert.equal(out.at(-1).code,"settlement_unavailable");
  await ctl.handle("legacy",legacy,packet(0));assert.equal(out.at(-1).code,"settlement_unavailable");
  out.length=0;await ctl.handle("one",one,packet(0));
  assert(out.some(m=>m.ws==="two"&&m.type==="settlement_state"&&m.points===10));
  assert(out.some(m=>m.ws==="guest"&&m.type==="settlement_state"));
  assert(!out.some(m=>["legacy","home"].includes(m.ws)));
  assert(out.filter(m=>m.ws!=="one").every(m=>!m.inventory&&!m.accountId&&!m.characterId&&!m.daily_remaining));
  assert(out.some(m=>m.ws==="one"&&m.type==="settlement_personal"&&m.daily_remaining===0));
  await ctl.handle("one",one,packet(1));assert.equal(out.at(-1).code,"settlement_cooldown");
  now+=1000;await ctl.handle("two",two,{type:"settlement_get"});assert(out.some(m=>m.ws==="two"&&m.type==="settlement_personal"&&m.daily_remaining===10));
 }finally{await r.close()}
});
