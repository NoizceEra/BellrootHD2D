"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave28_realpg_checkpoint_fixture.sh.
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
const fixture = path.join(path.resolve(process.env.BR_REALPG_ROOT || os.homedir()), "bellroot-wave28-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55680:runName==="candidate"?55681:runName==="candidate2"?55682:55683, db = "wave28_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave28_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave28-realpg.example.test",issuer="https://wave28-issuer.example.test",audience="wave28-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave28",alg:"RS256",use:"sig"};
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
async function admitted(url,subject,name,calling,extra={}){
 const c=await connect(url);
 c.send(join(subject,name,calling,{social:true,...extra}));
 const w=await c.wait(p=>p.type==="welcome","welcome "+name);
 assert.equal(w.realm_mode,MODE);assert.equal(w.movement_protocol,"input_v1");
 assert(w.features.includes(MODE));assert(!w.guest_session);assert(!w.features.includes("cloud_save_v1"));assert(!w.features.includes("trade_v1"));
 const ready=await c.wait(p=>p.type==="account_ready","account ready "+name);
 assert(w.features.includes("persistent_social_v1")); return {c,peer:w.id,ready,welcome:w};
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
 admin=new Pool(config("wave28_admin",adminPassword,"wave28-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave28_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave28-persistent-server"));
 const role=(await pool.query("SELECT current_user AS role,rolsuper,rolbypassrls,rolcreaterole,rolcreatedb FROM pg_roles WHERE rolname=current_user")).rows[0];
 assert.deepEqual(role,{role:"bellroot_server",rolsuper:false,rolbypassrls:false,rolcreaterole:false,rolcreatedb:false});
 const ledger=(await pool.query("SELECT name,sha256 FROM bellroot_schema_migrations ORDER BY name")).rows;
 assert.deepEqual(ledger,migrations().map(({name,sha256})=>({name,sha256})));
 assert.equal(await probePostgres(pool),true);
 if(initial){
  const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
  assert.deepEqual(counts,{accounts:"0",chars:"0",receipts:"0",legacy:"0"},"fresh synthetic database required; no data reset");
  passed("Real PostgreSQL 16, restricted server role, exact 001-016 migrate/reverify, persisted ledger and zero preexisting rows",{version:ident.version,migrations:ledger.length});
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
 let ai=await admitted(url,"wave28-a","W28A","hammer"),bi=await admitted(url,"wave28-b","W28B","bow");
 let a=ai.c,b=bi.c;
 const ac=await createChar(a,"W28A","hammer"),bc=await createChar(b,"W28B","bow"),alt=await createChar(b,"W28Alt","windhook");
 await select(a,ac);await select(b,bc);
 async function social(c,msg,predicate,label){
  const from=c.seen.length;c.send({type:"social_action",...msg});
  return waitNew(c,from,predicate,label);
 }
 const notice=m=>m.type==="social_notice";
 await social(a,{action:"friend_request",target_id:bi.peer},notice,"actual friend request");
 await social(b,{action:"friend_accept",handle:"W28A"},notice,"actual friend acceptance");
 const friends=await admin.query("SELECT accepted FROM social_friends");
 assert.deepEqual(friends.rows,[{accepted:true}]);
 passed("Actual accepted friendship via ordinary signed social actions");
 await delay(700);
 async function withBlockedLink(work){
  const lock=await admin.connect();let held=false;
  try{
   await lock.query("BEGIN");held=true;
   const blocker=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
   await lock.query("LOCK TABLE social_friends IN ACCESS EXCLUSIVE MODE");
   const pending=()=>until(async()=>{
    const q=await admin.query("SELECT pid,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave28-persistent-server' AND query LIKE 'SELECT * FROM social_friends WHERE%' AND wait_event_type='Lock'");
    return q.rows.find(x=>x.blockers.includes(blocker));
   },"actual friend lookup blocked");
   await work(pending);
   await lock.query("ROLLBACK");held=false;
  }finally{if(held)await lock.query("ROLLBACK");lock.release()}
 }
 async function disconnected(c){
  c.ws.terminate();await until(()=>c.seen.some(m=>m.type==="qa_socket_closed"),"socket closed");
  await delay(100);
 }
 const invites=m=>m.type==="social_meet_invite",ticket=m=>m.type==="social_rendezvous";
 let before=b.seen.length;
 await withBlockedLink(async blocked=>{
  a.send({type:"social_action",action:"friend_meet",target_id:bi.peer});
  const q=await blocked();console.log("REAL_BLOCK",q.wait_event);
  await disconnected(a);
 });
 await delay(500);
 const orphan=b.seen.slice(before).filter(invites);
 console.log("ORPHAN_OBSERVATION",JSON.stringify({count:orphan.length,handle:orphan[0]?.handle||null}));
 assert.equal(orphan.length,0,"disconnected sender must not publish stale invitation");
 passed("Real blocked friend lookup released after source disconnect: no orphan invite");
 ai=await admitted(url,"wave28-a","W28A","hammer");a=ai.c;await select(a,ac);
 async function invite(){
  const from=b.seen.length;
  await social(a,{action:"friend_meet",target_id:bi.peer},notice,"fresh invitation notice");
  return (await waitNew(b,from,invites,"fresh invite")).invite_id;
 }
 let id=await invite();
 await select(b,alt);await delay(700);
 const result=await social(b,{action:"meet_accept",invite_id:id},err("social_target_unavailable"),"old target char invite refused");
 assert(result);assert(!a.seen.some(ticket));
 passed("Invite cannot be accepted after recipient switches character");
 await delay(700);
 id=await invite();
 let from=a.seen.length;const acceptFrom=b.seen.length;
 await withBlockedLink(async blocked=>{
  b.send({type:"social_action",action:"meet_accept",invite_id:id});
  await blocked();await disconnected(a);
 });
 const refusal=await waitNew(b,acceptFrom,err("social_target_unavailable"),"stale source accept refused");
 assert(refusal);assert(!a.seen.slice(from).some(ticket));
 passed("Acceptance racing a source disconnect fails closed");
 ai=await admitted(url,"wave28-a","W28A","hammer");a=ai.c;await select(a,ac);await delay(700);
 id=await invite();from=a.seen.length;
 await delay(700);b.send({type:"social_action",action:"meet_accept",invite_id:id});
 let t=await waitNew(a,from,ticket,"legitimate accepted rendezvous");
 assert.equal(t.handle,"W28Alt");assert.equal(t.region,"chimecross");
 await disconnected(a);await select(b,bc);
 ai=await admitted(url,"wave28-a","W28A","hammer",{meet_ticket:t.ticket});a=ai.c;
 assert.equal(ai.welcome.rendezvous_unavailable,true);
 await select(a,ac);await delay(700);
 passed("Issued travel ticket refuses replacement target selection without moving source");
 id=await invite();from=a.seen.length;await delay(700);
 b.send({type:"social_action",action:"meet_accept",invite_id:id});
 t=await waitNew(a,from,ticket,"valid rendezvous");
 assert.equal(t.handle,"W28B");await disconnected(a);
 ai=await admitted(url,"wave28-a","W28A","hammer",{meet_ticket:t.ticket});a=ai.c;
 assert(!ai.welcome.rendezvous_unavailable);assert.equal(ai.welcome.instance,t.instance);await select(a,ac);
 passed("Fresh consent still supports legitimate same-account travel rejoin");
 const counts=(await admin.query("SELECT (SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy,(SELECT count(*) FROM player_characters WHERE xp<>0 OR coins<>0) AS changed")).rows[0];
 assert.deepEqual(counts,{receipts:"0",legacy:"0",changed:"0"});
 passed("No reward or legacy save writes; all three character progressions unchanged");
}
main().then(()=>console.log("RESULT",JSON.stringify({passed:checkLog.length}))).catch(e=>{console.error("FAIL",e.stack);process.exitCode=1}).finally(closeAll);
