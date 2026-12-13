"use strict";
// Disposable local PostgreSQL rehearsal only. No production DSN accepted.
const assert=require("node:assert/strict"),{randomUUID}=require("node:crypto"),{Pool}=require("pg"),path=require("node:path");
const {createPvpRepository}=require(path.join(process.argv[2],"world_pvp_repository.js"));
const port=Number(process.env.BELLROOT_PVP_QA_PG_PORT),password=process.env.BELLROOT_PVP_QA_PG_PASSWORD;
if(!Number.isInteger(port)||port<1024||port>65535||!password)throw Error("isolated QA credentials required");
const host=process.env.BELLROOT_PVP_QA_PG_HOST||"127.0.0.1";
if(host!=="127.0.0.1"&&!/^192\.168\.\d{1,3}\.\d{1,3}$/.test(host))throw Error("isolated host required");
const pool=new Pool({host,port,user:"bellroot_server",password,database:"bellroot_pvp_qa",connectionTimeoutMillis:3500,max:8});
const tx=async fn=>{const c=await pool.connect();try{await c.query("BEGIN");const out=await fn(c);await c.query("COMMIT");return out}catch(e){await c.query("ROLLBACK");throw e}finally{c.release()}};
const a={accountId:"00000000-0000-4000-8000-000000000001",characterId:"00000000-0000-4000-8000-000000000011"},b={accountId:"00000000-0000-4000-8000-000000000002",characterId:"00000000-0000-4000-8000-000000000012"};
let checks=0;const check=(ok,label)=>{assert(ok,label);checks++;console.log("PASS",label)};
(async()=>{
 try{
  const meta=(await pool.query("SELECT current_user AS role,current_database() AS db,version() AS version")).rows[0];
  check(meta.role==="bellroot_server"&&meta.db==="bellroot_pvp_qa"&&meta.version.includes("PostgreSQL 16"),"restricted actual PostgreSQL 16 connection");
  const store=createPvpRepository(pool,tx);check(await store.ready(),"migration visible");
  const first={matchId:randomUUID(),season:"2026-Q4",winner:a,loser:b,endedAt:Date.UTC(2026,11,13)};
  const duplicates=await Promise.all(Array.from({length:6},()=>store.record(first)));
  check(duplicates.filter(r=>!r.duplicate).length===1&&duplicates.every(r=>r.rated),"concurrent duplicate receipt exactly once");
  const results=await Promise.all(Array.from({length:6},()=>store.record({...first,matchId:randomUUID()})));
  check(results.filter(r=>r.rated).length===2,"concurrent pair cap exactly three rated");
  const row=await store.standings(a,first.season);
  check(row.personal.wins===3&&row.leaders.length===2,"durable standings");
  await assert.rejects(store.record({...first,winner:b,loser:a}),/pvp_receipt_conflict/);checks++;
  await assert.rejects(store.record({...first,matchId:randomUUID(),winner:{...a,characterId:"00000000-0000-4000-8000-000000000099"}}),/pvp_identity/);checks++;
  await assert.rejects(pool.query("UPDATE pvp_ranked_receipts SET rated=false"),e=>e.code==="42501");checks++;
  await assert.rejects(pool.query("UPDATE player_characters SET coins=999"),e=>e.code==="42501");checks++;
  check((await store.standings(a,"2027-Q1")).personal.rating===1000,"next season independent");
  console.log("PVP_PG_REHEARSAL",checks,"checks, 0 failures");
 }finally{await pool.end()}
})().catch(e=>{console.error(e.message);process.exitCode=1});
