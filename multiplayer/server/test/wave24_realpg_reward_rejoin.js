"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave24_realpg_reward_rejoin_fixture.sh.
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
assert(["baseline","candidate","candidate2","candidate3","candidate4"].includes(runName));
const fixture = path.join(os.homedir(), "bellroot-wave24-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55640:runName==="candidate"?55641:runName==="candidate2"?55642:runName==="candidate3"?55643:55644, db = "wave24_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave24_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave24-realpg.example.test",issuer="https://wave24-issuer.example.test",audience="wave24-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave24",alg:"RS256",use:"sig"};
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
 admin=new Pool(config("wave24_admin",adminPassword,"wave24-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave24_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave24-persistent-server"));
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
const hasMember=(m,id,online)=>m.type==="party_state"&&m.members.some(x=>x.id===id&&x.online===online);
const privatePartyPacket=m=>["party_state","party_banner","party_markers","party_loot","party_ready_check","party_ping","party_invite"].includes(m.type)||(m.type==="chat"&&m.channel==="party");
async function main(){
 await openDb(true);const url=await openApp();
 const ai=await admitted(url,"wave24-alpha","W24A","hammer"),bi=await admitted(url,"wave24-beta","W24B","bow"),ci=await admitted(url,"wave24-gamma","W24C","blades");
 const a=ai.c,b=bi.c,c=ci.c;
 const aId=await createChar(a,"W24A","hammer"),bId=await createChar(b,"W24B","bow"),alt=await createChar(b,"W24Alt","windhook"),cId=await createChar(c,"W24C","blades");
 const aAccount=await repo.ensureActiveAccount(issuer,"wave24-alpha"),bAccount=await repo.ensureActiveAccount(issuer,"wave24-beta"),cAccount=await repo.ensureActiveAccount(issuer,"wave24-gamma");
 const selectA=await select(a,aId),selectB=await select(b,bId);await select(c,cId);
 assert.equal(selectA.state.xp,0);assert.equal(selectB.state.xp,0);
 a.send({type:"party_invite",target_id:bi.peer});const invitation=await b.wait(p=>p.type==="party_invite","invite");
 b.send({type:"party_accept",invite_id:invitation.invite_id});
 await a.wait(p=>p.type==="party_state"&&p.members.length===2,"consensual party");
 passed("Actual signed selected characters form ordinary party; third peer is not a member");
 const landmark={id:"chimecross_root_patch",x:2.8,z:-2.5};
 assert(Math.hypot(selectB.selected.pos_x-landmark.x,selectB.selected.pos_z-landmark.z)>4);
 const lock=await admin.connect();let locked=false;
 const issued=[];const old=repo.applyEarnedReward.bind(repo);
 repo.applyEarnedReward=args=>{issued.push({...args});return old(args)};
 let seq=0;
 async function go(client,axis,sign,untilValue,label){
  let ack=null;
  for(let i=0;i<60;i++){
   const number=++seq,from=client.seen.length;
   client.send({type:"input",seq:number,dx:axis==="x"?sign:0,dz:axis==="z"?sign:0});
   ack=await waitNew(client,from,m=>m.type==="position_ack"&&m.seq===number,label);
   if(sign>0?ack[axis]>=untilValue:ack[axis]<=untilValue)break;
   await delay(100);
  }
  assert(sign>0?ack[axis]>=untilValue:ack[axis]<=untilValue,label+" reached threshold");
  const from=client.seen.length,number=++seq;client.send({type:"input",seq:number,dx:0,dz:0});
  return waitNew(client,from,m=>m.type==="position_ack"&&m.seq===number,label+" stop");
 }
 try{
  await lock.query("BEGIN");locked=true;
  const lockPid=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
  assert.equal((await lock.query("SELECT character_id FROM player_characters WHERE character_id=$1 FOR UPDATE",[aId])).rowCount,1);
  await go(a,"x",1,2.0,"east travel");
  const stop=await go(a,"z",-1,.75,"north travel");
  assert(Math.hypot(stop.x-landmark.x,stop.z-landmark.z)<=4);
  const blocked=await until(async()=>{
   const q=await admin.query("SELECT pid,wait_event_type,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave24-persistent-server' AND query LIKE 'SELECT revision,level,coins,xp FROM player_characters%FOR UPDATE' AND wait_event_type='Lock'");
   return q.rows.find(r=>r.blockers.includes(lockPid));
  },"actual PG exploration lock");
  assert.equal(issued.length,1);assert.equal(issued[0].characterId,aId);
  assert.equal((await admin.query("SELECT count(*) AS n FROM mutation_receipts")).rows[0].n,"0");
  passed("Genuine movement enters Root Fibre landmark; actual durable exploration row lock proves first award is still pending",{x:stop.x,z:stop.z,wait:blocked.wait_event});
  const leaveIndex=b.seen.length;b.ws.terminate();
 await until(()=>b.seen.slice(leaveIndex).some(p=>p.type==="qa_socket_closed"),"old target disconnect");await delay(300);
 const br=await admitted(url,"wave24-beta","W24B","bow");
 const from=br.c.seen.length;br.c.send({type:"character_select",character_id:bId});
 await delay(1000);
 const prematureSelected=br.c.seen.slice(from).some(p=>p.type==="character_selected");
 const premature=br.c.seen.slice(from).find(p=>p.type==="progression_state"&&p.scope==="verified_character");
 console.log("REJOIN_PENDING_OBSERVATION",JSON.stringify({premature:!!premature,prematureSelected,xp:premature?.xp??null}));
 await lock.query("COMMIT");locked=false;
 const state=await until(()=>br.c.seen.slice(from).find(p=>p.type==="progression_state"&&p.scope==="verified_character"),"rejoin authoritative state",20000).catch(async error=>{
  console.log("REJOIN_TIMEOUT",JSON.stringify({events:br.c.seen.slice(from).map(m=>({type:m.type,code:m.code})),issued:issued.length,queries:(await admin.query("SELECT wait_event_type,wait_event,left(query,120) AS query FROM pg_stat_activity WHERE application_name='wave24-persistent-server'")).rows,receipts:(await admin.query("SELECT count(*) AS n FROM mutation_receipts")).rows[0].n}));throw error;
 });
 const records=()=>admin.query("SELECT mutation_id,character_id,kind,result FROM mutation_receipts ORDER BY character_id");
 await until(async()=> (await records()).rowCount>=2,"two durable receipts");
 const rows=(await records()).rows;
 const bState=await repo.progressionForAccount(bAccount,bId);
 const selected=br.c.seen.slice(from).find(p=>p.type==="character_selected");
 const observed={premature:!!premature,prematureSelected,publishedXp:state.xp,selectedXp:Number(selected.character.xp),durableXp:bState.xp};
 console.log("FINAL_REJOIN_OBSERVATION",JSON.stringify(observed));
 assert.equal(!!premature,false,"rejoin must await pending earned reward before publishing selection state");
 assert.equal(prematureSelected,false);assert.equal(Number(selected.character.xp),12);
 assert.equal(state.xp,12);assert.equal(bState.xp,12);
 assert.deepEqual(new Set(rows.map(x=>x.character_id)),new Set([aId,bId]));assert.equal(rows.length,2);
 assert.equal((await repo.progressionForAccount(bAccount,alt)).xp,0);
 assert.equal((await repo.progressionForAccount(cAccount,cId)).xp,0);
 passed("Same-character reconnect waits for original pending party award and publishes exact durable XP once",observed);
 const oldIds=rows.map(x=>x.mutation_id).sort();
 seq=0;await go(br.c,"x",1,2.0,"revisit east");await go(br.c,"z",-1,.75,"revisit north");
 await delay(800);
 assert.deepEqual((await records()).rows.map(x=>x.mutation_id).sort(),oldIds);
 assert(!br.c.seen.some(m=>m.type==="progression_reward"&&m.source==="exploration:"+landmark.id));
 passed("Revisit after rejoin is silent and durable receipt is idempotent");

 }finally{if(locked)await lock.query("ROLLBACK");lock.release()}
 const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(counts,{accounts:"3",chars:"4",receipts:"2",legacy:"0"});
 passed("Actual later landmark revisit after reconnect is silent/idempotent; independent DB counts exact",counts);
 console.log("WAVE24_REALPG_REWARD_REJOIN_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated PG16, signed actual WebSocket, not browser or hosted"}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE24_REALPG_REWARD_REJOIN_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
