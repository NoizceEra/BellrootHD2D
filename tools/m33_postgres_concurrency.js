"use strict";
// Explicitly local, disposable PostgreSQL only. Never point at a production DB.
const {Pool}=require("../multiplayer/server/node_modules/pg");
const {randomUUID}=require("node:crypto"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../multiplayer/server/world_repository");
const uri=process.env.BELLROOT_M33_TEST_DB;
if(!uri)throw Error("BELLROOT_M33_TEST_DB required");
const url=new URL(uri);
if(!["localhost","127.0.0.1"].includes(url.hostname)||url.port!=="55483"||url.pathname!=="/postgres")throw Error("Only disposable localhost:55483/postgres allowed");
const schema="m33qa_"+randomUUID().replace(/-/g,"");
(async()=>{
 const admin=new Pool({connectionString:uri,max:1}),pool=new Pool({connectionString:uri,options:"-c search_path="+schema,max:8});
 const r=createWorldRepository(pool),e=r.economy;let created=false;
 try{
  const location=(await admin.query("SHOW data_directory")).rows[0].data_directory;
  if(!String(location).startsWith("/tmp/bellroot-m33-pg."))throw Error("Not the disposable M33 PostgreSQL cluster");
  await admin.query("CREATE SCHEMA "+schema);created=true;
  for(const f of ["001_world_foundation.sql","002_character_saves.sql","003_social_guilds.sql","004_economy.sql"])await pool.query(fs.readFileSync(path.join(__dirname,"../multiplayer/server/schema",f),"utf8"));
  assert(await e.ready());assert(await r.social.ready());
  const ids=[];
  for(const name of ["Moss","Fern","Reed"]){
   const accountId=await r.ensureAccount("https://m33.qa",name),c=await r.createCharacter(accountId,name,"hammer");
   const id={accountId,characterId:c.character_id};ids.push(id);
   await r.applyEarnedReward({...id,mutationId:randomUUID(),coins:1000,items:{sentinel_leaf:5,driftglass:4}});
   await e.snapshot(id);
  }
  const [a,b,c]=ids;
  const act=(id,action,data,nonce=randomUUID())=>e.mutate(id,action,data,nonce);
  // Same shared stock row, two competing buyers; exactly one succeeds.
  let res=await Promise.allSettled([act(a,"buy",{item_id:"w_hammer1",quantity:6}),act(b,"buy",{item_id:"w_hammer1",quantity:6})]);
  assert.equal(res.filter(x=>x.status==="fulfilled").length,1);
  assert.equal((await e.market()).find(x=>x.id==="w_hammer1").remaining,4);
  assert.equal((await e.snapshot(a)).coins+(await e.snapshot(b)).coins,1820);
  console.log("PASS real PostgreSQL competing stock purchases");
  // Receipt UUID collision across characters must roll back inventory AND stock.
  const nonce=randomUUID(),beforeA=await e.snapshot(a),beforeB=await e.snapshot(b);
  res=await Promise.allSettled([act(a,"buy",{item_id:"root_fibre",quantity:2},nonce),act(b,"buy",{item_id:"iron_bloom",quantity:2},nonce)]);
  assert.equal(res.filter(x=>x.status==="fulfilled").length,1);
  const afterA=await e.snapshot(a),afterB=await e.snapshot(b),market=await e.market();
  assert.equal((afterA.inventory.root_fibre||0)+(afterB.inventory.iron_bloom||0),2);
  assert.equal((100-market.find(x=>x.id==="root_fibre").remaining)+(60-market.find(x=>x.id==="iron_bloom").remaining),2);
  assert.equal(beforeA.coins+beforeB.coins-afterA.coins-afterB.coins,afterA.inventory.root_fibre?8:18);
  console.log("PASS conflicting receipt rollback preserves stock and inventory");
  // Overlapping trades contend for the same outgoing materials. No double-spend.
  const offer={coins:0,items:{sentinel_leaf:4}},empty={coins:0,items:{}};
  res=await Promise.allSettled([e.settle(a,b,offer,empty,randomUUID()),e.settle(a,c,offer,empty,randomUUID())]);
  assert.equal(res.filter(x=>x.status==="fulfilled").length,1);
  const states=await Promise.all(ids.map(id=>e.snapshot(id)));
  assert.equal(states[0].inventory.sentinel_leaf,1);
  assert.equal(states.reduce((sum,x)=>sum+x.inventory.sentinel_leaf,0),15);
  console.log("PASS overlapping trades cannot double-spend");
  // Combat reward and purchase take same character lock and preserve both writes.
  const before=await e.snapshot(c);
  await Promise.all([act(c,"buy",{item_id:"root_fibre",quantity:1}),r.applyEarnedReward({...c,mutationId:randomUUID(),coins:20,items:{driftglass:1}})]);
  const after=await e.snapshot(c);assert.equal(after.coins,before.coins+16);assert.equal(after.inventory.driftglass,before.inventory.driftglass+1);
  console.log("PASS concurrent reward and purchase conserve balances");
  // Both new schemas genuinely applied, RLS enabled.
  const secured=await pool.query("SELECT relname,relrowsecurity FROM pg_class JOIN pg_namespace n ON n.oid=pg_class.relnamespace WHERE n.nspname=$1 AND (relname LIKE 'social_%' OR relname LIKE 'economy_%') AND relkind='r'",[schema]);
  assert.equal(secured.rows.length,10);assert(secured.rows.every(x=>x.relrowsecurity));
  console.log("M33_POSTGRES_CONCURRENCY_PASS");
 }catch(e){console.error("M33_POSTGRES_CONCURRENCY_FAIL",e.message);process.exitCode=1}
 finally{await r.close();if(created)await admin.query("DROP SCHEMA IF EXISTS "+schema+" CASCADE");await admin.end()}
})();
