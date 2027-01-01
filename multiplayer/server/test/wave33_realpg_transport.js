"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave33_realpg_transport_fixture.sh.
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
assert(["baseline","candidate","baseline2","candidate2"].includes(runName));
const fixture = path.join(path.resolve(process.env.BR_REALPG_ROOT || os.homedir()), "bellroot-wave33-realpg-transport-20270101-"+runName);
const port = runName==="baseline"?55783:runName==="candidate"?55784:runName==="baseline2"?55786:55785, db = "wave33_realpg_transport";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave33_realpg_transport_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave33-realpg.example.test",issuer="https://wave33-issuer.example.test",audience="wave33-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave33",alg:"RS256",use:"sig"};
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
 c.send(join(subject,name,calling,{batch_movement:true}));
 const w=await c.wait(p=>p.type==="welcome","welcome "+name);
 assert.equal(w.realm_mode,MODE);assert.equal(w.movement_protocol,"input_v1");
 assert(w.features.includes(MODE));assert(w.features.includes("movement_batch_v1"));assert(!w.guest_session);assert(!w.features.includes("cloud_save_v1"));assert(!w.features.includes("trade_v1"));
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
 admin=new Pool(config("wave33_admin",adminPassword,"wave33-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave33_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave33-persistent-server"));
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


// Fault injection models only the server recipient socket's bufferedAmount at
// the real soft threshold. Real socket data, signed admission, player inputs,
// persistence and packet ordering remain untouched. No traffic is simulated.
const buffered = Object.getOwnPropertyDescriptor(WebSocket.prototype,"bufferedAmount");
let congestedPort=null, injectedReads=0;
assert(buffered.configurable&&typeof buffered.get==="function");
function injectSoft(){
 Object.defineProperty(WebSocket.prototype,"bufferedAmount",{...buffered,get(){
  const actual=buffered.get.call(this);
  if(this._isServer&&this._socket?.remotePort===congestedPort){injectedReads++;return Math.max(actual,65536);}
  return actual;
 }});
}
function uninject(){congestedPort=null;Object.defineProperty(WebSocket.prototype,"bufferedAmount",buffered)}
const coords=(m,id)=>m.type==="player_moves"&&m.players.find(row=>row[0]===id);
const equal=(x,y)=>Math.abs(Number(x)-Number(y))<.002;
async function main(){
 await openDb(true);const url=await openApp();
 const ai=await admitted(url,"wave33-alpha","W33A","hammer"),bi=await admitted(url,"wave33-beta","W33B","bow");
 const a=ai.c,b=bi.c;
 const original=await createChar(a,"W33A","hammer"),stranger=await createChar(b,"W33B","bow");
 const account=await repo.ensureActiveAccount(issuer,"wave33-alpha"),other=await repo.ensureActiveAccount(issuer,"wave33-beta");
 const first=await select(a,original),second=await select(b,stranger);
 await a.wait(m=>m.type==="player_join"&&m.player.id===bi.peer,"recipient sees actor");
 await b.wait(m=>m.type==="player_join"&&m.player.id===ai.peer,"actor sees recipient");
 assert.equal(first.state.xp,0);assert.equal(second.state.xp,0);
 const inspect=id=>admin.query("SELECT pos_x,pos_z,region_id,xp,coins FROM player_characters WHERE character_id=$1",[id]).then(x=>x.rows[0]);
 const beforeA=await inspect(original),beforeB=await inspect(stranger);
 const inventory=()=>admin.query("SELECT character_id,item_id,quantity FROM character_inventory ORDER BY character_id,item_id").then(x=>x.rows);
 const quests=()=>admin.query("SELECT character_id,quest_id,stage,state FROM character_quests ORDER BY character_id,quest_id").then(x=>x.rows);
 const beforeInventory=await inventory(),beforeQuests=await quests();
 let seq=0;
 async function move(client,dx,steps){
  let ack;
  for(let i=0;i<steps;i++){
   const n=++seq,from=client.seen.length;client.send({type:"input",seq:n,dx,dz:0});
   ack=await waitNew(client,from,m=>m.type==="position_ack"&&m.seq===n,"move "+n);
   await delay(60);
  }
  const n=++seq,from=client.seen.length;client.send({type:"input",seq:n,dx:0,dz:0});
  return waitNew(client,from,m=>m.type==="position_ack"&&m.seq===n,"stop "+n);
 }
 // Force an observed ordinary movement packet, then let it idle 2.6 s so
 // the periodic 2.5 s resync window has passed and the experiment starts
 // near its beginning; the negative baseline has no prompt recovery.
 const prior=a.seen.length,initial=await move(b,-1,2);
 await waitNew(a,prior,m=>coords(m,bi.peer)&&equal(coords(m,bi.peer)[1],initial.x),"initial ordinary movement");
 await delay(2600);
 passed("Both signed clients admitted, selected, ordinary movement packet delivered before fault",{x:initial.x,z:initial.z});
 injectSoft();congestedPort=a.ws._socket.localPort;
 assert(Number.isInteger(congestedPort));
 const start=a.seen.length,stamp=Date.now();
 const walked=await move(b,-1,3);
 assert(walked.x<initial.x);
 await delay(160); // last dirty authoritative movement has entered transport
 assert(!a.seen.slice(start).some(m=>coords(m,bi.peer)),"no movement wire output during soft congestion");
 assert(injectedReads>0,"recipient fault active");
 const release=Date.now();congestedPort=null;
 const prompt=await until(()=>a.seen.slice(start).find(m=>coords(m,bi.peer)), "prompt congestion recovery",650).catch(()=>null);
 console.log("RECOVERY_OBSERVATION",JSON.stringify({released_after_ms:release-stamp,first_wire_after_ms:Date.now()-release,initial_x:initial.x,walked_x:walked.x,received:prompt&&coords(prompt,bi.peer),injected_reads:injectedReads}));
 assert(prompt&&equal(coords(prompt,bi.peer)[1],walked.x)&&equal(coords(prompt,bi.peer)[2],walked.z),"latest movement must flush promptly without waiting for periodic resync");
 passed("At simulated SOFT bufferedAmount, latest real authoritative position recovered within 650 ms",{x:walked.x,z:walked.z,delay_ms:Date.now()-release});
 // Queue one more update while recipient is congested, then the actual
 // disconnect sends critical player_leave while movement remains queued.
 congestedPort=a.ws._socket.localPort;
 const last=await move(b,-1,2);
 await delay(160);
 const leaveFrom=a.seen.length;
 b.ws.terminate();
 await waitNew(a,leaveFrom,m=>m.type==="player_leave"&&m.id===bi.peer,"critical actor leave");
 const afterLeave=a.seen.length;congestedPort=null;
 await delay(350);
 assert(!a.seen.slice(afterLeave).some(m=>coords(m,bi.peer)),"no stale movement after actor leaves");
 passed("Real disconnect while movement held delivers critical leave and never flushes old actor position");
 uninject();
 const br=await admitted(url,"wave33-beta","W33B","bow");const rejoined=await select(br.c,stranger);
 assert.equal(rejoined.selected.character_id,stranger);
 assert(equal(rejoined.selected.pos_x,last.x)&&equal(rejoined.selected.pos_z,last.z),"rejoined same character exact final checkpoint");
 const stored=await inspect(stranger),storedA=await inspect(original);
 assert(equal(stored.pos_x,last.x)&&equal(stored.pos_z,last.z));
 assert.deepEqual(storedA,beforeA);
 assert.equal(stored.xp,beforeB.xp);assert.equal(stored.coins,beforeB.coins);
 assert.deepEqual(await inventory(),beforeInventory);assert.deepEqual(await quests(),beforeQuests);
 const rows=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(rows,{accounts:"2",chars:"2",receipts:"0",legacy:"0"});
 assert.equal((await repo.progressionForAccount(account,original)).xp,0);
 assert.equal((await repo.progressionForAccount(other,stranger)).xp,0);
 passed("Same-character reconnect restores final authoritative position; XP/coins, inventory/quests, unrelated actor, receipts and legacy saves unchanged",{x:last.x,z:last.z,...rows});
 console.log("WAVE33_REALPG_TRANSPORT_PASS",checkLog.length,JSON.stringify({checks:checkLog,fixture:"isolated PG16 signed actual WebSocket, injected soft threshold only, not hosted/browser"}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE33_REALPG_TRANSPORT_FAIL",e.stack||e);process.exitCode=1}finally{uninject();await closeAll()}})();
