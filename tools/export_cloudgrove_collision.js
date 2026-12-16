"use strict";
// Walkable-area fixture exported from the ISLES/WILDS/BRIDGES constants in the
// actual Godot Cloudgrove source (cloudgrove.gd). The walkable union is
// ground authority; separate reviewed static blockers still apply on the server.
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
 // Explicitly pin the shared and native-only decks. Cloudgrove's later
 // single-player districts (including Crown Grove) are not shared movement
 // authority. Any unreviewed change, even with unchanged counts, fails closed.
 const pinnedShared=[
  [24,36,-160,-150],
  [16,44,-184,-166],
  [19,41,-204,-190],
  [-6,10,-184,-166],
  [50,66,-184,-166],
  [-28,-12,-181,-167],
  [72,88,-181,-167],
  [21,39,-144,-131],
  [19,41,-226,-212],
  [94,110,-181,-167],
  [118,140,-184,-162],
  [-8,14,-212,-190],
  [46,68,-212,-190],
  [-30,-12,-208,-192],
  [46,72,-244,-220],
  [28,32,-166,-160],
  [28,32,-190,-184],
  [10,16,-177,-173],
  [44,50,-177,-173],
  [0,4,-190,-184],
  [56,60,-190,-184],
  [54,60,-220,-212],
  [-12,-6,-176,-172],
  [66,72,-176,-172],
  [28,32,-150,-144],
  [28,32,-212,-204],
  [88,94,-176,-172],
  [-22,-18,-192,-181],
  [110,118,-176,-172],
 ];
 const pinnedLocal=[
  [148,168,-182,-162],
  [150,166,-156,-144],
  [132,144,-156,-144],
  [172,184,-156,-144],
  [150,166,-138,-128],
  [132,144,-138,-128],
  [172,184,-138,-128],
  [190,206,-138,-128],
  [190,206,-156,-144],
  [212,228,-156,-144],
  [212,228,-138,-128],
  [234,258,-156,-144],
  [234,258,-138,-126],
  [264,284,-156,-144],
  [264,284,-138,-126],
  [-3,13,-230,-216],
  [-3,13,-248,-236],
  [290,310,-156,-144],
  [18,42,-246,-230],
  [148,168,-218,-192],
  [168,204,-218,-192],
  [168,204,-192,-162],
  [140,148,-175,-171],
  [154,162,-192,-182],
  [156,160,-162,-156],
  [144,150,-152,-148],
  [166,172,-152,-148],
  [156,160,-144,-138],
  [144,150,-135,-131],
  [166,172,-135,-131],
  [184,190,-135,-131],
  [196,200,-144,-138],
  [206,212,-152,-148],
  [206,212,-135,-131],
  [218,222,-144,-138],
  [228,234,-152,-148],
  [228,234,-135,-131],
  [244,248,-144,-138],
  [258,264,-152,-148],
  [258,264,-134,-130],
  [272,276,-144,-138],
  [13,19,-220,-216],
  [3,7,-236,-230],
  [284,290,-152,-148],
  [28,32,-230,-226],
 ];
 const all=[...isles,...wilds,...bridges];
 const key=r=>JSON.stringify([r.minX,r.maxX,r.minZ,r.maxZ]);
 const actual=all.map(key);
 const approved=[...pinnedShared,...pinnedLocal].map(r=>JSON.stringify(r));
 if(actual.length!==approved.length||new Set(actual).size!==actual.length||
    !approved.every(k=>actual.includes(k)))
  throw Error("Unreviewed Cloudgrove geometry; shared authority unchanged");
 const shared=pinnedShared.map(([minX,maxX,minZ,maxZ])=>({minX,maxX,minZ,maxZ}));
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
