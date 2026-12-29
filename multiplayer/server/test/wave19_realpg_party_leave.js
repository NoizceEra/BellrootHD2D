"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave19_realpg_party_fixture.sh.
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
assert(["baseline","candidate","candidate2"].includes(runName));
const fixture = path.join(os.homedir(), "bellroot-wave19-realpg-authority-20261228-"+runName);
const port = runName==="baseline"?55540:runName==="candidate"?55541:55542, db = "wave19_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave19_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave19-realpg.example.test",issuer="https://wave19-issuer.example.test",audience="wave19-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave19",alg:"RS256",use:"sig"};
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
 admin=new Pool(config("wave19_admin",adminPassword,"wave19-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave19_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave19-persistent-server"));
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
 const ai=await admitted(url,"wave19-alpha","W19A","hammer"),bi=await admitted(url,"wave19-beta","W19B","bow"),ci=await admitted(url,"wave19-gamma","W19C","blades");
 const a=ai.c,b=bi.c,c=ci.c;
 const aId=await createChar(a,"W19A","hammer"),bId=await createChar(b,"W19B","bow"),cId=await createChar(c,"W19C","blades");
 await select(a,aId);await select(b,bId);await select(c,cId);
 a.send({type:"party_invite",target_id:bi.peer});
 const first=await b.wait(p=>p.type==="party_invite","first invitation");
 b.send({type:"party_accept",invite_id:first.invite_id});
 const original=await a.wait(p=>p.type==="party_state"&&p.members.length===2,"original party");
 passed("Real selected characters form consensual original party",{id:original.id});
 await delay(3200);
 a.send({type:"party_invite",target_id:ci.peer});
 const old=await c.wait(p=>p.type==="party_invite","third member invitation");
 const af=a.seen.length,bf=b.seen.length;
 a.send({type:"party_leave"});
 await waitNew(a,af,p=>p.type==="party_left","explicit leave acknowledged");
 await waitNew(b,bf,p=>p.type==="party_state"&&p.members.length===1&&p.members[0].id===bi.peer,"remaining member stays");
 const cf=c.seen.length,after=a.seen.length;
 c.send({type:"party_accept",invite_id:old.invite_id});
 const observation=await waitNew(c,cf,p=>p.type==="party_state"||err("invalid_party_invite")(p),"accept or refuse stale invitation");
 console.log("STALE INVITE OBSERVATION",JSON.stringify({type:observation.type,code:observation.code,memberCount:observation.members?.length}));
 assert.equal(observation.type,"error","explicit leave must revoke previously offered invitations, never silently re-form a party");
 assert.equal(observation.code,"invalid_party_invite");
 await delay(120);assert(!a.seen.slice(after).some(p=>p.type==="party_state"));
 passed("Explicit departure revokes old outgoing invitation and leaves survivor party intact");
 await delay(3200);const cFresh=c.seen.length;
 a.send({type:"party_invite",target_id:ci.peer});
 const fresh=await waitNew(c,cFresh,p=>p.type==="party_invite","fresh invitation");
 assert.notEqual(fresh.invite_id,old.invite_id);
 const aFresh=a.seen.length;c.send({type:"party_accept",invite_id:fresh.invite_id});
 const reunited=await waitNew(a,aFresh,p=>p.type==="party_state"&&p.members.some(x=>x.id===ci.peer),"fresh consensual new party");
 assert.notEqual(reunited.id,original.id);passed("Fresh explicit consent still forms a new distinct party");
 // Use actual PostgreSQL relation lock to pause the asynchronous filter lookup.
 b.send({type:"party_leave"});await b.wait(p=>p.type==="party_left","B leaves old party");
 await delay(3200);
 const lock=await admin.connect();let locked=false;
 const aRace=a.seen.length,bRace=b.seen.length;
 try{
  await lock.query("BEGIN");locked=true;
  await lock.query("LOCK TABLE social_blocks IN ACCESS EXCLUSIVE MODE");
  a.send({type:"party_invite",target_id:bi.peer});
  await until(async()=>{const q=await admin.query("SELECT count(*)::integer AS n FROM pg_stat_activity WHERE application_name='wave19-persistent-server' AND wait_event_type='Lock' AND query LIKE '%SELECT blocker,blocked FROM social_blocks%'");return q.rows[0].n>0},"actual server block lookup waiting on relation lock");
  a.send({type:"party_leave"});
  await waitNew(a,aRace,p=>p.type==="party_left","leave during delayed invite");
  await lock.query("COMMIT");locked=false;
 }finally{if(locked)await lock.query("ROLLBACK");lock.release()}
 await waitNew(a,aRace,err("party_target_unavailable"),"delayed invite refused after leave");
 await delay(150);assert(!b.seen.slice(bRace).some(p=>p.type==="party_invite"));
 passed("Actual PostgreSQL-blocked asynchronous invite cannot outlive sender departure");
 const nextA=a.seen.length;b.send({type:"party_invite",target_id:ai.peer});
 const final=await waitNew(a,nextA,p=>p.type==="party_invite","fresh after blocked race");
 const nextB=b.seen.length;a.send({type:"party_accept",invite_id:final.invite_id});
 await waitNew(b,nextB,p=>p.type==="party_state"&&p.members.some(x=>x.id===ai.peer),"fresh after race accepted");
 passed("Fresh consent after cancellation remains usable");
 // Target consent is equally scoped. While C's invitation waits on storage,
 // A leaves the party with B. The older request may not cross that boundary.
 async function whileSocialLookupBlocked(request,interleave){
  const conn=await admin.connect();let txn=false;
  try{
   await conn.query("BEGIN");txn=true;await conn.query("LOCK TABLE social_blocks IN ACCESS EXCLUSIVE MODE");
   request();
   await until(async()=>{const q=await admin.query("SELECT count(*)::integer AS n FROM pg_stat_activity WHERE application_name='wave19-persistent-server' AND wait_event_type='Lock' AND query LIKE '%SELECT blocker,blocked FROM social_blocks%'");return q.rows[0].n>0},"second real PostgreSQL lock barrier");
   await interleave();await conn.query("COMMIT");txn=false;
  }finally{if(txn)await conn.query("ROLLBACK");conn.release()}
 }
 const fromTarget=a.seen.length,fromSource=c.seen.length;
 await whileSocialLookupBlocked(()=>c.send({type:"party_invite",target_id:ai.peer}),async()=>{
  a.send({type:"party_leave"});await waitNew(a,fromTarget,p=>p.type==="party_left","target leaves during lookup");
 });
 await waitNew(c,fromSource,err("party_target_unavailable"),"target consent epoch refusal");
 assert(!a.seen.slice(fromTarget).some(p=>p.type==="party_invite"));
 passed("Actual PostgreSQL-blocked invitation cannot cross target departure");
 // Cancel while accepting. C gives up its solo party, invites A, then A
 // withdraws before the asynchronous acceptance's storage read finishes.
 // A normal same-socket who response establishes leave processed before unlock.
 c.send({type:"party_leave"});await c.wait(p=>p.type==="party_left","C leaves solo roster");
 const newFrom=a.seen.length;c.send({type:"party_invite",target_id:ai.peer});
 const pending=await waitNew(a,newFrom,p=>p.type==="party_invite","new invitation for acceptance race");
 const acceptFrom=a.seen.length,senderFrom=c.seen.length;
 await whileSocialLookupBlocked(()=>a.send({type:"party_accept",invite_id:pending.invite_id}),async()=>{
  a.send({type:"party_leave"});a.send({type:"who"});
  await waitNew(a,acceptFrom,p=>p.type==="who","same-socket leave processed before unlock");
 });
 await waitNew(a,acceptFrom,err("invalid_party_invite"),"acceptance consent epoch refusal");
 assert(!a.seen.slice(acceptFrom).some(p=>p.type==="party_state"));
 assert(!c.seen.slice(senderFrom).some(p=>p.type==="party_state"));
 passed("Actual PostgreSQL-blocked acceptance cannot survive recipient withdrawal");
 const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(counts,{accounts:"3",chars:"3",receipts:"0",legacy:"0"});
 passed("Independent database counts retain all synthetic accounts and characters, no progression/legacy writes",counts);
 console.log("WAVE19_REALPG_PARTY_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated loopback PG16, signed WebSocket, not browser or hosted"}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE19_REALPG_PARTY_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
