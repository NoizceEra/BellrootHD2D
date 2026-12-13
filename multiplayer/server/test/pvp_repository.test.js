"use strict";
const test=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto"),{newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository"),{createPvpRepository,seasonFor}=require("../world_pvp_repository");
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"length",args:[DataType.text],returns:DataType.integer,implementation:s=>s.length});
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","012_pvp_seasons.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n").replace(/DO \$\$[\s\S]*?\$\$;/g,"").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg(),pool=new Pool(),r=createWorldRepository(pool);
 const tx=async fn=>{const c=await pool.connect();try{await c.query("BEGIN");const result=await fn(c);await c.query("COMMIT");return result}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
 const store=createPvpRepository(pool,tx);
 const players=[];
 for(const name of ["Moss","Fern","Reed"]){const accountId=await r.ensureAccount("https://qa.invalid",name),c=await r.createCharacter(accountId,name,"bow");players.push({accountId,characterId:c.character_id})}
 return {r,store,players};
}
test("quarter boundaries are UTC",()=>{assert.equal(seasonFor(Date.UTC(2026,11,31,23,59)),"2026-Q4");assert.equal(seasonFor(Date.UTC(2027,0,1)),"2027-Q1")});
test("season storage deduplicates, protects ownership and limits repeated account pairs",async()=>{
 const {r,store,players:[a,b,c]}=await fixture();
 try{
  assert(await store.ready());
  const endedAt=Date.UTC(2026,11,13),season=seasonFor(endedAt),first={matchId:randomUUID(),season,winner:a,loser:b,endedAt};
  assert.equal((await store.record(first)).rated,true);
  assert.equal((await store.record(first)).duplicate,true);
  await assert.rejects(store.record({...first,winner:b,loser:a}),/pvp_receipt_conflict/);
  assert.equal((await store.standings(a,season)).personal.rating,1012);
  await assert.rejects(store.record({...first,matchId:randomUUID(),winner:{...a,characterId:c.characterId}}),/pvp_identity/);
  for(let i=0;i<2;i++)assert.equal((await store.record({...first,matchId:randomUUID()})).rated,true);
  const fourth={...first,matchId:randomUUID()};
  assert.equal((await store.record(fourth)).rated,false);
  assert.equal((await store.record(fourth)).duplicate,true);
  const state=await store.standings(a,season);
  assert.equal(state.personal.wins,3);assert.equal(state.leaders.length,2);assert(!("character_id" in state.leaders[0]));
  assert.equal((await store.standings(a,"2027-Q1")).personal.rating,1000);
  assert.equal((await store.record({...first,matchId:randomUUID(),endedAt:endedAt+86400000})).rated,true);
 }finally{await r.close()}
});
