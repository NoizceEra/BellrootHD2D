"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{randomUUID}=require("node:crypto"),fs=require("node:fs"),path=require("node:path");
const {content,compile}=require("../world_content"),{createLivingWorld}=require("../world_living"),{loadoutFor}=require("../world_loadout");
const {sanitizeLook,appearanceFor,FIELD_SLOTS}=require("../world_appearance");
test("regional craft trail validates all three authored creatures and their distinct rewards",async()=>{
 for(const [map,id,item]of [["chimecross","orchard_pealbud","peal_petal"],["cloudgrove","sky_starspool","star_silk"],["reedmarsh","marsh_fogwarden","fog_amber"]]){
  let now=10000;const p={id:"frog",name:"Frog",joined:true,mode:"input_v1",classId:"hammer",regionalCombat:true,livingWorld:true};
  const peers=new Map([[1,p]]),rewards=[];
  const living=createLivingWorld({map,peers,clock:()=>now,send:()=>{},onReward:async(_,p,reward)=>rewards.push(reward)});
  const enemy=living.enemies.get(id);assert(enemy);const pos=enemy.enc.state();p.x=pos.x;p.z=pos.z;
  living.onJoin(1,p);
  for(let i=0;i<15&&enemy.enc.state().hp>0;i++){now+=1200;await living.handle(1,p,{type:"living_strike",target_id:id});}
  await new Promise(r=>setImmediate(r));
  assert.equal(enemy.enc.state().hp,0);assert.equal(rewards.length,1);
  assert.equal(rewards[0].item,item);assert.equal(rewards[0].quest,content.behaviours[id].reward.quest);assert.equal(rewards[0].xp,18);assert.equal(rewards[0].coins,3);
 }
 const d=structuredClone(content.data);d.behaviours.orchard_pealbud.reward.item="w_hammer4";
 assert.throws(()=>compile(d),/invalid creature reward/);
});
test("regional loot receipt replay, tier-four craft and owned equipment persist without cosmetic authority",async()=>{
 const {newDb,DataType}=require("pg-mem"),db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 for(const f of ["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"])db.public.none(fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,""));
 const {Pool}=db.adapters.createPg(),repo=require("../world_repository").createWorldRepository(new Pool());
 try{
  const accountId=await repo.ensureAccount("https://r23.test","owner"),char=await repo.createCharacter(accountId,"TrailFrog","hammer"),identity={accountId,characterId:char.character_id};
  const grant={...identity,mutationId:randomUUID(),coins:100,items:{fog_amber:3,iron_bloom:2,vault_shard:1},quests:{research_fogwarden:1}};
  await repo.applyEarnedReward(grant);await repo.applyEarnedReward(grant);
  assert.equal((await repo.progressionForAccount(accountId,char.character_id)).inventory.fog_amber,3);
  assert.equal((await repo.progressionForAccount(accountId,char.character_id)).quests.research_fogwarden,1);
  await repo.economy.ready();
  await repo.economy.mutate(identity,"craft",{item_id:"w_hammer4"},randomUUID());
  await repo.economy.mutate(identity,"equip",{item_id:"w_hammer4"},randomUUID());
  const snapshot=await repo.progressionForAccount(accountId,char.character_id);
  assert.equal(snapshot.inventory.w_hammer4,1);assert.equal(snapshot.inventory.fog_amber,undefined);
  const p={...identity,classId:"hammer",selectionEpoch:1,progressionCharacterId:char.character_id,progressionEpoch:1,trialProgress:snapshot,look:"look:robe0.hood.staff4"};
  assert.equal(loadoutFor(p).power_percent,35);
  p.look="look:plate2.helm.hammer3";assert.equal(loadoutFor(p).power_percent,35);
  for(const [id,r]of Object.entries(content.recipes).filter(([id])=>id.endsWith("4"))){assert(content.items[id]);assert(Object.keys(r.materials).some(i=>["peal_petal","star_silk","fog_amber"].includes(i)))}
 }finally{await repo.close()}
});
test("field wardrobe protocol accepts only known slot choices and strips suffix for legacy recipients",()=>{
 const base="look:robe0.hood.staff0",full=base+"|barkplate,orchard-breeches,acorn-boots,acorn-circlet,brass-spectacles,grass-blade,rootbound-staff";
 assert.equal(sanitizeLook(full,"bellstaff",true),full);
 assert.equal(sanitizeLook(full,"bellstaff"),base);
 assert.equal(appearanceFor(full,false),base);
 assert.equal(appearanceFor(full,true),full);
 for(const bad of [base+"|../private,,,,,,",base+"|barkplate",base+"|,,,,,,",base+"|mistcap,,,,,,",base+"|barkplate,,,,,,|x","look:leather0.none.bow0|,,,,,,rootbound-staff"])assert.notEqual(sanitizeLook(bad,"bellstaff",true),bad);
 const gd=fs.readFileSync(path.join(__dirname,"../../../scripts/field_wardrobe.gd"),"utf8");
 for(const choices of FIELD_SLOTS)for(const id of choices)assert(gd.includes('"'+id+'"'),id+" missing in Godot wardrobe");
});
test("mixed-capability WebSockets distribute the correct appearance without reconnecting",async()=>{
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,w=>world.wss.emit("connection",w,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));const sockets=[];
 async function join(name,field){
  const w=new WebSocket("ws://127.0.0.1:"+server.address().port),events=[];sockets.push(w);
  w.on("message",b=>events.push(JSON.parse(String(b))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m)),wait=async pred=>{const end=Date.now()+4000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,15))}throw Error("Missing packet "+name)};
  send({type:"join",name,class_id:"bellstaff",map:"chimecross",field_wardrobe:field});
  return {send,wait,welcome:await wait(m=>m.type==="welcome")};
 }
 try{
  const a=await join("Wardrobe",true),b=await join("Viewer",true),old=await join("Legacy",false);
  assert(a.welcome.features.includes("field_wardrobe_v1"));assert(!old.welcome.features.includes("field_wardrobe_v1"));
  const full="look:robe0.hood.staff0|barkplate,,,,,,rootbound-staff";
  a.send({type:"appearance",look:full});
  assert.equal((await b.wait(m=>m.type==="player_appearance"&&m.id===a.welcome.id)).look,full);
  assert.equal((await old.wait(m=>m.type==="player_appearance"&&m.id===a.welcome.id)).look,appearanceFor(full,false));
  const late=await join("Late",false);
  assert.equal(late.welcome.players.find(p=>p.id===a.welcome.id).look,appearanceFor(full,false));
 }finally{for(const w of sockets)w.terminate();await world.close();server.close()}
});

test("settlement buildings block shared movement, while doors remain reachable",()=>{
 const {MAPS,standable}=require("../world_movement"),data=require("../settlement_collision.json");
 for(const [region,rows]of Object.entries(data))for(const b of rows.filter(r=>r.id)){
  const x=(b.minX+b.maxX)/2,z=(b.minZ+b.maxZ)/2;
  assert(!standable(MAPS[region],x,z,.25),b.id);
  assert(standable(MAPS[region],x,z+1.9,.25),b.id+" entrance");
 }
});
test("new weapon skins are only accepted for the matching family",()=>{
 for(const [family,skin]of [["staff","moonfire-staff"],["sword","sunleaf-blade"],["bow","moonweave-bow"],["hammer","amber-maul"],["hook","silver-reedhook"]]){
  const look="look:robe0.none."+family+"0|amberplate,,,,,,"+skin;
  assert.equal(sanitizeLook(look,"bellstaff",true),look);
  assert.notEqual(sanitizeLook(look.replace(family+"0","lance0"),"bellstaff",true),look.replace(family+"0","lance0"));
 }
 assert.equal(FIELD_SLOTS.flat().length,87);
 const willow="look:robe0.none.staff0|reedmantle,orchard-breeches,mudstep-boots,willowleaf-cap,reedglass-mask,reed-whistle,tidebell-staff";
 assert.equal(sanitizeLook(willow,"bellstaff",true),willow);
 assert.equal(appearanceFor(willow,false),"look:robe0.none.staff0");
});

test("shared earned wardrobe rejects forged local progression and unlocks exact server thresholds",()=>{
 const {EARNED,wardrobeState,authorizedLook,wardrobeOwned,FIELD_SLOTS}=require("../world_appearance");
 for(const [id,[key,min]] of Object.entries(EARNED)){
  assert(FIELD_SLOTS.flat().includes(id));
  const mastery=["smithing","tailoring"].includes(key),bucket=mastery?"professionMastery":"quests";
  assert(!wardrobeOwned({flags:{[key]:999}},id));
  assert(!wardrobeOwned({[bucket]:{[key]:min-1}},id));
  assert(wardrobeOwned({[bucket]:{[key]:min}},id));
 }
 const base="look:plate0.helm.hammer0",look=base+"|ember-sentinel,,acorn-boots,,,,bellfoundry-maul";
 assert.equal(authorizedLook(look,null),base+"|,,acorn-boots,,,,");
 assert.equal(authorizedLook(look,{professionMastery:{smithing:40}}),look);
 assert(wardrobeState(null).locked.includes("ember-sentinel"));
 const city=base+"|lebellia-watch-cuirass,lebellia-watch-greaves,lebellia-watch-boots,lebellia-watch-crest,,,";
 assert.equal(sanitizeLook(city,"hammer",true),city);
 assert.equal(authorizedLook(city,{flags:{testimonies:["lebellia_charter","lebellia_council","lebellia_records"]}}),base);
 assert.equal(authorizedLook(city,{professionMastery:{tailoring:14}}),base);
 assert.equal(authorizedLook(city,{professionMastery:{tailoring:15}}),city);
});
