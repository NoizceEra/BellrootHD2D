"use strict";
// Local disposable data ONLY. Never run against actual accounts or hosted databases.
// BELLROOT_PERSISTENT_REALM_QA=1 node tools/online_test/persistent_realm_pg_qa.js exercise
// Restart the fixture cluster, dump/restore to a new fixture database, then verify.
// Explicit phase and database names intentionally prevent targeting a live database.
const assert = require("node:assert/strict"), fs = require("node:fs"), path = require("node:path");
const { generateKeyPairSync, sign, randomUUID } = require("node:crypto");
const { Pool, Client } = require("../../multiplayer/server/node_modules/pg");
const { WebSocket } = require("../../multiplayer/server/node_modules/ws");
const { run, migrations, matchesApplied } = require("../../multiplayer/server/migrate_world");
const { createWorldRepository } = require("../../multiplayer/server/world_repository");
const { createOidcVerifier } = require("../../multiplayer/server/oidc_verify");
const { createApp } = require("../../multiplayer/server/index");
const sleep = ms => new Promise(resolve=>setTimeout(resolve,ms));
const ORIGIN="https://realmqa.invalid", ISSUER="https://realmqa-fixture.invalid", AUDIENCE="realmqa";
const BASE="realmqa_lf", RESTORE="realmqa_restore", NEG="realmqa_negative", PORT=55491;
const compatibility = process.env.BELLROOT_REALMQA_MODE !== "persistent";
const phase=process.argv[2];
if(process.env.BELLROOT_PERSISTENT_REALM_QA!=="1" || !["exercise","verify","negative"].includes(phase) ||
 process.env.NODE_ENV==="production" || process.env.RENDER || process.env.VERCEL || process.env.RAILWAY_ENVIRONMENT)
 throw Error("Disposable realm QA only");
for(const k of ["BELLROOT_DATABASE_URL","DATABASE_URL","BELLROOT_OIDC_ISSUER","BELLROOT_OIDC_AUDIENCE","BELLROOT_OIDC_JWKS_URL"]) {
 if(process.env[k])throw Error("Refuse ambient service setting: "+k);
}
const db=phase==="negative"?NEG:(process.argv[3]||BASE);
if(![BASE,RESTORE,"realmqa_restore_persistent","realmqa_restore_v2_persistent",NEG].includes(db)|| (phase==="exercise"&&db!==BASE))throw Error("Fixture database only");
const connect=(user,database=db)=>({host:"127.0.0.1",port:PORT,user,database,connectionTimeoutMillis:5000,statement_timeout:12000});
const fixturePath=path.resolve(process.env.BELLROOT_REALMQA_RECEIPT||"realmqa-fixture-state.json");
let n=0;
async function assertFixture(admin){
 const row=(await admin.query("SELECT value FROM realmqa_fixture.marker")).rows;
 assert.deepEqual(row,[{value:"bellroot-realmqa-disposable-20261228"}],"disposable fixture marker");
}
function ok(label,condition=true){assert.ok(condition,label);console.log("PASS "+(++n)+" "+label)}
async function denied(client,sql,params=[]){await assert.rejects(client.query(sql,params),e=>["42501","0A000"].includes(e.code));}
async function role(user,database=db){const c=new Client(connect(user,database));await c.connect();return c}
const FOUNDATION={player_accounts:["SELECT","INSERT"],auth_identities:["SELECT","INSERT"],player_characters:["SELECT","INSERT","UPDATE"],character_inventory:["SELECT","INSERT","UPDATE","DELETE"],character_quests:["SELECT","INSERT","UPDATE","DELETE"],world_objects:["SELECT"],mutation_receipts:["SELECT","INSERT"]};
async function permissions(admin,application){
 const files=migrations(),actual=(await application.query("SELECT name,sha256 FROM public.bellroot_schema_migrations ORDER BY name")).rows;
 ok("exact canonical migration ledger count",actual.length===files.length);
 ok("all migration hashes match (only reviewed 001 equivalence)",files.every((f,i)=>actual[i].name===f.name&&matchesApplied(f,actual[i].sha256)));
 await denied(application,"SELECT * FROM public.bellroot_schema_migrations");ok("application cannot read ledger timestamps");
 await denied(application,"UPDATE public.bellroot_schema_migrations SET sha256='changed'");ok("application cannot rewrite ledger");
 await denied(application,"INSERT INTO public.bellroot_schema_migrations(name,sha256) VALUES('forged','forged')");ok("application cannot insert fake migrations");
 await denied(application,"DELETE FROM public.bellroot_schema_migrations");ok("application cannot erase ledger");
 const tables=(await admin.query("SELECT c.relname,c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON c.relnamespace=n.oid WHERE n.nspname='public' AND c.relkind='r' ORDER BY c.relname")).rows;
 ok("all "+tables.length+" migrated tables enforce RLS",tables.length>=27&&tables.every(t=>t.relrowsecurity));
 for(const [t,allow] of Object.entries(FOUNDATION)){
   const rights=[];for(const p of ["SELECT","INSERT","UPDATE","DELETE","TRUNCATE","REFERENCES","TRIGGER"])rights.push([p,(await application.query("SELECT has_table_privilege(current_user,$1,$2) AS yes",["public."+t,p])).rows[0].yes]);
   ok("least privilege "+t,rights.every(([p,yes])=>yes===allow.includes(p)));
 }
 for(const user of ["anon","authenticated"]){
  const browser=await role(user);
  try{
   for(const {relname} of tables){
    await denied(browser, "SELECT "+(relname==="bellroot_schema_migrations"?"name,sha256":"*")+" FROM public."+relname);
   }
   ok(user+" denied direct reads across "+tables.length+" tables");
   await denied(browser,"INSERT INTO player_accounts(account_id) VALUES($1)",[randomUUID()]);ok(user+" denied account insertion");
   await denied(browser,"UPDATE player_characters SET coins=9999999");ok(user+" denied wealth mutation");
  }finally{await browser.end()}
 }
}
function idp(){
 const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048}),jwk={...publicKey.export({format:"jwk"}),kid:"realmqa",alg:"RS256",use:"sig"};
 const verifier=createOidcVerifier({issuer:ISSUER,audience:AUDIENCE,jwksUrl:ISSUER+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
 const token=(sub,ttl=300)=>{const enc=o=>Buffer.from(JSON.stringify(o)).toString("base64url"),now=Math.floor(Date.now()/1000),body=enc({alg:"RS256",kid:"realmqa"})+"."+enc({iss:ISSUER,aud:AUDIENCE,sub,iat:now-10,exp:now+ttl});
  return body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url")};
 return {token,verifier};
}
async function socket(base,token,name){
 const ws=new WebSocket(base,{origin:ORIGIN}),messages=[];ws.on("message",raw=>messages.push(JSON.parse(String(raw))));
 await new Promise((resolve,reject)=>{ws.once("open",resolve);ws.once("error",reject)});
 const send=msg=>ws.send(JSON.stringify(msg));
 async function take(type,pred=()=>true){const end=Date.now()+12000;while(Date.now()<end){const i=messages.findIndex(m=>m.type===type&&pred(m));if(i>=0)return messages.splice(i,1)[0];await sleep(15)}throw Error("missing "+type+"; seen error codes "+messages.filter(m=>m.type==="error").map(m=>m.code).join(","))}
 send({type:"join",name,class_id:"bow",map:"chimecross",movement_protocol:"input_v1",social:true,economy:true,...(!compatibility?{realm_mode:"persistent_realm_v1"}:{}),...(token?{oidc_token:token}:{})});
 const close=()=>new Promise(resolve=>{if(ws.readyState===WebSocket.CLOSED)return resolve();ws.once("close",resolve);ws.close(1000)});
 return {ws,send,take,close};
}
async function start(repo,auth){
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";process.env.BELLROOT_REQUIRE_ACCOUNT="1";process.env.BELLROOT_ALLOWED_ORIGINS=ORIGIN;
 if(!compatibility)process.env.BELLROOT_PERSISTENT_REALM_ENABLED="1";
 const app=createApp({host:"127.0.0.1",port:0,signingKey:"isolated-realmqa-signing-key-uuid-1234",oidcVerifier:auth.verifier,worldRepository:repo,drainMs:0,...(!compatibility?{persistentRealm:true}:{})});
 const addr=await app.start();return {app,base:"ws://127.0.0.1:"+addr.port+"/world"};
}
async function enter(base,auth,subject,name,id){
 const c=await socket(base,auth.token(subject),name),welcome=await c.take("welcome"),account=await c.take("account_ready");
 let character=account.characters.find(x=>x.character_id===id);
 if(!id){
  c.send({type:"character_create",handle:name,calling:"bow"});
  character=(await c.take("character_created")).character;await sleep(1650);
 }
 assert(character);
 c.send({type:"character_select",character_id:character.character_id});
 const selected=await c.take("character_selected",x=>x.character.character_id===character.character_id);
 return {...c,id:welcome.id,character:selected.character};
}
async function readyStatus(base,expected){
 const url=base.replace(/^ws:/,"http:").replace(/\/world$/,"/ready"),end=Date.now()+12000;
 while(Date.now()<end){const res=await fetch(url),data=await res.json();
  if(res.status===expected){
   assert.deepEqual(data,{status:expected===200?"ready":"unavailable",mode:"persistent_realm_v1"});
   return;
  }
  await sleep(200);
 }
 throw Error("readiness did not reach "+expected);
}
async function noWelcome(base,token){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(base,{origin:ORIGIN}),t=setTimeout(()=>{ws.terminate();reject(Error("degraded socket not refused"))},7000);
  ws.on("open",()=>ws.send(JSON.stringify({type:"join",name:"QaDegraded",class_id:"bow",map:"chimecross",movement_protocol:"input_v1",realm_mode:"persistent_realm_v1",oidc_token:token})));
  ws.on("message",raw=>{if(JSON.parse(String(raw)).type==="welcome"){clearTimeout(t);ws.terminate();reject(Error("degraded realm admitted signed user"))}});
  ws.on("error",()=>{clearTimeout(t);resolve()});
  ws.on("close",()=>{clearTimeout(t);resolve()});
 });
}
async function waitClosed(c){
 const end=Date.now()+7000;while(Date.now()<end){if(c.ws.readyState===WebSocket.CLOSED)return;await sleep(50)}
 throw Error("degraded realm still connected");
}
async function readinessDrift(base,auth,admin,repo,clients,identity){
 await readyStatus(base,200);ok("actual HTTP /ready 200 with restricted PG and exact ledger");
 const ledger=(await admin.query("SELECT sha256 FROM public.bellroot_schema_migrations WHERE name='016_persistent_realm_access.sql'")).rows[0].sha256;
 try{
  await admin.query("UPDATE public.bellroot_schema_migrations SET sha256='fixture-corrupted' WHERE name='016_persistent_realm_access.sql'");
  await readyStatus(base,503);ok("actual corrupt migration digest closes /ready");
  await Promise.all(clients.filter(c=>c.ws.readyState===WebSocket.OPEN).map(waitClosed));ok("active sockets disconnected on schema drift");
  await noWelcome(base,auth.token(identity.sub));ok("signed join refused during degraded schema");
 }finally{await admin.query("UPDATE public.bellroot_schema_migrations SET sha256=$1 WHERE name='016_persistent_realm_access.sql'",[ledger])}
 await readyStatus(base,200);ok("exact ledger repair restores readiness");
 try{
  await admin.query("REVOKE SELECT(sha256) ON public.bellroot_schema_migrations FROM bellroot_server");
  await readyStatus(base,503);ok("actual revoked ledger column closes readiness");
  await noWelcome(base,auth.token(identity.sub));ok("signed join refused without ledger permission");
 }finally{await admin.query("GRANT SELECT(sha256) ON public.bellroot_schema_migrations TO bellroot_server")}
 await readyStatus(base,200);ok("least grant repair restores readiness");
 // Additional actual catalog drift, not a mocked readiness result.
 const cases=[
  ["server schema CREATE","GRANT CREATE ON SCHEMA public TO bellroot_server","REVOKE CREATE ON SCHEMA public FROM bellroot_server"],
  ["browser membership","GRANT bellroot_server TO anon","REVOKE bellroot_server FROM anon"],
  ["browser column ACL","GRANT SELECT(level) ON public.player_characters TO anon","REVOKE SELECT(level) ON public.player_characters FROM anon"],
  ["server ledger column write ACL","GRANT UPDATE(sha256) ON public.bellroot_schema_migrations TO bellroot_server","REVOKE UPDATE(sha256) ON public.bellroot_schema_migrations FROM bellroot_server"]
 ];
 for(const [label,grant,revoke] of cases){
  try{
   await admin.query(grant);
   await readyStatus(base,503);ok("real privilege drift closes readiness: "+label);
   await noWelcome(base,auth.token(identity.sub));ok("signed join blocked on "+label);
  }finally{await admin.query(revoke)}
  await readyStatus(base,200);ok("exact privilege repair restores readiness: "+label);
 }
 const c=await enter(base,auth,identity.sub,identity.name,identity.id);clients.push(c);
 ok("rejoined durable character after actual readiness loss and recovery",c.character.character_id===identity.id);
}
async function negative(){
 const a=await role("qa_admin");try{await assertFixture(a);
  const files=migrations();assert.equal(files.at(-1).name,"016_persistent_realm_access.sql");
  await run({client:a,files:files.slice(0,-1)});
  await a.query("CREATE POLICY unexpected_qa_policy ON public.player_accounts FOR SELECT TO anon USING (true)");
  await assert.rejects(run({client:a}),/Unexpected foundation policy/);
  ok("unexpected foundation policy refuses 016, transaction rolled back");
  ok("ledger remains exactly 15 prior migrations",(await a.query("SELECT count(*)::int AS n FROM bellroot_schema_migrations")).rows[0].n===15);
  ok("negative test preserved existing policy",(await a.query("SELECT count(*)::int AS n FROM pg_policies WHERE policyname='unexpected_qa_policy'")).rows[0].n===1);
 }finally{await a.end()}
}
async function main(){
 if(phase==="negative")return negative();
 const admin=await role("qa_admin"),application=await role("bellroot_server");
 const pool=new Pool({...connect("bellroot_server"),max:6});
 const repo=createWorldRepository(pool,{saveRules:{mode:"enforce",importUntil:null}});
 const auth=idp(),clients=[];
 let instance;
 try{
  await assertFixture(admin);
  const hasLedger=(await admin.query("SELECT to_regclass('public.bellroot_schema_migrations') IS NOT NULL AS ok")).rows[0].ok;
  if(!hasLedger){assert.equal(phase,"exercise");await run({client:admin});}
  const initial=(await admin.query("SELECT name,sha256,applied_at FROM public.bellroot_schema_migrations ORDER BY name")).rows;
  await run({client:admin});
  assert.deepEqual((await admin.query("SELECT name,sha256,applied_at FROM public.bellroot_schema_migrations ORDER BY name")).rows,initial);
  ok("idempotent migration leaves exact existing ledger unchanged");
  await permissions(admin,application);
  instance=await start(repo,auth);const base=instance.base;
  if(phase==="exercise"){
   const guest=await socket(base,null,"GuestQA");clients.push(guest);
   ok("anonymous socket refused",(await guest.take("error")).code==="account_required");
   const forged=await socket(base,auth.token("forged").slice(0,-8)+"aaaaaaaa","ForgeQA");clients.push(forged);
   ok("forged signed token refused",(await forged.take("error")).code==="unauthorized");
   const nonce=randomUUID().replaceAll("-","").slice(0,8),aSub="qa-a-"+nonce,bSub="qa-b-"+nonce,aName="QaA"+nonce,bName="QaB"+nonce;
   let a=await enter(base,auth,aSub,aName),b=await enter(base,auth,bSub,bName);clients.push(a,b);
   ok("two independent signed OIDC identities created distinct characters",a.character.character_id!==b.character.character_id);
   await a.take("player_join",x=>x.player.id===b.id);ok("two real WS clients share Chimecross");
   const before={x:Number(b.character.pos_x),z:Number(b.character.pos_z)};
   b.send({type:"input",seq:1,dx:1,dz:0});
   const ack=await b.take("position_ack",x=>x.seq===1 && Math.abs(x.x-before.x)>.01);
   const observed=await a.take("player_move",x=>x.id===b.id&&Math.abs(x.x-before.x)>.01);
   b.send({type:"input",seq:2,dx:0,dz:0});
   const stopped=await b.take("position_ack",x=>x.seq===2);
   ok("authoritative movement and peer visibility",ack.x>before.x&&observed.x>before.x&&stopped.x>=ack.x);
   a.send({type:"party_invite",target_id:b.id});const iv=await b.take("party_invite");b.send({type:"party_accept",invite_id:iv.invite_id});
   await a.take("party_state",x=>x.members?.length===2);ok("two signed players formed party");
   const aid=await repo.ensureAccount(ISSUER,aSub),bid=await repo.ensureAccount(ISSUER,bSub);
   ok("cross-account character read refused",await repo.characterForAccount(bid,a.character.character_id)===null);
   ok("cross-account progression refused",await repo.progressionForAccount(bid,a.character.character_id)===null);
   const forgedSave=JSON.stringify({class:"bow",level:99,xp:0,flags:{coins:9500000,bag:{sentinel_leaf:99999},bank_chimes:1}});
   const beforeLedger=await repo.progressionForAccount(aid,a.character.character_id);
   a.send({type:"save_put",data:forgedSave,base_revision:0});
   if(compatibility){
    await a.take("save_ok");ok("legacy compatibility accepts unverified first checkpoint, NOT realm authority");
    const archived=await repo.getSave(aid,a.character.character_id);
    ok("legacy checkpoint is separate private blob",archived.data===forgedSave);
   }else{
    const deniedSave=await a.take("error");ok("persistent realm refuses legacy save payload",deniedSave.code==="legacy_save_unavailable");
    ok("persistent realm did not create checkpoint",await repo.getSave(aid,a.character.character_id)===null);
   }
   const afterLedger=await repo.progressionForAccount(aid,a.character.character_id);
   ok("forged checkpoint cannot seed online level, coins, inventory or quests",afterLedger.level===beforeLedger.level&&afterLedger.coins===beforeLedger.coins&&JSON.stringify(afterLedger.inventory)===JSON.stringify(beforeLedger.inventory)&&JSON.stringify(afterLedger.quests)===JSON.stringify(beforeLedger.quests));
   const req={accountId:aid,characterId:a.character.character_id,mutationId:randomUUID(),coins:7,xp:9,items:{sentinel_leaf:1},quests:{grove_vigil:1}};
   const pair=await Promise.all([repo.applyEarnedReward(req),repo.applyEarnedReward(req)]);
   ok("real PG concurrent server-issued reward idempotent",pair.filter(r=>r.duplicate).length===1);
   const earned=await repo.progressionForAccount(aid,a.character.character_id);
   ok("exact earned ledger increment",earned.coins===beforeLedger.coins+7&&earned.xp===beforeLedger.xp+9&&earned.inventory.sentinel_leaf===(beforeLedger.inventory.sentinel_leaf||0)+1);
   await b.close();await sleep(1200);
   const savedPos=await repo.characterForAccount(bid,b.character.character_id);
   ok("disconnect persisted actual moved position",Number(savedPos.pos_x)>before.x&&Math.abs(Number(savedPos.pos_x)-stopped.x)<.25);
   const b2=await enter(base,auth,bSub,bName,b.character.character_id);clients.push(b2);
   ok("rejoin restores selected server position",Math.abs(Number(b2.character.pos_x)-Number(savedPos.pos_x))<.001);
   fs.writeFileSync(fixturePath,JSON.stringify({aSub,aName,aid,aId:a.character.character_id,bSub,bName,bid,bId:b.character.character_id,earned,savedPos,forgedSave,compatibility},null,2));
   ok("wrote synthetic restart/restore fixture receipt");
   if(!compatibility)await readinessDrift(base,auth,admin,repo,clients,{sub:bSub,name:bName,id:b.character.character_id});
  }else{
   const state=JSON.parse(fs.readFileSync(fixturePath,"utf8"));
   ok("fixture mode unchanged",state.compatibility===compatibility);
   const a=await enter(base,auth,state.aSub,state.aName,state.aId),b=await enter(base,auth,state.bSub,state.bName,state.bId);clients.push(a,b);
   ok("same two identities recovered after new server process",a.character.character_id===state.aId&&b.character.character_id===state.bId);
   const earned=await repo.progressionForAccount(state.aid,state.aId);
   ok("exact earned XP/coins/inventory/quests survived restart/restore",earned.level===state.earned.level&&earned.xp===state.earned.xp&&earned.coins===state.earned.coins&&JSON.stringify(earned.inventory)===JSON.stringify(state.earned.inventory)&&JSON.stringify(earned.quests)===JSON.stringify(state.earned.quests));
   ok("position survived restart/restore",Number(b.character.pos_x)===Number(state.savedPos.pos_x)&&Number(b.character.pos_z)===Number(state.savedPos.pos_z));
   const checkpoint=await repo.getSave(state.aid,state.aId);
   ok("archive separation survived restart/restore",compatibility?checkpoint.data===state.forgedSave:checkpoint===null);
  }
 }finally{
  for(const c of clients)c.ws.terminate();
  if(instance)await instance.app.close();
  await repo.close();await application.end();await admin.end();
 }
}
main().then(()=>console.log("REALM_PG_QA_PASS",phase,db,compatibility?"compatibility":"persistent",n)).catch(e=>{console.error("REALM_PG_QA_FAIL",e.message,e.stack);process.exitCode=1});
