"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto");
const {newDb}=require("pg-mem");
const {createFestivalRepository}=require("../world_lw_festival_repository");
const {createFestivalTrail}=require("../world_lw_festival_activity");
const {festivalAt}=require("../world_lw_festival");
const START=Date.UTC(2026,11,7),FEST=festivalAt(START).id;
function setup(){
 const db=newDb({autoCreateForeignKeyIndices:true});
 db.public.none("CREATE TABLE player_accounts (account_id UUID PRIMARY KEY,status TEXT NOT NULL DEFAULT 'active');CREATE TABLE player_characters (character_id UUID PRIMARY KEY,account_id UUID NOT NULL REFERENCES player_accounts(account_id));");
 const sql=fs.readFileSync(path.join(__dirname,"../schema/010_festival_discoveries.sql"),"utf8").split("DO $$")[0].replace("BEGIN;","").replace(/CHECK\(length\((festival_id|item_id)\) BETWEEN \d+ AND \d+\)/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();const pool=new Pool();
 const tx=async f=>{const c=await pool.connect();try{await c.query("BEGIN");const result=await f(c);await c.query("COMMIT");return result}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
 return {pool,repo:createFestivalRepository(pool,tx)};
}
test("LB10 durable SQL serializes account, festival, selected character and stage",async()=>{
 const {pool,repo}=setup(),accountId=randomUUID(),characterId=randomUUID(),other=randomUUID(),foreign=randomUUID();
 await pool.query("INSERT INTO player_accounts(account_id) VALUES($1),($2)",[accountId,foreign]);
 await pool.query("INSERT INTO player_characters(character_id,account_id) VALUES($1,$2),($3,$2)",[characterId,accountId,other]);
 assert.equal(await repo.progress({accountId,characterId,festivalId:FEST}),null);
 assert.deepEqual(await repo.advanceFestival({accountId,characterId,festivalId:FEST,step:0}),{ok:true,stage:1});
 assert.deepEqual(await repo.advanceFestival({accountId,characterId,festivalId:FEST,step:0}),{ok:false,code:"festival_order",stage:1});
 assert.equal((await repo.advanceFestival({accountId,characterId:other,festivalId:FEST,step:1})).code,"festival_character_locked");
 assert.equal((await repo.advanceFestival({accountId:foreign,characterId,festivalId:FEST,step:0})).code,"festival_character_unavailable");
 assert.deepEqual(await repo.progress({accountId,characterId,festivalId:FEST}),{characterId,stage:1});
 assert.equal((await repo.advanceFestival({accountId,characterId,festivalId:FEST,step:1})).stage,2);
 assert.equal((await repo.advanceFestival({accountId,characterId,festivalId:FEST,step:2})).stage,3);
 assert.equal((await repo.advanceFestival({accountId,characterId,festivalId:FEST,step:2})).code,"festival_completed");
 await assert.rejects(repo.advanceFestival({accountId,characterId,festivalId:FEST,step:3}),/invalid/);
 const {rows}=await pool.query("SELECT stage FROM festival_progress WHERE account_id=$1",[accountId]);
 assert.equal(rows.length,1);assert.equal(rows[0].stage,3);
 await pool.end();
});
test("LB10 restart hydration loads committed stage and rejected storage never mutates UI",async()=>{
 const accountId=randomUUID(),characterId=randomUUID(),actor={accountId,characterId,x:10,z:0};
 const states=new Map(),repo={async progress({festivalId}){return states.get(festivalId)||null},
 async advanceFestival({festivalId,step}){const row=states.get(festivalId);if(row&&row.stage!==step)return {ok:false,code:"festival_order",stage:row.stage};
 const next={characterId,stage:step+1};states.set(festivalId,next);return {ok:true,stage:next.stage}}};
 const stops=[{id:"a",x:0,z:0},{id:"b",x:10,z:0},{id:"c",x:20,z:0}];
 let x=createFestivalTrail({clock:()=>START,stops,enabled:true,repository:repo});
 assert.equal(x.view(actor).eligible,false);
 await x.hydrate(actor);assert.equal(x.view(actor).eligible,true);
 actor.x=0;assert.equal((await x.submit(actor,{type:"living_festival",festival_id:FEST,step:0})).stage,1);
 x=createFestivalTrail({clock:()=>START,stops,enabled:true,repository:repo});
 await x.hydrate(actor);assert.equal(x.view(actor).stage,1);
 actor.x=10;assert.equal((await x.submit(actor,{type:"living_festival",festival_id:FEST,step:1})).stage,2);
 const failing=createFestivalTrail({clock:()=>START,stops,enabled:true,repository:{progress:repo.progress,advanceFestival:async()=>{throw Error("unavailable")}}});
 await failing.hydrate(actor);actor.x=20;
 assert.equal((await failing.submit(actor,{type:"living_festival",festival_id:FEST,step:2})).code,"festival_storage_unavailable");
 assert.equal(failing.view(actor).stage,2);
});
test("LB10 migration is restricted and never includes browser write grants",()=>{
 const sql=fs.readFileSync(path.join(__dirname,"../schema/010_festival_discoveries.sql"),"utf8");
 assert.match(sql,/ENABLE ROW LEVEL SECURITY/);assert.match(sql,/rolbypassrls/);assert.match(sql,/REVOKE ALL/);
 assert.match(sql,/GRANT SELECT,INSERT,UPDATE/);assert.doesNotMatch(sql,/GRANT (?:ALL|INSERT).* TO (?:anon|authenticated)/i);
});

test("LB10 durable participants continue beyond bounded local cache; no 513th visitor lockout",async()=>{
 const {CAPACITY}=require("../world_lw_festival_activity"),rows=new Map(),stops=[{id:"a",x:0,z:0},{id:"b",x:10,z:0},{id:"c",x:20,z:0}];
 const repository={async progress({accountId}){return rows.get(accountId)||null},async advanceFestival({accountId,characterId,step}){rows.set(accountId,{characterId,stage:step+1});return {ok:true,stage:step+1}}};
 const trail=createFestivalTrail({clock:()=>START,stops,enabled:true,repository}),actors=[];
 for(let i=0;i<CAPACITY+12;i++){
  const p={accountId:randomUUID(),characterId:randomUUID(),x:0,z:0};actors.push(p);
  await trail.hydrate(p);
  assert.equal((await trail.submit(p,{type:"living_festival",festival_id:FEST,step:0})).stage,1);
 }
 assert.equal(rows.size,CAPACITY+12);
 assert(trail.view(actors.at(-1)).participants<=CAPACITY);
 await trail.hydrate(actors[0]);assert.equal(trail.view(actors[0]).stage,1);
});
