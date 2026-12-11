"use strict";
// Runs ONLY on a disposable cluster created by lw01_postgres_rehearsal.sh.
const assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto"),{Pool}=require("pg"),{WebSocket}=require("ws"),http=require("node:http");
const {createWorldRepository}=require("../multiplayer/server/world_repository"),{startWorldPresence}=require("../multiplayer/server/world_presence");
const {ID,ANCHOR,createSettlementRepository}=require("../multiplayer/server/world_settlement_repository");
const cfg={host:"127.0.0.1",port:55513,database:"postgres",user:process.env.LW01_QA_USER,password:process.env.LW01_QA_PASSWORD,max:8,connectionTimeoutMillis:5000};
if(!cfg.user||!cfg.password)throw Error("Disposable test credentials required");
const wait=ms=>new Promise(r=>setTimeout(r,ms));
const packet=(revision,quantity=10,nonce=randomUUID())=>({type:"settlement_contribute",project_id:ID,item_id:"root_fibre",quantity,expected_revision:revision,request_id:nonce});
(async()=>{
 const admin=new Pool(cfg);let pool,r,world,server;const sockets=[];
 try{
  const loc=(await admin.query("SHOW data_directory")).rows[0].data_directory;
  assert(loc.startsWith("/tmp/bellroot-lw01-qa."),"Wrong database cluster");
  for(const f of ["001_world_foundation.sql","002_character_saves.sql","003_social_guilds.sql","004_economy.sql","005_housing.sql","006_server_access.sql","007_character_save_access.sql","008_settlements.sql"])await admin.query(fs.readFileSync(path.join(__dirname,"../multiplayer/server/schema",f),"utf8"));
  const ids={};pool=new Pool(cfg);r=createWorldRepository(pool);
  assert(await r.settlement.ready());
  for(const name of ["MossQA","FernQA","ReedQA","BriarQA","DewQA","LeafQA","PetalQA"]){
   const accountId=await r.ensureAccount("https://lw01.qa",name),c=await r.createCharacter(accountId,name,"hammer");
   ids[name]={accountId,characterId:c.character_id};
   await admin.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,'root_fibre',30)",[c.character_id]);
   await r.persistPosition(accountId,c.character_id,{x:ANCHOR.x,z:ANCHOR.z,regionId:"chimecross"});
  }
  const a=ids.MossQA,b=ids.FernQA,c=ids.ReedQA;
  const s=r.settlement;
  const results=await Promise.allSettled([s.contribute(a,packet(0)),s.contribute(b,packet(0))]);
  assert.equal(results.filter(x=>x.status==="fulfilled").length,1);
  assert.equal(results.find(x=>x.status==="rejected").reason.message,"settlement_stale");
  assert.equal((await s.snapshot()).state.points,10);
  const winner=results[0].status==="fulfilled"?a:b,loser=winner===a?b:a;
  assert.equal((await s.snapshot(winner)).personal.inventory.root_fibre,20);
  assert.equal((await s.snapshot(loser)).personal.inventory.root_fibre,30);
  console.log("PASS real concurrent contributions, stale loser retains inventory");
  const nonce=randomUUID(),p=packet(1,10,nonce);
  const replay=await Promise.all([s.contribute(loser,p),s.contribute(loser,p)]);
  assert.equal(replay.filter(x=>x.duplicate).length,1);
  assert.equal((await s.snapshot()).state.stage,1);
  assert.equal((await s.snapshot(loser)).personal.inventory.root_fibre,20);
  await assert.rejects(s.contribute(loser,{...p,quantity:9}),/settlement_receipt_conflict/);
  assert.equal((await s.snapshot(loser)).personal.faction.points,10);
  assert.equal((await s.snapshot(loser)).personal.faction.rank,"Ally");
  assert.equal((await s.snapshot(c)).personal.faction.points,0);
  console.log("PASS concurrent same receipt exactly once and private faction recognition");
  for(const who of [a,b])await r.applyEarnedReward({...who,mutationId:randomUUID(),coins:100});
  const q=(await r.economy.regionalQuotes("garden"))[0];
  await admin.query("UPDATE economy_stock SET remaining=1 WHERE item_id='root_fibre'");
  const last=(await r.economy.regionalQuotes("garden"))[0];
  const buy={profile:"garden",item_id:"root_fibre",quantity:1,quote:last.quote};
  await assert.rejects(r.economy.mutate(a,"regional_buy",{...buy,quote:q.quote},randomUUID()),/economy_regional_quote_stale/);
  const beforeA=await r.economy.snapshot(a),beforeB=await r.economy.snapshot(b);
  const buyA=randomUUID(),buyB=randomUUID();
  const bought=await Promise.allSettled([r.economy.mutate(a,"regional_buy",buy,buyA),r.economy.mutate(b,"regional_buy",buy,buyB)]);
  assert.equal(bought.filter(x=>x.status==="fulfilled").length,1);
  const buyer=bought[0].status==="fulfilled"?a:b,buyId=buyer===a?buyA:buyB;
  assert((await r.economy.mutate(buyer,"regional_buy",buy,buyId)).duplicate);
  const afterA=await r.economy.snapshot(a),afterB=await r.economy.snapshot(b);
  assert.equal(beforeA.coins+beforeB.coins-afterA.coins-afterB.coins,last.unit_price);
  assert.equal(afterA.inventory.root_fibre+afterB.inventory.root_fibre-beforeA.inventory.root_fibre-beforeB.inventory.root_fibre,1);
  assert.equal((await r.economy.regionalQuotes("garden"))[0].remaining,0);
  console.log("PASS real regional quote last-stock race, stale quote, replay and conservation");
  const alternate=await r.createCharacter(winner.accountId,"MossAltQA","bow");
  await admin.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,'root_fibre',30)",[alternate.character_id]);
  await assert.rejects(s.contribute({accountId:winner.accountId,characterId:alternate.character_id},packet(2,1)),/settlement_daily_limit/);
  console.log("PASS account-wide cap across characters");
  // Restart repository/pool; retain database state.
  await r.close();pool=new Pool(cfg);r=createWorldRepository(pool);
  assert.equal((await r.settlement.snapshot()).state.points,20);
  world=startWorldPresence({server:server=http.createServer(),enabled:true,repository:r,signingKey:"lw01-local-test-signing-key-not-production",oidcVerifier:{verifyToken:async t=>({issuer:"https://lw01.qa",subject:t})},instanceCap:2,maxTotal:8});
  server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
  await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
  const url="ws://127.0.0.1:"+server.address().port;
  async function join(name,opt=true,guest=false){
   const w=new WebSocket(url),events=[];sockets.push(w);w.on("message",x=>events.push(JSON.parse(String(x))));
   await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
   const send=m=>w.send(JSON.stringify(m)),until=async(pred,from=0)=>{const end=Date.now()+8000;while(Date.now()<end){const x=events.slice(from).find(pred);if(x)return x;await wait(20)}throw Error(name+" event absent: "+events.slice(-8).map(x=>x.type+":"+String(x.code||"")).join(","))};
   send({type:"join",name,class_id:"hammer",...(guest?{}:{oidc_token:name}),map:"chimecross",economy:true,settlements:opt,movement_protocol:"input_v1"});
   const welcome=await until(x=>x.type==="welcome");assert.equal(welcome.features.includes("settlements_v1"),opt);
   if(!guest){await until(x=>x.type==="account_ready");send({type:"character_select",character_id:ids[name].characterId});await until(x=>x.type==="progression_state");await wait(200)}
   return {w,events,send,until,welcome};
  }
  const first=await join("ReedQA"),legacy=await join("BriarQA",false),second=await join("DewQA"),guest=await join("GuestQA",true,true);
  assert.notEqual(first.welcome.instance,second.welcome.instance);
  first.send({type:"settlement_get"});await first.until(x=>x.type==="settlement_personal"&&x.daily_remaining===10);
  await wait(800);
  first.send(packet(2));await first.until(x=>x.type==="settlement_result"&&x.accepted===10);
  await second.until(x=>x.type==="settlement_state"&&x.points===30);
  await guest.until(x=>x.type==="settlement_state"&&x.points===30);
  assert(!legacy.events.some(x=>x.type==="settlement_state"));
  assert(!guest.events.some(x=>x.type==="settlement_personal"));
  assert(!second.events.some(x=>x.type==="settlement_personal"));
  guest.send(packet(3,1));await guest.until(x=>x.type==="settlement_error"&&x.code==="settlement_account_required");
  second.send(packet(3));await second.until(x=>x.type==="settlement_result");
  await first.until(x=>x.type==="settlement_state"&&x.stage===2&&x.points===40);
  console.log("PASS real WebSockets cross-instance broadcasts, opt-in, private state, guest denial");
  await world.close();world=null;await new Promise(resolve=>server.close(resolve));server=null;
  await r.close();pool=new Pool(cfg);r=createWorldRepository(pool);
  assert.equal((await r.settlement.snapshot()).state.points,40);
  const d=ids.BriarQA,e=ids.LeafQA;
  await r.settlement.contribute(d,packet(4));
  const race=await Promise.allSettled([r.settlement.contribute(e,packet(5)),r.settlement.contribute(ids.PetalQA,packet(5))]);
  assert.equal(race.filter(x=>x.status==="fulfilled").length,1);
  assert.equal((await r.settlement.snapshot()).state.points,60);
  await assert.rejects(r.settlement.contribute(a,packet(6,1)),/settlement_goal_limit/);
  console.log("PASS restart persistence and final-stage contention");
  for(const t of ["settlement_projects","settlement_daily"]){
   for(const role of ["anon","authenticated"]){for(const privilege of ["SELECT","INSERT","UPDATE","DELETE","TRUNCATE"]){
    assert.equal((await admin.query("SELECT has_table_privilege($1,$2,$3) AS allowed",[role,"public."+t,privilege])).rows[0].allowed,false);
   }}
   assert.equal((await admin.query("SELECT relrowsecurity FROM pg_class WHERE oid=$1::regclass",["public."+t])).rows[0].relrowsecurity,true);
  }
  const restricted=await admin.connect();
  try{await restricted.query("SET ROLE bellroot_server");assert.equal(Number((await restricted.query("SELECT points FROM settlement_projects")).rows[0].points),60);
   await assert.rejects(restricted.query("TRUNCATE settlement_projects"),/permission denied/);
  }finally{await restricted.query("RESET ROLE");restricted.release()}
  console.log("LW01_POSTGRES_JOURNEY_PASS");
 }catch(e){console.error("LW01_POSTGRES_JOURNEY_FAIL",e.message);process.exitCode=1}
 finally{if(world)await world.close();if(server)await new Promise(resolve=>server.close(resolve));if(r)await r.close();await admin.end()}
})();
