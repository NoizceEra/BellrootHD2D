"use strict";
// Ground-truth fixture exported from the four _side() calls and GATES constants
// in the actual Godot Chimecross wall-building source. No guessed coordinates.
// Run: node tools/export_chimecross_collision.js [--check]
const fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto");
const ROOT=path.resolve(__dirname,"..");
const SOURCE=path.join(ROOT,"scripts/chimecross_walls.gd");
const OUT=path.join(ROOT,"multiplayer/server/chimecross_collision.json");
function generate(source){
 const constants={};
 for(const [,key,value] of source.matchAll(/const\s+([A-Z_]+)\s*:=\s*(-?\d+(?:\.\d+)?)/g))
  constants[key]=Number(value);
 if(!Number.isFinite(constants.EAST)||!Number.isFinite(constants.THICKNESS))throw Error("Missing wall constants");
 const number=value=>{
  const s=value.trim();
  if(Object.hasOwn(constants,s))return constants[s];
  if(!/^-?\d+(?:\.\d+)?$/.test(s))throw Error("Unexpected nonnumeric wall coordinate: "+s);
  return Number(s);
 };
 const vec=value=>{
  const arr=value.split(",").map(number);
  if(arr.length!==3||arr.some(n=>!Number.isFinite(n)))throw Error("Invalid Vector3 "+value);
  return {x:arr[0],z:arr[2]};
 };
 const gates={};
 for(const match of source.matchAll(/"(north|south|west|orchard)"\s*:\s*Vector3\(([^)]*)\)/g))
  gates[match[1]]=vec(match[2]);
 const blockers=[];
 const round=n=>Math.round(n*10000)/10000;
 const add=(x,z,width,depth)=>{
  const rect={minX:round(x-width/2),maxX:round(x+width/2),
   minZ:round(z-depth/2),maxZ:round(z+depth/2)};
  if(!(rect.minX<rect.maxX&&rect.minZ<rect.maxZ))throw Error("Degenerate wall rectangle");
  blockers.push(rect);
 };
 const regex=/^\s*_side\(world,\s*mesh_batches,\s*Vector3\(([^)]*)\),\s*Vector3\(([^)]*)\),\s*GATES\.(\w+),\s*([\d.]+),\s*([\d.]+),\s*"[^"]+"\)/gm;
 let found=0;
 for(const match of source.matchAll(regex)){
  found++;
  const a=vec(match[1]),b=vec(match[2]),gate=gates[match[3]],width=Number(match[4]);
  if(!gate||!Number.isFinite(width)||width<=0)throw Error("Invalid gate "+match[3]);
  const length=Math.hypot(b.x-a.x,b.z-a.z);
  if(!length)throw Error("Invalid wall span");
  const t={x:(b.x-a.x)/length,z:(b.z-a.z)/length};
  const horizontal=Math.abs(t.x)>0.5, half=width*0.5;
  const spans=[
   [a,{x:gate.x-t.x*half,z:gate.z-t.z*half}],
   [{x:gate.x+t.x*half,z:gate.z+t.z*half},b]
  ];
  for(const [start,end] of spans){
   const span=Math.hypot(end.x-start.x,end.z-start.z);
   if(span<=0)throw Error("Gate beyond wall");
   add((start.x+end.x)*0.5,(start.z+end.z)*0.5,
    horizontal?span:constants.THICKNESS+0.13,
    horizontal?constants.THICKNESS+0.13:span);
  }
  for(const sign of [-1,1]){
   const offset=sign*(half+0.31);
   add(gate.x+t.x*offset,gate.z+t.z*offset,
     horizontal?0.63:0.91,horizontal?0.91:0.63);
  }
 }
 if(found!==4||Object.keys(gates).length!==4||blockers.length!==16)
  throw Error("Expected four authored wall segments with four gates; found "+found);
 const sha=crypto.createHash("sha256").update(source).digest("hex");
 return JSON.stringify({version:1,region:"chimecross",source:"scripts/chimecross_walls.gd",
   source_sha256:sha,blockers},null,2)+"\n";
}
function main(){
 // Canonical LF ensures identical geometry hashes on Windows and Linux CI.
 const output=generate(fs.readFileSync(SOURCE,"utf8").replace(/\r\n/g,"\n"));
 if(process.argv.includes("--check")){
  if(!fs.existsSync(OUT)||fs.readFileSync(OUT,"utf8").replace(/\r\n/g,"\n")!==output)
   throw Error("CHIMECROSS_COLLISION_STALE: regenerate via node tools/export_chimecross_collision.js");
  console.log("CHIMECROSS_COLLISION_SYNC_OK");
 }else{
  fs.writeFileSync(OUT,output);
  console.log("CHIMECROSS_COLLISION_EXPORTED",JSON.parse(output).blockers.length);
 }
}
if(require.main===module)try{main()}catch(err){console.error(err.message);process.exitCode=1}
module.exports={generate};
