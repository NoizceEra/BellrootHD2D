"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave25_realpg_reward_rejoin_fixture.sh.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const { randomBytes, generateKeyPairSync, sign } = require("node:crypto");
const { Pool } = require("pg");
const { WebSocket } = require("ws");

const { createOidcVerifier } = require("../oidc_verify");
const { createWorldRepository } = require("../world_repository");
const { MODE, probePostgres } = require("../persistent_realm");
const { migrations, run } = require("../migrate_world");

const runName = process.env.BR_REALPG_RUN;
assert(["baseline","candidate","candidate2","candidate3","candidate4","candidate5"].includes(runName));
const fixture = path.join(os.homedir(), "bellroot-wave25-realpg-authority-20261229-"+runName);
const port = runName==="baseline"?55650:runName==="candidate"?55651:runName==="candidate2"?55652:runName==="candidate3"?55653:runName==="candidate4"?55654:55655, db = "wave25_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave25_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave25-realpg.example.test",issuer="https://wave25-issuer.example.test",audience="wave25-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
process.env.BELLROOT_WORLD_INSTANCE_CAP="2";
const { createApp } = require("../index");
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave25",alg:"RS256",use:"sig"};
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
 c.send(join(subject,name,calling,extra));
 const w=await c.wait(p=>p.type==="welcome","welcome "+name);
 assert.equal(w.realm_mode,MODE);assert.equal(w.movement_protocol,"input_v1");
 assert(w.features.includes(MODE));assert(!w.guest_session);assert(!w.features.includes("cloud_save_v1"));assert(!w.features.includes("trade_v1"));
 const ready=await c.wait(p=>p.type==="account_ready","account ready "+name);
 return {c,peer:w.id,ready,w};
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
 admin=new Pool(config("wave25_admin",adminPassword,"wave25-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave25_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave25-persistent-server"));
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
 const ai=await admitted(url,"wave25-alpha","W25A","hammer"),bi=await admitted(url,"wave25-beta","W25B","bow"),ci=await admitted(url,"wave25-gamma","W25C","blades");
 const a=ai.c,b=bi.c,c=ci.c;
 assert.equal(ai.w.capacity,2);assert.equal(ai.w.instance,bi.w.instance);assert.notEqual(ai.w.instance,ci.w.instance);
 const aId=await createChar(a,"W25A","hammer"),bId=await createChar(b,"W25B","bow"),cId=await createChar(c,"W25C","blades");
 const aAccount=await repo.ensureActiveAccount(issuer,"wave25-alpha"),bAccount=await repo.ensureActiveAccount(issuer,"wave25-beta"),cAccount=await repo.ensureActiveAccount(issuer,"wave25-gamma");
 await select(a,aId);await select(b,bId);await select(c,cId);
 await a.wait(m=>m.type==="encounter_resources");await b.wait(m=>m.type==="encounter_resources");await c.wait(m=>m.type==="encounter_resources");
 passed("Three actual signed PostgreSQL-backed characters admitted across two distinct live Chimecross instances",{first:ai.w.instance,second:ci.w.instance});
 let seq=0;
 async function go(client,threshold=1.7){
  let ack;
  for(let i=0;i<80;i++){
   const number=++seq,from=client.seen.length;
   client.send({type:"input",seq:number,dx:1,dz:0});
   ack=await waitNew(client,from,m=>m.type==="position_ack"&&m.seq===number,"east movement").catch(e=>{console.log("MOVEMENT_DIAGNOSTIC",JSON.stringify({number,ready:client.ws.readyState,events:client.seen.slice(from).slice(-12)}));throw e;});
   if(ack.x>=threshold)break;
   await delay(80);
  }
  assert(ack.x>=threshold);
  const number=++seq,from=client.seen.length;client.send({type:"input",seq:number,dx:0,dz:0});
  return waitNew(client,from,m=>m.type==="position_ack"&&m.seq===number,"movement stop");
 }
 const pos=await go(a);assert(Math.hypot(pos.x-5,pos.z-4)<=4.5);
 const start=Date.now(),from=a.seen.length;
 a.send({type:"encounter_skill",target_id:"grove_sentinel",slot:1});
 const hit=await waitNew(a,from,m=>m.type==="encounter_hit"&&m.source_id===ai.peer&&m.slot===1,"first real cast");
 const budget=await waitNew(a,from,m=>m.type==="encounter_resources"&&m.slot_ms[1]>0,"first slot budget");
 assert(budget.energy<100);assert(hit.remaining_hp<180);assert(budget.slot_ms[1]>5000);
 passed("Authoritative movement enters range and genuine slot-one cast spends energy and starts live cooldown",{x:pos.x,z:pos.z,damage:hit.damage,energy:budget.energy,remaining:budget.slot_ms[1]});
 const bFrom=b.seen.length;a.ws.terminate();
 await waitNew(b,bFrom,m=>m.type==="player_leave"&&m.id===ai.peer,"old instance departure");
 const ar=await admitted(url,"wave25-alpha","W25A","hammer",{instance:ci.w.instance});
 assert.equal(ar.peer,ai.peer);assert.equal(ar.w.instance,ci.w.instance);
 const selFrom=ar.c.seen.length,selected=await select(ar.c,aId);
 const rejoinBudget=await waitNew(ar.c,selFrom,m=>m.type==="encounter_resources","same-character other instance resources");
 const fresh=await waitNew(ar.c,selFrom,m=>m.type==="encounter_state","independent new instance encounter");
 assert.equal(fresh.hp,180);assert.equal(selected.selected.pos_x,pos.x);assert.equal(selected.selected.pos_z,pos.z);
 const elapsed=Date.now()-start;
 assert(elapsed<5500,"fixture must rejoin before original cooldown naturally expires");
 const actionFrom=ar.c.seen.length;
 ar.c.send({type:"encounter_skill",target_id:"grove_sentinel",slot:1});
 const result=await waitNew(ar.c,actionFrom,m=>(m.type==="error"&&m.code==="encounter_cooldown")||(m.type==="encounter_hit"&&m.source_id===ar.peer),"second cast outcome");
 console.log("INSTANCE_HOP_OBSERVATION",JSON.stringify({elapsed,rejoinEnergy:rejoinBudget.energy,rejoinSlotMs:rejoinBudget.slot_ms[1],action:result.type,code:result.code,damage:result.damage}));
 assert(rejoinBudget.slot_ms[1]>0,"same-map instance hop must retain original per-slot cooldown");
 assert.equal(result.type,"error","same cooldown cannot be bypassed via other instance");
 assert.equal(result.code,"encounter_cooldown");
 assert(rejoinBudget.energy<100,"instance hop must not replenish spent energy");
 passed("Same character rejoining different live instance retains slot cooldown and energy; early cast denied",{elapsed,remaining:rejoinBudget.slot_ms[1],energy:rejoinBudget.energy});
 await delay(Math.max(250,7300-(Date.now()-start)));
 const legalFrom=ar.c.seen.length;ar.c.send({type:"encounter_skill",target_id:"grove_sentinel",slot:1});
 const legal=await waitNew(ar.c,legalFrom,m=>m.type==="encounter_hit"&&m.source_id===ar.peer,"legal second cast after original cooldown");
 assert.equal(legal.damage,hit.damage);assert.equal(legal.remaining_hp,180-hit.damage);
 passed("Legal skill succeeds after original cooldown with independent target HP",{damage:legal.damage,remaining:legal.remaining_hp});
 seq=0;
 const inner=await go(ar.c,3.6);assert(Math.hypot(inner.x-5,inner.z-4)<=2.8);
 let damagedBefore=ar.c.seen.length;
 for(const action of [{type:"encounter_skill",target_id:"grove_sentinel",slot:2},{type:"encounter_strike",target_id:"grove_sentinel"}]){
  let accepted=false;
  for(let attempt=0;attempt<3;attempt++){
   await delay(1500);
   const f=ar.c.seen.length;ar.c.send(action);
   const observed=await waitNew(ar.c,f,m=>(m.type==="encounter_hit"&&m.source_id===ar.peer)||m.type==="error","genuine pulse threshold cast");
   if(observed.type==="encounter_hit"){accepted=true;break;}
   console.log("PULSE_ACTION_OBSERVATION",JSON.stringify({attempt,code:observed.code}));
   assert.equal(observed.code,"encounter_cooldown");
  }
  assert(accepted,"normal attack reached threshold");
 }
 const hurt=await waitNew(ar.c,damagedBefore,m=>m.type==="encounter_resources"&&m.vitals.hp<100,"actual Sentinel pulse damage");
 assert.equal(hurt.vitals.hp,70);
 const cFrom=c.seen.length;ar.c.ws.terminate();
 await waitNew(c,cFrom,m=>m.type==="player_leave"&&m.id===ar.peer,"second instance departure");
 const ar2=await admitted(url,"wave25-alpha","W25A","hammer",{instance:ai.w.instance});
 assert.equal(ar2.w.instance,ai.w.instance);assert.equal(ar2.peer,ai.peer);
 const backFrom=ar2.c.seen.length;await select(ar2.c,aId);
 const backBudget=await waitNew(ar2.c,backFrom,m=>m.type==="encounter_resources","return shard vitals");
 const backTarget=await waitNew(ar2.c,backFrom,m=>m.type==="encounter_state","first shard target");
 assert.equal(backTarget.hp,180);assert.equal(backBudget.vitals.hp,hurt.vitals.hp);
 passed("Actual Sentinel pulse damage persists across another same-character instance reconnect, with independent encounter health",{hp:backBudget.vitals.hp,targetHp:backTarget.hp});

 const rows=(await admin.query("SELECT (SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(rows,{receipts:"0",legacy:"0"});
 for(const [account,id] of [[aAccount,aId],[bAccount,bId],[cAccount,cId]])assert.equal((await repo.progressionForAccount(account,id)).xp,0);
 passed("No rewards, forged damage, cross-character progression or legacy save writes",rows);
 console.log("WAVE25_REALPG_INSTANCE_COMBAT_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label)}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE25_REALPG_INSTANCE_COMBAT_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
