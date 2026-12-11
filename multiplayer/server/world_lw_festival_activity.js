"use strict";
// LB10: opted-in regional civic festival trail. Server-checked, no currency/XP.
// Volatile per-instance progress: NOT a replacement for durable shared collection receipts.
const {festivalAt}=require("./world_lw_festival");
const UUID=/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const CAPACITY=512,RANGE=2.75;
function createFestivalTrail({clock=Date.now,stops=[],enabled=false}={}){
 if(!Array.isArray(stops)||stops.length!==3||stops.some(s=>typeof s?.id!=="string"||!s.id||!Number.isFinite(s.x)||!Number.isFinite(s.z)))throw Error("festival_stations_invalid");
 const stations=Object.freeze(stops.map(s=>Object.freeze({id:s.id,name:String(s.name||s.id).slice(0,64),x:s.x,z:s.z})));
 if(new Set(stations.map(s=>s.id)).size!==3)throw Error("festival_stations_duplicate");
 const records=new Map();let week=null,lastNow=-1;
 function session(){
  const now=clock();if(!Number.isSafeInteger(now)||now<lastNow)throw Error("festival_clock_regression");
  lastNow=now;const fest=festivalAt(now);
  if(fest.id!==week){week=fest.id;records.clear()}
  return fest;
 }
 function identity(p){
  if(typeof p?.accountId!=="string"||!UUID.test(p.accountId)||typeof p.characterId!=="string"||!UUID.test(p.characterId))return null;
  return {account:p.accountId.toLowerCase(),character:p.characterId.toLowerCase()};
 }
 function view(p){
  if(!enabled)return null;
  const fest=session(),actor=identity(p),record=actor&&records.get(actor.account);
  return {festival_id:fest.id,stage:record?.stage||0,completed:record?.stage===3,
   eligible:!!actor&&(!record||record.character===actor.character),
   participants:records.size,capacity:CAPACITY,stops:stations,
   reward_available:false,persistence:"instance_only"};
 }
 function submit(p,msg){
  if(!enabled)return {ok:false,code:"festival_disabled"};
  const fest=session(),actor=identity(p);
  if(!actor)return {ok:false,code:"festival_verified_character_required"};
  if(!msg||Object.keys(msg).sort().join(",")!=="festival_id,step,type"||msg.type!=="living_festival"||msg.festival_id!==fest.id||!Number.isSafeInteger(msg.step))return {ok:false,code:"festival_request"};
  const previous=records.get(actor.account),stage=previous?.stage||0;
  if(previous&&previous.character!==actor.character)return {ok:false,code:"festival_character_locked"};
  if(stage===3)return {ok:false,code:"festival_completed"};
  if(msg.step!==stage)return {ok:false,code:"festival_order"};
  if(!Number.isFinite(p.x)||!Number.isFinite(p.z)||Math.hypot(p.x-stations[stage].x,p.z-stations[stage].z)>RANGE)return {ok:false,code:"festival_out_of_range"};
  if(!previous&&records.size>=CAPACITY)return {ok:false,code:"festival_capacity"};
  records.set(actor.account,{character:actor.character,stage:stage+1});
  return {ok:true,festival_id:fest.id,stage:stage+1,completed:stage===2,reward_available:false};
 }
 return {view,submit,enabled:()=>enabled};
}
module.exports={createFestivalTrail,CAPACITY,RANGE};
