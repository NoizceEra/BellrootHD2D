"use strict";
// Pure candidate contract for later integration with authenticated durable authority.
// NOT registered in the public server; callers must supply committed server-owned state.
const fs=require("node:fs");
const path=require("node:path");
const catalog=JSON.parse(fs.readFileSync(path.join(__dirname,"../../content/regions/exterior_expansion.json"),"utf8"));
const ids=catalog.regions.map(r=>r.id);
const byId=new Map(catalog.regions.map(r=>[r.id,r]));
const exact=(v,keys)=>v!==null&&typeof v==="object"&&!Array.isArray(v)&&Object.keys(v).sort().join(",")===keys.slice().sort().join(",");
const int=v=>Number.isSafeInteger(v)&&v>=0;
const near=(p,x,z)=>p&&Number.isFinite(p.x)&&Number.isFinite(p.z)&&Math.hypot(p.x-x,p.z-z)<=1.8;
const order=id=>byId.get(id)?.sites.map(s=>s.id)||[];
function validRecords(records){
 if(!records||typeof records!=="object"||Array.isArray(records)||Object.keys(records).some(k=>!byId.has(k)))return false;
 let prior=true;
 for(const id of ids){
  if(!Object.hasOwn(records,id)){prior=false;continue;}
  const row=records[id],expected=order(id);
  if(!prior||!Array.isArray(row)||!row.length||row.length>expected.length||row.some((v,i)=>v!==expected[i]))return false;
  prior=row.length===expected.length;
 }
 return true;
}
function eligible(id,records,baseComplete){
 const i=ids.indexOf(id);
 return baseComplete===true&&i>=0&&validRecords(records)&&(i===0||records[ids[i-1]]?.length===order(ids[i-1]).length);
}
function record(actor,req){
 const deny=code=>({ok:false,code});
 if(!actor||actor.authenticated!==true||actor.active!==true||!int(actor.revision)||!validRecords(actor.records))return deny("unauthorized");
 if(!exact(req,["revision","site"])||!int(req.revision)||typeof req.site!=="string")return deny("invalid_request");
 if(req.revision!==actor.revision)return deny("stale_revision");
 if(actor.revision>=Number.MAX_SAFE_INTEGER)return deny("revision_limit");
 if(!eligible(actor.region,actor.records,actor.baseComplete))return deny("locked");
 const r=byId.get(actor.region),site=r.sites.find(s=>s.id===req.site),row=actor.records[actor.region]||[];
 if(!site||order(r.id)[row.length]!==req.site)return deny("out_of_order");
 if(!near(actor.position,r.center[0]+site.at[0],r.center[1]+site.at[1]))return deny("out_of_range");
 return {ok:true,revision:actor.revision+1,records:{...structuredClone(actor.records),[r.id]:[...row,site.id]}};
}
function gate(actor){
 if(!actor||actor.authenticated!==true||actor.active!==true||actor.baseComplete!==true||!validRecords(actor.records))return null;
 if(actor.region==="great_plains_windgrass"&&near(actor.position,1495,400)){
  const r=byId.get(ids[0]);return {region:r.id,x:r.center[0]+r.arrival[0],z:r.center[1]+r.arrival[1]};
 }
 const r=byId.get(actor.region);
 if(!r||!eligible(r.id,actor.records,actor.baseComplete))return null;
 if(near(actor.position,r.center[0]+r.arrival[0],r.center[1]+r.arrival[1])){
  const prev=byId.get(r.previous);
  return prev?{region:prev.id,x:prev.center[0]+prev.exit[0],z:prev.center[1]+prev.exit[1]}:{region:"great_plains_windgrass",x:1495,z:400};
 }
 const next=byId.get(ids[ids.indexOf(r.id)+1]);
 if(next&&eligible(next.id,actor.records,actor.baseComplete)&&near(actor.position,r.center[0]+r.exit[0],r.center[1]+r.exit[1]))return {region:next.id,x:next.center[0]+next.arrival[0],z:next.center[1]+next.arrival[1]};
 return null;
}
module.exports={validRecords,eligible,record,gate};
