"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {randomUUID}=require("node:crypto"),{newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createEconomyController}=require("../world_economy_controller");
const {loadoutFor,damageWithLoadout}=require("../world_loadout");
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),r=createWorldRepository(new Pool()),e=r.economy;
 const a={},c={};
 for(const name of ["Moss","Fern","Reed"]){
  const accountId=await r.ensureAccount("https://qa.test",name);
  const character=await r.createCharacter(accountId,name,name==="Fern"?"bow":"hammer");
  a[name]={accountId,characterId:character.character_id};c[name]=character;
  await r.applyEarnedReward({...a[name],mutationId:randomUUID(),coins:1000,items:{sentinel_leaf:5,driftglass:4,vault_shard:2}});
 }
 assert(await e.ready());assert(await r.social.ready());
 return {r,e,a,c};
}
const act=(e,id,action,data,nonce=randomUUID())=>e.mutate(id,action,data,nonce);
test("gathering mastery commits with reward, survives replay and stays character-specific",async()=>{
 const {r,e,a}=await fixture();
 try{
  const grant={...a.Moss,mutationId:randomUUID(),items:{root_fibre:1},profession:"gathering"};
  await r.applyEarnedReward(grant);assert((await r.applyEarnedReward(grant)).duplicate);
  assert.equal((await e.snapshot(a.Moss)).professions.gathering.xp,1);
  assert.equal((await e.snapshot(a.Fern)).professions.gathering.xp,0);
  for(let i=0;i<4;i++)await r.applyEarnedReward({...grant,mutationId:randomUUID()});
  const state=await e.snapshot(a.Moss);assert.equal(state.professions.gathering.rank,"Apprentice");
  assert.equal(state.professions.smithing.xp,0);
  const progress=await r.progressionForAccount(a.Moss.accountId,a.Moss.characterId);
  assert.equal(progress.professionMastery.gathering,5);
  assert(!Object.keys(progress.quests).some(k=>k.startsWith("_server_profession_")));
  await assert.rejects(r.applyEarnedReward({...grant,mutationId:randomUUID(),profession:"forged"}),/invalid_reward/);
 }finally{await r.close()}
});
test("legacy loadout converts once to owned gear, manual equip and unequip control actual stats",async()=>{
 const {r,e,a}=await fixture();
 try{
  const first=await e.snapshot(a.Moss);
  assert.equal(first.equipment.weapon,"w_hammer2");assert.equal(first.inventory.w_hammer0,1);assert.equal(first.inventory.w_hammer2,1);
  await assert.rejects(act(e,a.Moss,"equip",{item_id:"w_bow2"}),/economy_incompatible_item/);
  await assert.rejects(act(e,a.Moss,"sell",{item_id:"w_hammer2",quantity:1}),/economy_item_equipped/);
  await act(e,a.Moss,"unequip",{slot:"weapon"});
  const peer={...a.Moss,classId:"hammer",selectionEpoch:1,progressionEpoch:1,progressionCharacterId:a.Moss.characterId,trialProgress:await r.progressionForAccount(a.Moss.accountId,a.Moss.characterId)};
  assert.equal(loadoutFor(peer).weapon.name,"Unequipped");assert.equal(damageWithLoadout(peer,20),20);
  await act(e,a.Moss,"equip",{item_id:"w_hammer2"});
  peer.trialProgress=await r.progressionForAccount(a.Moss.accountId,a.Moss.characterId);
  assert.equal(damageWithLoadout(peer,20),24);
  await act(e,a.Moss,"sell",{item_id:"sentinel_leaf",quantity:5});
  assert.equal((await e.snapshot(a.Moss)).equipment.weapon,"w_hammer2");
 }finally{await r.close()}
});
test("merchant server prices, bounded stock and receipt replay conflict",async()=>{
 const {r,e,a}=await fixture();
 try{
  const nonce=randomUUID();
  await act(e,a.Moss,"buy",{item_id:"root_fibre",quantity:3,price:0},nonce);
  assert((await act(e,a.Moss,"buy",{item_id:"root_fibre",quantity:3},nonce)).duplicate);
  await assert.rejects(act(e,a.Moss,"buy",{item_id:"root_fibre",quantity:4},nonce),/economy_receipt_conflict/);
  await assert.rejects(act(e,a.Fern,"buy",{item_id:"root_fibre",quantity:3},nonce),/economy_receipt_conflict/);
  const s=await e.snapshot(a.Moss);assert.equal(s.coins,988);assert.equal(s.inventory.root_fibre,3);
  await act(e,a.Moss,"buy",{item_id:"w_hammer1",quantity:10});
  await assert.rejects(act(e,a.Fern,"buy",{item_id:"w_hammer1",quantity:1}),/economy_out_of_stock/);
  assert.equal((await e.snapshot(a.Fern)).coins,1000);
  assert.equal((await e.market()).find(i=>i.id==="w_hammer1").remaining,0);
  await assert.rejects(act(e,a.Moss,"buy",{item_id:"root_fibre",quantity:-1}),/economy_invalid_item/);
  await assert.rejects(act(e,a.Moss,"buy",{item_id:"vault_shard",quantity:1}),/economy_invalid_item/);
 }finally{await r.close()}
});
test("craft consumes exact materials and currency, preserves balances on invalid request",async()=>{
 const {r,e,a}=await fixture();
 try{
  await act(e,a.Moss,"buy",{item_id:"iron_bloom",quantity:2});
  const before=await e.snapshot(a.Moss);
  const id=randomUUID();
  await act(e,a.Moss,"craft",{item_id:"w_hammer3"},id);
  assert((await act(e,a.Moss,"craft",{item_id:"w_hammer3"},id)).duplicate);
  const s=await e.snapshot(a.Moss);
  assert.equal(s.coins,before.coins-18);assert.equal(s.inventory.driftglass,before.inventory.driftglass-2);assert.equal(s.inventory.vault_shard,before.inventory.vault_shard-1);assert.equal(s.inventory.iron_bloom,undefined);assert.equal(s.inventory.w_hammer3,1);
  assert.equal(s.professions.smithing.xp,3);assert.equal(s.professions.tailoring.xp,0);
  assert.equal((await e.snapshot(a.Fern)).professions.smithing.xp,0);
  const progress=await r.progressionForAccount(a.Moss.accountId,a.Moss.characterId);assert(!Object.keys(progress.quests).some(k=>k.startsWith("_server_profession_")));
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_hammer3"}),/economy_missing_item/);
  assert.deepEqual(await e.snapshot(a.Moss),s);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_bow3"}),/economy_incompatible_item/);
  await act(e,a.Moss,"equip",{item_id:"w_hammer3"});
  assert.equal((await e.snapshot(a.Moss)).equipment.weapon,"w_hammer3");
 }finally{await r.close()}
});
test("atomic trade conserves items and currency, denies replay mismatch, blocks and missing assets",async()=>{
 const {r,e,a}=await fixture();
 try{
  const oa={coins:20,items:{sentinel_leaf:2}},ob={coins:10,items:{driftglass:1}},id=randomUUID();
  await e.settle(a.Moss,a.Fern,oa,ob,id);assert((await e.settle(a.Moss,a.Fern,oa,ob,id)).duplicate);
  const m=await e.snapshot(a.Moss),f=await e.snapshot(a.Fern);
  assert.equal(m.coins+f.coins,2000);assert.equal(m.coins,990);assert.equal(f.coins,1010);assert.equal(m.inventory.sentinel_leaf+f.inventory.sentinel_leaf,10);assert.equal(m.inventory.driftglass+f.inventory.driftglass,8);
  await assert.rejects(e.settle(a.Moss,a.Fern,{coins:0,items:{sentinel_leaf:99}},ob,randomUUID()),/economy_missing_item/);
  await assert.rejects(e.settle(a.Moss,a.Fern,oa,{coins:0,items:{w_bow2:1}},randomUUID()),/economy_item_equipped/);
  await assert.rejects(e.settle(a.Moss,a.Fern,oa,{coins:0,items:{w_bow0:1}},randomUUID()),/economy_invalid_offer/);
  assert.deepEqual(await e.snapshot(a.Moss),m);assert.deepEqual(await e.snapshot(a.Fern),f);
  await r.social.mutate(a.Fern.accountId,"block",{handle:"Moss"});
  await assert.rejects(e.settle(a.Moss,a.Fern,oa,ob,randomUUID()),/economy_trade_blocked/);
  await assert.rejects(e.settle(a.Moss,a.Moss,oa,ob,randomUUID()),/economy_invalid_trade/);
 }finally{await r.close()}
});
test("trade controller consent, offer revision, cancellation, range and outsider isolation",async()=>{
 const {r,e,a}=await fixture();
 try{
  let now=10000;const out=[],everyone=new Map(),inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
  for(const name of ["Moss","Fern","Reed"])everyone.set(name,{...a[name],id:name,name,joined:true,economyEnabled:true,progressionCharacterId:a[name].characterId,inst,x:.6,z:1.8});
  const ctl=createEconomyController({repository:r,everyone,clock:()=>now,send:(ws,msg)=>out.push({ws,msg})});
  const send=async(name,msg)=>{now+=500;return ctl.handle(name,everyone.get(name),msg)};
  const last=name=>out.filter(x=>x.ws===name&&x.msg.type==="trade_state").at(-1)?.msg;
  await send("Moss",{type:"trade_open",target_id:"Fern"});const id=last("Moss").id;
  assert(last("Fern").can_accept);assert(!last("Moss").can_accept);assert(!last("Reed"));
  await send("Reed",{type:"trade_accept",trade_id:id});assert.equal(out.at(-1).msg.code,"economy_trade_unavailable");
  await send("Fern",{type:"trade_accept",trade_id:id});
  await send("Moss",{type:"trade_offer",trade_id:id,revision:1,offer:{coins:25,items:{}}});
  await send("Moss",{type:"trade_confirm",trade_id:id,revision:2});assert(last("Moss").confirmed);
  await send("Fern",{type:"trade_offer",trade_id:id,revision:2,offer:{coins:0,items:{driftglass:1}}});assert(!last("Moss").confirmed);
  await send("Moss",{type:"trade_confirm",trade_id:id,revision:2});assert.equal(out.at(-1).msg.code,"economy_trade_stale");
  await send("Moss",{type:"trade_confirm",trade_id:id,revision:3});
  await send("Fern",{type:"trade_confirm",trade_id:id,revision:3});
  assert(out.some(x=>x.msg.type==="trade_closed"&&x.msg.notice.includes("completed")));
  assert.equal((await e.snapshot(a.Moss)).coins,975);assert.equal((await e.snapshot(a.Moss)).inventory.driftglass,5);
  await send("Moss",{type:"trade_open",target_id:"Fern"});everyone.get("Fern").x=100;ctl.update();
  assert(out.at(-1).msg.notice.includes("expired"));
  await send("Fern",{type:"economy_action",action:"buy",item_id:"root_fibre",quantity:1,request_id:randomUUID()});
  assert.equal(out.at(-1).msg.code,"economy_merchant_out_of_range");
 }finally{await r.close()}
});

test("real authenticated sockets: economy, ownership, two-party trade and reconnect",async()=>{
 const {r,e,a,c}=await fixture();
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:r,signingKey:"m33-local-test-signing-key-not-production",oidcVerifier:{verifyToken:async token=>({issuer:"https://qa.test",subject:token})}});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 async function join(name){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(resolve=>setTimeout(resolve,15))}throw Error("missing event: "+events.slice(-5).map(m=>m.type))};
  send({type:"join",name,class_id:c[name].calling,oidc_token:name,map:"chimecross",social:true,economy:true,movement_protocol:"input_v1"});
  const welcome=await wait(m=>m.type==="welcome");assert(welcome.features.includes("economy_v1"));
  await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:c[name].character_id});await wait(m=>m.type==="progression_state");
  return {w,events,send,wait,welcome};
 }
 const pause=()=>new Promise(resolve=>setTimeout(resolve,500));
 try{
  const m=await join("Moss"),f=await join("Fern"),x=await join("Reed");
  m.send({type:"economy_get"});await m.wait(p=>p.type==="economy_state"&&p.merchant);
  await pause();m.send({type:"economy_action",action:"buy",item_id:"root_fibre",quantity:2,request_id:randomUUID(),price:0});
  await m.wait(p=>p.type==="economy_state"&&p.inventory.root_fibre===2&&p.coins===992);
  await pause();m.send({type:"trade_open",target_id:f.welcome.id});
  const invite=await f.wait(p=>p.type==="trade_state"&&p.phase==="invite");
  assert(invite.can_accept);
  f.send({type:"trade_accept",trade_id:invite.id});await m.wait(p=>p.type==="trade_state"&&p.phase==="offer");
  await pause();m.send({type:"trade_offer",trade_id:invite.id,revision:1,offer:{coins:5,items:{root_fibre:1}}});
  await f.wait(p=>p.type==="trade_state"&&p.revision===2);
  f.send({type:"trade_offer",trade_id:invite.id,revision:2,offer:{coins:0,items:{driftglass:1}}});
  await m.wait(p=>p.type==="trade_state"&&p.revision===3);await pause();
  m.send({type:"trade_confirm",trade_id:invite.id,revision:3});
  await f.wait(p=>p.type==="trade_state"&&p.revision===3&&p.other_confirmed);
  f.send({type:"trade_confirm",trade_id:invite.id,revision:3});
  await m.wait(p=>p.type==="trade_closed"&&p.notice.includes("completed"));
  await f.wait(p=>p.type==="economy_state"&&p.inventory.root_fibre===1);
  assert(!x.events.some(p=>p.type==="trade_state"));
  assert.equal((await e.snapshot(a.Moss)).coins,987);
  await new Promise(resolve=>{m.w.once("close",resolve);m.w.close()});
  const again=await join("Moss");again.send({type:"economy_get"});
  const persisted=await again.wait(p=>p.type==="economy_state");
  assert.equal(persisted.coins,987);assert.equal(persisted.inventory.driftglass,5);assert.equal(persisted.inventory.root_fibre,1);
 }finally{for(const w of all)w.terminate();await world.close();server.close();await r.close()}
});

test("Fen masterwork counter requires authoritative quest mastery, proximity and tier four",async()=>{
 const {r,e,a}=await fixture();
 try{
  let now=10000;const out=[],inst={map:"willowmere_fen",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
  const p={...a.Moss,id:"Moss",name:"Moss",joined:true,economyEnabled:true,mode:"input_v1",chorlingAuthority:true,progressionCharacterId:a.Moss.characterId,progressionEpoch:0,inst,x:-100,z:-121};
  const everyone=new Map([["Moss",p]]),ctl=createEconomyController({repository:r,everyone,clock:()=>now,send:(_,m)=>out.push(m)});
  const send=async(msg)=>{now+=500;return ctl.handle("Moss",p,msg)};
  const refresh=async()=>{p.trialProgress=await r.progressionForAccount(p.accountId,p.characterId)};
  await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),items:{fog_amber:3,iron_bloom:2}});
  await refresh();const initial=await e.snapshot(a.Moss);
  const craft={type:"economy_action",action:"craft",item_id:"w_hammer4",request_id:randomUUID()};
  await send(craft);assert.equal(out.at(-1).code,"economy_fen_masterwork_locked");
  await send({...craft,mastery:999});assert.equal(out.at(-1).code,"economy_fen_masterwork_locked");
  assert.deepEqual(await e.snapshot(a.Moss),initial);
  for(let i=0;i<2;i++)await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),quests:{fen_sluice_vigil:1}});
  await refresh();p.x=-80;
  await send(craft);assert.equal(out.at(-1).code,"economy_merchant_out_of_range");
  p.x=-100;
  await send({...craft,item_id:"w_hammer3",request_id:randomUUID()});assert.equal(out.at(-1).code,"economy_fen_masterwork_locked");
  await send({type:"economy_action",action:"buy",item_id:"root_fibre",quantity:1,request_id:randomUUID()});assert.equal(out.at(-1).code,"economy_merchant_out_of_range");
  await send({type:"economy_get"});
  const state=out.at(-1);assert.equal(state.crafting_location,"Fen Masterwork Counter");assert.equal(state.merchant,false);assert.equal(state.fen_master,true);
  assert(state.recipes.find(r=>r.id==="w_hammer4").available_here);assert(!state.recipes.find(r=>r.id==="w_hammer3").available_here);
  await send(craft);assert.equal(out.at(-1).type,"economy_notice");
  const result=await e.snapshot(a.Moss);assert.equal(result.inventory.w_hammer4,1);assert.equal(result.coins,initial.coins-28);assert.equal(result.inventory.fog_amber,undefined);assert.equal(result.inventory.iron_bloom,undefined);assert.equal(result.inventory.vault_shard,initial.inventory.vault_shard-1);
  await send(craft);assert.deepEqual(await e.snapshot(a.Moss),result);
  p.progressionEpoch=999;await send({...craft,request_id:randomUUID()});assert.equal(out.at(-1).code,"economy_fen_masterwork_locked");
 }finally{await r.close()}
});

test("cooking creates tradeable provisions, enforces mastery, consumes inputs and rejects replay abuse",async()=>{
 const {r,e,a}=await fixture();
 try{
  await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),items:{root_fibre:10,peal_petal:10,fog_amber:3}});
  await e.snapshot(a.Moss);const initial=await e.snapshot(a.Moss);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"pealpetal_tea",mastery:100}),/economy_profession_locked/);
  assert.deepEqual(await e.snapshot(a.Moss),initial);
  const nonce=randomUUID();
  await act(e,a.Moss,"craft",{item_id:"rootleaf_broth"},nonce);
  assert((await act(e,a.Moss,"craft",{item_id:"rootleaf_broth"},nonce)).duplicate);
  const once=await e.snapshot(a.Moss);
  assert.equal(once.professions.cooking.xp,1);assert.equal(once.inventory.rootleaf_broth,1);
  assert.equal(once.inventory.root_fibre,9);assert.equal(once.inventory.sentinel_leaf,4);assert.equal(once.coins,999);
  for(let i=0;i<4;i++)await act(e,a.Moss,"craft",{item_id:"rootleaf_broth"});
  assert.equal((await e.snapshot(a.Moss)).professions.cooking.rank,"Apprentice");
  for(let i=0;i<5;i++)await act(e,a.Moss,"craft",{item_id:"pealpetal_tea"});
  const trained=await e.snapshot(a.Moss);assert.equal(trained.professions.cooking.xp,15);
  assert.equal(trained.inventory.pealpetal_tea,5);assert.equal(trained.inventory.peal_petal,undefined);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"fen_lantern_stew"}),/economy_missing_item/);
  assert.deepEqual(await e.snapshot(a.Moss),trained);
  assert.equal((await e.snapshot(a.Fern)).professions.cooking.xp,0);
  assert.equal(trained.professions.smithing.xp,0);
  await act(e,a.Moss,"sell",{item_id:"rootleaf_broth",quantity:1});
  assert.equal((await e.snapshot(a.Moss)).coins,trained.coins+5);
  assert.deepEqual(e.validateOffer({coins:0,items:{pealpetal_tea:1}}),{coins:0,items:{pealpetal_tea:1}});
 }finally{await r.close()}
});
test("regional cooking station cannot be spoofed from Chimecross or out of range",async()=>{
 const {r,e,a}=await fixture();
 try{
  let now=10000;const out=[],inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
  const p={...a.Moss,id:"Moss",name:"Moss",joined:true,economyEnabled:true,mode:"input_v1",chorlingAuthority:true,progressionCharacterId:a.Moss.characterId,progressionEpoch:0,inst,x:.6,z:1.8};
  const ctl=createEconomyController({repository:r,everyone:new Map([["Moss",p]]),clock:()=>now,send:(_,m)=>out.push(m)});
  const send=async msg=>{now+=500;return ctl.handle("Moss",p,msg)};
  await send({type:"economy_get"});assert(out.at(-1).recipes.find(r=>r.id==="rootleaf_broth").available_here);
  assert(!out.at(-1).recipes.find(r=>r.id==="pealpetal_tea").mastery_met);
  await send({type:"economy_action",action:"craft",item_id:"fen_lantern_stew",request_id:randomUUID(),station:"willowmere_fen"});assert.equal(out.at(-1).code,"economy_cooking_station_required");
  p.x=30;await send({type:"economy_action",action:"craft",item_id:"rootleaf_broth",request_id:randomUUID()});assert.equal(out.at(-1).code,"economy_cooking_station_required");
  inst.map="willowmere_fen";p.x=-100;p.z=-121;
  await send({type:"economy_get"});assert(!out.at(-1).recipes.find(r=>r.id==="fen_lantern_stew").available_here);
  for(let i=0;i<2;i++)await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),quests:{fen_sluice_vigil:1}});
  p.trialProgress=await r.progressionForAccount(p.accountId,p.characterId);
  await send({type:"economy_get"});assert(out.at(-1).recipes.find(r=>r.id==="fen_lantern_stew").available_here);
 }finally{await r.close()}
});

test("field provisions are consumed once, persist per character and boost only the next gathering receipt",async()=>{
 const {r,e,a}=await fixture();
 try{
  await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),items:{root_fibre:4}});
  await act(e,a.Moss,"craft",{item_id:"rootleaf_broth"});
  await act(e,a.Moss,"craft",{item_id:"rootleaf_broth"});
  const nonce=randomUUID(),meal={item_id:"rootleaf_broth"};
  await act(e,a.Moss,"eat",meal,nonce);
  assert((await act(e,a.Moss,"eat",meal,nonce)).duplicate);
  let state=await e.snapshot(a.Moss);
  assert.equal(state.inventory.rootleaf_broth,1);
  assert.equal(state.provision_bonus,1);
  assert.equal((await e.snapshot(a.Fern)).provision_bonus,0);
  await assert.rejects(act(e,a.Moss,"eat",meal),/economy_provision_active/);
  await assert.rejects(act(e,a.Moss,"eat",{item_id:"sentinel_leaf"}),/economy_invalid_provision/);
  await r.applyEarnedReward({...a.Moss,mutationId:randomUUID(),items:{root_fibre:1}});
  assert.equal((await e.snapshot(a.Moss)).provision_bonus,1);
  const grant={...a.Moss,mutationId:randomUUID(),items:{root_fibre:1},profession:"gathering"};
  const earned=await r.applyEarnedReward(grant);
  assert.equal(earned.provision_bonus,1);
  assert.equal((await r.applyEarnedReward(grant)).duplicate,true);
  state=await e.snapshot(a.Moss);
  assert.equal(state.inventory.root_fibre,5);
  assert.equal(state.provision_bonus,0);
  assert(!Object.hasOwn((await r.progressionForAccount(a.Moss.accountId,a.Moss.characterId)).quests,"_server_provision_gathering"));
  await act(e,a.Moss,"eat",meal);
  assert.equal((await e.snapshot(a.Moss)).inventory.rootleaf_broth,undefined);
  await assert.rejects(act(e,a.Moss,"eat",meal),/economy_provision_active/);
  await r.applyEarnedReward({...grant,mutationId:randomUUID()});
  await assert.rejects(act(e,a.Moss,"eat",meal),/economy_missing_item/);
 }finally{await r.close()}
});

test("tier>=2 recipes are discovered by signature material or owned piece and persist per character",async()=>{
 const {r,e,a}=await fixture();
 try{
  const accountId=await r.ensureAccount("https://qa.test","Pip");
  const character=await r.createCharacter(accountId,"Pip","hammer");
  const pip={accountId,characterId:character.character_id};
  await r.applyEarnedReward({...pip,mutationId:randomUUID(),coins:500,items:{sentinel_leaf:2,iron_bloom:2}});
  const before=await e.snapshot(pip);
  assert(before.known_recipes.includes("w_hammer1"));assert(!before.known_recipes.includes("w_hammer2"));assert(!before.known_recipes.includes("w_hammer4"));
  const nonce=randomUUID();
  await assert.rejects(act(e,pip,"craft",{item_id:"w_hammer2",known:true,discovered:true},nonce),/economy_recipe_unknown/);
  assert.deepEqual(await e.snapshot(pip),before);
  await act(e,pip,"buy",{item_id:"root_fibre",quantity:2});
  await act(e,pip,"craft",{item_id:"w_hammer1"});
  await r.applyEarnedReward({...pip,mutationId:randomUUID(),items:{sentinel_leaf:2,driftglass:1}});
  const learnedSnap=await e.snapshot(pip);
  assert(learnedSnap.known_recipes.includes("w_hammer2"));
  assert(learnedSnap.learned_recipes.includes("w_hammer2"));
  assert.deepEqual((await e.snapshot(pip)).learned_recipes,[]);
  const crafted=await act(e,pip,"craft",{item_id:"w_hammer2"},nonce);
  assert.equal(crafted.inventory.w_hammer2,1);assert.equal(crafted.inventory.driftglass,undefined);
  await act(e,pip,"sell",{item_id:"w_hammer2",quantity:1});
  const after=await e.snapshot(pip);
  assert(after.known_recipes.includes("w_hammer2"));assert.equal(after.inventory.w_hammer2,undefined);
  await act(e,a.Moss,"buy",{item_id:"iron_bloom",quantity:2});
  await act(e,a.Moss,"craft",{item_id:"w_hammer3"});
  const settled=await e.settle(a.Moss,pip,{coins:0,items:{w_hammer3:1}},{coins:1,items:{}},randomUUID());
  assert(settled.learned_recipes[pip.characterId].includes("w_hammer3"));
  assert(!settled.learned_recipes[a.Moss.characterId].includes("w_hammer3"));
  const traded=await e.snapshot(pip);
  assert(traded.known_recipes.includes("w_hammer3"));assert.equal(traded.inventory.vault_shard,undefined);
  assert(!traded.known_recipes.includes("w_hammer4"));
  const progress=await r.progressionForAccount(pip.accountId,pip.characterId);
  assert(!Object.keys(progress.quests).some(k=>k.startsWith("_server_recipe_")));
  const out=[],inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
  const p={...pip,id:"Pip",name:"Pip",joined:true,economyEnabled:true,mode:"input_v1",progressionCharacterId:pip.characterId,progressionEpoch:0,inst,x:.6,z:1.8};
  const ctl=createEconomyController({repository:r,everyone:new Map([["Pip",p]]),send:(_,m)=>out.push(m)});
  await ctl.handle("Pip",p,{type:"economy_get"});
  const state=out.at(-1),unknown=state.recipes.find(x=>x.id==="w_hammer4"),knownRecipe=state.recipes.find(x=>x.id==="w_hammer2");
  assert.equal(unknown.known,false);assert.equal(unknown.hint,"fog_amber");assert.equal(unknown.materials,undefined);assert.equal(unknown.available_here,false);
  assert.equal(knownRecipe.known,true);assert.equal(knownRecipe.materials.driftglass,1);
  assert.deepEqual(state.learned_recipes,[]);
  const wrenAccount=await r.ensureAccount("https://qa.test","Juniper");
  const wrenCharacter=await r.createCharacter(wrenAccount,"Juniper","hammer");
  const wren={accountId:wrenAccount,characterId:wrenCharacter.character_id};
  await r.applyEarnedReward({...wren,mutationId:randomUUID(),items:{driftglass:1}});
  const wrenPeer={...wren,id:"Juniper",name:"Juniper",joined:true,economyEnabled:true,mode:"input_v1",progressionCharacterId:wren.characterId,progressionEpoch:0,inst,x:.6,z:1.8};
  let wrenClock=100000;const wrenCtl=createEconomyController({repository:r,everyone:new Map([["Juniper",wrenPeer]]),send:(_,m)=>out.push(m),clock:()=>wrenClock});
  await wrenCtl.handle("Juniper",wrenPeer,{type:"economy_get"});
  assert.deepEqual(out.at(-1).learned_recipes.map(x=>x.id).sort(),["a_heavy2","w_hammer2"]);
  wrenClock+=1000;await wrenCtl.handle("Juniper",wrenPeer,{type:"economy_get"});
  assert.deepEqual(out.at(-1).learned_recipes,[]);
  await r.applyEarnedReward({...pip,mutationId:randomUUID(),items:{fog_amber:1,root_fibre:1}});
  const sellNonce=randomUUID(),sold=await act(e,pip,"sell",{item_id:"root_fibre",quantity:1},sellNonce);
  assert(sold.learned_recipes.includes("w_hammer4"));
  const replay=await act(e,pip,"sell",{item_id:"root_fibre",quantity:1},sellNonce);
  assert(replay.duplicate&&replay.learned_recipes.includes("w_hammer4"));
  assert.deepEqual((await e.snapshot(pip)).learned_recipes,[]);
 }finally{await r.close()}
});
test("batch crafting scales costs and training atomically, validates quantity fail-closed",async()=>{
 const {r,e,a}=await fixture();
 try{
  await e.snapshot(a.Moss);const before=await e.snapshot(a.Moss);
  for(const quantity of [0,11,1.5,"5",-1])await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_hammer1",quantity}),/economy_invalid_quantity/);
  assert.deepEqual(await e.snapshot(a.Moss),before);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_hammer4",quantity:2}),/economy_recipe_unknown/);
  await act(e,a.Moss,"buy",{item_id:"iron_bloom",quantity:2});
  const id=randomUUID(),batch=await act(e,a.Moss,"craft",{item_id:"w_hammer2",quantity:2},id);
  assert.deepEqual(batch.crafted,{item_id:"w_hammer2",quantity:2});
  assert((await act(e,a.Moss,"craft",{item_id:"w_hammer2",quantity:2},id)).duplicate);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_hammer2",quantity:1},id),/economy_receipt_conflict/);
  const s=await e.snapshot(a.Moss);
  assert.equal(s.inventory.w_hammer2,3);assert.equal(s.inventory.sentinel_leaf,1);assert.equal(s.inventory.driftglass,2);
  assert.equal(s.inventory.iron_bloom,undefined);assert.equal(s.coins,1000-18-24);assert.equal(s.professions.smithing.xp,4);
  await assert.rejects(act(e,a.Moss,"craft",{item_id:"w_hammer2",quantity:2}),/economy_missing_item/);
  assert.deepEqual(await e.snapshot(a.Moss),s);
  await act(e,a.Fern,"buy",{item_id:"root_fibre",quantity:10});
  const cooked=await act(e,a.Fern,"craft",{item_id:"rootleaf_broth",quantity:5});
  assert.deepEqual(cooked.crafted,{item_id:"rootleaf_broth",quantity:5});
  const f=await e.snapshot(a.Fern);
  assert.equal(f.inventory.rootleaf_broth,5);assert.equal(f.inventory.sentinel_leaf,undefined);assert.equal(f.inventory.root_fibre,5);
  assert.equal(f.coins,1000-40-5);assert.equal(f.professions.cooking.xp,5);
  await assert.rejects(act(e,a.Fern,"craft",{item_id:"rootleaf_broth",quantity:5}),/economy_missing_item/);
  assert.deepEqual(await e.snapshot(a.Fern),f);
 }finally{await r.close()}
});
test("salvage returns half recipe materials per unit, never coins or training, equipped copy protected",async()=>{
 const {r,e,a}=await fixture();
 try{
  // Moss (hammer) starts equipped w_hammer2 with one copy: salvage of the
  // equipped-only copy is refused, snapshot unchanged.
  await e.snapshot(a.Moss);const start=await e.snapshot(a.Moss);
  assert.equal(start.equipment.weapon,"w_hammer2");assert.equal(start.inventory.w_hammer2,1);
  await assert.rejects(act(e,a.Moss,"salvage",{item_id:"w_hammer2",quantity:1}),/economy_item_equipped/);
  assert.deepEqual(await e.snapshot(a.Moss),start);
  // Craft a spare T2 (12c + sentinel 2 + driftglass 1 + iron_bloom 1),
  // then salvage it: floor(n/2) per unit = sentinel_leaf 1 only.
  await act(e,a.Moss,"buy",{item_id:"iron_bloom",quantity:1});
  await act(e,a.Moss,"craft",{item_id:"w_hammer2"});
  const before=await e.snapshot(a.Moss);
  assert.equal(before.inventory.w_hammer2,2);
  const id=randomUUID(),done=await act(e,a.Moss,"salvage",{item_id:"w_hammer2",quantity:1},id);
  assert.deepEqual(done.salvaged,{item_id:"w_hammer2",quantity:1,returned:{sentinel_leaf:1}});
  assert((await act(e,a.Moss,"salvage",{item_id:"w_hammer2",quantity:1},id)).duplicate);
  await assert.rejects(act(e,a.Moss,"salvage",{item_id:"w_hammer2",quantity:2},id),/economy_receipt_conflict/);
  await assert.rejects(act(e,a.Fern,"salvage",{item_id:"w_hammer2",quantity:1},id),/economy_receipt_conflict/);
  const s=await e.snapshot(a.Moss);
  assert.equal(s.inventory.w_hammer2,1);assert.equal(s.equipment.weapon,"w_hammer2");
  assert.equal(s.inventory.sentinel_leaf,before.inventory.sentinel_leaf+1);
  assert.equal(s.coins,before.coins);assert.equal(s.professions.smithing.xp,before.professions.smithing.xp);
  // Batch rounding pin: 2x T1 returns root_fibre 2 and NO sentinel_leaf
  // (per-unit floor, never floor(total/2)).
  await act(e,a.Moss,"buy",{item_id:"w_hammer1",quantity:2});
  const preBatch=await e.snapshot(a.Moss);
  const batch=await act(e,a.Moss,"salvage",{item_id:"w_hammer1",quantity:2});
  assert.deepEqual(batch.salvaged.returned,{root_fibre:2});
  const afterBatch=await e.snapshot(a.Moss);
  assert.equal(afterBatch.inventory.w_hammer1,undefined);
  assert.equal(afterBatch.inventory.root_fibre,(preBatch.inventory.root_fibre||0)+2);
  assert.equal(afterBatch.inventory.sentinel_leaf,preBatch.inventory.sentinel_leaf);
  // Quantity fail-closed; invalid targets rejected with snapshot intact.
  for(const quantity of [0,11,1.5,"5",-1])await assert.rejects(act(e,a.Moss,"salvage",{item_id:"w_hammer2",quantity}),/economy_invalid_quantity/);
  for(const item_id of ["root_fibre","rootleaf_broth","w_hammer0","__proto__","nope"])await assert.rejects(act(e,a.Moss,"salvage",{item_id,quantity:1}),/economy_invalid_item/);
  await assert.rejects(act(e,a.Moss,"salvage",{item_id:"w_hammer4",quantity:1}),/economy_missing_item/);
  assert.deepEqual(await e.snapshot(a.Moss),afterBatch);
  // Other-calling gear salvages fine (no calling/recipe-known gate):
  // Moss buys a bow T1 and dismantles it.
  await act(e,a.Moss,"buy",{item_id:"w_bow1",quantity:1});
  const bow=await act(e,a.Moss,"salvage",{item_id:"w_bow1",quantity:1});
  assert.deepEqual(bow.salvaged.returned,{root_fibre:1});
 }finally{await r.close()}
});
test("salvage is workshop-gated in the controller and annotated in economy_state",async()=>{
 const {r,e,a}=await fixture();
 try{
  await act(e,a.Moss,"buy",{item_id:"w_hammer1",quantity:1});
  let now=10000;const out=[],everyone=new Map(),inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
  everyone.set("Moss",{...a.Moss,id:"Moss",name:"Moss",joined:true,economyEnabled:true,progressionCharacterId:a.Moss.characterId,inst,x:100,z:100});
  const ctl=createEconomyController({repository:r,everyone,clock:()=>now,send:(ws,msg)=>out.push({ws,msg})});
  const send=async msg=>{now+=500;return ctl.handle("Moss",everyone.get("Moss"),msg)};
  await send({type:"economy_action",action:"salvage",item_id:"w_hammer1",quantity:1,request_id:randomUUID()});
  assert.equal(out.at(-1).msg.code,"economy_merchant_out_of_range");
  assert.equal((await e.snapshot(a.Moss)).inventory.w_hammer1,1);
  everyone.get("Moss").x=.6;everyone.get("Moss").z=1.8;
  await send({type:"economy_get"});
  const state=out.filter(x=>x.msg.type==="economy_state").at(-1).msg;
  const hammer1=state.catalog.find(i=>i.id==="w_hammer1"),fibre=state.catalog.find(i=>i.id==="root_fibre");
  assert.deepEqual(hammer1.salvage,{root_fibre:1});assert.equal(hammer1.salvage_available_here,true);
  assert.deepEqual(fibre.salvage,{});assert.equal(fibre.salvage_available_here,false);
  await send({type:"economy_action",action:"salvage",item_id:"w_hammer1",quantity:1,request_id:randomUUID()});
  assert.equal(out.at(-1).msg.type,"economy_notice");
  assert.equal((await e.snapshot(a.Moss)).inventory.w_hammer1,undefined);
 }finally{await r.close()}
});
