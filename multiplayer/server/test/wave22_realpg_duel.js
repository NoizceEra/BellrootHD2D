"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave22_realpg_duel_fixture.sh.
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
const fixture = path.join(os.homedir(), "bellroot-wave22-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55620:runName==="candidate"?55621:runName==="candidate2"?55622:55623, db = "wave22_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave22_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave22-realpg.example.test",issuer="https://wave22-issuer.example.test",audience="wave22-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave22",alg:"RS256",use:"sig"};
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
 admin=new Pool(config("wave22_admin",adminPassword,"wave22-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave22_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave22-persistent-server"));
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
 const ai=await admitted(url,"wave22-alpha","W22A","hammer"),bi=await admitted(url,"wave22-beta","W22B","bow"),ci=await admitted(url,"wave22-gamma","W22C","windhook");
 const a=ai.c,b=bi.c,c=ci.c;
 const ca=await createChar(a,"W22A","hammer"),cb=await createChar(b,"W22B","bow"),cc=await createChar(c,"W22C","windhook");
 const aa=await repo.ensureActiveAccount(issuer,"wave22-alpha"),ba=await repo.ensureActiveAccount(issuer,"wave22-beta"),ga=await repo.ensureActiveAccount(issuer,"wave22-gamma");
 const readPosition=id=>admin.query("SELECT pos_x,pos_z,region_id,xp,coins FROM player_characters WHERE character_id=$1",[id]).then(x=>x.rows[0]);
 async function selectReady(peer,id){
  const from=peer.seen.length,selection=await select(peer,id);
  await waitNew(peer,from,m=>m.type==="encounter_state","selected realm ready");
  return selection;
 }
 await selectReady(a,ca);await selectReady(b,cb);await selectReady(c,cc);
 const start=[await readPosition(ca),await readPosition(cb),await readPosition(cc)];
 assert(a.seen.find(m=>m.type==="welcome").features.includes("duel_v1"));
 async function begin(from,to,targetId){
  const f=from.seen.length,t=to.seen.length;
  from.send({type:"duel",action:"challenge",target_id:targetId});
  const challenge=await waitNew(to,t,m=>m.type==="duel_challenge","duel consent request");
  assert(!to.seen.slice(t).some(m=>m.type==="duel_started"),"no duel before acceptance");
  to.send({type:"duel",action:"accept",challenge_id:challenge.challenge_id});
  const started=await waitNew(from,f,m=>m.type==="duel_started","first accepted");
  await waitNew(to,t,m=>m.type==="duel_started"&&m.duel_id===started.duel_id,"second accepted");
  return started;
 }
 await begin(a,b,bi.peer);
 const first=a.seen.length,firstB=b.seen.length;
 a.send({type:"duel",action:"tap"});
 assert.equal((await waitNew(a,first,m=>m.type==="duel_tap","valid first tap")).your_taps,1);
 assert.equal((await waitNew(b,firstB,m=>m.type==="duel_tap","opponent sees consented tap")).opponent_taps,1);
 passed("Advertised ordinary two-player opt-in duel starts only after acceptance and scores first deliberate tap");
 const markA=a.seen.length,markB=b.seen.length,stamp=Date.now();
 b.send({type:"chat_mute",target_id:ai.peer,muted:true});
 const ack=await waitNew(b,markB,m=>m.type==="chat_mute_ack"&&m.id===ai.peer,"mute acknowledgement");
 assert.equal(ack.muted,true);
 await until(async()=>Boolean((await admin.query("SELECT 1 FROM social_mutes WHERE muter=$1 AND muted=$2",[ba,aa])).rowCount),"durable actual mute row");
 await delay(950);
 a.send({type:"duel",action:"tap"});
 const reply=await waitNew(a,markA,m=>m.type==="duel_tap"||m.type==="duel_ended"||err("duel_unavailable")(m),"after-mute verdict");
 await delay(150);
 const aAfter=a.seen.slice(markA),bAfter=b.seen.slice(markB);
 const endingA=aAfter.find(m=>m.type==="duel_ended"),endingB=bAfter.find(m=>m.type==="duel_ended");
 console.log("MUTE_OBSERVATION",JSON.stringify({reply,afterA:aAfter.filter(m=>m.type.startsWith("duel_")||m.type==="error"),afterB:bAfter.filter(m=>m.type.startsWith("duel_")),elapsed_ms:Date.now()-stamp}));
 assert(endingA&&endingB,"revocation must terminate active duel for both players");
 for(const ending of [endingA,endingB]){assert.equal(ending.reason,"unavailable");assert.equal(ending.winner,null);}
 assert.equal(endingA.your_taps,1);assert.equal(endingB.opponent_taps,1);
 assert(!aAfter.some(m=>m.type==="duel_tap")&&!bAfter.some(m=>m.type==="duel_tap"),"no post-revocation scoring or named duel event");
 assert(aAfter.some(err("duel_unavailable")),"post-revocation tap refused generically");
 passed("Actual acknowledged and durable mute ends active duel without winner, preserves score and refuses later tap",{reason:endingA.reason,score:endingA.your_taps});
 await begin(c,a,ai.peer);
 const markC=c.seen.length,markA2=a.seen.length;
 c.send({type:"duel",action:"tap"});
 assert.equal((await waitNew(c,markC,m=>m.type==="duel_tap","unrelated valid tap")).your_taps,1);
 assert.equal((await waitNew(a,markA2,m=>m.type==="duel_tap","unrelated valid opponent tap")).opponent_taps,1);
 a.send({type:"duel",action:"leave"});
 await waitNew(c,markC,m=>m.type==="duel_ended"&&m.reason==="left","unrelated voluntary leave");
 passed("Revocation releases duel occupancy; unrelated consented duel works and voluntary leave ends it");
 b.ws.terminate();await delay(350);
 const br=await admitted(url,"wave22-beta","W22B","bow");assert.equal(br.peer,bi.peer);
 await selectReady(br.c,cb);
 const t=br.c.seen.length,f=a.seen.length;
 a.send({type:"duel",action:"challenge",target_id:br.peer});
 await waitNew(a,f,err("duel_unavailable"),"persistent muted pair unavailable");
 await delay(150);assert(!br.c.seen.slice(t).some(m=>m.type==="duel_challenge"),"muted player does not receive another challenge");
 passed("Actual signed reconnect restores durable ignore; muted opponent cannot open a new challenge");
 const end=[await readPosition(ca),await readPosition(cb),await readPosition(cc)];
 assert.deepEqual(end,start,"duel must not modify stored positions, XP or coins");
 for(const [account,id] of [[aa,ca],[ba,cb],[ga,cc]]){const progress=await repo.progressionForAccount(account,id);assert.equal(progress.xp,0);assert.equal(progress.coins,0);}
 const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy,(SELECT count(*) FROM social_mutes) AS mutes")).rows[0];
 assert.deepEqual(counts,{accounts:"3",chars:"3",receipts:"0",legacy:"0",mutes:"1"});
 assert(![...a.seen,...b.seen,...c.seen,...br.c.seen].some(x=>["save_state","save_ok","save_conflict","progression_reward"].includes(x.type)));
 passed("All three synthetic character progress/positions remain unchanged; no XP, coins, reward receipts or legacy-save packets",counts);
 console.log("WAVE22_REALPG_DUEL_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated PG16 signed actual WebSocket, not hosted/browser"}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE22_REALPG_DUEL_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
