"use strict";
// Explicit loopback PostgreSQL16 QA only. Never reads DATABASE_URL or hosted auth.
// Run via test/wave18_realpg_party_fixture.sh.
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
assert(["baseline","candidate","candidate2","candidate3","candidate4","baseline2","candidate5"].includes(runName));
const fixture = path.join(os.homedir(), "bellroot-wave18-realpg-authority-20261228-"+runName);
const port = runName==="baseline"?55518:runName==="candidate"?55528:runName==="candidate2"?55529:runName==="candidate3"?55530:runName==="candidate4"?55531:runName==="baseline2"?55532:55533, db = "wave18_realpg_authority";
assert.equal(process.platform, "linux", "fixture must run in isolated WSL/Linux");
assert.equal(process.env.BR_REALPG_FIXTURE, fixture);
assert.equal(fs.realpathSync(fixture), fixture);
assert.equal(fs.readFileSync(path.join(fixture,"OWNER_MARKER"),"utf8").trim(),"wave18_realpg_authority_"+port);
assert.equal(fs.readFileSync(path.join(fixture,"data","PG_VERSION"),"utf8").trim(),"16");
const adminPassword = process.env.BR_REALPG_ADMIN_PASSWORD;
const serverPassword = process.env.BR_REALPG_SERVER_PASSWORD;
assert.match(adminPassword || "", /^[a-f0-9]{40}$/);
assert.match(serverPassword || "", /^[a-f0-9]{40}$/);
assert.notEqual(adminPassword,serverPassword);
// Only local connection configuration. Do not let deployment environment leak into this fixture.
for (const key of Object.keys(process.env)) if (key.startsWith("BELLROOT_") || key === "DATABASE_URL") delete process.env[key];
const origin="https://wave18-realpg.example.test",issuer="https://wave18-issuer.example.test",audience="wave18-only";
process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
process.env.BELLROOT_ALLOWED_ORIGINS=origin;
process.env.NODE_ENV="test";
const signingKey=randomBytes(32).toString("hex");
const { privateKey, publicKey }=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"wave18",alg:"RS256",use:"sig"};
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
 admin=new Pool(config("wave18_admin",adminPassword,"wave18-qa-admin"));
 const ident=(await admin.query("SELECT current_database() AS db,current_user AS role,inet_server_port() AS port,inet_server_addr()::text AS addr,current_setting('server_version_num')::integer AS version")).rows[0];
 assert.equal(ident.db,db);assert.equal(ident.role,"wave18_admin");assert.equal(ident.port,port);assert.match(ident.addr,/^127\.0\.0\.1/);assert(ident.version>=160000&&ident.version<170000);
 if(initial){
  const m=await admin.connect();
  try{ assert.equal(await run({client:m}),16); assert.equal(await run({client:m}),16); }finally{m.release()}
 }
 pool=new Pool(config("bellroot_server",serverPassword,"wave18-persistent-server"));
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
 const aInfo=await admitted(url,"wave18-alpha","W18A","hammer");
 const bInfo=await admitted(url,"wave18-beta","W18B","bow");
 const cInfo=await admitted(url,"wave18-gamma","W18C","blades");
 const a=aInfo.c,b=bInfo.c,c=cInfo.c;
 const aId=await createChar(a,"W18A","hammer"), bId=await createChar(b,"W18B","bow"), alt=await createChar(b,"W18Alt","blades"), cId=await createChar(c,"W18C","blades");
 await select(a,aId);await select(b,bId);
 // A selected actor may not use a known account peer ID to invite a lobby.
 const aFrom=a.seen.length,cFrom=c.seen.length;
 a.send({type:"party_invite",target_id:cInfo.peer});
 if(runName==="baseline2")await waitNew(c,cFrom,p=>p.type==="party_invite","baseline lobby delivery");
 else await waitNew(a,aFrom,err("party_target_unavailable"),"lobby invite refusal");
 await delay(150);
 const unselectedRefused=a.seen.slice(aFrom).some(err("party_target_unavailable"));
 const lobbyReceived=c.seen.slice(cFrom).some(privatePartyPacket);
 console.log("LOBBY INVITE OBSERVATION",{refused:unselectedRefused,lobbyReceived});
 if(runName==="baseline2"){assert(!unselectedRefused&&lobbyReceived,"baseline must demonstrate real lobby invitation");await delay(4100);}
 else{assert(unselectedRefused,"unselected target was not refused");assert(!lobbyReceived,"unselected character received party invite");passed("Unselected signed lobby cannot receive party invitation");}
 await select(c,cId);
 a.send({type:"party_invite",target_id:bInfo.peer});
 const firstInvite=await b.wait(p=>p.type==="party_invite","B invite");
 b.send({type:"party_accept",invite_id:firstInvite.invite_id});
 await a.wait(p=>p.type==="party_state"&&p.members.length===2,"A+B party");
 passed("Two original selected characters consent and form a party");
 let from=a.seen.length;
 b.ws.terminate();
 await waitNew(a,from,p=>hasMember(p,bInfo.peer,false),"B held away");
 from=a.seen.length;
 const bReturn=await admitted(url,"wave18-beta","W18Lobby","bow");
 assert.equal(bReturn.peer,bInfo.peer);
 await delay(350);
 const returnLobbyReceived=bReturn.c.seen.some(privatePartyPacket),prematureOnline=a.seen.slice(from).some(p=>hasMember(p,bInfo.peer,true));
 console.log("RECONNECT OBSERVATION",{returnLobbyReceived,prematureOnline});
 if(runName==="baseline2"){assert(returnLobbyReceived&&prematureOnline,"baseline must demonstrate concrete resume leak");throw Error("Expected baseline: unselected lobby accepted invitation and prematurely restored private party roster");}
 assert(!returnLobbyReceived,"rejoining unselected lobby received private party state");
 assert(!prematureOnline,"lobby prematurely marked online");
 // Another fresh invite to a held peer would also bypass ownership.
 const heldInviteFrom=a.seen.length;
 a.send({type:"party_invite",target_id:bInfo.peer});
 await waitNew(a,heldInviteFrom,err("party_target_unavailable"),"held lobby invite refusal");
 assert(!bReturn.c.seen.some(privatePartyPacket),"held unselected lobby received a party packet");
 passed("Abnormal reconnect holds seat without party exposure before verified selection");
 from=a.seen.length;
 await select(bReturn.c,bId);
 const reunited=await waitNew(a,from,p=>hasMember(p,bInfo.peer,true),"verified B restored");
 assert.equal(reunited.members.find(x=>x.id===bInfo.peer).name,"W18B");
 const restored=await bReturn.c.wait(p=>hasMember(p,bInfo.peer,true),"same owned character receives roster");assert.equal(restored.members.length,2);
 passed("Original character selection restores exactly its party seat and real handle");
 from=a.seen.length;bReturn.c.ws.terminate();
 await waitNew(a,from,p=>hasMember(p,bInfo.peer,false),"B held again");
 const bAlt=await admitted(url,"wave18-beta","W18Alt","blades");
 await delay(180);
 assert(!bAlt.c.seen.some(privatePartyPacket),"alternate lobby exposed party");
 from=a.seen.length;await select(bAlt.c,alt);
 await waitNew(a,from,p=>p.type==="party_state"&&p.members.length===1,"alternate removes old seat");
 assert(!bAlt.c.seen.some(p=>p.type==="party_state"),"alternate received B's old roster");
 passed("Alternate character cannot inherit original's party");
 // A fresh invitation to Alt must die if Alt switches before accepting.
 await delay(4100);
 const altFrom=bAlt.c.seen.length;const aAltFrom=a.seen.length;
 a.send({type:"party_invite",target_id:bAlt.peer});
 await delay(400);console.log("ALT INVITE OUTCOME",JSON.stringify(a.seen.slice(aAltFrom).filter(p=>p.type==="error"||p.type==="party_invite_sent").map(p=>({type:p.type,code:p.code}))),JSON.stringify(bAlt.c.seen.slice(altFrom).filter(p=>p.type==="party_invite").map(p=>({type:p.type}))));
 const altInvite=await waitNew(bAlt.c,altFrom,p=>p.type==="party_invite","alt invite");
 await select(bAlt.c,bId);
 const refuseFrom=bAlt.c.seen.length;
 bAlt.c.send({type:"party_accept",invite_id:altInvite.invite_id});
 await waitNew(bAlt.c,refuseFrom,err("invalid_party_invite"),"stale invite refused after switch");
 passed("A pending invitation cannot follow a different character on the same account");
 // A different selected character may send a new explicit invitation.
 const bFresh=bAlt.c.seen.length;const cFresh=c.seen.length;
 assert.equal(c.ws.readyState,WebSocket.OPEN,"fresh inviter socket");
 assert.equal(bAlt.c.ws.readyState,WebSocket.OPEN,"fresh recipient socket");
 c.send({type:"party_invite",target_id:bAlt.peer});
 await delay(400);console.log("FRESH INVITE OUTCOME",JSON.stringify(c.seen.slice(cFresh).filter(p=>p.type==="error"||p.type==="party_invite_sent"||p.type==="qa_socket_closed").map(p=>({type:p.type,code:p.code}))),JSON.stringify(bAlt.c.seen.slice(bFresh).filter(p=>p.type==="party_invite"||p.type==="qa_socket_closed").map(p=>({type:p.type,code:p.code}))));
 const invite2=await waitNew(bAlt.c,bFresh,p=>p.type==="party_invite","fresh invitation");
 bAlt.c.send({type:"party_accept",invite_id:invite2.invite_id});
 await waitNew(bAlt.c,bFresh,p=>p.type==="party_state"&&p.members.length===2,"fresh accept");
 passed("Fresh explicit invite after selection still works");
 const counts=(await admin.query("SELECT (SELECT count(*) FROM player_accounts) AS accounts,(SELECT count(*) FROM player_characters) AS chars,(SELECT count(*) FROM mutation_receipts) AS receipts,(SELECT count(*) FROM character_saves) AS legacy")).rows[0];
 assert.deepEqual(counts,{accounts:"3",chars:"4",receipts:"0",legacy:"0"});
 passed("All four characters and original accounts retained, no progression or legacy writes");
 console.log("WAVE18_REALPG_PARTY_PASS",checkLog.length,JSON.stringify({checks:checkLog.map(x=>x.label),fixture:"isolated loopback PG16, signed WebSocket, not browser or hosted"}));
}
(async()=>{try{await main()}catch(e){console.error("WAVE18_REALPG_PARTY_FAIL",e.stack||e);process.exitCode=1}finally{await closeAll()}})();
