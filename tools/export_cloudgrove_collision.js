"use strict";
// Walkable-area fixture exported from the ISLES/WILDS/BRIDGES constants in the
// actual Godot Cloudgrove source (cloudgrove.gd). Cloudgrove has no walls: you
// may stand anywhere inside the union of these rectangles and nowhere else.
// Run: node tools/export_cloudgrove_collision.js [--check]
const fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto");
const ROOT=path.resolve(__dirname,"..");
const SOURCE=path.join(ROOT,"scripts/cloudgrove.gd");
const OUT=path.join(ROOT,"multiplayer/server/cloudgrove_collision.json");
const round=n=>Math.round(n*10000)/10000;
function generate(source){
 const stripped=source.split("\n").map(l=>l.replace(/#.*$/,"")).join("\n");
 const centre=/const\s+CENTRE\s*:=\s*Vector3\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)/.exec(stripped);
 if(!centre)throw Error("Missing CENTRE");
 const cx=Number(centre[1]),cz=Number(centre[3]);
 const rect=text=>{
  const m=/Rect2\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)/.exec(text);
  if(!m)throw Error("Bad Rect2 "+text);
  const [x,z,w,d]=m.slice(1).map(Number);
  if(!(w>0&&d>0))throw Error("Degenerate rect "+text);
  return {minX:round(cx+x),maxX:round(cx+x+w),minZ:round(cz+z),maxZ:round(cz+z+d)};
 };
 const named={};
 for(const [,name,body] of stripped.matchAll(/const\s+(FRONTIER|FRONTIER_BRIDGE)\s*:=\s*(Rect2\([^)]*\))/g))named[name]=rect(body);
 if(!named.FRONTIER||!named.FRONTIER_BRIDGE)throw Error("Missing FRONTIER rects");
 const list=name=>{
  const at=stripped.indexOf("const "+name+" :=");
  if(at<0)throw Error("Missing "+name);
  const open=stripped.indexOf("[",at),close=stripped.indexOf("]"+String.fromCharCode(10),open);
  if(open<0||close<0)throw Error("Unterminated "+name);
  const items=[];
  for(const part of stripped.slice(open,close).matchAll(/Rect2\([^)]*\)|FRONTIER_BRIDGE|FRONTIER/g))
   items.push(part[0].startsWith("Rect2")?rect(part[0]):named[part[0]]);
  return items;
 };
 const isles=list("ISLES"),wilds=list("WILDS"),bridges=list("BRIDGES");
 if(isles.length!==12||wilds.length!==7||bridges.length!==16)
  throw Error(`Unexpected Cloudgrove layout ${isles.length}/${wilds.length}/${bridges.length}`);
 // These exact six rectangles are a native-only expansion. Fail closed if
 // their geometry changes; do not silently widen authoritative movement.
 const excluded=[
  {minX:148,maxX:168,minZ:-182,maxZ:-162},
  {minX:148,maxX:168,minZ:-218,maxZ:-192},
  {minX:168,maxX:204,minZ:-218,maxZ:-192},
  {minX:168,maxX:204,minZ:-192,maxZ:-162},
  {minX:140,maxX:148,minZ:-175,maxZ:-171},
  {minX:154,maxX:162,minZ:-192,maxZ:-182}
 ];
 const all=[...isles,...wilds,...bridges];
 const equal=(a,b)=>Object.keys(b).every(k=>a[k]===b[k]);
 if(!excluded.every(e=>all.filter(r=>equal(r,e)).length===1))throw Error("Local-only Cloudgrove geometry changed");
 const shared=all.filter(r=>!excluded.some(e=>equal(r,e)));
 if(shared.length!==29||shared.some(r=>r.maxX>140))throw Error("Shared Cloudgrove authority expanded");
 const sha=crypto.createHash("sha256").update(source).digest("hex");
 const land=centre.slice(1).map(Number);
 const landing=/static func landing\(\)[\s\S]*?CENTRE\s*\+\s*Vector3\(\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)\s*\)/.exec(stripped);
 if(!landing)throw Error("Missing landing()");
 const spawn={x:round(cx+Number(landing[1])),z:round(cz+Number(landing[3]))};
 return JSON.stringify({version:1,region:"cloudgrove",source:"scripts/cloudgrove.gd",
  source_sha256:sha,spawn,walkable:shared},null,2)+"\n";
}
function main(){
 const output=generate(fs.readFileSync(SOURCE,"utf8").replace(/\r\n/g,"\n"));
 if(process.argv.includes("--check")){
  if(!fs.existsSync(OUT)||fs.readFileSync(OUT,"utf8").replace(/\r\n/g,"\n")!==output)
   throw Error("CLOUDGROVE_COLLISION_STALE: regenerate via node tools/export_cloudgrove_collision.js");
  console.log("CLOUDGROVE_COLLISION_SYNC_OK");
 }else{
  fs.writeFileSync(OUT,output);
  console.log("CLOUDGROVE_COLLISION_EXPORTED",JSON.parse(output).walkable.length);
 }
}
if(require.main===module)try{main()}catch(err){console.error(err.message);process.exitCode=1}
module.exports={generate};
