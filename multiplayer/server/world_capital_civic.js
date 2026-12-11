"use strict";
// LB10 capital festival authority. Stations mirror capital_festival.gd.
// Never enable ecology/combat, client position writes, currency or item rewards.
const {mapConfig,standable}=require("./world_movement");
const {festivalAt}=require("./world_lw_festival");
const {createFestivalTrail}=require("./world_lw_festival_activity");
const {loadoutFor}=require("./world_loadout");
const STOPS=Object.freeze([
 Object.freeze({id:"lantern_garden",name:"Lantern Gardens",x:382,z:32}),
 Object.freeze({id:"heartroot_plaza",name:"Heartroot Plaza",x:420,z:14}),
 Object.freeze({id:"south_commons",name:"South Commons",x:420,z:52})
]);
if(STOPS.some(s=>!standable(mapConfig("lebellia"),s.x,s.z,.5)))throw Error("capital_festival_station_unwalkable");
function createCapitalCivic({clock=Date.now,peers,send,repository=null,enabled=false}={}){
 if(!(peers instanceof Map)||typeof send!=="function")throw Error("capital_civic_contract");
 const trail=createFestivalTrail({clock,stops:STOPS,repository,enabled:enabled&&!!repository}),valid=p=>p?.joined&&p.mode==="input_v1"&&p.accountId&&p.characterId&&p.fieldGuideEnabled&&loadoutFor(p).ready;
 let lastBroadcast=0;
 const near=(p,s,r=3)=>Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.hypot(p.x-s.x,p.z-s.z)<=r;
 function state(p){
  const now=clock(),festival=festivalAt(now),view=trail.view(p);
  return {type:"living_state",region:"lebellia",name:"Lebellia",event:festival.name,phase:"active",
   contributions:view?.stage||0,goal:3,remaining_ms:festival.end_ms-now,sites:[],attuned:false,reward_retry:false,route:null,
   field_guide:{period:"day",weather:"clear",guide:"Lantern Stewards",nearby:STOPS.some(s=>near(p,s)),
    calendar:{server_ms:now,festival,caravan:null,activity:view}}};
 }
 function onJoin(ws,p){
  if(!trail.enabled()||!valid(p)||peers.get(ws)!==p)return;
  send(ws,state(p));
  trail.hydrate(p).then(()=>{if(peers.get(ws)===p&&valid(p))send(ws,state(p))})
   .catch(()=>{if(peers.get(ws)===p)send(ws,{type:"error",code:"festival_storage_unavailable"})});
 }
 function update(){
  if(!trail.enabled())return;
  const now=clock();if(now-lastBroadcast<2000)return;lastBroadcast=now;
  for(const [ws,p]of peers)if(valid(p))send(ws,state(p));
 }
 async function handle(ws,p,msg){
  if(typeof msg?.type!=="string"||!msg.type.startsWith("living_"))return false;
  const fail=code=>{send(ws,{type:"error",code});return true};
  if(!["living_get","living_festival"].includes(msg.type))return fail("event_not_in_region");
  if(!trail.enabled()||!valid(p)||peers.get(ws)!==p)return fail("festival_unavailable");
  if(msg.type==="living_get"){
   if(Object.keys(msg).length!==1)return fail("festival_request");
   try{await trail.hydrate(p)}catch{return fail("festival_storage_unavailable")}
   send(ws,state(p));return true;
  }
  if(Object.keys(msg).some(k=>!["type","festival_id","step"].includes(k)))return fail("festival_request");
  if(p.economyBusy||p.pendingCharacter||p.livingBusy)return fail("festival_busy");
  const now=clock();if(p.lastFestivalAt!==undefined&&now-p.lastFestivalAt<750)return fail("festival_cooldown");
  try{if(!await trail.hydrate(p))return fail("festival_unavailable")}catch{return fail("festival_storage_unavailable")}
  const result=await trail.submit(p,msg);
  if(!result.ok)return fail(result.code);
  p.lastFestivalAt=now;send(ws,{type:"living_festival_result",...result});
  send(ws,state(p));return true;
 }
 return {onJoin,update,handle,remove(){},state,enabled:trail.enabled};
}
module.exports={createCapitalCivic,STOPS};
