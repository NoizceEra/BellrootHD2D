"use strict";
// Explicit local disposable database only. Runs actual WebSockets against
// real PostgreSQL; uses synthetic accounts and server-side fixture grants.
const {Pool}=require("../multiplayer/server/node_modules/pg"),{WebSocket}=require("../multiplayer/server/node_modules/ws");
const {randomUUID}=require("node:crypto"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),http=require("node:http");
const {createWorldRepository}=require("../multiplayer/server/world_repository"),{startWorldPresence}=require("../multiplayer/server/world_presence");
const uri=process.env.BELLROOT_M33_TEST_DB;if(!uri)throw Error("Explicit test DB required");
const parsed=new URL(uri);if(!["localhost","127.0.0.1"].includes(parsed.hostname)||parsed.port!=="55483"||parsed.pathname!=="/postgres")throw Error("Disposable test DB only");
const schema="m35qa_"+randomUUID().replace(/-/g,""),pause=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 const admin=new Pool({connectionString:uri,max:1}),pool=new Pool({connectionString:uri,options:"-c search_path="+schema,max:8});
 const r=createWorldRepository(pool),server=http.createServer(),all=[],checks=[];let world,created=false;
 const pass=name=>{checks.push(name);console.log("PASS",name)};
 try{
  const location=(await admin.query("SHOW data_directory")).rows[0].data_directory;if(!String(location).startsWith("/tmp/bellroot-m33-pg."))throw Error("Not isolated QA cluster");
  await admin.query("CREATE SCHEMA "+schema);created=true;
  for(const f of ["001_world_foundation.sql","002_character_saves.sql","003_social_guilds.sql","004_economy.sql"])await pool.query(fs.readFileSync(path.join(__dirname,"../multiplayer/server/schema",f),"utf8"));
  assert(await r.social.ready());assert(await r.economy.ready());
  const ids={};
  for(const name of ["MossQA","FernQA","ReedQA"]){
   const accountId=await r.ensureAccount("https://m35.qa",name),c=await r.createCharacter(accountId,name,"hammer");
   ids[name]={accountId,characterId:c.character_id};
   await r.applyEarnedReward({...ids[name],mutationId:randomUUID(),coins:1000,items:{sentinel_leaf:5,driftglass:4,vault_shard:2}});
  }
  world=startWorldPresence({server,enabled:true,repository:r,signingKey:"m35-test-key-local-only-not-production",oidcVerifier:{verifyToken:async token=>({issuer:"https://m35.qa",subject:token})},maxTotal:6});
  server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
  await new Promise(r=>server.listen(0,"127.0.0.1",r));
  const url="ws://127.0.0.1:"+server.address().port;
  async function join(name,map="chimecross"){
   const w=new WebSocket(url),events=[];all.push(w);w.on("message",raw=>events.push(JSON.parse(String(raw))));
   await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
   const send=m=>w.send(JSON.stringify(m)),wait=async(pred,from=0)=>{const end=Date.now()+6000;while(Date.now()<end){const m=events.slice(from).find(pred);if(m)return m;await pause(15)}throw Error(name+" missing event; last "+events.slice(-8).map(m=>m.type+(m.code?":"+m.code:"")).join(","))};
   const request=async(m,pred)=>{const from=events.length;send(m);return wait(pred,from)};
   send({type:"join",name,class_id:"hammer",oidc_token:name,map,social:true,economy:true,living_world:true,regional_combat:true,dungeons:true,spatial_dungeon:true,batch_movement:true});
   const welcome=await wait(m=>m.type==="welcome");assert(welcome.features.includes("economy_v1")&&welcome.features.includes("persistent_social_v1")&&welcome.features.includes("movement_batch_v1"));
   await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:ids[name].characterId});await wait(m=>m.type==="progression_state");await pause(100);
   return {w,events,send,wait,request,welcome,name};
  }
  const close=c=>new Promise(resolve=>{c.w.once("close",resolve);c.w.close()});
  let a=await join("MossQA"),b=await join("FernQA"),outsider=await join("ReedQA");
  const blob=JSON.stringify({class:"hammer",level:4,xp:30,flags:{coins:9},pos:[1,2]});
  await a.request({type:"save_put",data:blob,base_revision:0},m=>m.type==="save_ok"&&m.revision===1);
  outsider.send({type:"character_select",character_id:ids.MossQA.characterId});await outsider.wait(m=>m.code==="character_not_found");
  pass("verified selection, cloud checkpoint and foreign-character denial");
  async function social(c,action,data,pred){const out=await c.request({type:"social_action",action,...data},m=>m.type==="social_state"&&pred(m));await pause(650);return out}
  await social(a,"friend_request",{handle:"FernQA"},m=>m.friends.some(f=>f.handle==="FernQA"));
  await social(b,"friend_accept",{handle:"MossQA"},m=>m.friends.some(f=>f.handle==="MossQA"));
  const guild=await social(a,"guild_create",{name:"M35 QA Guild"},m=>m.guild?.name==="M35 QA Guild");
  await social(a,"guild_invite",{handle:"FernQA"},m=>m.guild?.name==="M35 QA Guild");
  await social(b,"guild_accept",{guild_id:guild.guild.guild_id},m=>m.guild?.name==="M35 QA Guild");
  a.send({type:"social_guild_chat",text:"Synthetic guild greeting"});await b.wait(m=>m.type==="chat"&&m.channel==="guild");assert(!outsider.events.some(m=>m.type==="chat"&&m.channel==="guild"));
  pass("friend consent, persistent guild and private guild chat");
  async function economy(c,action,data,pred){const out=await c.request({type:"economy_action",action,request_id:randomUUID(),...data},m=>m.type==="economy_state"&&pred(m));await pause(450);return out}
  await economy(a,"buy",{item_id:"iron_bloom",quantity:2},m=>m.inventory.iron_bloom===2);
  await economy(a,"craft",{item_id:"w_hammer3"},m=>m.inventory.w_hammer3===1);
  await economy(a,"equip",{item_id:"w_hammer3"},m=>m.equipment.weapon==="w_hammer3");
  const before=await r.economy.snapshot(ids.MossQA);
  a.send({type:"trade_open",target_id:b.welcome.id});const inv=await b.wait(m=>m.type==="trade_state"&&m.phase==="invite");
  b.send({type:"trade_accept",trade_id:inv.id});await a.wait(m=>m.type==="trade_state"&&m.phase==="offer");await pause(450);
  a.send({type:"trade_offer",trade_id:inv.id,revision:1,offer:{coins:5,items:{sentinel_leaf:1}}});await b.wait(m=>m.type==="trade_state"&&m.revision===2);
  b.send({type:"trade_offer",trade_id:inv.id,revision:2,offer:{coins:0,items:{driftglass:1}}});await a.wait(m=>m.type==="trade_state"&&m.revision===3);await pause(450);
  a.send({type:"trade_confirm",trade_id:inv.id,revision:3});await b.wait(m=>m.type==="trade_state"&&m.revision===3&&m.other_confirmed);
  b.send({type:"trade_confirm",trade_id:inv.id,revision:3});await a.wait(m=>m.type==="trade_closed"&&m.notice.includes("completed"));
  const after=await r.economy.snapshot(ids.MossQA);assert.equal(after.coins,before.coins-5);assert.equal(after.inventory.driftglass,before.inventory.driftglass+1);
  pass("merchant purchase, craft, owned equip and atomic two-party trade");
  a.send({type:"party_invite",target_id:b.welcome.id});const party=await b.wait(m=>m.type==="party_invite");
  b.send({type:"party_accept",invite_id:party.invite_id});await a.wait(m=>m.type==="party_state"&&m.members.length===2);
  a.send({type:"dungeon_open"});await b.wait(m=>m.type==="dungeon_state"&&m.phase==="invite");
  b.send({type:"dungeon_accept"});await a.wait(m=>m.type==="dungeon_state"&&m.phase==="runes"&&m.space);
  const move=async(c,...dirs)=>{for(const direction of dirs){await c.request({type:"dungeon_move",direction},m=>m.type==="dungeon_state"&&m.space);await pause(330)}};
  await Promise.all([move(a,"west","north"),move(b,"east","north")]);
  await a.request({type:"dungeon_action",action:"attune"},m=>m.type==="dungeon_state"&&m.roster.some(x=>x.id===a.welcome.id&&x.rune));
  await b.request({type:"dungeon_action",action:"attune"},m=>m.type==="dungeon_state"&&m.phase==="combat");
  await Promise.all([move(a,"east","north","north"),move(b,"west","north","north")]);
  const latest=c=>c.events.filter(m=>m.type==="dungeon_state").at(-1);
  async function fight(){for(let i=0;i<12&&latest(a).phase==="combat";i++){a.send({type:"dungeon_action",action:"strike"});b.send({type:"dungeon_action",action:"strike"});await pause(1200)}}
  await fight();assert.equal(latest(a).phase,"checkpoint");
  await move(a,"east","north","north");await a.request({type:"dungeon_action",action:"rally"},m=>m.type==="dungeon_state"&&m.phase==="combat"&&m.wave===1);
  await move(b,"west","north","north");await fight();assert.equal(latest(a).phase,"complete");
  await a.wait(m=>m.type==="progression_reward"&&m.source==="underroot_vault");await b.wait(m=>m.type==="progression_reward"&&m.source==="underroot_vault");
  assert(!outsider.events.some(m=>m.type==="dungeon_state"));assert.equal((await r.progressionForAccount(ids.MossQA.accountId,ids.MossQA.characterId)).quests.underroot_clear,1);
  pass("real private spatial dungeon, two waves, outsider isolation and persisted rewards");
  await close(a);a=await join("MossQA","reedmarsh");await a.wait(m=>m.type==="living_state"&&m.region==="reedmarsh");
  const save=await a.request({type:"save_get"},m=>m.type==="save_state");assert.equal(save.data,blob);
  await a.request({type:"living_gather",site_id:"reed_fibre"},m=>m.type==="progression_reward"&&m.source==="gather_reed_fibre");
  await pause(550);a.send({type:"living_gather",site_id:"reed_fibre"});await a.wait(m=>m.code==="living_already_gathered");
  await close(a);await pause(100);a=await join("MossQA","reedmarsh");
  const snapshot=await a.request({type:"economy_get"},m=>m.type==="economy_state");
  assert.equal(snapshot.equipment.weapon,"w_hammer3");assert(snapshot.inventory.root_fibre>=1);
  const account=await r.characterForAccount(ids.MossQA.accountId,ids.MossQA.characterId);assert.equal(account.region_id,"reedmarsh");
  pass("regional transfer, save recovery, replay-safe harvest and gear persistence");
  await social(a,"block",{handle:"ReedQA"},m=>m.blocks.includes("ReedQA"));
  pass("persistent moderation block");
  console.log("M35_POSTGRES_JOURNEY_PASS",checks.length);
 }catch(e){console.error("M35_POSTGRES_JOURNEY_FAIL",e.message);process.exitCode=1}
 finally{for(const w of all)w.terminate();if(world)await world.close();server.close();await r.close();if(created)await admin.query("DROP SCHEMA "+schema+" CASCADE");await admin.end()}
})();
