"use strict";
// Other-calling commissions: synchronous trade-session pattern, no escrow.
// Requester supplies materials + recipe coins + fee; crafter must be
// calling-compatible and recipe-known; output to requester, fee and
// smithing/tailoring training to crafter. Repository settle is atomic
// with an idempotent receipt; controller session mirrors trade invites
// (generic refusal, decline rests the pair, workshop + proximity bound).
const {test}=require("node:test"),assert=require("node:assert/strict");
const {randomUUID}=require("node:crypto"),{newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createEconomyController}=require("../world_economy_controller");
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8")).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),r=createWorldRepository(new Pool()),e=r.economy;
 const a={};
 for(const name of ["Moss","Fern","Reed"]){
  const accountId=await r.ensureAccount("https://qa.test",name);
  const character=await r.createCharacter(accountId,name,name==="Fern"?"bow":"hammer");
  a[name]={accountId,characterId:character.character_id};
  await r.applyEarnedReward({...a[name],mutationId:randomUUID(),coins:1000,items:{sentinel_leaf:5,driftglass:4,vault_shard:2,iron_bloom:3}});
 }
 assert(await e.ready());assert(await r.social.ready());
 return {r,e,a};
}
test("commission settles atomically: mats+coins+fee from requester, output+learning to requester, fee+training to crafter",async()=>{
 const {r,e,a}=await fixture();
 try{
  const quote=e.commissionQuote("w_bow2",2,50);
  assert.deepEqual(quote.materials,{sentinel_leaf:4,driftglass:2,iron_bloom:2});
  assert.equal(quote.recipe_coins,24);assert.equal(quote.total_coins,74);
  const id=randomUUID();
  const settled=await e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow2",quantity:2,fee:50},id);
  assert.equal(settled.settled,true);
  assert((await e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow2",quantity:2,fee:50},id)).duplicate,"receipt replay does not double-pay");
  await assert.rejects(e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow2",quantity:2,fee:51},id),/economy_receipt_conflict/);
  const moss=await e.snapshot(a.Moss),fern=await e.snapshot(a.Fern);
  assert.equal(moss.coins,1000-74);assert.equal(moss.inventory.w_bow2,2);
  assert.equal(moss.inventory.sentinel_leaf,1);assert.equal(moss.inventory.driftglass,2);assert.equal(moss.inventory.iron_bloom,1);
  assert(moss.known_recipes.includes("w_bow2"),"owning the piece teaches the requester");
  assert.equal(fern.coins,1050,"fee only; recipe coins are a sink");
  assert.equal(fern.inventory.w_bow2,1,"crafter bag untouched (1 = own starter conversion)");
  assert.equal(fern.professions.smithing.xp,4,"tier 2 x quantity 2 training to crafter");
  assert.equal(moss.professions.smithing.xp,0);
 }finally{await r.close()}
});
test("commission gates: incompatible or unknowing crafter, bounds, same account, insufficient purse",async()=>{
 const {r,e,a}=await fixture();
 try{
  await assert.rejects(e.settleCommission(a.Moss,a.Reed,{item_id:"w_bow2",quantity:1,fee:10},randomUUID()),/economy_incompatible_item/,"hammer crafter cannot make a bow");
  await assert.rejects(e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow4",quantity:1,fee:10},randomUUID()),/economy_recipe_unknown/,"tier-4 signature never held by crafter");
  await assert.rejects(e.settleCommission(a.Moss,a.Moss,{item_id:"w_bow2",quantity:1,fee:10},randomUUID()),/economy_invalid_commission/);
  for(const terms of [{item_id:"w_bow2",quantity:0,fee:10},{item_id:"w_bow2",quantity:11,fee:10},{item_id:"w_bow2",quantity:1,fee:-1},{item_id:"w_bow2",quantity:1,fee:100001},{item_id:"w_bow2",quantity:1,fee:1.5},{item_id:"nope",quantity:1,fee:10}])
   await assert.rejects(e.settleCommission(a.Moss,a.Fern,terms,randomUUID()),/economy_invalid_commission/,JSON.stringify(terms));
  assert.equal(e.commissionQuote("w_bow2",1,100000).fee,100000);
  await assert.rejects(e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow2",quantity:3,fee:10},randomUUID()),/economy_missing_item/,"3x needs 6 sentinel_leaf, holds 5");
  await assert.rejects(e.settleCommission(a.Moss,a.Fern,{item_id:"w_bow1",quantity:1,fee:100000},randomUUID()),/economy_insufficient_coins/);
  const moss=await e.snapshot(a.Moss),fern=await e.snapshot(a.Fern);
  assert.equal(moss.coins,1000);assert.equal(fern.coins,1000,"failed settles move nothing");
  assert.equal(moss.inventory.w_bow2,undefined);
 }finally{await r.close()}
});
function sessionSetup(){
 let now=100000;const out=[],everyone=new Map(),settled=[];
 const inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
 for(const name of ["Moss","Fern","Reed"])everyone.set(name,{id:name,name,joined:true,economyEnabled:true,
  accountId:"acct-"+name,characterId:"char-"+name,progressionCharacterId:"char-"+name,inst,x:.6,z:1.8,
  muted:new Set(),blockedAccounts:new Set(),mutedAccounts:new Set(),showPresence:true});
 const repository={economy:{validateOffer:o=>o,
   commissionQuote:(item_id,quantity,fee)=>item_id==="w_bow2"&&quantity>=1&&quantity<=10&&fee>=0&&fee<=100000
    ?{item_id,name:"Chorus Bow",quantity,materials:{sentinel_leaf:2*quantity},recipe_coins:12*quantity,fee,total_coins:12*quantity+fee}:null,
   settleCommission:async(req,craft,terms,id)=>{settled.push({req,craft,terms,id});return {settled:true,learned_recipes:{}}},
   snapshot:async()=>({coins:0,inventory:{},equipment:{},calling:"hammer",capacity:60,stack_limit:999,professions:{cooking:{xp:0}},known_recipes:[],learned_recipes:[]}),
   market:async()=>[]},
  social:{ready:async()=>true,blockedAccounts:async()=>new Set()}};
 const ctl=createEconomyController({repository,everyone,clock:()=>now,send:(ws,msg)=>out.push({ws,msg})});
 const send=async(name,msg)=>{now+=500;await ctl.handle(name,everyone.get(name),msg)};
 const states=name=>out.filter(x=>x.ws===name&&x.msg.type==="commission_state");
 const lastCode=name=>out.filter(x=>x.ws===name&&x.msg.type==="error").at(-1)?.msg.code;
 return {out,everyone,settled,ctl,send,states,lastCode,advance:ms=>{now+=ms}};
}
test("commission session: invite, accept, requester terms, both confirm settles once",async()=>{
 const s=sessionSetup();
 await s.send("Moss",{type:"commission_open",target_id:"Fern"});
 assert.equal(s.states("Fern").at(-1).msg.can_accept,true);
 assert.equal(s.states("Moss").at(-1).msg.role,"requester");
 const id=s.states("Moss").at(-1).msg.id;
 await s.send("Fern",{type:"commission_terms",commission_id:id,revision:0,item_id:"w_bow2",quantity:1,fee:10});
 assert.equal(s.lastCode("Fern"),"economy_commission_stale","no terms before accept");
 await s.send("Fern",{type:"commission_accept",commission_id:id});
 const rev=s.states("Moss").at(-1).msg.revision;
 await s.send("Fern",{type:"commission_terms",commission_id:id,revision:rev,item_id:"w_bow2",quantity:1,fee:10});
 assert.equal(s.lastCode("Fern"),"economy_commission_unavailable","only requester sets terms");
 await s.send("Moss",{type:"commission_terms",commission_id:id,revision:rev,item_id:"w_bow2",quantity:2,fee:50});
 const shown=s.states("Fern").at(-1).msg;
 assert.equal(shown.quote.total_coins,74,"crafter sees full breakdown before confirming");
 await s.send("Fern",{type:"commission_confirm",commission_id:id,revision:shown.revision-1});
 assert.equal(s.lastCode("Fern"),"economy_commission_stale");
 await s.send("Fern",{type:"commission_confirm",commission_id:id,revision:shown.revision});
 assert.equal(s.settled.length,0,"one confirm is not settlement");
 await s.send("Moss",{type:"commission_confirm",commission_id:id,revision:shown.revision});
 assert.equal(s.settled.length,1);
 assert.deepEqual(s.settled[0].terms,{item_id:"w_bow2",quantity:2,fee:50});
 assert.equal(s.settled[0].req.characterId,"char-Moss");assert.equal(s.settled[0].craft.characterId,"char-Fern");
});
test("commission invite anti-grief: filtered pairs refused silently, decline rests the pair, workshop bound",async()=>{
 for(const mutate of [
  s=>s.everyone.get("Fern").muted.add("Moss"),
  s=>{s.everyone.get("Fern").blockedIds=new Set(["Moss"])}, // session block shield
  s=>s.everyone.get("Fern").blockedAccounts.add("acct-Moss"),
  s=>{s.everyone.get("Fern").showPresence=false},
  s=>{s.everyone.get("Fern").x=40},
 ]){
  const s=sessionSetup();mutate(s);
  await s.send("Moss",{type:"commission_open",target_id:"Fern"});
  assert.equal(s.lastCode("Moss"),"economy_commission_unavailable");
  assert.equal(s.states("Fern").length,0,"target never notified");
 }
 const s=sessionSetup();
 await s.send("Moss",{type:"commission_open",target_id:"Fern"});
 const id=s.states("Moss").at(-1).msg.id;
 await s.send("Fern",{type:"commission_cancel",commission_id:id});
 await s.send("Moss",{type:"commission_open",target_id:"Fern"});
 assert.equal(s.lastCode("Moss"),"economy_commission_cooldown","decline rests the pair");
 await s.send("Fern",{type:"commission_open",target_id:"Moss"});
 assert.equal(s.lastCode("Fern"),"economy_commission_cooldown","rest binds both directions");
 s.advance(31000);
 await s.send("Moss",{type:"commission_open",target_id:"Fern"});
 assert.equal(s.states("Fern").at(-1).msg.can_accept,true,"re-invite works after rest");
});
