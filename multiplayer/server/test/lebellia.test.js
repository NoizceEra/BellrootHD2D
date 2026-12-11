"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path");
const {mapConfig,standable,advance}=require("../world_movement");
const cfg=mapConfig("lebellia"),layout=JSON.parse(fs.readFileSync(path.join(__dirname,"../../../content/regions/lebellia.json"),"utf8"));
test("Lebellia city geometry matches authored buildings; all stewards reachable",()=>{
 assert.deepEqual(layout.size,[144,132]);assert.equal(layout.districts.length,12);assert.equal(layout.npcs.length,13);
 assert.equal(cfg.blockers.length,layout.buildings.length+1);
 for(const [i,b] of layout.buildings.entries()){
  assert.deepEqual(cfg.blockers[i],{minX:420+b.x-b.w/2,maxX:420+b.x+b.w/2,minZ:b.z-b.d/2,maxZ:b.z+b.d/2});
  assert(!standable(cfg,420+b.x,b.z));
 }
 assert.deepEqual(cfg.blockers.at(-1),{minX:414,maxX:426,minZ:-6,maxZ:6});assert(!standable(cfg,425,0));assert(standable(cfg,420,9));assert(standable(cfg,420,45));assert(standable(mapConfig("chimecross"),3,7));assert(standable(mapConfig("chimecross"),3,8.5));
 for(const n of layout.npcs)assert(standable(cfg,420+n.x,n.z,.5),n.id);
 // BFS on unit grid verifies actual accessible path from arrival to every NPC.
 const visited=new Set(["420,45"]),queue=[[420,45]];
 for(let i=0;i<queue.length;i++){const [x,z]=queue[i];for(const [dx,dz] of [[0,1],[0,-1],[1,0],[-1,0]]){
 const a=x+dx,b=z+dz,k=a+","+b;
 if(!visited.has(k)&&standable(cfg,a,b,.5)){visited.add(k);queue.push([a,b]);}
 }}
 for(const n of layout.npcs)assert(visited.has((420+n.x)+","+n.z),n.id);
 // Local civic stations and three door/return points must remain on safe public streets.
 for(const [x,z] of [[382,32],[420,14],[420,52],[448,31.9],[448,32.6],[448,-40.1],[448,-39.4],[372,-40.1],[372,-39.4]]){
  assert(standable(cfg,x,z,.5),`civic approach ${x},${z}`);
  assert(visited.has(Math.round(x)+","+Math.round(z)),`connected civic approach ${x},${z}`);
 }
 assert(visited.size>13000);
 const peer={joined:true,mode:"input_v1",x:491,z:0,dx:1,dz:0,lastIntentAt:1000};
 advance(peer,100,1000,cfg);assert(peer.x<=cfg.bounds.maxX);
});
test("Lebellia negotiated shared capital: two clients congregate, old client falls back, no combat rewards",async()=>{
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,lebelliaEnabled:true,signingKey:"lebellia-local-test-signing-key"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const all=[],url="ws://127.0.0.1:"+server.address().port;
 async function join(opt){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("missing "+events.slice(-8).map(m=>m.type))};
  send({type:"join",name:"CityFrog"+all.length,class_id:"hammer",map:"lebellia",movement_protocol:"input_v1",lebellia:opt,living_world:true,regional_combat:true});
  return {send,wait,events,welcome:await wait(m=>m.type==="welcome")};
 }
 try{
  const a=await join(true),b=await join(true),old=await join(false);
  assert.equal(a.welcome.map,"lebellia");assert(a.welcome.features.includes("lebellia_v1"));assert.equal(a.welcome.instance,b.welcome.instance);
  assert(b.welcome.players.some(p=>p.id===a.welcome.id));assert.deepEqual(a.welcome.spawn,{x:420,z:45});
  assert.equal(old.welcome.map,"chimecross");assert(!old.welcome.features.includes("lebellia_v1"));
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(m=>m.code==="event_not_in_region");
  a.send({type:"living_gather",site_id:"fake"});await a.wait(m=>m.code==="event_not_in_region");
  assert(!a.events.some(m=>m.type==="progression_reward"));
  a.send({type:"lebellia_get"});const calendar=await a.wait(m=>m.type==="lebellia_state");
  assert(calendar.festival.optional);assert.equal(calendar.boss_preview.playable,false);
  assert(["chimecross","reedmarsh"].includes(calendar.caravan.from));
  old.send({type:"lebellia_get"});await old.wait(m=>m.code==="event_not_in_region");
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});

test("Lebellia services use current authoritative proximity and existing economy transaction path",async()=>{
 const {createEconomyController}=require("../world_economy_controller"),{recipes,items}=require("../world_economy_catalog");
 const {randomUUID}=require("node:crypto"),out=[],mutations=[];
 let now=1000;
 const actor={joined:true,id:"city",mode:"input_v1",economyEnabled:true,accountId:randomUUID(),characterId:randomUUID(),selectionEpoch:0,progressionEpoch:0,x:382,z:0,inst:{map:"lebellia",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}}};
 actor.progressionCharacterId=actor.characterId;
 const repo={economy:{snapshot:async()=>({calling:"hammer",professions:{cooking:{xp:0}}}),market:async()=>[],mutate:async(...args)=>mutations.push(args)}};
 const c=createEconomyController({repository:repo,everyone:new Map([[1,actor]]),send:(_,m)=>out.push(m),clock:()=>now});
 const send=async(action,extra={})=>{now+=1000;await c.handle(1,actor,{type:"economy_action",action,request_id:randomUUID(),...extra})};
 await send("buy",{item_id:"root_fibre",quantity:1});assert.equal(mutations.length,1);
 assert.equal(out.find(m=>m.type==="economy_state").merchant_location,"Lebellia Bellmarket");
 const craft=Object.values(recipes).find(r=>r.profession==="cooking"&&r.station==="chimecross");
 const fen=Object.values(recipes).find(r=>r.profession==="cooking"&&r.station==="willowmere_fen");
 assert(craft&&fen);
 await send("craft",{item_id:craft.output});assert.equal(mutations.length,1);assert.equal(out.at(-1).code,"economy_cooking_station_required");
 actor.x=458;await send("craft",{item_id:craft.output});assert.equal(mutations.length,2);
 await send("craft",{item_id:fen.output});assert.equal(mutations.length,2);assert.equal(out.at(-1).code,"economy_cooking_station_required");
 await send("buy",{item_id:"root_fibre",quantity:1});assert.equal(mutations.length,2);assert.equal(out.at(-1).code,"economy_merchant_out_of_range");
 actor.x=382;actor.selectionEpoch=1;await send("buy",{item_id:"root_fibre",quantity:1});assert.equal(mutations.length,2);
});

test("Authenticated city sockets restore character position and purchase from Bellmarket",async()=>{
 const {newDb,DataType}=require("pg-mem"),{randomUUID}=require("node:crypto"),{createWorldRepository}=require("../world_repository"),{startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repo=createWorldRepository(new Pool());
 const records={};
 for(const name of ["CityMoss","CityFern"]){
  const accountId=await repo.ensureAccount("https://qa.test",name),char=await repo.createCharacter(accountId,name,"hammer");
  records[name]={accountId,characterId:char.character_id};
  await repo.applyEarnedReward({...records[name],mutationId:randomUUID(),coins:100});
  await repo.persistPosition(accountId,char.character_id,{x:382,z:0,regionId:"lebellia"});
 }
 await assert.rejects(repo.persistPosition(records.CityMoss.accountId,records.CityMoss.characterId,{x:420,z:0,regionId:"lebellia"}),/invalid_position/);
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,lebelliaEnabled:true,repository:repo,signingKey:"city-auth-test-only-signing-key-12345",oidcVerifier:{verifyToken:async token=>({issuer:"https://qa.test",subject:token})}});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const all=[];
 async function join(name){
  const w=new WebSocket("ws://127.0.0.1:"+server.address().port),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("missing "+events.slice(-8).map(m=>m.type))};
  send({type:"join",name,class_id:"hammer",oidc_token:name,map:"lebellia",movement_protocol:"input_v1",lebellia:true,economy:true,social:true});
  const welcome=await wait(m=>m.type==="welcome");assert.equal(welcome.map,"lebellia");assert(welcome.features.includes("economy_v1"));
  await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:records[name].characterId});
  const selected=await wait(m=>m.type==="character_selected");assert.equal(selected.character.pos_x,382);assert.equal(selected.character.region_id,"lebellia");
  await wait(m=>m.type==="progression_state"&&m.scope==="verified_character");
  return {w,send,wait,welcome};
 }
 try{
  const a=await join("CityMoss"),b=await join("CityFern");
  await a.wait(m=>m.type==="player_join"&&m.player.id===b.welcome.id);
  a.send({type:"economy_action",action:"buy",item_id:"root_fibre",quantity:2,request_id:randomUUID()});
  const purchased=await a.wait(m=>m.type==="economy_state"&&m.inventory.root_fibre===2);
  assert.equal(purchased.coins,92);assert.equal(purchased.merchant_location,"Lebellia Bellmarket");
  assert.equal((await repo.economy.snapshot(records.CityFern)).coins,100);
  await new Promise(r=>{a.w.once("close",r);a.w.close()});
  const again=await join("CityMoss");again.send({type:"economy_get"});
  const saved=await again.wait(m=>m.type==="economy_state");assert.equal(saved.inventory.root_fibre,2);assert.equal(saved.coins,92);
 }finally{for(const w of all)w.terminate();await world.close();server.close();await repo.close()}
});
