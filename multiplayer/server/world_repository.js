"use strict";
// Database authority for verified OIDC identities. All SQL is parameterized.
// No guest-token reward migration; only SERVER actions may mutate character data.
const {judgeSave,saveRulesFromEnv}=require("./world_save_rules");
const { randomUUID } = require("node:crypto");
const {isCleanName}=require("./safety_filter");
const {content}=require("./world_content");
const {KEY:PROVISION_KEY,validBonus}=require("./world_provisions");
const CLASSES = new Set(Object.keys(content.callings));
const REWARD_ITEMS=new Set(content.rewardItems),QUEST_STEPS=new Set(content.questSteps);
const NAME = /^[A-Za-z0-9_]{2,20}$/;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const REWARD_ITEM="sentinel_leaf";
const REWARD_QUEST="grove_vigil";
const MAX_LEVEL=100; // Match the native candidate Skills.LEVEL_CAP
const nextLevelXp=level=>level>=MAX_LEVEL?0:60+level*60+Math.max(0,level-50)*60;
function advanceXp(level,xp,earned){
 let currentLevel=Number(level),currentXp=Number(xp)+earned;
 while(currentLevel<MAX_LEVEL&&currentXp>=nextLevelXp(currentLevel)){
  currentXp-=nextLevelXp(currentLevel);currentLevel++;
 }
 if(currentLevel>=MAX_LEVEL)currentXp=0;
 return {level:currentLevel,xp:currentXp};
}
function createWorldRepository(pool,options={}){
 const saveRules=options.saveRules||{mode:"off",importUntil:null};
 if(!pool||typeof pool.connect!=="function")throw Error("pool required");
 async function tx(work){
  const client=await pool.connect();
  try{
   await client.query("BEGIN");
   const value=await work(client);
   await client.query("COMMIT");
   return value;
  }catch(e){
   try{await client.query("ROLLBACK")}catch{}
   throw e;
  }finally{client.release()}
 }
 const social=require("./world_social_repository").createSocialRepository(pool,tx,options.clock);
 // Reserved server-only preference record, excluded from public quest progress.
 const companionKey="_server_companion_selection";
 const formPrefix="_server_chorling_form_";
 async function setCompanionForm(accountId,characterId,id,awakened){
  checkId(accountId);checkId(characterId);
  const kits=require("./world_chorlings").KITS,forms=require("./world_chorling_awakenings").FORMS;
  if(typeof id!=="string"||!Object.hasOwn(forms,id)||typeof awakened!=="boolean")throw Error("chorling_form_invalid");
  return tx(async c=>{
   const owner=(await c.query("SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId])).rows[0];
   const account=(await c.query("SELECT status FROM player_accounts WHERE account_id=$1",[accountId])).rows[0];
   if(!owner||account?.status!=="active")throw Error("character_not_found");
   const row=(await c.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,kits[id].quest])).rows[0];
   if(Number(row?.stage||0)<5)throw Error("chorling_form_locked");
   const key=formPrefix+id,prior=(await c.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,key])).rows[0];
   const stage=awakened?1:0;
   if(Number(prior?.stage||0)===stage)return awakened;
   await c.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,$3) ON CONFLICT(character_id,quest_id) DO UPDATE SET stage=EXCLUDED.stage",[characterId,key,stage]);
   await c.query("UPDATE player_characters SET revision=revision+1,updated_at=now() WHERE character_id=$1",[characterId]);
   return awakened;
  });
 }
 async function equipCompanion(accountId,characterId,id){
  checkId(accountId);checkId(characterId);
  const kits=require("./world_chorlings").KITS;
  if(typeof id!=="string"||(id!==""&&!Object.hasOwn(kits,id)))throw Error("chorling_not_owned");
  return tx(async c=>{
   const owner=(await c.query("SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId])).rows[0];
   if(!owner)throw Error("character_not_found");
   if(id!==""){
    const kit=kits[id],row=(await c.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,kit.quest])).rows[0];
    if(Number(row?.stage||0)<kit.unlock)throw Error("chorling_not_owned");
   }
   await c.query("INSERT INTO character_quests(character_id,quest_id,stage,state) VALUES($1,$2,0,$3::jsonb) ON CONFLICT(character_id,quest_id) DO UPDATE SET state=EXCLUDED.state",[characterId,companionKey,JSON.stringify({id})]);
   return id;
  });
 }
 const economy=require("./world_economy_repository").createEconomyRepository(pool,tx,social);
 const settlement=require("./world_settlement_repository").createSettlementRepository(pool,tx);
 const marketplace=require("./world_lw_market_repository").createMarketplaceRepository(tx);
 const festival=require("./world_lw_festival_repository").createFestivalRepository(pool,tx);
 const boss=require("./world_lw_boss_claim_repository").createBossClaimRepository(pool,tx);
 function checkId(id){if(typeof id!=="string"||!UUID.test(id))throw Error("invalid_id")}
 async function ensureAccount(issuer,subject){
  if(typeof issuer!=="string"||typeof subject!=="string"||
   issuer.length>300||subject.length>256||!issuer.startsWith("https://")||!subject)throw Error("invalid_identity");
  // PostgreSQL text disallows NUL; JSON-array encoding is collision-safe here.
  const authKey=JSON.stringify([issuer,subject]);
  return tx(async client=>{
   await client.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",[authKey]);
   const existing=await client.query("SELECT account_id FROM auth_identities WHERE provider='oidc' AND provider_subject=$1",[authKey]);
   if(existing.rows[0])return existing.rows[0].account_id;
   const id=randomUUID();
   await client.query("INSERT INTO player_accounts(account_id) VALUES($1)",[id]);
   await client.query("INSERT INTO auth_identities(provider,provider_subject,account_id) VALUES('oidc',$1,$2)",[authKey,id]);
   return id;
  });
 }
 // Persistent admission never treats a suspended/deleting account as active.
 async function ensureActiveAccount(issuer,subject){
  const accountId=await ensureAccount(issuer,subject);
  const row=(await pool.query("SELECT status FROM player_accounts WHERE account_id=$1",[accountId])).rows[0];
  if(row?.status!=="active")throw Error("account_unavailable");
  return accountId;
 }
 async function listCharacters(accountId){
  checkId(accountId);
  const result=await pool.query("SELECT character_id,handle,calling,level,xp,coins,region_id,pos_x,pos_z,revision FROM player_characters WHERE account_id=$1 ORDER BY created_at ASC",[accountId]);
  return result.rows.map(row=>({...row,xp:String(row.xp),coins:String(row.coins),revision:String(row.revision)}));
 }
 async function createCharacter(accountId,handle,calling){
  checkId(accountId);
  if(typeof handle!=="string"||!NAME.test(handle)||!isCleanName(handle)||/^(admin|administrator|mod|moderator|staff|system|bellroot|grove)$/i.test(handle)||!CLASSES.has(calling))throw Error("invalid_character");
  return tx(async client=>{
   await client.query("SELECT pg_advisory_xact_lock(hashtextextended($1,0))",[accountId]);
   const count=await client.query("SELECT count(*)::integer AS total FROM player_characters WHERE account_id=$1",[accountId]);
   if(Number(count.rows[0].total)>=3)throw Error("character_limit");
   const id=randomUUID();
   try{
    const created=await client.query("INSERT INTO player_characters(character_id,account_id,handle,calling,pos_x,pos_z) VALUES($1,$2,$3,$4,$5,$6) RETURNING character_id,handle,calling,level,region_id,pos_x,pos_z,revision",[id,accountId,handle,calling,0.6,1.8]);
    return created.rows[0];
   }catch(error){if(error.code==="23505")throw Error("handle_taken");throw error}
  });
 }
 async function characterForAccount(accountId,characterId){
  checkId(accountId);checkId(characterId);
  const result=await pool.query("SELECT character_id,handle,calling,level,xp,coins,region_id,pos_x,pos_z,revision FROM player_characters WHERE account_id=$1 AND character_id=$2",[accountId,characterId]);
  return result.rows[0]||null;
 }
 async function persistPosition(accountId,characterId,{x,z,regionId}){
  checkId(accountId);checkId(characterId);
  if(!Number.isFinite(x)||!Number.isFinite(z)||Math.abs(x)>5000||Math.abs(z)>5000||
    typeof regionId!=="string"||(!Object.hasOwn(content.regions,regionId)&&regionId!=="lebellia"))throw Error("invalid_position");
  if(regionId==="lebellia"){const {mapConfig,standable}=require("./world_movement");if(!standable(mapConfig(regionId),x,z))throw Error("invalid_position")}
  const result=await pool.query("UPDATE player_characters SET pos_x=$3,pos_z=$4,region_id=$5,revision=revision+1,updated_at=now() WHERE account_id=$1 AND character_id=$2 RETURNING revision",[accountId,characterId,x,z,regionId]);
  return result.rows.length===1;
 }
 async function progressionForAccount(accountId,characterId){
  checkId(accountId);checkId(characterId);
  const hasEconomy=await economy.ready();
  if(hasEconomy){
   // One-time legacy conversion under the same lock used by economic writes.
   if(!await characterForAccount(accountId,characterId))return null;
   await economy.snapshot({accountId,characterId});
  }
  return tx(async c=>{
   const character=(await c.query("SELECT level,xp,coins,revision FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId])).rows[0];
   if(!character)return null;
   const inventory=await c.query("SELECT item_id,quantity FROM character_inventory WHERE character_id=$1 ORDER BY item_id",[characterId]);
   const quests=await c.query("SELECT quest_id,stage,state FROM character_quests WHERE character_id=$1",[characterId]);
   const gear=hasEconomy?(await c.query("SELECT slot,item_id FROM economy_equipment WHERE character_id=$1",[characterId])).rows:null;
   const discoveredGear=process.env.BELLROOT_DISCOVERY_HISTORY_ENABLED==="1"?(await c.query("SELECT item_id FROM character_discoveries WHERE character_id=$1 ORDER BY item_id",[characterId])).rows.map(r=>r.item_id):null;
   return {level:Number(character.level),xp:Number(character.xp),coins:Number(character.coins),revision:String(character.revision),
    inventory:Object.fromEntries(inventory.rows.map(row=>[row.item_id,Number(row.quantity)])),
    ...(quests.rows.some(row=>row.quest_id.startsWith("_server_profession_"))?{professionMastery:Object.fromEntries(quests.rows.filter(row=>row.quest_id.startsWith("_server_profession_")).map(row=>[row.quest_id.slice("_server_profession_".length),Number(row.stage)]))}:{}),...(quests.rows.some(row=>row.quest_id===companionKey)?{companionSelection:quests.rows.find(row=>row.quest_id===companionKey)?.state?.id??""}:{}),...(quests.rows.some(row=>row.quest_id.startsWith(formPrefix))?{companionForms:quests.rows.filter(row=>row.quest_id.startsWith(formPrefix)&&Number(row.stage)===1&&Object.hasOwn(require("./world_chorling_awakenings").FORMS,row.quest_id.slice(formPrefix.length))).map(row=>row.quest_id.slice(formPrefix.length))}:{}),quests:Object.fromEntries(quests.rows.filter(row=>row.quest_id!==companionKey&&row.quest_id!==PROVISION_KEY&&!row.quest_id.startsWith(formPrefix)&&!row.quest_id.startsWith("_server_profession_")&&!row.quest_id.startsWith("_server_recipe_")).map(row=>[row.quest_id,Number(row.stage)])),...(gear?{equipment:Object.fromEntries(gear.map(r=>[r.slot,r.item_id]))}:{}),...(discoveredGear?{discoveredGear}:{})};
  });
 }
 // Internal-only operation; never exposed as a client message or HTTP endpoint.
 async function applyEarnedReward({accountId,characterId,mutationId,coins=0,xp=0,items={},quests={},profession=null}){
  checkId(accountId);checkId(characterId);checkId(mutationId);
  if(profession!==null&&profession!=="gathering")throw Error("invalid_reward");
  if(!Number.isSafeInteger(coins)||coins<0||coins>10000||!Number.isSafeInteger(xp)||xp<0||xp>10000||
    !items||typeof items!=="object"||Array.isArray(items)||
    Object.keys(items).some(id=>!REWARD_ITEMS.has(id)||!Number.isSafeInteger(items[id])||items[id]<1||items[id]>10)||
    !quests||typeof quests!=="object"||Array.isArray(quests)||
    Object.keys(quests).some(id=>!QUEST_STEPS.has(id)||quests[id]!==1))
    throw Error("invalid_reward");
  await social.ready();
  return tx(async client=>{
   const locked=await client.query("SELECT revision,level,coins,xp FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId]);
   if(!locked.rows[0])throw Error("character_not_found");
   const duplicate=await client.query("SELECT character_id,kind,result FROM mutation_receipts WHERE mutation_id=$1",[mutationId]);
   if(duplicate.rows[0]){
    if(duplicate.rows[0].character_id!==characterId||duplicate.rows[0].kind!=="server_reward")throw Error("mutation_conflict");
    return {...duplicate.rows[0].result,duplicate:true};
   }
   const previous=locked.rows[0];
   // The fixed first-clear bonus and repeatable reward commit in ONE transaction,
   // under the same character row lock as inventory, quest stage and receipt.
   let firstClear=false;
   if(quests.underroot_clear===1){
    const prior=await client.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,"underroot_clear"]);
    firstClear=Number(prior.rows[0]?.stage||0)===0;
    if(firstClear){xp+=60;coins+=20}
   }
   const next=advanceXp(previous.level,previous.xp,xp);
   const updated=await client.query("UPDATE player_characters SET coins=coins+$3,level=$4,xp=$5,revision=revision+1,updated_at=now() WHERE account_id=$1 AND character_id=$2 RETURNING level,coins,xp,revision",[accountId,characterId,coins,next.level,next.xp]);
   const inventory={};
   // Consume nourishment only on a new, ordinary server-issued gather receipt.
   // The character lock serializes this with eating, trading and other rewards.
   let provisionBonus=0;
   const rewardItems=Object.entries(items);
   if(profession==="gathering"&&rewardItems.length===1&&rewardItems[0][1]===1&&coins===0&&!Object.keys(quests).length){
    const meal=await client.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,PROVISION_KEY]);
    provisionBonus=validBonus(Number(meal.rows[0]?.stage||0));
    if(provisionBonus)await client.query("DELETE FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,PROVISION_KEY]);
   }
   for(const [itemId,baseQty]of rewardItems){
    const qty=baseQty+provisionBonus;
    const item=await client.query("INSERT INTO character_inventory(character_id,item_id,quantity) VALUES($1,$2,$3) ON CONFLICT(character_id,item_id) DO UPDATE SET quantity=character_inventory.quantity+EXCLUDED.quantity RETURNING quantity",[characterId,itemId,qty]);
    inventory[itemId]=Number(item.rows[0].quantity);
   }
   const questProgress={};
   for(const [questId,delta]of Object.entries(quests)){
    const existing=await client.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,questId]);
    const stage=Math.min(5,Number(existing.rows[0]?.stage||0)+delta);
    if(existing.rows[0])await client.query("UPDATE character_quests SET stage=$3 WHERE character_id=$1 AND quest_id=$2",[characterId,questId,stage]);
    else await client.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,$3)",[characterId,questId,stage]);
    questProgress[questId]=stage;
   }
   if(profession==="gathering"){
    const key="_server_profession_gathering";
    const prior=await client.query("SELECT stage FROM character_quests WHERE character_id=$1 AND quest_id=$2",[characterId,key]);
    const stage=Math.min(1000,Number(prior.rows[0]?.stage||0)+1);
    await client.query("INSERT INTO character_quests(character_id,quest_id,stage) VALUES($1,$2,$3) ON CONFLICT(character_id,quest_id) DO UPDATE SET stage=EXCLUDED.stage",[characterId,key,stage]);
   }
   const receipt={level:Number(updated.rows[0].level),coins:String(updated.rows[0].coins),xp:String(updated.rows[0].xp),revision:String(updated.rows[0].revision),inventory,quests:questProgress,...(provisionBonus?{provision_bonus:provisionBonus}:{}),...(quests.underroot_clear===1?{earned:{xp,coins,vault_shard:items.vault_shard||0},first_clear:firstClear}:{})};
   await client.query("INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result) VALUES($1,$2,'server_reward',$3,$4)",[mutationId,characterId,updated.rows[0].revision,JSON.stringify(receipt)]);
   await social.recordGuildReward(client,accountId,mutationId,quests.fen_vault_clear?5:quests.fen_sluice_vigil?3:quests.reedmarsh_vigil?2:quests.underroot_clear?5:quests.sky_warden_vigil?3:quests.grove_vigil?2:quests.harmony_vigil?1:0);
   return receipt;
  });
 }
 // Cloud save: a validated client checkpoint per character, with optimistic revision control.
 const MAX_SAVE=200000;
 function checkSave(data){
  if(typeof data!=="string"||data.length<2||data.length>MAX_SAVE)throw Error("invalid_save");
  let parsed;try{parsed=JSON.parse(data)}catch{throw Error("invalid_save")}
  if(!parsed||typeof parsed!=="object"||Array.isArray(parsed)||typeof parsed.class!=="string"||
     !Number.isInteger(parsed.level)||parsed.level<1||parsed.level>MAX_LEVEL||
     !Number.isSafeInteger(parsed.xp)||parsed.xp<0||!parsed.flags||typeof parsed.flags!=="object"||Array.isArray(parsed.flags)||
     (parsed.pos!==undefined&&(!Array.isArray(parsed.pos)||parsed.pos.length!==2||!parsed.pos.every(Number.isFinite))))throw Error("invalid_save");
 }
 async function getSave(accountId,characterId){
  checkId(accountId);checkId(characterId);
  const result=await pool.query("SELECT s.data,s.revision,s.updated_at FROM character_saves s JOIN player_characters c ON c.character_id=s.character_id WHERE c.account_id=$1 AND s.character_id=$2",[accountId,characterId]);
  const row=result.rows[0];
  return row?{data:row.data,revision:Number(row.revision),updated_at:new Date(row.updated_at).getTime()}:null;
 }
 // Resolves {revision} on success, {conflict:true,revision} when baseRevision is stale,
 // {rejected,revision} when the save rules refuse it, null if not the owner.
 async function putSave(accountId,characterId,data,baseRevision){
  checkId(accountId);checkId(characterId);checkSave(data);
  if(!Number.isSafeInteger(baseRevision)||baseRevision<0)throw Error("invalid_save");
  return tx(async client=>{
   const owner=await client.query("SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId]);
   if(!owner.rows[0])return null;
   const current=await client.query("SELECT revision,data,updated_at FROM character_saves WHERE character_id=$1",[characterId]);
   const have=current.rows[0]?Number(current.rows[0].revision):0;
   if(have!==baseRevision)return {conflict:true,revision:have};
   if(saveRules.mode!=="off"){
    let prev=null;try{prev=current.rows[0]?JSON.parse(current.rows[0].data):null}catch{}
    const others=have?0:Number((await client.query("SELECT count(*) AS n FROM character_saves s JOIN player_characters c ON c.character_id=s.character_id WHERE c.account_id=$1",[accountId])).rows[0].n);
    const reason=judgeSave(prev,JSON.parse(data),{elapsedMs:current.rows[0]?Date.now()-new Date(current.rows[0].updated_at).getTime():0,
     otherSaves:others,importUntil:saveRules.importUntil,nextLevelXp});
    if(reason){
     console.warn(`save_rules ${saveRules.mode} ${reason}`); // reason only: no account or save data
     if(saveRules.mode==="enforce")return {rejected:reason,revision:have};
    }
   }
   if(have===0)await client.query("INSERT INTO character_saves(character_id,data,revision) VALUES($1,$2,1)",[characterId,data]);
   else await client.query("UPDATE character_saves SET data=$2,revision=revision+1,updated_at=now() WHERE character_id=$1",[characterId,data]);
   return {revision:have+1};
  });
 }
 return {social,economy,settlement,marketplace,festival,boss,equipCompanion,setCompanionForm,ensureAccount,ensureActiveAccount,probePersistentRealm:()=>require("./persistent_realm").probePostgres(pool),listCharacters,createCharacter,characterForAccount,persistPosition,progressionForAccount,applyEarnedReward,getSave,putSave,close:()=>pool.end()};
}
// Tolerant Postgres URL parser. Hosts hand out URLs whose passwords often contain raw @ # / ? %,
// which WHATWG URL parsing rejects. The password runs to the LAST "@" before the host.
function parseDatabaseUrl(value){
 if(typeof value!=="string")throw Error("Postgres URL required");
 const m=/^postgres(?:ql)?:\/\/([^:@\/]+):(.*)@([^@\/:?#]+)(?::(\d{1,5}))?\/([^?#]*)(?:[?#].*)?$/s.exec(value.trim());
 if(!m)throw Error("Postgres URL required");
 const safe=s=>{try{return decodeURIComponent(s)}catch{return s}};
 const [,user,password,host,port,database]=m;
 return {user:safe(user),password:safe(password),host,port:port?Number(port):5432,database:safe(database)||"postgres"};
}
function makePostgresRepository(connectionString){
 const parts=parseDatabaseUrl(connectionString);
 const {Pool}=require("pg");
 // Managed Postgres (Supabase pooler) is reached over TLS; its CA is not in Node's bundle.
 const ssl=/\.supabase\.(com|co)$/.test(parts.host)?{rejectUnauthorized:false}:undefined;
 const pool=new Pool({...parts,ssl,max:4,idleTimeoutMillis:15000,connectionTimeoutMillis:5000});
 return createWorldRepository(pool,{saveRules:saveRulesFromEnv()});
}
module.exports={createWorldRepository,makePostgresRepository,parseDatabaseUrl,advanceXp,REWARD_ITEM,REWARD_QUEST};

module.exports.nextLevelXp=nextLevelXp;
module.exports.MAX_LEVEL=MAX_LEVEL;
