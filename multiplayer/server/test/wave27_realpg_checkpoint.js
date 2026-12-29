"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave27_realpg_checkpoint_fixture.sh.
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
const fixture = path.join(path.resolve(process.env.BR_REALPG_ROOT || os.homedir()), "bellroot-wave27-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55670:runName==="candidate"?55671:runName==="candidate2"?55672:55673, db = "wave27_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave27_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave27-realpg.example.test",issuer="https://wave27-issuer.example.test",audience="wave27-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave27",alg:"RS256",use:"sig"};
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
function join(subject,name,calling,extra={}){return {type:"join",realm_mode:MODE,name,class_id:calling,map:"chimecross",oidc_token:token(subject),...extra}}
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
 admin=new Pool(config("wave27_admin",adminPassword,"wave27-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave27_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave27-persistent-server"));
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
 const ai=await admitted(url,"wave27-alpha","W27A","hammer"),bi=await admitted(url,"wave27-beta","W27B","bow");
 const a=ai.c,b=bi.c;
 const original=await createChar(a,"W27A","hammer"),alternate=await createChar(a,"W27Alt","windhook"),stranger=await createChar(b,"W27B","bow");
 const account=await repo.ensureActiveAccount(issuer,"wave27-alpha"),other=await repo.ensureActiveAccount(issuer,"wave27-beta");
 const first=await select(a,original);await select(b,stranger);
 const read=id=>admin.query("SELECT pos_x,pos_z,region_id,revision,xp,coins FROM player_characters WHERE character_id=$1",[id]).then(x=>x.rows[0]);
 const samePosition=(p,q)=>Math.abs(Number(p.pos_x??p.x)-Number(q.pos_x??q.x))<.000001&&Math.abs(Number(p.pos_z??p.z)-Number(q.pos_z??q.z))<.000001;
 assert.equal(first.state.xp,0);
 const alt0=await read(alternate),third0=await read(stranger);
 let seq=0;
 async function moveEast(c,threshold){
  let ack;
  for(let i=0;i<40;i++){
   const n=++seq,from=c.seen.length;c.send({type:"input",seq:n,dx:1,dz:0});
   ack=await waitNew(c,from,m=>m.type==="position_ack"&&m.seq===n,"east");
   if(ack.x>=threshold)break;
   await delay(70);
  }
  assert(ack.x>=threshold,"east threshold");
  const n=++seq,from=c.seen.length;c.send({type:"input",seq:n,dx:0,dz:0});
  return waitNew(c,from,m=>m.type==="position_ack"&&m.seq===n,"stop");
 }
 const stamp=Date.now();
 const walked=await moveEast(a,1.4),old=await read(original);
 assert(!samePosition(walked,old),"test must catch movement before periodic checkpoint");
 const lock=await admin.connect();let held=false;
 async function waitingUpdate(blocker){
  return until(async()=>{
   const q=await admin.query("SELECT pid,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave27-persistent-server' AND query LIKE 'UPDATE player_characters SET pos_x%' AND wait_event_type='Lock'");
   return q.rows.find(x=>x.blockers.includes(blocker));
  },"actual blocked checkpoint");
 }
 try{
  await lock.query("BEGIN");held=true;
  const blocker=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
  await lock.query("SELECT character_id FROM player_characters WHERE character_id=$1 FOR UPDATE",[original]);
  a.ws.terminate();
  const pending=await waitingUpdate(blocker);
  assert.equal((await admin.query("SELECT pg_cancel_backend($1) AS canceled",[pending.pid])).rows[0].canceled,true);
  await until(async()=>!(await admin.query("SELECT 1 FROM pg_stat_activity WHERE pid=$1 AND wait_event_type='Lock'",[pending.pid])).rowCount,"canceled update released");
  await delay(150);
  assert(samePosition(await read(original),old),"canceled write did not change DB");
  await lock.query("ROLLBACK");held=false;
  passed("Real last acknowledged movement, canceled disconnect checkpoint without DB commit",{old:Number(old.pos_x),walked:walked.x,elapsed_ms:Date.now()-stamp,wait:pending.wait_event});
 }finally{if(held)await lock.query("ROLLBACK");lock.release()}
 const ar=await admitted(url,"wave27-alpha","W27A","hammer");
 const reopened=await select(ar.c,original);
 const stored=await read(original);
 console.log("RECONNECT_OBSERVATION",JSON.stringify({walked:walked.x,selected:Number(reopened.selected.pos_x),stored:Number(stored.pos_x),old:Number(old.pos_x)}));
 assert(samePosition(reopened.selected,walked)&&samePosition(stored,walked),"rejoin must recover last authoritative checkpoint after failed disconnect write");
 passed("Same account reconnect retries canceled disconnect checkpoint and returns exact last acknowledged position");
 seq=0;
 const walked2=await moveEast(ar.c,2.2),old2=await read(original);
 assert(!samePosition(walked2,old2),"second movement before periodic checkpoint");
 const retryLock=await admin.connect();let retryHeld=false,ar2;
 try{
  await retryLock.query("BEGIN");retryHeld=true;
  const blocker=(await retryLock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
  await retryLock.query("SELECT character_id FROM player_characters WHERE character_id=$1 FOR UPDATE",[original]);
  ar.c.ws.terminate();
  const pending=await waitingUpdate(blocker);
  assert.equal((await admin.query("SELECT pg_cancel_backend($1) AS canceled",[pending.pid])).rows[0].canceled,true);
  await until(async()=>!(await admin.query("SELECT 1 FROM pg_stat_activity WHERE pid=$1 AND wait_event_type='Lock'",[pending.pid])).rowCount,"canceled second update released");
  await delay(150);
  ar2=await admitted(url,"wave27-alpha","W27A","hammer");
  const from=ar2.c.seen.length;ar2.c.send({type:"character_select",character_id:original});
  const retrying=await waitingUpdate(blocker);
  assert(!ar2.c.seen.slice(from).some(m=>m.type==="character_selected"));
  assert.equal((await admin.query("SELECT pg_cancel_backend($1) AS canceled",[retrying.pid])).rows[0].canceled,true);
  await waitNew(ar2.c,from,err("character_save_unavailable"),"failed retry refuses selection");
  assert(!ar2.c.seen.slice(from).some(m=>m.type==="character_selected"));
  assert(samePosition(await read(original),old2));
  await retryLock.query("ROLLBACK");retryHeld=false;
  passed("Canceled reconnect retry fails closed without publishing stale actor");
 }finally{if(retryHeld)await retryLock.query("ROLLBACK");retryLock.release()}
 // A different owned character is unaffected; a foreign request never replays a checkpoint.
 const alt=await select(ar2.c,alternate);
 assert(samePosition(alt.selected,alt0));assert(samePosition(await read(alternate),alt0));
 const f=b.seen.length;b.send({type:"character_select",character_id:original});
 await waitNew(b,f,err("character_not_found"),"foreign selection refused");
 assert(samePosition(await read(original),old2));
 passed("Alternate owned character unaffected; foreign selection cannot replay another actor checkpoint");
 const final=await select(ar2.c,original);
 assert(samePosition(final.selected,walked2));assert(samePosition(await read(original),walked2));assert.equal(final.state.xp,0);
 assert(samePosition(await read(stranger),third0));
 passed("Later legitimate retry resumes exact latest movement, all other positions unchanged");
 const rows=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(rows,{accounts:"2",chars:"3",receipts:"0",legacy:"0"});assert.equal((await repo.progressionForAccount(account,original)).xp,0);
 assert.equal((await repo.progressionForAccount(other,stranger)).xp,0);
 assert(![...a.seen,...ar.c.seen,...ar2.c.seen].some(x=>["save_state","save_ok","save_conflict"].includes(x.type)));
 passed("No earned rewards, legacy writes or unrelated actor mutation",rows);
 console.log("WAVE27_REALPG_CHECKPOINT_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated PG16 signed actual WebSocket, not hosted/browser"}));
}

(async()=>{try{await main()}catch(e){console.error("WAVE27_REALPG_CHECKPOINT_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
