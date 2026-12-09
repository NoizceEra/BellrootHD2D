"use strict";
// Fixed Willowmere pilot only: local draft validation, no arbitrary source writes.
const fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto");
const kinds=["box","prism","cylinder","tree","label"],materials=["cobble","wood","white","blue","gold","seed_glow"],packs=["falling-leaves","fog"];
const number=(v,lo,hi)=>typeof v==="number"&&Number.isFinite(v)&&v>=lo&&v<=hi;
const vector=(v,lo,hi)=>Array.isArray(v)&&v.length===3&&v.every(x=>number(x,lo,hi));
const hash=v=>crypto.createHash("sha256").update(JSON.stringify(v)).digest("hex");
function verify(d){
 if(!d||d.schema!==1||d.id!=="willowmere_pilot"||typeof d.name!=="string"||d.name.length>80)throw Error("Invalid pilot identity");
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
  if(r.kind==="label"&&(typeof r.text!=="string"||r.text.length>80))fail();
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
module.exports={createPilot,verify};
