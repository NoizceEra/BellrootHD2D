"use strict";
// Private story authority. Host supplies committed server state and a verified
// predecessor receipt; no client save or client-supplied coordinates are read.
// The repository adapter must atomically compare-and-set the record revision.
const {validRecords,record:surveyRecord}=require("./exterior_route_candidate");
const OUTER="great_plains_frontier",WIND="great_plains_windgrass",BRIAR="briarwood_commons";
const SITES=Object.freeze([
 [OUTER,"fox_scout",1286,406],[OUTER,"owl_liaison",1300,392],
 [OUTER,"automaton_watch",1314,406],[OUTER,"fox_keeper",1328,394],
 [WIND,"courier",1428,407],[WIND,"owl_watch",1454,392],[WIND,"waystation",1478,405]
].map(Object.freeze));
const exact=(v,keys)=>v&&typeof v==="object"&&!Array.isArray(v)&&Object.keys(v).length===keys.length&&keys.every(k=>Object.hasOwn(v,k));
const rev=v=>Number.isSafeInteger(v)&&v>=0;
const deny=code=>({ok:false,code});
function valid(s){
 return !!s&&s.authenticated===true&&s.active===true&&s.alive===true&&s.inCombat===false&&
 typeof s.accountId==="string"&&s.accountId.length>0&&typeof s.characterId==="string"&&s.characterId.length>0&&
 typeof s.instanceId==="string"&&s.instanceId.length>0&&s.predecessorVerified===true&&rev(s.revision)&&
 Array.isArray(s.story)&&s.story.length<=SITES.length&&s.story.every((v,i)=>v===SITES[i][1])&&validRecords(s.records)&&
 Number.isFinite(s.position?.x)&&Number.isFinite(s.position?.z);
}
function grant(s){
 if(!valid(s))return null;
 const campaignComplete=s.story.length===SITES.length;
 return {campaignComplete,briarwoodSurveyComplete:campaignComplete&&s.records[BRIAR]?.length===4};
}
function advance(s,req){
 if(!valid(s))return deny("unauthorized");
 if(!exact(req,["revision","site"])||!rev(req.revision)||typeof req.site!=="string")return deny("invalid_request");
 if(req.revision!==s.revision)return deny("stale_revision");
 if(s.revision===Number.MAX_SAFE_INTEGER)return deny("revision_limit");
 if(s.story.length<SITES.length){
  const [region,site,x,z]=SITES[s.story.length];
  if(s.region!==region||req.site!==site)return deny("out_of_order");
  if(Math.hypot(s.position.x-x,s.position.z-z)>1.8)return deny("out_of_range");
  return {ok:true,revision:s.revision+1,story:[...s.story,site],records:structuredClone(s.records)};
 }
 const out=surveyRecord({...s,baseComplete:true},req);
 return out.ok?{...out,story:[...s.story]}:out;
}
// Only the server invokes this adapter with authenticated session identity.
// read() must obtain live committed position and the actual predecessor proof;
// compareAndSet() must fence identity, instance, movement revision and proof.
async function commit(repo,identity,req){
 if(!exact(identity,["accountId","characterId","instanceId"])||Object.values(identity).some(v=>typeof v!=="string"||!v))return deny("unauthorized");
 try{
  const s=await repo.read(identity);
  if(!valid(s)||Object.keys(identity).some(k=>s[k]!==identity[k]))return deny("unauthorized");
  const next=advance(s,req);if(!next.ok)return next;
  return await repo.compareAndSet(identity,s,next,req)?next:deny("stale_revision");
 }catch{return deny("storage_unavailable")}
}
module.exports={SITES,grant,advance,commit};
