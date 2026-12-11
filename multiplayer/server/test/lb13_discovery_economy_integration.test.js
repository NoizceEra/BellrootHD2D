"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),{newDb,DataType}=require("pg-mem"),
 fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto");
const {createWorldRepository}=require("../world_repository");
function setup(){
 const db=newDb({autoCreateForeignKeyIndices:true});
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const root=path.join(__dirname,"../schema");
 const source=["001_world_foundation.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(root,f),"utf8")).join("\n")
 .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(source);
 db.public.none(fs.readFileSync(path.join(root,"010_festival_discoveries.sql"),"utf8").split("DO $$")[0].replace("BEGIN;","").replace(/CHECK\(length\((festival_id|item_id)\) BETWEEN \d+ AND \d+\)/g,""));
 const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
test("LB13 real economic purchase records first ownership without backfilling starters, then survives sale",async()=>{
 const original=process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED;process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED="1";
 let repo;
 try{
  repo=setup();
  const accountId=await repo.ensureAccount("https://lb13.test","collection-owner");
  const char=await repo.createCharacter(accountId,"FrogHistorian","bellstaff"),characterId=char.character_id,actor={accountId,characterId};
  await repo.applyEarnedReward({...actor,mutationId:randomUUID(),coins:200});
  let snapshot=await repo.progressionForAccount(accountId,characterId);
  assert.deepEqual(snapshot.discoveredGear,[]);
  assert(snapshot.inventory.w_staff0>=1); // Starter initialization is NOT historical discovery.
  await repo.economy.mutate(actor,"buy",{item_id:"w_staff1",quantity:1},randomUUID());
  snapshot=await repo.progressionForAccount(accountId,characterId);
  assert.deepEqual(snapshot.discoveredGear,["w_staff1"]);
  assert.equal(snapshot.inventory.w_staff1,1);
  await repo.economy.mutate(actor,"sell",{item_id:"w_staff1",quantity:1},randomUUID());
  snapshot=await repo.progressionForAccount(accountId,characterId);
  assert.deepEqual(snapshot.discoveredGear,["w_staff1"]);
  assert(!snapshot.inventory.w_staff1);
  await repo.economy.mutate(actor,"buy",{item_id:"w_staff1",quantity:1},randomUUID());
  snapshot=await repo.progressionForAccount(accountId,characterId);
  assert.deepEqual(snapshot.discoveredGear,["w_staff1"]);
 }finally{
  if(original===undefined)delete process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED;else process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED=original;
  if(repo)await repo.close();
 }
});
