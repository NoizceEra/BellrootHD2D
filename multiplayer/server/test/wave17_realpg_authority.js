"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via tools/qa/wave17_realpg_authority_fixture.sh.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const { spawnSync } = require("node:child_process");
const { randomBytes, generateKeyPairSync, sign } = require("node:crypto");
const { Pool } = require("pg");
const { WebSocket } = require("ws");
const { createApp } = require("../index");
const { createOidcVerifier } = require("../oidc_verify");
const { createWorldRepository } = require("../world_repository");
const { MODE, probePostgres } = require("../persistent_realm");
const { migrations, run } = require("../migrate_world");

const fixture = path.join(os.homedir(), "bellroot-wave17-realpg-authority-20261228");
const port = 55496, db = "wave17_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave17_realpg_authority_55496");
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave17-realpg.example.test",issuer="https://wave17-issuer.example.test",audience="wave17-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave17",alg:"RS256",use:"sig"};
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
let admin,pool,repo,app,lock=null,clients=[];
const issued=[];
let lockPid=null;
const err=code=>m=>m.type==="error"&&m.code===code;
function connect(url,sendOrigin=origin){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,{origin:sendOrigin});
  const seen=[];
  const timer=setTimeout(()=>{ws.terminate();reject(Error("open timeout"))},8000);
  ws.on("message",raw=>seen.push(JSON.parse(String(raw))));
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
 admin=new Pool(config("wave17_admin",adminPassword,"wave17-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave17_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave17-persistent-server"));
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
async function state(account,id){ return repo.progressionForAccount(account,id) }
function rewardState(s,earned){
 assert(s);assert.equal(s.level,1);assert.equal(s.xp,earned?30:0);assert.equal(s.coins,earned?6:0);
 assert.equal(s.inventory.sentinel_leaf,earned?1:undefined);assert.equal(Number(s.quests.grove_vigil||0),earned?1:0);
}
async function allReceipts(){
 return (await admin.query("SELECT mutation_id,character_id,kind,committed_revision,result FROM mutation_receipts ORDER BY mutation_id")).rows;
}
async function assertReceiptSet(aId,bId){
 const r=await allReceipts();assert.equal(r.length,2);
 assert.deepEqual(r.map(v=>v.character_id).sort(),[aId,bId].sort());assert(r.every(v=>v.kind==="server_reward"));
 for(const v of r){assert.equal(Number(v.result.xp),30);assert.equal(Number(v.result.coins),6);assert.equal(v.result.inventory.sentinel_leaf,1);assert.equal(v.result.quests.grove_vigil,1);assert.equal(String(v.result.revision),String(v.committed_revision))}
 return r;
}
async function closeAll(){
 // Release only our test transaction before closing sockets and pools.
 if(lock){try{await lock.query("ROLLBACK")}finally{lock.release();lock=null}}
 for(const c of clients)c.ws.terminate();clients=[];
 if(app){const old=app;app=null;await old.close()}
 if(repo){const old=repo;repo=null;pool=null;await old.close()}
 else if(pool){const old=pool;pool=null;await old.end()}
 if(admin){const old=admin;admin=null;await old.end()}
}
async function main(){
 await openDb(true);let url=await openApp();
 await assert.rejects(connect(url,"https://unrelated.example.test"),/HTTP 403/);
 const bad=await connect(url);bad.send(join("invalid","InvalidFrog","bow",{oidc_token:token("invalid",{aud:"wrong"})}));await bad.wait(err("unauthorized"),"invalid audience denied");assert(!bad.seen.some(p=>p.type==="welcome"));bad.ws.terminate();
 passed("Origin and invalid signed audience refused");
 const ad=await admitted(url,"wave17-combat-alpha","W17Hammer","hammer"),bd=await admitted(url,"wave17-combat-beta","W17Bow","bow");
 assert.deepEqual(ad.ready.characters,[]);assert.deepEqual(bd.ready.characters,[]);
 const a=ad.c,b=bd.c;
 const aId=await createChar(a,"W17Hammer","hammer"),bId=await createChar(b,"W17Bow","bow"),alt=await createChar(b,"W17Alt","blades");
 const aAccount=await repo.ensureActiveAccount(issuer,"wave17-combat-alpha"),bAccount=await repo.ensureActiveAccount(issuer,"wave17-combat-beta");
 rewardState((await select(a,aId)).state,false);rewardState((await select(b,bId)).state,false);
 passed("Two real signed owned character selections with fresh zero progression");
 b.send({type:"character_select",character_id:aId});await b.wait(err("character_not_found"),"cross-account");
 b.send({type:"save_put",base_revision:0,data:{level:100,coins:999999}});await b.wait(err("legacy_save_unavailable"),"forged archive");
 assert.equal((await admin.query("SELECT count(*) AS n FROM character_saves")).rows[0].n,"0");
 passed("Cross-account selection and forged local save denied");
 a.send({type:"party_invite",target_id:bd.peer});const invite=await b.wait(m=>m.type==="party_invite","party invite");
 b.send({type:"party_accept",invite_id:invite.invite_id});await a.wait(m=>m.type==="party_state"&&m.members.length===2,"party accepted");
 passed("Actual server-side two-character party");
 a.send({type:"encounter_strike",target_id:"grove_sentinel",damage:99999});await a.wait(err("invalid_encounter_action"),"forged strike");
 a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(err("encounter_out_of_range"),"out of range");
 assert.equal((await allReceipts()).length,0);
 passed("Forged damage and out-of-range hits refused with no receipt");
 a.send({type:"input",seq:1,dx:1,dz:0});await a.wait(m=>m.type==="position_ack"&&m.seq===1&&m.x>=1.5,"authoritative movement");
 a.send({type:"input",seq:2,dx:0,dz:0});const stop=await a.wait(m=>m.type==="position_ack"&&m.seq===2,"authoritative stop");
 const distance=Math.hypot(stop.x-5,stop.z-4);assert(distance<4.5&&distance>3.8);
 passed("Genuine server movement reaches strike range",{x:stop.x,z:stop.z,distance});
 const originalReward=repo.applyEarnedReward.bind(repo);
 repo.applyEarnedReward=args=>{if(args.quests?.grove_vigil===1)issued.push({...args});return originalReward(args)};
 const damage=[];
 for(let n=0;n<11;n++){
  if(n===10){
   lock=await admin.connect();await lock.query("BEGIN");
   lockPid=(await lock.query("SELECT pg_backend_pid() AS pid")).rows[0].pid;
   assert.equal((await lock.query("SELECT character_id FROM player_characters WHERE character_id=$1 FOR UPDATE",[aId])).rowCount,1);
  }
  const before=a.seen.filter(m=>m.type==="encounter_hit"&&m.id==="grove_sentinel").length;
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});
  const hit=await until(()=>a.seen.filter(m=>m.type==="encounter_hit"&&m.id==="grove_sentinel")[before],"hit "+n);
  assert.equal(hit.damage,Math.min(17,180-n*17));damage.push(hit.damage);
  if(n===0){a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(err("encounter_cooldown"),"cooldown");}
  if(n<10)await delay(1140);
 }
 assert.equal(damage.reduce((n,d)=>n+d,0),180);
 passed("Eleven server-derived, timed strikes defeat Sentinel; cooldown enforced",{damage,total:180});
 const blocked=await until(async()=>{
  const result=await admin.query("SELECT pid,wait_event_type,wait_event,pg_blocking_pids(pid) AS blockers FROM pg_stat_activity WHERE application_name='wave17-persistent-server' AND query LIKE 'SELECT revision,level,coins,xp FROM player_characters%FOR UPDATE' AND wait_event_type='Lock'");
  return result.rows.find(row=>row.blockers.includes(lockPid));
 },"actual PostgreSQL reward transaction blocked by our row lock");
 assert.equal(issued.length,1);assert.equal(issued[0].characterId,aId);assert.equal((await allReceipts()).length,0);
 passed("Genuine PostgreSQL transaction blocked at server reward row lock, no partial receipt",{wait_event_type:blocked.wait_event_type,wait_event:blocked.wait_event});
 rewardState((await select(b,alt)).state,false);
 assert(!b.seen.some(m=>m.type==="progression_reward"&&m.source==="grove_sentinel"));
 const beforeClose=new Promise(r=>b.ws.once("close",r));b.ws.terminate();await beforeClose;
 passed("Next recipient switches to alternate and disconnects during locked payout");
 const cd=await admitted(url,"wave17-combat-late","W17Late","bow"),c=cd.c;
 const cId=await createChar(c,"W17Late","bow"),cAccount=await repo.ensureActiveAccount(issuer,"wave17-combat-late");
 rewardState((await select(c,cId)).state,false);
 c.send({type:"character_select",character_id:bId});await c.wait(err("character_not_found"),"late cross-account select");
 assert.equal((await allReceipts()).length,0);
 passed("Late third account admitted without inherited encounter credit");
 await lock.query("COMMIT");lock.release();lock=null;
 const earned=await a.wait(m=>m.type==="progression_reward"&&m.source==="grove_sentinel","A earned reward");assert.deepEqual(earned.earned,{xp:30,coins:6,sentinel_leaf:1});
 await until(async()=> (await state(bAccount,bId)).inventory.sentinel_leaf===1,"B original reward committed");
 assert.deepEqual(issued.map(v=>v.characterId),[aId,bId]);assert.notEqual(issued[0].mutationId,issued[1].mutationId);
 rewardState(await state(aAccount,aId),true);rewardState(await state(bAccount,bId),true);
 rewardState(await state(bAccount,alt),false);rewardState(await state(cAccount,cId),false);
 assert(!b.seen.some(m=>m.type==="progression_reward"&&m.source==="grove_sentinel"));
 assert(!c.seen.some(m=>m.type==="progression_reward"&&m.source==="grove_sentinel"));
 const committed=await assertReceiptSet(aId,bId);
 passed("Completion-time roster paid exactly both original characters; alternate and late zero",{reward:{xp:30,coins:6,sentinel_leaf:1,grove_vigil:1},receipts:committed.length});
 a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(err("encounter_resting"),"resting replay");
 assert.deepEqual(await assertReceiptSet(aId,bId),committed);assert.equal(issued.length,2);
 passed("Resting encounter replay denied; no extra receipt");
 const dup=await Promise.all([originalReward(issued[0]),originalReward(issued[0]),originalReward(issued[1]),originalReward(issued[1])]);
 assert(dup.every(r=>r.duplicate===true));assert.deepEqual(await assertReceiptSet(aId,bId),committed);
 await assert.rejects(originalReward({...issued[1],characterId:alt}),/mutation_conflict/);
 await assert.rejects(originalReward({...issued[1],accountId:aAccount}),/character_not_found/);
 rewardState(await state(aAccount,aId),true);rewardState(await state(bAccount,bId),true);rewardState(await state(bAccount,alt),false);
 passed("Real PG concurrent same-receipt internal replay idempotent; cross-character/account conflicts denied",{duplicateResults:dup.length});
 const reconnect=await admitted(url,"wave17-combat-beta","W17Bow","bow");
 assert(reconnect.ready.characters.some(x=>x.character_id===bId));
 rewardState((await select(reconnect.c,bId)).state,true);
 passed("Actual signed reconnect restores original earned character instead of alternate");
 const storedBefore=await repo.characterForAccount(aAccount,aId);
 assert.equal(Number(storedBefore.pos_x),stop.x);assert.equal(Number(storedBefore.pos_z),stop.z);
 assert.equal((await admin.query("SELECT count(*) AS n FROM character_saves")).rows[0].n,"0");
 passed("Authoritative movement persisted and legacy archive table empty");
 await closeAll();
 // Restart exclusively the verified sandbox cluster; no system service or hosted endpoint.
 const ctl="/usr/lib/postgresql/16/bin/pg_ctl",data=path.join(fixture,"data");
 assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave17_realpg_authority_55496");
 const status=spawnSync(ctl,["-D",data,"status"],{encoding:"utf8"});assert.equal(status.status,0);
 const restart=spawnSync(ctl,["-D",data,"restart","-m","fast","-o","-h 127.0.0.1 -p "+port+" -k "+path.join(fixture,"socket"),"-l",path.join(fixture,"postgres.log")],{encoding:"utf8",timeout:30000});
 assert.equal(restart.status,0,"owned fixture restart failed: "+restart.stderr);
 await openDb(false);url=await openApp();
 const aNext=await admitted(url,"wave17-combat-alpha","W17Hammer","hammer"),bNext=await admitted(url,"wave17-combat-beta","W17Bow","bow");
 const aSel=await select(aNext.c,aId),bSel=await select(bNext.c,bId);
 rewardState(aSel.state,true);rewardState(bSel.state,true);
 assert.equal(aSel.selected.pos_x,stop.x);assert.equal(aSel.selected.pos_z,stop.z);
 rewardState(await state(bAccount,alt),false);rewardState(await state(cAccount,cId),false);
 assert.deepEqual(await assertReceiptSet(aId,bId),committed);assert.equal((await admin.query("SELECT count(*) AS n FROM character_saves")).rows[0].n,"0");
 passed("Actual PostgreSQL process and app restart restore both original identities, rewards, position, untouched ledger",{receipts:2,legacyRows:0});
 console.log("WAVE17_REALPG_AUTHORITY_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated loopback PostgreSQL16 + signed WebSocket, not browser or hosted",damage:180,receipts:2}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE17_REALPG_AUTHORITY_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
