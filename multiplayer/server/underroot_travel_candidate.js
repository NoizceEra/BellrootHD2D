"use strict";
// Candidate contract only: NOT wired to production presence, auth or database.
// State must be supplied by a trusted authenticated server adapter, never by a client.
const graph=require("./content/underroot_routes_candidate.json");
const PROTOCOL="underroot_travel_v1";
const own=(o,k)=>Object.prototype.hasOwnProperty.call(o,k);
const point=p=>p&&typeof p==="object"&&Number.isFinite(p.x)&&Number.isFinite(p.z);
const exact=(o,keys)=>o&&typeof o==="object"&&!Array.isArray(o)&&Object.keys(o).length===keys.length&&keys.every(k=>own(o,k));
const records=["boot","accord_ledger","memorial_register","annex_index"];
const allowed=(state,id)=>{
 if(!own(graph.centers,id)||state.charter!==true)return false;
 const m=state.memory;
 const awake=Array.isArray(m)&&m.length>0&&m.length<=records.length&&m[0]==="boot"&&new Set(m).size===m.length&&m.every(x=>records.includes(x));
 if(id==="underroot_annex")return awake;
 if(id==="underroot_vault")return awake&&m.length===records.length;
 return true;
};
function port(region,side){
 if(!own(graph.centers,region)||!own(graph.ports,side))return null;
 const c=graph.centers[region],p=graph.ports[side];
 return {x:c[0]+p[0],z:c[1]+p[1]};
}
function decide(state,request){
 const deny=code=>({ok:false,code});
 if(!state||state.authenticated!==true||typeof state.characterId!=="string"||!state.characterId||typeof state.instanceId!=="string"||!state.instanceId||state.protocol!==PROTOCOL)return deny("unauthorized");
 if(!exact(request,["type","target","revision"])||request.type!=="underroot_travel"||typeof request.target!=="string"||!Number.isSafeInteger(request.revision)||request.revision<0)return deny("invalid_request");
 if(!Number.isSafeInteger(state.revision)||state.revision<0||state.revision>=Number.MAX_SAFE_INTEGER||request.revision!==state.revision)return deny("stale_revision");
 if(state.alive!==true||state.inCombat!==false||!point(state.position))return deny("unavailable");
 const source=state.region,target=request.target;
 if(!allowed(state,source)||!allowed(state,target))return deny("locked_destination");
 const side=Object.keys(graph.links[source]).find(k=>graph.links[source][k]===target);
 if(!side)return deny("not_adjacent");
 const exit=port(source,side);
 if(Math.hypot(state.position.x-exit.x,state.position.z-exit.z)>graph.radius)return deny("out_of_range");
 const back=Object.keys(graph.links[target]).find(k=>graph.links[target][k]===source);
 if(!back)return deny("missing_return");
 return {ok:true,region:target,position:port(target,back),revision:state.revision+1,instanceId:state.instanceId,characterId:state.characterId};
}
module.exports={PROTOCOL,decide,port,allowed};
