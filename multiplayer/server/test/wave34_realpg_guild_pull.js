"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave34_realpg_guild_pull_fixture.sh.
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
assert(["baseline","candidate"].includes(runName));
const fixture = path.join(path.resolve(process.env.BR_REALPG_ROOT || os.homedir()), "bellroot-wave34-realpg-guild-pull-20270101-"+runName);
const port = runName==="baseline"?55791:55792, db = "wave34_realpg_guild_pull";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave34_realpg_guild_pull_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave34-realpg.example.test",issuer="https://wave34-issuer.example.test",audience="wave34-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave34",alg:"RS256",use:"sig"};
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
 admin=new Pool(config("wave34_admin",adminPassword,"wave34-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave34_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave34-persistent-server"));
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
 const baseline=runName==="baseline", outcomes=[];
 await openDb(true);
 const url=await openApp();
 const ai=await admitted(url,"wave34-a","W34A","hammer"),bi=await admitted(url,"wave34-b","W34B","bow");
 const a=ai.c,b=bi.c,ac=await createChar(a,"W34A","hammer"),bc=await createChar(b,"W34B","bow");
 await select(a,ac);await select(b,bc);
 const aa=await repo.ensureActiveAccount(issuer,"wave34-a"),ba=await repo.ensureActiveAccount(issuer,"wave34-b");
 async function action(c,action,msg){
  const f=c.seen.length;c.send({type:"social_action",action,...msg});
  const response=await waitNew(c,f,m=>m.type==="error"||m.type==="qa_socket_closed"||m.type==="social_notice"&&m.notice==="Social records updated.",action+" ack");
  assert.equal(response.type,"social_notice",action+" "+JSON.stringify(response));
  await delay(800);return c.seen.slice(f).find(m=>m.type==="social_state");
 }
 function row(m,type){
  const member=(type==="guild_presence"?m.members:m.guild?.members)?.find(x=>x.handle==="W34A");
  assert(member,"guild member row");assert(!JSON.stringify(member).includes(aa));return member;
 }
 async function pull(type){
  const f=b.seen.length;b.send({type});
  const packet=await waitNew(b,f,m=>m.type==="error"||m.type==="qa_socket_closed"||m.type===(type==="social_get"?"social_state":type),type);
  assert.equal(packet.type,type==="social_get"?"social_state":type,JSON.stringify(packet));await delay(800);return row(packet,type);
 }
 await delay(850);
 const created=await action(a,"guild_create",{name:"Wave34 Grove"});
 const guild=created.guild.guild_id;assert(guild);await action(a,"guild_invite",{handle:"W34B"});await action(b,"guild_accept",{guild_id:guild});
 assert.equal((await pull("guild_presence")).online,true);
 assert.equal((await pull("social_get")).online,true);
 passed("Ordinary signed guild create, invite, acceptance and both visible pulls");
 const original=repo.social.guildRoster;
 async function race(type,{disconnect=false}={}){
  let release,entered,claimed=false;
  const reached=new Promise(r=>entered=r),held=new Promise(r=>release=r);
  // Pause only the viewer's real repository response after PostgreSQL
  // returned a visible row. No fake policy data or application mutation.
  repo.social.guildRoster=async(account)=>{
   const roster=await original(account);
   if(account===ba&&!claimed){
    claimed=true;assert.equal(roster.members.find(r=>r.account_id===aa).show_presence,true);
    entered();await held;
   }
   return roster;
  };
  const from=b.seen.length;b.send({type});
  try{
   await Promise.race([reached,delay(10000).then(()=>{if(!claimed)throw Error("no real roster query reached")})]);
   await action(a,"privacy",{enabled:false});
   assert.equal((await admin.query("SELECT show_presence FROM social_preferences WHERE account_id=$1",[aa])).rows[0].show_presence,false);
   if(disconnect){a.ws.terminate();await delay(1200);}
  }finally{release();repo.social.guildRoster=original}
  const response=await waitNew(b,from,m=>m.type==="error"||m.type==="qa_socket_closed"||m.type===(type==="social_get"?"social_state":type),"late "+type);
  assert.equal(response.type,type==="social_get"?"social_state":type,JSON.stringify(response));
  const member=row(response,type);console.log("STALE_GUILD_PULL",JSON.stringify({type,disconnect,member}));
  outcomes.push({type,disconnect,online:member.online,last_seen:member.last_seen});
  if(baseline){if(disconnect){assert.equal(member.online,false);assert(member.last_seen>0,"baseline discloses last seen after Hide")}else assert.equal(member.online,true)}
  else{assert.equal(member.online,false);assert.equal(member.last_seen,null);passed("Committed Hide defeats stale guild pull",{type,disconnect,member});}
  await delay(850);
  if(!disconnect) {
   const fresh=await pull(type);assert.equal(fresh.online,false);assert.equal(fresh.last_seen,null);
   await action(a,"privacy",{enabled:true});assert.equal((await pull(type)).online,true);
   passed("Explicit Show restores normal visibility",{type});
  }
 }
 await race("guild_presence");
 await race("social_get");
 await race("guild_presence",{disconnect:true});
 const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) accounts,(SELECT count(*) FROM player_characters) chars,(SELECT count(*) FROM mutation_receipts) receipts,(SELECT count(*) FROM character_saves) legacy,(SELECT count(*) FROM player_characters WHERE xp<>0 OR coins<>0) changed")).rows[0];
 assert.deepEqual(counts,{accounts:"2",chars:"2",receipts:"0",legacy:"0",changed:"0"});
 passed("No reward, legacy save or progression mutation");
 if(baseline){assert.equal(outcomes.length,3);throw Error("Expected exact baseline guild privacy defects observed");}
}
main().then(()=>console.log("RESULT",JSON.stringify({passed:checkLog.length}))).catch(e=>{console.error("FAIL",e.stack);process.exitCode=1}).finally(closeAll);
