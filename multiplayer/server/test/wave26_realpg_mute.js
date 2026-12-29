"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave26_realpg_mute_fixture.sh.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const { randomBytes, generateKeyPairSync, sign } = require("node:crypto");
const { Pool } = require("pg");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
const { createOidcVerifier } = require("../oidc_verify");
const { createWorldRepository } = require("../world_repository");
const { MODE, probePostgres } = require("../persistent_realm");
const { migrations, run } = require("../migrate_world");

const runName = process.env.BR_REALPG_RUN;
assert(["baseline","candidate","candidate2","candidate3"].includes(runName));
const fixture = path.join(os.homedir(), "bellroot-wave26-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55660:runName==="candidate"?55661:runName==="candidate2"?55662:55663, db = "wave26_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave26_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave26-realpg.example.test",issuer="https://wave26-issuer.example.test",audience="wave26-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave26",alg:"RS256",use:"sig"};
const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
function token(subject,extra={}){
 const now=Math.floor(Date.now()/1000),encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
 const data=encode({alg:"RS256",kid:jwk.kid})+"."+encode({iss:issuer,aud:audience,sub:subject,iat:now,exp:now+600,...extra});
 return data+"."+sign("RSA-SHA256",Buffer.from(data),privateKey).toString("base64url");
}
const delay=ms=>new Promise(r=>setTimeout(r,ms));
async function until(fn,label,timeout=20000){
 const deadline=Date.now()+timeout;
 do { const value=await fn();if(value)return value;await delay(20); }while(Date.now()<deadline);
 throw Error("timed out: "+label);
}
const checkLog=[];
function passed(label,detail={}){
 checkLog.push({label,...detail});
 console.log("PASS",String(checkLog.length).padStart(2,"0"),label,JSON.stringify(detail));
}
function config(role,password,application_name){
 return {host:"127.0.0.1",port,database:db,user:role,password,application_name,ssl:false,connectionTimeoutMillis:5000,max:12};
}
let admin,pool,repo,app,clients=[];
const err=code=>m=>m.type==="error"&&m.code===code;
function connect(url,sendOrigin=origin){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,{origin:sendOrigin});
  const seen=[];
  const timer=setTimeout(()=>{ws.terminate();reject(Error("open timeout"))},8000);
  ws.on("message",raw=>seen.push(JSON.parse(String(raw))));
  ws.on("close",(code)=>seen.push({type:"qa_socket_closed",code}));
  ws.once("open",()=>{clearTimeout(timer);const c={ws,seen,send:m=>ws.send(JSON.stringify(m)),wait:(p,label)=>until(()=>seen.find(p),label)};
   clients.push(c);resolve(c);});
  ws.once("unexpected-response",(_,res)=>{res.resume();clearTimeout(timer);ws.terminate();reject(Error("HTTP "+res.statusCode));});
  ws.on("error",e=>{clearTimeout(timer);reject(e)});
 });
}
function join(subject,name,calling,extra={}){return {type:"join",realm_mode:MODE,name,class_id:calling,map:"chimecross",oidc_token:token(subject),social:true,...extra}}
async function admitted(url,subject,name,calling){
 const c=await connect(url);
 c.send(join(subject,name,calling));
 const w=await c.wait(p=>p.type==="welcome","welcome "+name);
 assert.equal(w.realm_mode,MODE);assert.equal(w.movement_protocol,"input_v1");
 assert(w.features.includes(MODE));assert(!w.guest_session);assert(!w.features.includes("cloud_save_v1"));assert(!w.features.includes("trade_v1"));
 const ready=await c.wait(p=>p.type==="account_ready","account ready "+name);
 return {c,peer:w.id,ready};
}
async function createChar(c,handle,calling){
 c.send({type:"character_create",handle,calling});
 return (await c.wait(p=>p.type==="character_created"&&p.character.handle===handle,"create "+handle)).character.character_id;
}
async function select(c,id){
 const prior=c.seen.length;c.send({type:"character_select",character_id:id});
 const selected=await until(()=>c.seen.slice(prior).find(p=>p.type==="character_selected"&&p.character.character_id===id),"select "+id);
 const state=await until(()=>c.seen.slice(prior).find(p=>p.type==="progression_state"&&p.scope==="verified_character"),"state "+id);
 return {selected: selected.character,state};
}
async function openDb(initial){
 admin=new Pool(config("wave26_admin",adminPassword,"wave26-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave26_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave26-persistent-server"));
 const role=(await pool.query("SELECT current_user AS role,rolsuper,rolbypassrls,rolcreaterole,rolcreatedb FROM pg_roles WHERE rolname=current_user")).rows[0];
 assert.deepEqual(role,{role:"bellroot_server",rolsuper:false,rolbypassrls:false,rolcreaterole:false,rolcreatedb:false});
 const ledger=(await pool.query("SELECT name,sha256 FROM bellroot_schema_migrations ORDER BY name")).rows;
 assert.deepEqual(ledger,migrations().map(({name,sha256})=>({name,sha256})));
 assert.equal(await probePostgres(pool),true);
 if(initial){
  const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
  assert.deepEqual(counts,{accounts:"0",chars:"0",receipts:"0",legacy:"0"},"fresh synthetic database required; no data reset");
  passed("Real PostgreSQL 16, restricted server role, exact 001–016 migrate/reverify, persisted ledger and zero preexisting rows",{version:ident.version,migrations:ledger.length});
 } else passed("Post-restart real database, exact schema ledger and restricted role ready",{version:ident.version});
 repo=createWorldRepository(pool);
}
async function openApp(){
 app=createApp({port:0,host:"127.0.0.1",persistentRealm:true,signingKey,oidcVerifier:verifier,worldRepository:repo,metricsToken:"",resumeGraceMs:0,drainMs:1000});
 const endpoint="127.0.0.1:"+(await app.start()).port;
 const ready=await fetch("http://"+endpoint+"/ready");
 assert.equal(ready.status,200);assert.deepEqual(await ready.json(),{status:"ready",mode:MODE});
 return "ws://"+endpoint+"/world";
}
async function closeAll(){
 for(const c of clients)c.ws.terminate();clients=[];
 if(app){const old=app;app=null;await old.close()}
 if(repo){const old=repo;repo=null;pool=null;await old.close()}
 else if(pool){const old=pool;pool=null;await old.end()}
 if(admin){const old=admin;admin=null;await old.end()}
}

async function waitNew(c,from,predicate,label){
 return until(()=>c.seen.slice(from).find(predicate),label);
}


async function main(){
 await openDb(true);const url=await openApp();
 const ai=await admitted(url,"wave26-alpha","W26A","hammer"),bi=await admitted(url,"wave26-beta","W26B","bow");
 const a=ai.c,b=bi.c,ca=await createChar(a,"W26A","hammer"),cb=await createChar(b,"W26B","bow");
 const aa=await repo.ensureActiveAccount(issuer,"wave26-alpha"),ba=await repo.ensureActiveAccount(issuer,"wave26-beta");
 async function selectReady(c,id){
  const from=c.seen.length,selection=await select(c,id);
  await waitNew(c,from,m=>m.type==="encounter_state","selected realm ready");return selection;
 }
 await selectReady(a,ca);await selectReady(b,cb);
 const lock=await admin.connect();let held=false,ar;
 try{
  await lock.query("BEGIN");held=true;
  const pid=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
  await lock.query("LOCK TABLE social_mutes IN SHARE MODE");
  const f=a.seen.length;a.send({type:"chat_mute",target_id:bi.peer,muted:true});
  await waitNew(a,f,m=>m.type==="chat_mute_ack"&&m.id===bi.peer&&m.muted===true,"uniform mute ack");
  const pending=await until(async()=>{
   const q=await admin.query("SELECT pid,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave26-persistent-server' AND query LIKE 'INSERT INTO social_mutes%' AND wait_event_type='Lock'");
   return q.rows.find(x=>x.blockers.includes(pid));
  },"actual pending durable mute INSERT");
  passed("Normal chat mute ACK received with real PostgreSQL mutation blocked",{wait:pending.wait_event});
  a.ws.terminate();await delay(650);
  ar=await admitted(url,"wave26-alpha","W26A","hammer");
  const rs=ar.c.seen.length;ar.c.send({type:"character_select",character_id:ca});
  await delay(750);
  const early=ar.c.seen.slice(rs).some(m=>m.type==="character_selected");
  const bf=b.seen.length;b.send({type:"chat",channel:"world",text:"Wave 26 private witness during pending mute"});
  await waitNew(b,bf,m=>m.type==="chat"&&m.text==="Wave 26 private witness during pending mute","sender echo");
  await delay(200);
  const leaked=ar.c.seen.slice(rs).some(m=>m.type==="chat"&&m.text==="Wave 26 private witness during pending mute");
  console.log("PENDING_MUTE_OBSERVATION",JSON.stringify({early,leaked,wait:pending.wait_event}));
  assert.equal(early,false,"rejoining character must wait for acknowledged pending durable mute");
  assert.equal(leaked,false,"acknowledged mute must not leak chat on reconnect");
  await lock.query("ROLLBACK");held=false;
  await waitNew(ar.c,rs,m=>m.type==="character_selected"&&m.character.character_id===ca,"selected after durable mute");
  await waitNew(ar.c,rs,m=>m.type==="progression_state"&&m.scope==="verified_character","progression after selection");
  passed("Rejoin waits for the actual pending durable mute, no premature selection/chat",{early,leaked});
 }finally{if(held)await lock.query("ROLLBACK");lock.release()}
 assert.equal((await admin.query("SELECT muted FROM social_mutes WHERE muter=$1 AND muted=$2",[aa,ba])).rowCount,1);
 await delay(1900);
 const ar0=ar.c.seen.length,b0=b.seen.length;b.send({type:"chat",channel:"world",text:"Wave 26 post-commit private witness"});
 await waitNew(b,b0,m=>m.type==="chat"&&m.text==="Wave 26 post-commit private witness","post-commit sender echo");
 await delay(200);assert(!ar.c.seen.slice(ar0).some(m=>m.type==="chat"&&m.text==="Wave 26 post-commit private witness"));
 passed("Durable mute suppresses subsequent normal world chat after rejoin");
 // Verify normal unmute, including session/account sets after rejoin.
 const uf=ar.c.seen.length;ar.c.send({type:"chat_mute",target_id:bi.peer,muted:false});
 await waitNew(ar.c,uf,m=>m.type==="chat_mute_ack"&&m.id===bi.peer&&m.muted===false,"unmute ack");
 await until(async()=> (await admin.query("SELECT muted FROM social_mutes WHERE muter=$1 AND muted=$2",[aa,ba])).rowCount===0,"durable unmute");
 await delay(1900);
 const un=ar.c.seen.length,bn=b.seen.length;b.send({type:"chat",channel:"world",text:"Wave 26 deliberately unmuted witness"});
 await waitNew(b,bn,m=>m.type==="chat"&&m.text==="Wave 26 deliberately unmuted witness","unmuted sender echo");
 await waitNew(ar.c,un,m=>m.type==="chat"&&m.text==="Wave 26 deliberately unmuted witness","unmuted recipient");
 passed("Explicit unmute durable and resumes normal chat");
 // A canceled durable write must not admit a new selection against the
 // pre-mute database, even though the uniform session ACK already returned.
 const failureLock=await admin.connect();let failureHeld=false;
 try{
  await failureLock.query("BEGIN");failureHeld=true;
  const pid=(await failureLock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
  await failureLock.query("LOCK TABLE social_mutes IN SHARE MODE");
  const af=ar.c.seen.length;ar.c.send({type:"chat_mute",target_id:bi.peer,muted:true});
  await waitNew(ar.c,af,m=>m.type==="chat_mute_ack"&&m.id===bi.peer&&m.muted===true,"second immediate mute ack");
  const pending=await until(async()=>{
   const q=await admin.query("SELECT pid,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave26-persistent-server' AND query LIKE 'INSERT INTO social_mutes%' AND wait_event_type='Lock'");
   return q.rows.find(x=>x.blockers.includes(pid));
  },"second actual blocked INSERT");
  ar.c.ws.terminate();await delay(650);
  ar=await admitted(url,"wave26-alpha","W26A","hammer");
  const rs=ar.c.seen.length;ar.c.send({type:"character_select",character_id:ca});
  await delay(500);
  assert(!ar.c.seen.slice(rs).some(m=>m.type==="character_selected"));
  assert.equal((await admin.query("SELECT pg_cancel_backend($1) AS canceled",[pending.pid])).rows[0].canceled,true);
  await waitNew(ar.c,rs,err("social_storage_unavailable"),"selection fails closed after canceled mute");
  assert(!ar.c.seen.slice(rs).some(m=>m.type==="character_selected"));
  await failureLock.query("ROLLBACK");failureHeld=false;
  await selectReady(ar.c,ca);
  assert.equal((await admin.query("SELECT muted FROM social_mutes WHERE muter=$1 AND muted=$2",[aa,ba])).rowCount,1);
  passed("Canceled actual mutation refuses selection; next selection retries acknowledged mute durably");
 }finally{if(failureHeld)await failureLock.query("ROLLBACK");failureLock.release()}
 const row=(await admin.query("SELECT (SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy,(SELECT count(*) FROM player_characters) AS chars")).rows[0];
 assert.deepEqual(row,{receipts:"0",legacy:"0",chars:"2"});
 passed("Synthetic characters preserved, no rewards or legacy writes",row);
 console.log("WAVE26_REALPG_MUTE_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label)}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE26_REALPG_MUTE_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
