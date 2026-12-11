"use strict";
// LB10: opted-in regional civic festival trail. Server-checked, no currency/XP.
// Volatile per-instance progress: NOT a replacement for durable shared collection receipts.
const {festivalAt}=require("./world_lw_festival");
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const CAPACITY=512,RANGE=2.75;
function createFestivalTrail({clock=Date.now,stops=[],enabled=false,repository=null}={}){
 if(!Array.isArray(stops)||stops.length!==3||stops.some(s=>typeof s?.id!=="string"||!s.id||!Number.isFinite(s.x)||!Number.isFinite(s.z)))throw Error("festival_stations_invalid");
 const stations=Object.freeze(stops.map(s=>Object.freeze({id:s.id,name:String(s.name||s.id).slice(0,64),x:s.x,z:s.z})));
 if(new Set(stations.map(s=>s.id)).size!==3)throw Error("festival_stations_duplicate");
 const records=new Map(),loaded=new Set();let week=null,lastNow=-1;
 function touch(account){
  if(loaded.has(account))loaded.delete(account);
  loaded.add(account);
  if(loaded.size>CAPACITY){const oldest=loaded.values().next().value;loaded.delete(oldest);records.delete(oldest)}
 }
 function session(){
  const now=clock();if(!Number.isSafeInteger(now)||now<lastNow)throw Error("festival_clock_regression");
  lastNow=now;const fest=festivalAt(now);
  if(fest.id!==week){week=fest.id;records.clear();loaded.clear()}
  return fest;
 }
 function identity(p){
  if(typeof p?.accountId!=="string"||!UUID.test(p.accountId)||typeof p.characterId!=="string"||!UUID.test(p.characterId))return null;
  return {account:p.accountId.toLowerCase(),character:p.characterId.toLowerCase()};
 }
 async function hydrate(p){
  if(!enabled||!repository)return true;
  const actor=identity(p);if(!actor)return false;
  const fest=session();
  if(typeof repository.progress!=="function")throw Error("festival_repository_unavailable");
  const row=await repository.progress({accountId:actor.account,characterId:actor.character,festivalId:fest.id});
  if(session().id!==fest.id||identity(p)?.character!==actor.character)return false;
  const existing=records.get(actor.account);
  if(row){
   const stage=Number(row.stage);
   if(!Number.isInteger(stage)||stage<0||stage>3)throw Error("festival_record_invalid");
   if(!existing||existing.character!==row.characterId||stage>=existing.stage)records.set(actor.account,{character:row.characterId,stage});
  }
  touch(actor.account);
  return true;
 }
 function view(p){
  if(!enabled)return null;
  const fest=session(),actor=identity(p),record=actor&&records.get(actor.account);
  return {festival_id:fest.id,stage:record?.stage||0,completed:record?.stage===3,
   eligible:!!actor&&(!repository||loaded.has(actor.account))&&(!record||record.character===actor.character),
   participants:records.size,participant_scope:"instance_cache",capacity:CAPACITY,stops:stations,
   reward_available:false,persistence:repository?"server_durable":"instance_only",...(repository?{loading:!!actor&&!loaded.has(actor.account)}:{})};
 }
 async function submit(p,msg){
  if(repository&&typeof repository.advanceFestival!=="function")return {ok:false,code:"festival_repository_unavailable"};
  if(!enabled)return {ok:false,code:"festival_disabled"};
  const fest=session(),actor=identity(p);
  if(!actor)return {ok:false,code:"festival_verified_character_required"};
  if(!msg||Object.keys(msg).sort().join(",")!=="festival_id,step,type"||msg.type!=="living_festival"||msg.festival_id!==fest.id||!Number.isSafeInteger(msg.step))return {ok:false,code:"festival_request"};
  const previous=records.get(actor.account),stage=previous?.stage||0;
  if(previous&&previous.character!==actor.character)return {ok:false,code:"festival_character_locked"};
  if(stage===3)return {ok:false,code:"festival_completed"};
  if(msg.step!==stage)return {ok:false,code:"festival_order"};
  if(!Number.isFinite(p.x)||!Number.isFinite(p.z)||Math.hypot(p.x-stations[stage].x,p.z-stations[stage].z)>RANGE)return {ok:false,code:"festival_out_of_range"};
  if(!repository&&!previous&&records.size>=CAPACITY)return {ok:false,code:"festival_capacity"};
  let committed=null;
  if(repository){
   try{committed=await repository.advanceFestival({accountId:actor.account,characterId:actor.character,festivalId:fest.id,step:stage})}
   catch{return {ok:false,code:"festival_storage_unavailable"}}
   if(!committed?.ok){if(Number.isSafeInteger(committed?.stage))records.set(actor.account,{character:actor.character,stage:committed.stage});return {ok:false,code:committed?.code||"festival_storage_unavailable"}}
  }
  const next=committed?.stage??stage+1;
  records.set(actor.account,{character:actor.character,stage:next});touch(actor.account);
  return {ok:true,festival_id:fest.id,stage:next,completed:next===3,reward_available:false};
 }
 return {view,submit,hydrate,enabled:()=>enabled};
}
module.exports={createFestivalTrail,CAPACITY,RANGE};
