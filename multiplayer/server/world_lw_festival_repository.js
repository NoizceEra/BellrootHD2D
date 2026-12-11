"use strict";
// LB10 durable, server-only festival receipts. One account + one selected
// character per festival. No currency, XP or client-written state.
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const FESTIVAL=/^festival:[a-zA-Z0-9:_-]{1,70}$/;
function createFestivalRepository(pool,tx){
 const valid=(accountId,characterId,festivalId)=>{
  if(!UUID.test(accountId||"")||!UUID.test(characterId||"")||!FESTIVAL.test(festivalId||""))throw Error("festival_identity");
 };
 async function progress({accountId,characterId,festivalId}){
  valid(accountId,characterId,festivalId);
  const result=await pool.query("SELECT character_id,stage FROM festival_progress WHERE account_id=$1 AND festival_id=$2",[accountId,festivalId]);
  const row=result.rows[0];return row?{characterId:row.character_id,stage:Number(row.stage)}:null;
 }
 async function advanceFestival({accountId,characterId,festivalId,step}){
  valid(accountId,characterId,festivalId);
  if(!Number.isSafeInteger(step)||step<0||step>2)throw Error("festival_step_invalid");
  return tx(async c=>{
   const owner=(await c.query("SELECT character_id FROM player_characters WHERE account_id=$1 AND character_id=$2 FOR UPDATE",[accountId,characterId])).rows[0];
   const status=(await c.query("SELECT status FROM player_accounts WHERE account_id=$1",[accountId])).rows[0];
   if(!owner||status?.status!=="active")return {ok:false,code:"festival_character_unavailable"};
   await c.query("INSERT INTO festival_progress(festival_id,account_id,character_id,stage) VALUES($1,$2,$3,0) ON CONFLICT(festival_id,account_id) DO NOTHING",[festivalId,accountId,characterId]);
   const row=(await c.query("SELECT character_id,stage FROM festival_progress WHERE festival_id=$1 AND account_id=$2 FOR UPDATE",[festivalId,accountId])).rows[0];
   if(row.character_id!==characterId)return {ok:false,code:"festival_character_locked"};
   const current=Number(row.stage);
   if(current===3)return {ok:false,code:"festival_completed",stage:3};
   if(step!==current)return {ok:false,code:"festival_order",stage:current};
   const changed=(await c.query("UPDATE festival_progress SET stage=stage+1,updated_at=now() WHERE festival_id=$1 AND account_id=$2 AND character_id=$3 AND stage=$4 RETURNING stage",[festivalId,accountId,characterId,step])).rows[0];
   if(!changed)throw Error("festival_advance_conflict");
   return {ok:true,stage:Number(changed.stage)};
  });
 }
 return {progress,advanceFestival};
}
module.exports={createFestivalRepository};
