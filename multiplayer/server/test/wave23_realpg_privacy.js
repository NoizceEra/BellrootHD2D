"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave23_realpg_privacy_fixture.sh.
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
const fixture = path.join(os.homedir(), "bellroot-wave23-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55630:runName==="candidate"?55631:runName==="candidate2"?55632:55633, db = "wave23_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave23_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave23-realpg.example.test",issuer="https://wave23-issuer.example.test",audience="wave23-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave23",alg:"RS256",use:"sig"};
const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
function token(subject,extra={}){
 const now=Math.floor(Date.now()/1000),encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
 const data=encode({alg:"RS256",kid:jwk.kid})+"."+encode({iss:issuer,aud:audience,sub:subject,iat:now,exp:now+600,...extra});
 return data+"."+sign("RSA-SHA256",Buffer.from(data),privateKey).toString("base64url");
}
const delay=ms=>new Promise(r=>setTimeout(r,ms));
async function until(fn,label,timeout=8000){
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
 admin=new Pool(config("wave23_admin",adminPassword,"wave23-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave23_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave23-persistent-server"));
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
 const ai=await admitted(url,"wave23-alpha","W23A","hammer"),bi=await admitted(url,"wave23-beta","W23B","bow");
 const a=ai.c,b=bi.c,ca=await createChar(a,"W23A","hammer"),cb=await createChar(b,"W23B","bow");
 const aa=await repo.ensureActiveAccount(issuer,"wave23-alpha"),ba=await repo.ensureActiveAccount(issuer,"wave23-beta");
 assert(a.seen.find(m=>m.type==="welcome").features.includes("persistent_social_v1"));
 async function selectReady(c,id){
  const from=c.seen.length,selection=await select(c,id);
  await waitNew(c,from,m=>m.type==="encounter_state","selected realm ready");
  return selection;
 }
 await selectReady(a,ca);await selectReady(b,cb);
 async function privacy(c,enabled){
  const f=c.seen.length;c.send({type:"social_action",action:"privacy",enabled});
  await waitNew(c,f,m=>m.type==="social_notice"&&m.notice==="Social records updated.","privacy ack");
 }
 await privacy(a,false);
 await until(async()=> (await admin.query("SELECT show_presence FROM social_preferences WHERE account_id=$1",[aa])).rows[0]?.show_presence===false,"durable hide");
 await delay(750);
 {const f=a.seen.length;a.send({type:"social_action",action:"block",handle:"W23B"});
  await waitNew(a,f,m=>m.type==="social_notice"&&m.notice==="Social records updated.","block ack");}
 assert.equal((await admin.query("SELECT blocker,blocked FROM social_blocks WHERE blocker=$1 AND blocked=$2",[aa,ba])).rowCount,1);
 async function who(c,target){
  const f=c.seen.length;c.send({type:"who",filter:"W23A"});
  const w=await waitNew(c,f,m=>m.type==="who"||m.type==="error","who reply");
  assert.equal(w.type,"who");return w.players.some(p=>p.id===target);
 }
 assert.equal(await who(b,ai.peer),false);
 passed("Real privacy opt-out and durable block established; another signed account cannot find actor");
 await delay(2100);
 async function holdAndInspect(actor,id,observer,peerId,{cancel=false,label,chat=false}){
  const lock=await admin.connect();let held=false;
  try{
   await lock.query("BEGIN");held=true;
   const pid=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
   await lock.query("LOCK TABLE social_preferences IN ACCESS EXCLUSIVE MODE");
   const from=actor.seen.length;actor.send({type:"character_select",character_id:id});
   const waiting=await until(async()=>{
    const q=await admin.query("SELECT pid,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave23-persistent-server' AND query LIKE 'SELECT show_presence FROM social_preferences%' AND wait_event_type='Lock'");
    return q.rows.find(x=>x.blockers.includes(pid));
   },"real social preference lock").catch(async e=>{console.log("LOCK_TIMEOUT_DIAGNOSTIC",JSON.stringify({label,events:actor.seen.slice(from).map(m=>({type:m.type,code:m.code})),queries:(await admin.query("SELECT wait_event_type,wait_event,left(query,120) AS query FROM pg_stat_activity WHERE application_name='wave23-persistent-server'")).rows}));throw e});
   const exposed=await who(observer,peerId);
   let leaked=false;
   if(chat){
    const f=actor.seen.length,of=observer.seen.length;
    observer.send({type:"chat",channel:"world",text:"Wave 23 private QA witness"});
    await waitNew(observer,of,m=>m.type==="chat"&&m.text==="Wave 23 private QA witness","sender echo");
    await delay(200);
    leaked=actor.seen.slice(f).some(m=>m.type==="chat"&&m.text==="Wave 23 private QA witness");
   }
   const committed=actor.seen.slice(from).some(m=>m.type==="character_selected");
   console.log("LOCK_OBSERVATION",JSON.stringify({label,exposed,leaked,committed,wait:waiting.wait_event}));
   assert.equal(exposed,false,"hidden/blocked actor must not become discoverable during preference query");
   assert.equal(leaked,false,"durable block must stay active while query waits");
   assert.equal(committed,false,"selection must not publish until durable filters are known");
   if(cancel){
    assert.equal((await admin.query("SELECT pg_cancel_backend($1) AS canceled",[waiting.pid])).rows[0].canceled,true);
    await waitNew(actor,from,err("social_storage_unavailable"),"failed refresh refusal");
    assert(!actor.seen.slice(from).some(m=>m.type==="character_selected"));
   }
   await lock.query("ROLLBACK");held=false;
   if(!cancel)await waitNew(actor,from,m=>m.type==="character_selected"&&m.character.character_id===id,"selection after release");
   passed(label,{wait:waiting.wait_event,exposed,leaked,committed});
  }finally{if(held)await lock.query("ROLLBACK");lock.release()}
 }
 await holdAndInspect(a,ca,b,ai.peer,{label:"Same-character refresh keeps hidden/blocked identity private during real PG lock",chat:true});
 await delay(2150);
 await holdAndInspect(a,ca,b,ai.peer,{label:"Canceled durable filter query refuses selection without clearing old filters",cancel:true});
 await delay(2150);
 assert.equal(await who(b,ai.peer),false);
 const from=a.seen.length;a.send({type:"input",seq:1,dx:1,dz:0});
 assert(await waitNew(a,from,m=>m.type==="position_ack"&&m.seq===1,"original actor remains usable"));
 passed("Failed selection leaves original character active and private");
 a.ws.terminate();await delay(600);
 const ar=await admitted(url,"wave23-alpha","W23A","hammer");
 await delay(2100);
 await holdAndInspect(ar.c,ca,b,ar.peer,{label:"Fresh reconnect keeps hidden character unselected until durable filters load"});
 await delay(2150);assert.equal(await who(b,ar.peer),false);
 const row=(await admin.query("SELECT (SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy,(SELECT count(*) FROM player_characters) AS chars")).rows[0];
 assert.deepEqual(row,{receipts:"0",legacy:"0",chars:"2"});
 assert.equal((await admin.query("SELECT show_presence FROM social_preferences WHERE account_id=$1",[aa])).rows[0].show_presence,false);
 assert.equal((await admin.query("SELECT blocker,blocked FROM social_blocks WHERE blocker=$1 AND blocked=$2",[aa,ba])).rowCount,1);
 passed("Reconnect preserves actual privacy records, no rewards or legacy writes",row);
 console.log("WAVE23_REALPG_PRIVACY_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label)}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE23_REALPG_PRIVACY_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
