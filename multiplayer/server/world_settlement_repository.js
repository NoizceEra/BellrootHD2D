"use strict";
// Global shared project. Existing character row lock protects all inventory writers.
// Lock order: character -> project -> daily budget. No transaction locks other characters.
const {content,active}=require("./world_content");
const {recognition}=require("./world_faction_reputation");
const {seasonWindow}=require("./world_season_calendar");
const {mapConfig,standable}=require("./world_movement");
const ID="chimecross_resting_garden",MAP="chimecross",ANCHOR=Object.freeze({x:14,z:8});
const TARGET=60,CAP=10,ITEMS=Object.freeze(["root_fibre","iron_bloom"]);
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const fail=code=>{throw Error(code)};
if(!standable(mapConfig(MAP),ANCHOR.x,ANCHOR.z,1.8)||!ITEMS.every(id=>active(content.items[id])&&content.items[id].kind==="material"&&!content.items[id].provision))throw Error("Invalid settlement catalog");
function publicState(row){
 const points=Number(row.points),revision=Number(row.revision);
 if(!Number.isSafeInteger(points)||points<0||points>TARGET||!Number.isSafeInteger(revision)||revision<0||revision>TARGET)fail("settlement_invalid_state");
 return {project_id:ID,name:"The Resting Garden",region:MAP,x:ANCHOR.x,z:ANCHOR.z,points,revision,target:TARGET,stage:Math.floor(points/20),complete:points===TARGET,materials:ITEMS};
}
function createSettlementRepository(pool,tx,{clock=Date.now}={}){
 const one=async(c,q,args=[])=> (await c.query(q,args)).rows[0]||null;
 const day=()=>new Date(clock()).toISOString().slice(0,10);
 let checked=-Infinity,available=false,inflight=null;
 async function ready(){
  if(available)return true;
  if(inflight)return inflight;
  if(clock()-checked<15000)return false;
  checked=clock();
  inflight=(async()=>{try{await pool.query("SELECT 1 FROM settlement_daily LIMIT 0");available=!!await one(pool,"SELECT points,revision FROM settlement_projects WHERE project_id=$1",[ID]);return available}catch{return false}finally{inflight=null}})();
  return inflight;
 }
 async function state(c=pool,lock=false){
  const row=await one(c,"SELECT points,revision FROM settlement_projects WHERE project_id=$1"+(lock?" FOR UPDATE":""),[ID]);
  if(!row)fail("settlement_unavailable");return {...publicState(row),season:seasonWindow(clock())};
 }
 async function owner(c,id){
  if(typeof id?.accountId!=="string"||typeof id?.characterId!=="string"||!UUID.test(id.accountId)||!UUID.test(id.characterId))fail("settlement_account_required");
  const row=await one(c,"SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[id.accountId,id.characterId]);
  const account=await one(c,"SELECT status FROM player_accounts WHERE account_id=$1",[id.accountId]);
  if(!row||account?.status!=="active")fail("settlement_account_required");
 }
 async function used(c,id,utcDay){
  const row=await one(c,"SELECT points FROM settlement_daily WHERE project_id=$1 AND account_id=$2 AND utc_day=$3",[ID,id.accountId,utcDay]);
  return Number(row?.points||0);
 }
 async function personal(c,id,utcDay){
  const inventory={};
  for(const item of ITEMS)inventory[item]=Number((await one(c,"SELECT quantity FROM character_inventory WHERE character_id=$1 AND item_id=$2",[id.characterId,item]))?.quantity||0);
  const total=await one(c,"SELECT COALESCE(SUM(points),0) AS total FROM settlement_daily WHERE project_id=$1 AND account_id=$2",[ID,id.accountId]);
  return {utc_day:utcDay,daily_remaining:CAP-await used(c,id,utcDay),inventory,faction:recognition(Number(total.total))};
 }
 async function snapshot(id=null){
  if(!id)return {state:await state()};
  return tx(async c=>{await owner(c,id);const project=await state(c,true);return {state:project,personal:await personal(c,id,day())}});
 }
 async function contribute(id,msg){
  if(msg?.project_id!==ID||!ITEMS.includes(msg.item_id)||!Number.isSafeInteger(msg.quantity)||msg.quantity<1||msg.quantity>CAP||
    !Number.isSafeInteger(msg.expected_revision)||msg.expected_revision<0||msg.expected_revision>TARGET||typeof msg.request_id!=="string"||!UUID.test(msg.request_id))fail("settlement_invalid_request");
  const {item_id:item,quantity:n,expected_revision:revision,request_id:nonce}=msg;
  const signature=JSON.stringify([ID,item,n,revision]);
  return tx(async c=>{
   await owner(c,id);
   const project=await state(c,true);
   const prior=await one(c,"SELECT character_id,kind,result FROM mutation_receipts WHERE mutation_id=$1",[nonce]);
   if(prior){
    if(prior.character_id!==id.characterId||prior.kind!=="settlement"||prior.result.signature!==signature)fail("settlement_receipt_conflict");
    return {state:project,personal:await personal(c,id,day()),duplicate:true,accepted:prior.result.accepted};
   }
   if(project.revision!==revision)fail("settlement_stale");
   if(project.complete||n>TARGET-project.points)fail("settlement_goal_limit");
   const utcDay=day(),spent=await used(c,id,utcDay);
   if(spent+n>CAP)fail("settlement_daily_limit");
   const row=await one(c,"SELECT quantity FROM character_inventory WHERE character_id=$1 AND item_id=$2",[id.characterId,item]);
   const have=Number(row?.quantity||0);
   if(have<n)fail("settlement_missing_material");
   if(have===n)await c.query("DELETE FROM character_inventory WHERE character_id=$1 AND item_id=$2",[id.characterId,item]);
   else await c.query("UPDATE character_inventory SET quantity=$3 WHERE character_id=$1 AND item_id=$2",[id.characterId,item,have-n]);
   await c.query("INSERT INTO settlement_daily(project_id,account_id,utc_day,points) VALUES($1,$2,$3,$4) ON CONFLICT(project_id,account_id,utc_day) DO UPDATE SET points=EXCLUDED.points",[ID,id.accountId,utcDay,spent+n]);
   const after={...publicState(await one(c,"UPDATE settlement_projects SET points=points+$2,revision=revision+1,updated_at=now() WHERE project_id=$1 RETURNING points,revision",[ID,n])),season:seasonWindow(clock())};
   const updated=await one(c,"UPDATE player_characters SET revision=revision+1,updated_at=now() WHERE character_id=$1 RETURNING revision",[id.characterId]);
   await c.query("INSERT INTO mutation_receipts(mutation_id,character_id,kind,committed_revision,result) VALUES($1,$2,'settlement',$3,$4)",[nonce,id.characterId,updated.revision,JSON.stringify({signature,accepted:n})]);
   return {state:after,personal:await personal(c,id,utcDay),duplicate:false,accepted:n};
  }).catch(e=>{if(e.code==="23505")fail("settlement_receipt_conflict");throw e});
 }
 return {ready,snapshot,contribute};
}
module.exports={ID,MAP,ANCHOR,TARGET,CAP,ITEMS,createSettlementRepository};
