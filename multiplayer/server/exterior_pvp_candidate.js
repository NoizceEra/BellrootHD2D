"use strict";
// Private integration contract. Only a trusted server adapter may commit a
// snapshot. Public world_presence never reads client campaign flags for this.
const {standable,advance}=require("./world_movement");
const data=require("./content/exterior_pvp_collision_candidate.json");
const PROTOCOL="exterior_pvp_v1",IDS=["great_plains_windgrass","briarwood_commons","highwind_ridge"];
const point=p=>p&&Number.isFinite(p.x)&&Number.isFinite(p.z);
const own=(o,k)=>Object.hasOwn(o,k);
const deny=code=>({ok:false,code});
const rect=b=>({minX:b.min[0],maxX:b.max[0],minZ:b.min[2],maxZ:b.max[2]});
const configs=Object.create(null);
if(data.schema!==1||Object.keys(data.regions).sort().join(",")!==IDS.slice().sort().join(","))throw Error("invalid exterior geometry");
for(const id of IDS){
 const r=data.regions[id];
 if(!Array.isArray(r.boxes)||!r.boxes.every(b=>[b.min,b.max].every(v=>Array.isArray(v)&&v.length===3&&v.every(Number.isFinite))&&b.min.every((n,i)=>n<b.max[i]))||!Array.isArray(r.arena)||r.arena.length!==4||!r.arena.every(Number.isFinite))throw Error("invalid exterior boxes");
 const floors=r.boxes.filter(b=>Math.abs(b.max[1])<.01).map(rect);
 const blockers=r.boxes.filter(b=>b.max[1]>.05&&b.min[1]<1.25).map(rect);
 const cfg={walkable:floors,blockers,spawn:{x:r.ports.arrival[0],z:r.ports.arrival[2]}};
 if(!floors.length||!standable(cfg,cfg.spawn.x,cfg.spawn.z,.3))throw Error("invalid exterior spawn");
 const [minX,maxX,minZ,maxZ]=r.arena;
 if(maxX-minX!==6||maxZ-minZ!==6)throw Error("invalid exterior arena");
 for(let x=minX;x<=maxX;x+=.25)for(let z=minZ;z<=maxZ;z+=.25)if(!standable(cfg,x,z,.3))throw Error("blocked exterior arena");
 configs[id]=cfg;
}
function allowed(s,id){
 return IDS.includes(id)&&s?.campaignComplete===true&&(id!==IDS[2]||s.briarwoodSurveyComplete===true);
}
function clear(id,p){return own(configs,id)&&point(p)&&standable(configs[id],p.x,p.z,.3)}
function decide(state,req){
 if(!state||state.authenticated!==true||state.protocol!==PROTOCOL||typeof state.characterId!=="string"||!state.characterId||typeof state.instanceId!=="string"||!state.instanceId)return deny("unauthorized");
 if(!req||Object.keys(req).length!==3||!["type","target","revision"].every(k=>own(req,k))||req.type!=="exterior_travel"||typeof req.target!=="string"||!Number.isSafeInteger(req.revision))return deny("invalid_request");
 if(!Number.isSafeInteger(state.revision)||state.revision<0||state.revision>=Number.MAX_SAFE_INTEGER||req.revision!==state.revision)return deny("stale_revision");
 if(state.alive!==true||state.inCombat!==false||!clear(state.region,state.position))return deny("unavailable");
 if(!allowed(state,state.region)||!allowed(state,req.target))return deny("locked_destination");
 const from=IDS.indexOf(state.region),to=IDS.indexOf(req.target);
 const forward=to===from+1,back=to===from-1;
 if(!forward&&!back)return deny("not_adjacent");
 const exit=data.regions[state.region].ports[forward?"exit":"arrival"],dest=data.regions[req.target].ports[forward?"arrival":"exit"];
 if(Math.hypot(state.position.x-exit[0],state.position.z-exit[2])>2)return deny("out_of_range");
 const position={x:dest[0],z:dest[2]};
 if(!clear(req.target,position))return deny("blocked_geometry");
 return {ok:true,region:req.target,position,revision:state.revision+1,instanceId:state.instanceId,characterId:state.characterId};
}
function createExteriorAuthority({now=Date.now}={}){
 const snapshots=new WeakMap();
 function commit(peer,snap,current){
  if(!peer?.accountId||!peer.characterId||typeof current!=="function"||!current()||snap?.authenticated!==true||snap.protocol!==PROTOCOL||snap.accountId!==peer.accountId||snap.characterId!==peer.characterId||!Number.isSafeInteger(snap.revision)||snap.revision<0||!Number.isFinite(snap.expiresAt)||snap.expiresAt<=now()||typeof snap.instanceId!=="string"||!snap.instanceId||!allowed(snap,snap.region)||!clear(snap.region,snap.position)||snap.alive!==true||snap.inCombat!==false)return false;
  const old=snapshots.get(peer);
  if(old&&old.epoch===peer.selectionEpoch&&snap.revision<=old.snap.revision)return false;
  snapshots.set(peer,{snap:{...snap,position:{...snap.position}},epoch:peer.selectionEpoch,current});
  return true;
 }
 function snapshot(peer){
  const e=snapshots.get(peer),s=e?.snap;
  if(!s||!e.current()||e.epoch!==peer.selectionEpoch||s.accountId!==peer.accountId||s.characterId!==peer.characterId||s.expiresAt<=now())return null;
  return s;
 }
 function arena(peer){
  const s=snapshot(peer);
  if(!s||peer.inst?.map!==s.region||peer.inst.key!==s.instanceId||!clear(s.region,{x:peer.x,z:peer.z})||Math.hypot(peer.x-s.position.x,peer.z-s.position.z)>.01)return false;
  const [a,b,c,d]=data.regions[s.region].arena;
  return peer.x>=a&&peer.x<=b&&peer.z>=c&&peer.z<=d;
 }
 return {commit,snapshot,arena,forget:p=>snapshots.delete(p)};
}
module.exports={PROTOCOL,IDS,allowed,clear,decide,createExteriorAuthority,configs,advance};
