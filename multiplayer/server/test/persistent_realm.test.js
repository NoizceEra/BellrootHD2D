"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {generateKeyPairSync,sign}=require("node:crypto");
const fs=require("node:fs"),path=require("node:path");
const {WebSocket}=require("ws");
const {newDb,DataType}=require("pg-mem");
const {createApp}=require("../index");
const {createOidcVerifier}=require("../oidc_verify");
const {createWorldRepository}=require("../world_repository");
const {MODE,ACCESS,probePostgres}=require("../persistent_realm");
const {migrations}=require("../migrate_world");
const origin="https://realm-fixture.example.test",issuer="https://issuer.example.test",audience="bellroot-fixture";
const signingKey="isolated-realm-fixture-signing-key-32bytes";
const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"fixture",alg:"RS256",use:"sig"};
function token(subject="alpha",extra={}){
 const now=Math.floor(Date.now()/1000),encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
 const data=encode({alg:"RS256",kid:jwk.kid})+"."+encode({iss:issuer,aud:audience,sub:subject,iat:now,exp:now+600,...extra});
 return data+"."+sign("RSA-SHA256",Buffer.from(data),privateKey).toString("base64url");
}
function verifier(good=true){
 return createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",fetcher:async()=>({ok:good,text:async()=>JSON.stringify({keys:[jwk]})})});
}
function fakeDatabase(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.none(fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,""));
 const {Pool}=db.adapters.createPg(),pool=new Pool(),repo=createWorldRepository(pool);
 // Catalog SQL is independently exercised against disposable real PG;
 // this transport fixture controls *only* readiness to simulate outages.
 let ready=true,probes=0;
 repo.probePersistentRealm=async()=>{probes++;return ready};
 // This pg-mem fixture intentionally has only the foundation migration.
 // Explicitly model the already-probed empty moderation policy; actual
 // social tables/locks and strict admission are covered by real PG16 QA.
 repo.social.ready=async()=>true;
 repo.social.showPresence=async()=>true;
 repo.social.blockedBy=async()=>new Set();
 repo.social.mutedAccounts=async()=>new Set();
 repo.social.blockedAccounts=async()=>new Set();
 return {repo,pool,setReady(v){ready=v},probes:()=>probes};
}
const delay=ms=>new Promise(r=>setTimeout(r,ms));
async function until(fn,timeout=5000){
 const limit=Date.now()+timeout;
 do{const value=await fn();if(value)return value;await delay(15)}while(Date.now()<limit);
 throw Error("timed out awaiting fixture state");
}
async function withEnv(run){
 const changes={BELLROOT_PUBLIC_WORLD_ENABLED:"true",BELLROOT_ALLOWED_ORIGINS:origin,BELLROOT_DATABASE_URL:undefined,DATABASE_URL:undefined,
  BELLROOT_OIDC_ISSUER:undefined,BELLROOT_OIDC_AUDIENCE:undefined,BELLROOT_OIDC_JWKS_URL:undefined,BELLROOT_REQUIRE_ACCOUNT:undefined};
 const prior=Object.fromEntries(Object.keys(changes).map(k=>[k,process.env[k]]));
 for(const [k,v] of Object.entries(changes))if(v===undefined)delete process.env[k];else process.env[k]=v;
 try{return await run()}finally{for(const [k,v] of Object.entries(prior))if(v===undefined)delete process.env[k];else process.env[k]=v}
}
async function appFor(repo,overrides={}){
 const app=createApp({port:0,host:"127.0.0.1",persistentRealm:true,signingKey,oidcVerifier:verifier(),worldRepository:repo,...overrides});
 const endpoint="127.0.0.1:"+(await app.start()).port;
 return {app,url:"ws://"+endpoint+"/world",http:"http://"+endpoint};
}
async function status(http){
 const response=await fetch(http+"/ready");
 return [response.status,await response.json()];
}
function open(url,sendOrigin=origin){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,{origin:sendOrigin});
  const seen=[];ws.on("message",raw=>seen.push(JSON.parse(String(raw))));
  ws.once("open",()=>resolve({ws,seen,send:m=>ws.send(JSON.stringify(m)),wait:p=>until(()=>seen.find(p))}));
  ws.once("unexpected-response",(_,res)=>{res.resume();ws.terminate();reject(Error("HTTP "+res.statusCode))});
  ws.on("error",reject);
 });
}
const join=(oidc_token=token(),extra={})=>({type:"join",realm_mode:MODE,name:"AlphaFrog",class_id:"bow",map:"chimecross",oidc_token,...extra});
const err=(code)=>p=>p.type==="error"&&p.code===code;
test("strict missing URL/repository, verifier, signing, issuer, and origin never admit or claim ready; legacy remains available",()=>withEnv(async()=>{
 const {repo}=fakeDatabase();
 try{
  for(const [repository,options] of [[null,{}],[repo,{oidcVerifier:null}],[repo,{signingKey:""}],[repo,{oidcVerifier:verifier(false)}]]){
   const {app,url,http}=await appFor(repository,options);
   try{
    assert.deepEqual(await status(http),[503,{status:"unavailable",mode:MODE}]);
    assert.equal((await fetch(http+"/health")).status,200);
    await assert.rejects(open(url),/HTTP 503/);
   }finally{await app.close()}
  }
  delete process.env.BELLROOT_ALLOWED_ORIGINS;
  const absent=await appFor(repo);
  try{assert.equal((await status(absent.http))[0],503);await assert.rejects(open(absent.url),/HTTP 503/)}finally{await absent.app.close()}
  process.env.BELLROOT_ALLOWED_ORIGINS=origin;
  const legacy=await appFor(null,{persistentRealm:false});
  let c;
  try{
   assert.equal((await fetch(legacy.http+"/ready")).status,404);
   c=await open(legacy.url);
   c.send(join());await c.wait(err("realm_unavailable"));
   c.send({type:"join",name:"Visitor",class_id:"bow"});
   assert.equal((await c.wait(p=>p.type==="welcome")).realm_mode,undefined);
  }finally{c?.ws.terminate();await legacy.app.close()}
 }finally{await repo.close()}
}));
test("signed admission, exact mode, ownership, starter profile, durable-server movement and legacy/trade refusal",()=>withEnv(async()=>{
 const {repo,pool}=fakeDatabase();
 let {app,url,http}=await appFor(repo),alpha,beta;
 try{
  assert.deepEqual(await status(http),[200,{status:"ready",mode:MODE}]);
  await assert.rejects(open(url,"https://other.example.test"),/HTTP 403/);
  alpha=await open(url);
  alpha.send({...join(),realm_mode:undefined});await alpha.wait(err("realm_mode_required"));
  alpha.send(join(undefined,{oidc_token:undefined}));await alpha.wait(err("account_required"));
  alpha.send(join(token("alpha",{aud:"bad"})));await alpha.wait(err("unauthorized"));
  alpha.send(join(token("alpha",{exp:Math.floor(Date.now()/1000)-10})));await alpha.wait(p=>err("unauthorized")(p)&&alpha.seen.filter(err("unauthorized")).length===2);
  alpha.send(join(token("alpha"),{save_peek:true}));await alpha.wait(err("legacy_save_unavailable"));
  alpha.send(join(token("alpha"),{map:"lebellia"}));await alpha.wait(err("realm_region_unavailable"));
  assert(!alpha.seen.some(p=>p.type==="welcome"));
  alpha.send(join());const welcome=await alpha.wait(p=>p.type==="welcome");
  assert.equal(welcome.realm_mode,MODE);assert.equal(welcome.movement_protocol,"input_v1");
  assert(welcome.features.includes(MODE));assert(!welcome.guest_session);
  assert(!welcome.features.includes("cloud_save_v1"));assert(!welcome.features.includes("trade_v1"));
  assert.deepEqual((await alpha.wait(p=>p.type==="account_ready")).characters,[]);
  alpha.send({type:"unknown_future_action"});await alpha.wait(err("character_selection_required"));
  alpha.send({type:"character_create",handle:"RealmFrog",calling:"bow"});
  const id=(await alpha.wait(p=>p.type==="character_created")).character.character_id;
  alpha.send({type:"character_select",character_id:id});
  await alpha.wait(p=>p.type==="character_selected");
  const state=await alpha.wait(p=>p.type==="progression_state");
  assert.equal(state.scope,"verified_character");assert.equal(state.level,1);assert.equal(state.coins,0);
  alpha.send({type:"save_put",base_revision:0,data:{level:100,coins:999999}});
  await alpha.wait(p=>err("legacy_save_unavailable")(p)&&alpha.seen.filter(err("legacy_save_unavailable")).length>=2);
  alpha.send({type:"trade_open",target_id:"bogus"});await alpha.wait(err("realm_feature_unavailable"));
  alpha.send({type:"input",seq:1,dx:1,dz:0});
  await alpha.wait(p=>p.type==="position_ack"&&p.seq===1&&p.x>0.05);
  alpha.send({type:"input",seq:2,dx:0,dz:0});
  const pos=await alpha.wait(p=>p.type==="position_ack"&&p.seq===2);
  assert(pos.x<2);
  beta=await open(url);
  beta.send(join(token("beta"),{name:"BetaFrog"}));
  await beta.wait(p=>p.type==="account_ready");
  beta.send({type:"character_select",character_id:id});await beta.wait(err("character_not_found"));
  alpha.ws.terminate();beta.ws.terminate();await app.close();app=null;
  const accountId=await repo.ensureActiveAccount(issuer,"alpha");
  const stored=await repo.characterForAccount(accountId,id);
  assert.equal(Number(stored.pos_x),pos.x);
  const next=await appFor(repo);app=next.app;url=next.url;
  alpha=await open(url);alpha.send(join());
  const same=await alpha.wait(p=>p.type==="account_ready");
  assert.equal(same.characters[0].character_id,id);
  alpha.send({type:"character_select",character_id:id});
  assert.equal((await alpha.wait(p=>p.type==="character_selected")).character.pos_x,pos.x);
  await pool.query("UPDATE player_accounts SET status='suspended' WHERE account_id=$1",[accountId]);
  alpha.ws.terminate();
  await delay(100);
  alpha=await open(url);alpha.send(join());await alpha.wait(err("unauthorized"));
  assert(!alpha.seen.some(p=>p.type==="welcome"));
 }finally{alpha?.ws.terminate();beta?.ws.terminate();if(app)await app.close();await repo.close()}
}));
test("failed probe drops current peer, refuses joins, and recovers only after fresh success",()=>withEnv(async()=>{
 const f=fakeDatabase(),{app,url,http}=await appFor(f.repo);
 let c;
 try{
  c=await open(url);c.send(join());await c.wait(p=>p.type==="account_ready");
  const lost=new Promise(r=>c.ws.once("close",r));f.setReady(false);
  await lost;assert.equal((await status(http))[0],503);
  await assert.rejects(open(url),/HTTP 503/);
  f.setReady(true);
  await until(async()=>((await status(http))[0]===200));
  c=await open(url);c.send(join());await c.wait(p=>p.type==="account_ready");
  assert(f.probes()>=3);
 }finally{c?.ws.terminate();await app.close();await f.repo.close()}
}));
test("catalog readiness exact table/role/policy/ledger grants and hashes fail closed",async()=>{
 function fixture(edit){
  const names=[...Object.keys(ACCESS),"bellroot_schema_migrations"],privs=["SELECT","INSERT","UPDATE","DELETE","TRUNCATE","REFERENCES","TRIGGER"];
  const records={
   role:[{name:"bellroot_server",rolsuper:false,rolbypassrls:false,rolcreaterole:false,rolcreatedb:false,rolreplication:false,schema_create:false,elevated_membership:false}],
   tables:names.map(name=>({name,rls:true,owner:false,...Object.fromEntries(privs.map(p=>[p,(ACCESS[name]||[]).includes(p)])),...Object.fromEntries(["SELECT","INSERT","UPDATE","REFERENCES"].map(p=>["column_"+p.toLowerCase(),(ACCESS[name]||[]).includes(p)||name==="bellroot_schema_migrations"&&p==="SELECT"]))})),
   leaked:[],
   policies:names.map(name=>({name,policyname:name==="bellroot_schema_migrations"?"ledger_readiness":"server_all",roles:"{bellroot_server}",cmd:name==="bellroot_schema_migrations"?"SELECT":"ALL",qual:"true",with_check:name==="bellroot_schema_migrations"?null:"true",permissive:"PERMISSIVE"})),
   ledgerAccess:[{name:true,digest:true,applied_at:false}],
   ledger:migrations().map(({name,sha256})=>({name,sha256}))
  };
  edit?.(records);
  return {query:async({text})=>({rows:text.startsWith("WITH protected_tables")?records.leaked:text.includes("FROM pg_roles")?records.role:text.includes("FROM pg_class")?records.tables:text.includes("FROM pg_policies")?records.policies:text.includes("has_column_privilege")?records.ledgerAccess:records.ledger})};
 }
 assert.equal(await probePostgres(fixture()),true);
 for(const edit of [
  x=>x.role[0].rolbypassrls=true,x=>x.role[0].schema_create=true,x=>x.role[0].elevated_membership=true,x=>x.leaked.push({exists:1}),x=>x.tables.at(-1).column_update=true,x=>x.role[0].name="postgres",x=>x.tables.pop(),
  x=>x.tables[0].rls=false,x=>x.tables[0].owner=true,x=>x.tables[0].TRUNCATE=true,
  x=>x.tables.find(t=>t.name==="player_characters").UPDATE=false,x=>x.policies.pop(),
  x=>x.policies[0].roles="{public}",x=>x.ledgerAccess[0].applied_at=true,
  x=>x.ledger.pop(),x=>x.ledger[0].sha256="bad",x=>x.ledger.push({name:"999_extra.sql",sha256:"bad"})
 ])assert.equal(await probePostgres(fixture(edit)),false);
});
test("concurrent stalled probes time out once; late completion cannot advertise readiness",()=>withEnv(async()=>{
 const f=fakeDatabase();
 let release,count=0;
 f.repo.probePersistentRealm=()=>{count++;return new Promise(r=>{release=r})};
 const {app,url,http}=await appFor(f.repo);
 try{
  const start=Date.now(),answers=await Promise.all([status(http),status(http),status(http)]);
  assert(answers.every(a=>a[0]===503),"a stalled database must deny every waiter");
  assert(Date.now()-start<4000,"readiness response must be bounded");
  assert.equal(count,1,"in-flight work is coalesced across health requests");
  await assert.rejects(open(url),/HTTP 503/);
  assert.equal(count,1,"timed out raw work stays single-flight until settled");
  // A stale success cannot reopen admission after timeout; only a new probe.
  f.repo.probePersistentRealm=async()=>{count++;return true};
  release(true);
  await delay(50);
  assert.equal((await status(http))[0],503);
  await until(async()=>(await status(http))[0]===200);
  assert.equal(count,2);
 }finally{release?.(false);await app.close();await f.repo.close()}
}));

test("persistent Sentinel: signed party earn normal loot, character switch during DB payout is isolated, late join and forged or replayed hits cannot mint",()=>withEnv(async()=>{
 const f=fakeDatabase(),repo=f.repo;
 const originalReward=repo.applyEarnedReward.bind(repo),issued=[];
 let blocked=false,releaseFirst,observeFirst;
 const release=new Promise(r=>releaseFirst=r),firstReached=new Promise(r=>observeFirst=r);
 repo.applyEarnedReward=async args=>{
  if(args.quests?.grove_vigil===1){
   issued.push({accountId:args.accountId,characterId:args.characterId,mutationId:args.mutationId});
   if(!blocked){blocked=true;observeFirst();await release}
  }
  return originalReward(args);
 };
 const {app,url}=await appFor(repo);let a,b,c;
 async function select(client,subject,handle,calling){
  client.send(join(token(subject),{name:handle,class_id:calling}));const welcome=await client.wait(m=>m.type==="welcome");
  await client.wait(m=>m.type==="account_ready");
  client.send({type:"character_create",handle,calling});
  const id=(await client.wait(m=>m.type==="character_created"&&m.character.handle===handle)).character.character_id;
  client.send({type:"character_select",character_id:id});
  await client.wait(m=>m.type==="character_selected"&&m.character.character_id===id);
  await client.wait(m=>m.type==="progression_state"&&m.scope==="verified_character");
  return {id,peer:welcome.id};
 }
 try{
  a=await open(url);b=await open(url);
  const aInfo=await select(a,"combat-alpha","RealmHammer","hammer");
  const bInfo=await select(b,"combat-beta","RealmBow","bow");
  b.send({type:"character_create",handle:"RealmAlt",calling:"blades"});
  const alt=(await b.wait(m=>m.type==="character_created"&&m.character.handle==="RealmAlt")).character.character_id;
  a.send({type:"party_invite",target_id:bInfo.peer});
  const invite=await b.wait(m=>m.type==="party_invite");
  b.send({type:"party_accept",invite_id:invite.invite_id});
  await a.wait(m=>m.type==="party_state"&&m.members.length===2);
  a.send({type:"encounter_strike",target_id:"grove_sentinel",damage:99999});
  await a.wait(err("invalid_encounter_action"));
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});
  await a.wait(err("encounter_out_of_range"));
  assert.equal(issued.length,0);
  a.send({type:"input",seq:1,dx:1,dz:0});
  await a.wait(m=>m.type==="position_ack"&&m.seq===1&&m.x>=1.5);
  a.send({type:"input",seq:2,dx:0,dz:0});
  const stop=await a.wait(m=>m.type==="position_ack"&&m.seq===2);
  assert(Math.hypot(stop.x-5,stop.z-4)<4.5);
  assert(Math.hypot(stop.x-5,stop.z-4)>3.8);
  // Eleven real hammer strikes, all server-timed and damage-derived.
  for(let n=0;n<11;n++){
   const prior=a.seen.filter(m=>m.type==="encounter_hit"&&m.id==="grove_sentinel").length;
   a.send({type:"encounter_strike",target_id:"grove_sentinel"});
   const hit=await until(()=>a.seen.filter(m=>m.type==="encounter_hit"&&m.id==="grove_sentinel")[prior],3000);
   assert.equal(hit.damage,Math.min(17,180-n*17));
   if(n===0){a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(err("encounter_cooldown"))}
   if(n<10)await delay(1140);
  }
  await Promise.race([firstReached,delay(3000).then(()=>{throw Error("first authoritative payout did not start")})]);
  assert.equal(issued.length,1);
  assert.equal(issued[0].characterId,aInfo.id);
  // Switch the *next* party recipient while the first receipt waits for
  // storage. The real server removes the prior party seat during selection.
  b.send({type:"character_select",character_id:alt});
  await b.wait(m=>m.type==="character_selected"&&m.character.character_id===alt);
  await until(()=>b.seen.filter(m=>m.type==="progression_state").length>=2);
  c=await open(url);const cInfo=await select(c,"combat-late","RealmLate","bow");
  releaseFirst();
  const earned=await a.wait(m=>m.type==="progression_reward"&&m.source==="grove_sentinel");
  assert.deepEqual(earned.earned,{xp:30,coins:6,sentinel_leaf:1});
  const aAccount=await repo.ensureActiveAccount(issuer,"combat-alpha"),bAccount=await repo.ensureActiveAccount(issuer,"combat-beta"),cAccount=await repo.ensureActiveAccount(issuer,"combat-late");
  await until(async()=> (await repo.progressionForAccount(bAccount,bInfo.id)).inventory.sentinel_leaf===1);
  assert.deepEqual(issued.map(x=>x.characterId),[aInfo.id,bInfo.id]);
  assert.notEqual(issued[0].mutationId,issued[1].mutationId);
  for(const [accountId,id] of [[aAccount,aInfo.id],[bAccount,bInfo.id]]){
   const s=await repo.progressionForAccount(accountId,id);
   assert.equal(s.xp,30);assert.equal(s.coins,6);assert.equal(s.inventory.sentinel_leaf,1);assert.equal(s.quests.grove_vigil,1);
  }
  for(const [accountId,id] of [[bAccount,alt],[cAccount,cInfo.id]]){
   const s=await repo.progressionForAccount(accountId,id);
   assert.equal(s.xp,0);assert.equal(s.coins,0);assert.equal(s.inventory.sentinel_leaf,undefined);
  }
  assert(!b.seen.some(m=>m.type==="progression_reward"&&m.source==="grove_sentinel"),"switched UI must not receive old award");
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(err("encounter_resting"));
  assert.equal(issued.length,2);
  c.send({type:"character_select",character_id:bInfo.id});await c.wait(err("character_not_found"));
  const receipts=(await f.pool.query("SELECT character_id FROM mutation_receipts WHERE kind='server_reward'")).rows;
  assert.deepEqual(receipts.map(r=>r.character_id).sort(),[aInfo.id,bInfo.id].sort());
  // Re-select original owned character and independently verify its durable
  // reward projection. No save upload or local progression injection.
  b.send({type:"character_select",character_id:bInfo.id});
  await b.wait(m=>m.type==="character_selected"&&m.character.character_id===bInfo.id&&b.seen.filter(x=>x.type==="character_selected"&&x.character.character_id===bInfo.id).length===2);
  const restored=await b.wait(m=>m.type==="progression_state"&&m.inventory?.sentinel_leaf===1);
  assert.equal(restored.scope,"verified_character");assert.equal(restored.xp,30);assert.equal(restored.coins,6);
 }finally{releaseFirst();for(const client of [a,b,c])client?.ws.terminate();await app.close();await repo.close()}
}));

test("persistent selection checkpoints unsaved authoritative movement, refreshes in place, and fails closed on write failure",()=>withEnv(async()=>{
 const f=fakeDatabase(),{repo}=f,{app,url}=await appFor(repo);let c;
 try{
  c=await open(url);c.send(join());await c.wait(p=>p.type==="account_ready");
  const next=(from,p)=>until(()=>c.seen.slice(from).find(p));
  const create=async(handle,calling)=>{
   const from=c.seen.length;c.send({type:"character_create",handle,calling});
   return (await next(from,p=>p.type==="character_created"&&p.character.handle===handle)).character.character_id;
  };
  const select=async id=>{
   const from=c.seen.length;c.send({type:"character_select",character_id:id});
   const selected=await next(from,p=>p.type==="character_selected"&&p.character.character_id===id);
   await next(from,p=>p.type==="progression_state"&&p.scope==="verified_character");
   return selected.character;
  };
  const a=await create("CheckpointA","bow"),b=await create("CheckpointB","hammer");
  const account=await repo.ensureActiveAccount(issuer,"alpha");
  const move=async()=>{
   let from=c.seen.length;c.send({type:"input",seq:1,dx:1,dz:0});
   await next(from,p=>p.type==="position_ack"&&p.seq===1);
   await delay(170);
   from=c.seen.length;c.send({type:"input",seq:2,dx:0,dz:0});
   return next(from,p=>p.type==="position_ack"&&p.seq===2);
  };
  const init=await select(a),move1=await move();
  assert(move1.x>init.pos_x);
  assert.equal((await repo.characterForAccount(account,a)).pos_x,init.pos_x);
  const second=await select(b);assert.equal(second.pos_x,init.pos_x);
  assert.equal((await repo.characterForAccount(account,a)).pos_x,move1.x);
  assert.equal((await select(a)).pos_x,move1.x);
  const move2=await move();assert(move2.x>move1.x);
  assert.equal((await select(a)).pos_x,move2.x);
  const move3=await move();assert(move3.x>move2.x);
  const old=repo.persistPosition.bind(repo);
  repo.persistPosition=async()=>{throw Error("isolated failure")};
  const from=c.seen.length;c.send({type:"character_select",character_id:b});
  await next(from,err("character_save_unavailable"));
  assert(!c.seen.slice(from).some(p=>p.type==="character_selected"));
  const still=await next(c.seen.length,p=>p.type==="position_ack");assert.equal(still.x,move3.x);
  repo.persistPosition=old;
  await select(b);
  assert.equal((await repo.characterForAccount(account,a)).pos_x,move3.x);
  assert.equal((await repo.characterForAccount(account,b)).pos_x,second.pos_x);
 }finally{c?.ws.terminate();await app.close();await repo.close()}
}));

test("persistent reconnect retries failed disconnect movement before publishing a selected actor",()=>withEnv(async()=>{
 const {repo}=fakeDatabase(),{app,url}=await appFor(repo);let a,b;
 const originalWrite=repo.persistPosition.bind(repo);
 const attempts=[];
 let fail=true;
 repo.persistPosition=async(account,id,next)=>{
  attempts.push({account,id,...next});
  if(fail)return false;
  return originalWrite(account,id,next);
 };
 try{
  a=await open(url);a.send(join());await a.wait(m=>m.type==="account_ready");
  a.send({type:"character_create",handle:"RecoveryFrog",calling:"bow"});
  const id=(await a.wait(m=>m.type==="character_created")).character.character_id;
  const account=await repo.ensureActiveAccount(issuer,"alpha");
  a.send({type:"character_select",character_id:id});
  const selected=(await a.wait(m=>m.type==="character_selected")).character;
  await a.wait(m=>m.type==="encounter_state");
  a.send({type:"input",seq:1,dx:1,dz:0});
  await a.wait(m=>m.type==="position_ack"&&m.seq===1);
  await delay(150);
  a.send({type:"input",seq:2,dx:0,dz:0});
  const walked=await a.wait(m=>m.type==="position_ack"&&m.seq===2);
  assert(walked.x>selected.pos_x);
  assert.equal((await repo.characterForAccount(account,id)).pos_x,selected.pos_x);
  a.ws.terminate();await until(()=>attempts.length===1);
  b=await open(url);b.send(join());await b.wait(m=>m.type==="account_ready");
  b.send({type:"character_select",character_id:id});
  await b.wait(err("character_save_unavailable"));
  assert.equal(attempts.length,2);
  assert(!b.seen.some(m=>m.type==="character_selected"));
  assert.equal((await repo.characterForAccount(account,id)).pos_x,selected.pos_x);
  fail=false;
  b.send({type:"character_select",character_id:id});
  const resumed=(await b.wait(m=>m.type==="character_selected")).character;
  assert.equal(resumed.pos_x,walked.x);assert.equal(resumed.pos_z,walked.z);
  assert.equal((await repo.characterForAccount(account,id)).pos_x,walked.x);
  assert.deepEqual(attempts.map(x=>({id:x.id,x:x.x,z:x.z})),Array(3).fill({id,x:walked.x,z:walked.z}));
  await b.wait(m=>m.type==="progression_state");
 }finally{a?.ws.terminate();b?.ws.terminate();await app.close();await repo.close()}
}));

test("persistent selection never exposes a hidden actor or clears durable recipient shields while filters load",()=>withEnv(async()=>{
 const {repo}=fakeDatabase(),{app,url}=await appFor(repo);let a,b,release;
 const aa=await repo.ensureActiveAccount(issuer,"privacy-alpha"),ba=await repo.ensureActiveAccount(issuer,"privacy-beta");
 let block=false,fail=false,reached;
 repo.social.showPresence=async id=>{
  if(id!==aa)return true;
  if(block){await new Promise(r=>{release=r;reached=true});if(fail)throw Error("isolated privacy read failure")}
  return false;
 };
 repo.social.blockedBy=async id=>new Set(id===aa?[ba]:[]);
 const next=(c,from,p)=>until(()=>c.seen.slice(from).find(p));
 async function admit(subject,handle){
  const c=await open(url);c.send(join(token(subject),{name:handle}));const w=await c.wait(m=>m.type==="welcome");
  await c.wait(m=>m.type==="account_ready");c.send({type:"character_create",handle,calling:"bow"});
  const id=(await c.wait(m=>m.type==="character_created")).character.character_id;
  return {c,id,peer:w.id};
 }
 async function who(observer,peer){const from=observer.seen.length;observer.send({type:"who"});const w=await next(observer,from,m=>m.type==="who");return w.players.some(p=>p.id===peer)}
 try{
  const A=await admit("privacy-alpha","PrivateFrog"),B=await admit("privacy-beta","ObserverFrog");a=A.c;b=B.c;
  b.send({type:"character_select",character_id:B.id});await b.wait(m=>m.type==="encounter_state");
  block=true;reached=false;
  const init=a.seen.length;a.send({type:"character_select",character_id:A.id});await until(()=>reached);
  assert(!a.seen.slice(init).some(m=>m.type==="character_selected"));
  assert.equal(await who(b,A.peer),false,"first selection must not publish before durable privacy load");
  release();await next(a,init,m=>m.type==="encounter_state");await delay(2100);
  block=true;fail=true;reached=false;
  const from=a.seen.length;a.send({type:"character_select",character_id:A.id});await until(()=>reached);
  assert(!a.seen.slice(from).some(m=>m.type==="character_selected"));
  assert.equal(await who(b,A.peer),false,"previous privacy remains while reload is pending");
  const start=a.seen.length,echo=b.seen.length;b.send({type:"chat",channel:"world",text:"Fixture shield check"});
  await next(b,echo,m=>m.type==="chat"&&m.text==="Fixture shield check");await delay(30);
  assert(!a.seen.slice(start).some(m=>m.type==="chat"&&m.text==="Fixture shield check"));
  release();await next(a,from,err("social_storage_unavailable"));
  assert(!a.seen.slice(from).some(m=>m.type==="character_selected"));
  const motion=a.seen.length;a.send({type:"input",seq:1,dx:1,dz:0});
  await next(a,motion,m=>m.type==="position_ack"&&m.seq===1);
 }finally{release?.();a?.ws.terminate();b?.ws.terminate();await app.close();await repo.close()}
}));
