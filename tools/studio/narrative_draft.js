"use strict";
// Stable, source-only story copy editor. Never writes quest mechanics or IDs.
const fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto");
const npcIds=["lantern-keeper","osier","market-runner"],questIds=["m24_watch","m24_lantern"];
const hash=v=>crypto.createHash("sha256").update(JSON.stringify(v)).digest("hex");
const exact=(v,keys)=>v&&typeof v==="object"&&!Array.isArray(v)&&Object.keys(v).length===keys.length&&keys.every(k=>Object.hasOwn(v,k));
const line=(v,max)=>typeof v==="string"&&v.trim().length>0&&v.length<=max&&!/[\u0000-\u001f\u007f-\u009f\u2028\u2029\u202a-\u202e\u2066-\u2069]/u.test(v);
function verify(v){
 if(!exact(v,["schema","npcs","quests"])||v.schema!==1||!exact(v.npcs,npcIds)||!exact(v.quests,questIds))throw Error("Stable narrative IDs and fields are required");
 for(const id of npcIds)if(!line(v.npcs[id],300))throw Error("Invalid greeting: "+id);
 for(const id of questIds)if(!exact(v.quests[id],["name","ask"])||!line(v.quests[id].name,80)||!line(v.quests[id].ask,400))throw Error("Invalid quest text: "+id);
 // Normalize property ordering so the revision is independent of request key order.
 return {schema:1,npcs:Object.fromEntries(npcIds.map(id=>[id,v.npcs[id]])),quests:Object.fromEntries(questIds.map(id=>[id,{name:v.quests[id].name,ask:v.quests[id].ask}]))};
}
function createNarrative(root){
 const source=path.join(root,"content","narrative","renaissance.json"),backup=path.join(root,"build","studio-narrative-rollback.json");
 const read=file=>JSON.parse(fs.readFileSync(file,"utf8"));
 const current=()=>{const content=verify(read(source));return {baseRevision:hash(content),content}};
 function validate(draft){
  const base=current();if(draft?.baseRevision!==base.baseRevision)throw Error("Stale narrative revision");
  const content=verify(draft.content),details=[];
  for(const id of npcIds)if(base.content.npcs[id]!==content.npcs[id])details.push({kind:"npc",id,field:"greeting",before:base.content.npcs[id],after:content.npcs[id]});
  for(const id of questIds)for(const field of ["name","ask"])if(base.content.quests[id][field]!==content.quests[id][field])details.push({kind:"quest",id,field,before:base.content.quests[id][field],after:content.quests[id][field]});
  return {revision:hash(content),details};
 }
 function atomic(file,value){fs.mkdirSync(path.dirname(file),{recursive:true});const temp=file+"."+crypto.randomUUID()+".tmp";try{fs.writeFileSync(temp,JSON.stringify(value,null,2)+"\n",{flag:"wx"});fs.renameSync(temp,file)}finally{if(fs.existsSync(temp))fs.unlinkSync(temp)}}
 function apply(draft,revision,confirm){
  const result=validate(draft);
  if(confirm!=="APPLY NARRATIVE LOCALLY"||revision!==result.revision||!result.details.length)throw Error("Validate and confirm changed narrative first");
  const before=current();
  atomic(backup,{content:before.content,appliedRevision:result.revision});
  atomic(source,verify(draft.content));return current();
 }
 function rollback(revision,confirm){
  if(confirm!=="ROLLBACK NARRATIVE LOCALLY"||!fs.existsSync(backup))throw Error("Rollback confirmation and backup required");
  const b=read(backup),now=current();
  if(now.baseRevision!==revision||b.appliedRevision!==revision)throw Error("Narrative changed since apply");
  atomic(source,verify(b.content));return current();
 }
 return {current,validate,apply,rollback};
}
module.exports={verify,createNarrative};
