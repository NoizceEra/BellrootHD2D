"use strict";
// Fixed Willowmere pilot only: local draft validation, no arbitrary source writes.
const fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto");
const kinds=["box","prism","cylinder","tree","label"],materials=["cobble","wood","white","blue","gold","seed_glow","grass","path","water","lily"],packs=["falling-leaves","fog"];
const number=(v,lo,hi)=>typeof v==="number"&&Number.isFinite(v)&&v>=lo&&v<=hi;
const vector=(v,lo,hi)=>Array.isArray(v)&&v.length===3&&v.every(x=>number(x,lo,hi));
const hash=v=>crypto.createHash("sha256").update(JSON.stringify(v)).digest("hex");
// Single-line readable landmark text; reject invisible controls and bidi overrides.
const labelText=v=>typeof v==="string"&&v.trim().length>0&&v.length<=80&&!/[\u0000-\u001f\u007f-\u009f\u2028\u2029\u202a-\u202e\u2066-\u2069]/u.test(v);
function verify(d,id="willowmere_pilot"){
 if(!d||d.schema!==1||d.id!==id||typeof d.name!=="string"||d.name.length>80)throw Error("Invalid pilot identity");
 const b=d.bounds;if(!Array.isArray(b)||b.length!==4||!number(b[0],-500,500)||!number(b[1],-500,500)||!number(b[2],1,100)||!number(b[3],1,100))throw Error("Invalid bounds");
 if(!Array.isArray(d.optional_packs)||d.optional_packs.length>packs.length||!d.optional_packs.every(id=>packs.includes(id))||new Set(d.optional_packs).size!==d.optional_packs.length)throw Error("Unknown or duplicate optional pack");
 if(!Array.isArray(d.objects)||d.objects.length<1||d.objects.length>256)throw Error("Invalid placement count");
 d.objects.forEach((r,i)=>{
  const fail=()=>{throw Error("Invalid placement "+(i+1))};
  if(!r||!kinds.includes(r.kind)||!vector(r.position,-500,500))fail();
  const [x,y,z]=r.position;if(x<b[0]||x>b[0]+b[2]||z<b[1]||z>b[1]+b[3]||!number(y,-20,30))fail();
  if(r.kind==="box"||r.kind==="prism"){if(!vector(r.size,.01,100)||!materials.includes(r.material)||("solid" in r&&typeof r.solid!=="boolean")||(r.kind==="prism"&&r.solid))fail()}
  if(r.kind==="cylinder"&&(!materials.includes(r.material)||!number(r.top,0,10)||!number(r.bottom,.01,10)||!number(r.height,.01,30)||!number(r.sides,3,24)||!Number.isInteger(r.sides)))fail();
  if(r.kind==="tree"&&(typeof r.color!=="string"||!/^[0-9a-f]{6}$/i.test(r.color)))fail();
  if(r.kind==="label"&&!labelText(r.text))fail();
 });
 return d;
}
function createPilot(root){
 const sourcePath=path.join(root,"tools","fixtures","willowmere_pilot.json"),draftPath=path.join(root,"build","studio-willowmere-draft.json");
 const source=()=>verify(JSON.parse(fs.readFileSync(sourcePath,"utf8")));
 const current=()=>{const base=source();return {baseRevision:hash(base),layout:base}};
 const load=()=>fs.existsSync(draftPath)?JSON.parse(fs.readFileSync(draftPath,"utf8")):current();
 function validate(draft){
  const base=current();if(draft?.baseRevision!==base.baseRevision)throw Error("Pilot draft is stale; reload the source");
  const layout=verify(draft.layout),changes=[];
  for(const key of ["name","bounds","optional_packs"])if(JSON.stringify(base.layout[key])!==JSON.stringify(layout[key]))changes.push(key);
  for(let i=0;i<Math.max(base.layout.objects.length,layout.objects.length);i++)if(JSON.stringify(base.layout.objects[i])!==JSON.stringify(layout.objects[i]))changes.push("placement "+(i+1));
  return {revision:hash(layout),changes,objects:layout.objects.length,optionalPacks:layout.optional_packs};
 }
 function save(draft){const result=validate(draft);fs.mkdirSync(path.dirname(draftPath),{recursive:true});const tmp=draftPath+"."+process.pid+".tmp";try{fs.writeFileSync(tmp,JSON.stringify(draft,null,2)+"\n",{flag:"wx"});fs.renameSync(tmp,draftPath)}finally{if(fs.existsSync(tmp))fs.unlinkSync(tmp)}return result}
 return {load,current,validate,save};
}
// Live authored modules: only cosmetic label text/position changes are allowed.
const liveIds=["willowmere_reedgate","willowmere_lilyglass"];
function createRegion(root,id){
 if(!liveIds.includes(id))throw Error("Unknown region");
 const sourcePath=path.join(root,"content","regions",id+".json"),dir=path.join(root,"build"),backup=path.join(dir,"studio-"+id+"-rollback.json");
 const current=()=>{const layout=verify(JSON.parse(fs.readFileSync(sourcePath,"utf8")),id);return {baseRevision:hash(layout),layout}};
 function validate(draft){
  const base=current();if(draft?.baseRevision!==base.baseRevision)throw Error("Stale region revision");
  const layout=verify(draft.layout,id),changes=[],details=[];
  const shell=d=>Object.fromEntries(Object.entries(d).filter(([k])=>k!=="objects"));
  if(hash(shell(layout))!==hash(shell(base.layout))||layout.objects.length!==base.layout.objects.length)throw Error("Structural edits require engineering review");
  for(let i=0;i<layout.objects.length;i++){
   const a=base.layout.objects[i],b=layout.objects[i];
   if(hash(a)===hash(b))continue;
   if(a.kind!=="label"||b.kind!=="label"||Object.keys(b).some(k=>!["kind","position","text"].includes(k)))throw Error("Only existing landmark labels are editable; collision and dependencies remain fixed");
   if(!number(b.position[1],.5,12))throw Error("Landmark height must be between 0.5 and 12");
   changes.push(i+1);
   details.push({index:i+1,before:{text:a.text,position:a.position.slice()},after:{text:b.text,position:b.position.slice()}});
  }
  return {revision:hash(layout),changes,details};
 }
 function atomic(file,data){fs.mkdirSync(path.dirname(file),{recursive:true});const tmp=file+"."+process.pid+".tmp";try{fs.writeFileSync(tmp,JSON.stringify(data,null,2)+"\n",{flag:"wx"});fs.renameSync(tmp,file)}finally{if(fs.existsSync(tmp))fs.unlinkSync(tmp)}}
 function apply(draft,revision,confirm){
  const result=validate(draft);if(confirm!=="APPLY REGION LOCALLY"||revision!==result.revision||!result.changes.length)throw Error("Validate and confirm a changed region first");
  const base=current();atomic(backup,{layout:base.layout,appliedRevision:result.revision});atomic(sourcePath,draft.layout);return current();
 }
 function rollback(revision,confirm){
  if(confirm!=="ROLLBACK REGION LOCALLY"||!fs.existsSync(backup))throw Error("Rollback confirmation and backup required");
  const b=JSON.parse(fs.readFileSync(backup,"utf8")),now=current();
  if(revision!==now.baseRevision||revision!==b.appliedRevision)throw Error("Region has changed since apply");
  validate({baseRevision:revision,layout:b.layout});atomic(sourcePath,b.layout);return current();
 }
 return {current,validate,apply,rollback};
}
module.exports={createPilot,verify,createRegion,liveIds};
