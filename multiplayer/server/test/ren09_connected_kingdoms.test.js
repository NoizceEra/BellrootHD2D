"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {mapConfig,standable,advance}=require("../world_movement");
const {createLivingWorld}=require("../world_living");
const {createDungeons}=require("../world_dungeons");
const {createWorldProgression}=require("../world_progression");
const {createWorldRepository}=require("../world_repository");
const {content}=require("../world_content");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path"),http=require("node:http"),{WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
const MAP="willowmere_fen",cfg=mapConfig(MAP);
const peer=(id,x=cfg.spawn.x,z=cfg.spawn.z)=>({id,name:id,joined:true,mode:"input_v1",classId:"hammer",regionalCombat:true,livingWorld:true,dungeonEnabled:true,spatialDungeon:true,x,z});
test("Fen geometry matches native authored obstacles, paths are reachable",()=>{
 const layout=require("../../../content/regions/willowmere_lilyglass.json");
 const rect=(x,z,w,d)=>({minX:+(x-w/2).toFixed(4),maxX:+(x+w/2).toFixed(4),minZ:+(z-d/2).toFixed(4),maxZ:+(z+d/2).toFixed(4)});
 const expected=layout.objects.flatMap(o=>{const [x,,z]=o.position;return o.kind==="tree"?[rect(x-100,z-140,.5,.5)]:o.kind==="box"&&o.solid?[rect(x-100,z-140,o.size[0],o.size[2])]:[]});
 for(const x of [-2.1,2.1])expected.push(rect(x-100,-158,.8,.8));
 // The Lantern Quay boardwalk gap is native-only: the server keeps the south rail solid.
 const halves=[rect(-113,-119,22,.4),rect(-87,-119,22,.4)].map(h=>expected.findIndex(r=>["minX","maxX","minZ","maxZ"].every(k=>r[k]===h[k])));
 assert(halves[0]>=0&&halves[1]===halves[0]+1,"split south rail present in the native layout");
 expected.splice(halves[0],2,rect(-100,-119,48,.4));
 assert.deepEqual(cfg.blockers,expected);
 // Native expansion is local-only until the shared map is explicitly admitted.
 assert.deepEqual(cfg.bounds,{minX:-123.5,maxX:-76.5,minZ:-160.5,maxZ:-119.5});
 for(const [x,z] of [[-75,-150],[-62,-149],[-31,-142],[-43,-124]])assert(!standable(cfg,x,z), "expanded Fen remains outside shared authority");
 assert(standable(cfg,-100,-121));assert(!standable(cfg,-124,-140));assert(!standable(cfg,-111,-137.6));assert(!standable(cfg,-97.9,-158));
 const seen=new Set(),todo=[[cfg.spawn.x,cfg.spawn.z]];
 for(let i=0;i<todo.length;i++){
  const [x,z]=todo[i],key=x+","+z;
  if(seen.has(key)||!standable(cfg,x,z,.35))continue;seen.add(key);
  for(const [dx,dz]of [[1,0],[-1,0],[0,1],[0,-1]])if(!seen.has((x+dx)+","+(z+dz)))todo.push([x+dx,z+dz]);
 }
 for(const row of [...content.regions[MAP].enemies.map(e=>[e[3],e[4]]),...content.regions[MAP].sites.map(s=>[s[2],s[3]]),[-100,-157]])assert(seen.has(Math.round(row[0])+","+Math.round(row[1])),row);
 const a=peer("a");a.dx=1;a.dz=0;for(let i=0;i<400;i++){a.lastIntentAt=1000+i*50;advance(a,50,a.lastIntentAt,cfg);assert(standable(cfg,a.x,a.z))}
});
test("Fen ecology: server range, unique claims, two distinct sluices and no forged damage",async()=>{
 let now=10000;const a=peer("a"),b=peer("b"),c=peer("c"),out=[],awards=[];
 const living=createLivingWorld({map:MAP,peers:new Map([[1,a],[2,b],[3,c]]),clock:()=>now,send:(ws,m)=>out.push({ws,m}),onReward:async(ws,p,r)=>awards.push({ws,r})});
 assert.equal(living.enemies.size,3);const [west,east]=living.sites;
 const send=async(ws,p,type,extra={})=>{now+=1200;await living.handle(ws,p,{type,...extra})};
 await send(1,a,"living_gather",{site_id:west.id});assert.equal(out.at(-1).m.code,"living_out_of_range");
 Object.assign(a,{x:west.x,z:west.z});Object.assign(b,{x:east.x,z:east.z});Object.assign(c,{x:west.x,z:west.z});
 await send(1,a,"living_gather",{site_id:west.id});assert.equal(awards.length,1);
 await send(1,a,"living_gather",{site_id:west.id});assert.equal(out.at(-1).m.code,"living_already_gathered");
 await send(1,a,"living_strike",{target_id:"fen_wick",damage:100000});assert.equal(out.at(-1).m.code,"living_invalid_target");
 await send(1,a,"living_attune",{site_id:west.id});await send(3,c,"living_attune",{site_id:west.id});assert.equal(awards.length,1);
 await send(2,b,"living_attune",{site_id:east.id});assert.equal(awards.length,4);
 assert(awards.slice(1).every(a=>a.r.key==="event:"+MAP+":0"&&a.r.quest==="fen_sluice_vigil"));
 await send(2,b,"living_attune",{site_id:east.id});assert.equal(awards.length,4);
 await send(1,a,"living_travel",{region:"chimecross"});assert.equal(out.at(-1).m.code,"living_route_unavailable");
});
test("Fen enemy defeat uses server-computed damage and awards only contributors",async()=>{
 let now=10000;const a=peer("a"),b=peer("b"),outsider=peer("c"),out=[],awards=[];
 const living=createLivingWorld({map:MAP,peers:new Map([[1,a],[2,b],[3,outsider]]),clock:()=>now,send:(ws,m)=>out.push({ws,m}),onReward:async(ws,p,r)=>awards.push({ws,r})});
 const entry=living.enemies.get("fen_wick");
 living.onJoin(1,a);
 await living.handle(3,outsider,{type:"living_strike",target_id:"fen_wick"});
 assert.equal(out.at(-1).m.code,"encounter_out_of_range");
 for(let i=0;i<20&&entry.enc.state().hp>0;i++){
  now+=1200;const p=i%2?a:b,ws=i%2?1:2,state=entry.enc.state();
  Object.assign(p,{x:state.x,z:state.z});
  await living.handle(ws,p,{type:"living_strike",target_id:"fen_wick"});
 }
 assert.equal(entry.enc.state().hp,0);
 await new Promise(r=>setImmediate(r));
 assert.deepEqual(awards.map(a=>a.ws).sort(),[1,2]);
 assert(awards.every(a=>a.r.item==="root_fibre"&&a.r.quest==="fen_wilds"));
});
test("private Fen vault needs spatial party at the actual gate; two waves and exact reward callback",async()=>{
 let now=10000;const a={...peer("a"),partyId:"p"},b={...peer("b"),partyId:"p"},outsider=peer("c",-100,-157),out=[],clears=[];
 const d=createDungeons({region:MAP,peers:new Map([[1,a],[2,b],[3,outsider]]),clock:()=>now,send:(ws,m)=>out.push({ws,m}),onClear:(id,entries)=>clears.push({id,entries})});
 const state=ws=>out.filter(e=>e.ws===ws&&e.m.type==="dungeon_state").at(-1)?.m;
 const send=(ws,p,type,action)=>{now+=1150;d.handle(ws,p,{type,...(type==="dungeon_move"?{direction:action}:action?{action}:{})})};
 const move=(ws,p,...dirs)=>dirs.forEach(dir=>send(ws,p,"dungeon_move",dir));
 send(1,a,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_party_required");
 Object.assign(a,{x:-100,z:-157});Object.assign(b,{x:-100,z:-157});
 b.spatialDungeon=false;send(1,a,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_party_not_ready");b.spatialDungeon=true;
 send(1,a,"dungeon_open");send(2,b,"dungeon_accept");assert.equal(state(1).name,"Siltbound Vault (Shared)");
 send(3,outsider,"dungeon_status");assert.equal(out.at(-1).m.code,"dungeon_not_found");
 move(1,a,"west","north");move(2,b,"east","north");
 send(1,a,"dungeon_action","attune");send(2,b,"dungeon_action","attune");assert.equal(state(1).hp,105);
 move(1,a,"east","north","north");move(2,b,"west","north","north");
 for(let i=0;i<12&&state(1).phase==="combat";i++){send(1,a,"dungeon_action","strike");send(2,b,"dungeon_action","strike")}
 assert.equal(state(1).phase,"checkpoint");
 move(1,a,"east","north","north");send(1,a,"dungeon_action","rally");assert.equal(state(1).hp,175);
 move(2,b,"west","north","north");
 for(let i=0;i<16&&state(1).phase==="combat";i++){send(1,a,"dungeon_action","strike");send(2,b,"dungeon_action","strike")}
 assert.equal(state(1).phase,"complete");assert.equal(clears.length,1);assert.deepEqual(clears[0].entries.map(e=>e[1].id).sort(),["a","b"]);
 await new Promise(r=>setImmediate(r));send(1,a,"dungeon_status");assert.equal(clears.length,1);
});
test("Fen rewards persist and replay once across two progression instances; no solo flags or Underroot credit",async()=>{
 const db=newDb();db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 try{
  const accountId=await repository.ensureAccount("https://qa.test","fen"),other=await repository.ensureAccount("https://qa.test","other"),char=await repository.createCharacter(accountId,"FenFrog","hammer");
  const p={...peer("a"),accountId,characterId:char.character_id},peers=new Map([[1,p]]),out=[];
  const a=createWorldProgression({peers,repository,send:(_,m)=>out.push(m)}),b=createWorldProgression({peers,repository,send:()=>{}});
  const reward={source:"regional_"+MAP,key:"event:"+MAP+":42",xp:30,coins:8,item:"fog_amber",quest:"fen_sluice_vigil"};
  await a.awardLiving(1,p,reward);await b.awardLiving(1,p,reward);
  await a.awardFenVault("test-run",[[1,p]]);await b.awardFenVault("test-run",[[1,p]]);
  const saved=await repository.progressionForAccount(accountId,char.character_id);
  assert.equal(saved.coins,26);assert.deepEqual(saved.inventory,{fog_amber:1,vault_shard:1});assert.deepEqual(saved.quests,{fen_sluice_vigil:1,fen_vault_clear:1});
  assert.equal(await repository.progressionForAccount(other,char.character_id),null);
  assert(await repository.persistPosition(accountId,char.character_id,{...cfg.spawn,regionId:MAP}));
  assert(out.some(m=>m.type==="progression_state"&&m.journal.some(q=>q.id==="fen_listening_waters")));
 }finally{await repository.close()}
});
test("real sockets: opt-in Fen instance, old client isolation, companion whitelist, no sentinel or other region packets",async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,instanceCap:3});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));const url="ws://127.0.0.1:"+server.address().port,all=[];
 async function join(map,cap,companion){
  const w=new WebSocket(url),events=[];all.push(w);w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m)),wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("Missing event: "+events.slice(-4).map(m=>m.type))};
  send({type:"join",name:"FenFrog"+all.length,class_id:"hammer",map,movement_protocol:"input_v1",living_world:true,regional_combat:true,willowmere:cap,spatial_dungeon:true,dungeons:true,companion_visual:cap,companion});
  return {w,send,wait,events,welcome:await wait(m=>m.type==="welcome")};
 }
 try{
  const a=await join(MAP,true,"lilychime"),b=await join(MAP,true,"mossbell"),legacy=await join(MAP,false,"lilychime"),c=await join("reedmarsh",true,"drizzlet");
  assert.equal(a.welcome.map,MAP);assert.equal(a.welcome.instance,b.welcome.instance);assert(a.welcome.features.includes("willowmere_fen_v1"));assert(a.welcome.features.includes("dungeons_v1"));assert(!a.welcome.features.includes("shared_encounter_v1"));
  assert.equal(legacy.welcome.map,"chimecross");assert(!legacy.welcome.features.includes("companion_visual_v1"));
  assert.equal(b.welcome.players.find(p=>p.id===a.welcome.id).companion,"lilychime");
  await a.wait(m=>m.type==="living_encounter_state"&&m.id==="fen_wick");await b.wait(m=>m.type==="living_state"&&m.region===MAP);
  a.send({type:"companion_appearance",companion:"unknown"});await a.wait(m=>m.code==="invalid_companion_appearance");
  a.send({type:"companion_appearance",companion:"hushcap",damage:1000});await a.wait(m=>m.code==="invalid_companion_appearance");
  a.send({type:"companion_appearance",companion:"hushcap"});await b.wait(m=>m.type==="player_appearance"&&m.companion==="hushcap");
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(m=>m.code==="event_not_in_region");
  a.send({type:"living_strike",target_id:"marsh_snail"});await a.wait(m=>m.code==="living_invalid_target");
  assert(!legacy.events.some(m=>m.region===MAP||m.id==="fen_wick"));assert(!c.events.some(m=>m.id==="fen_wick"));
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});
