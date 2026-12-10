"use strict";
// Bounded read-only live audit. Four ephemeral guest sessions, no account
// creation, mutations, purchases or combat actions.
const {WebSocket}=require("../multiplayer/server/node_modules/ws"),fs=require("node:fs"),path=require("node:path"),{randomBytes}=require("node:crypto");
const args=Object.fromEntries(process.argv.slice(2).filter(v=>v.includes("=")).map(v=>{const n=v.indexOf("=");return [v.slice(0,n),v.slice(n+1)]}));
const expected=args["--expected"];
if(!/^[a-f0-9]{40}$/i.test(expected||""))throw Error("--expected=<full Git SHA> required");
const site=new URL(args["--site"]||"https://www.bellroot.fun"),backend=new URL(args["--backend"]||"https://bellroot-coop-alpha.onrender.com");
if(site.protocol!=="https:"||backend.protocol!=="https:")throw Error("HTTPS targets required");
const wsUrl=new URL("/world",backend);wsUrl.protocol="wss:";
const checks=[];
async function check(name,fn){try{const details=await fn();checks.push({name,pass:true,details});console.log("PASS",name,JSON.stringify(details||{}))}catch(e){checks.push({name,pass:false,error:String(e.message).slice(0,180)});console.log("FAIL",name,String(e.message).slice(0,180))}}
async function json(url){const res=await fetch(url,{signal:AbortSignal.timeout(20000)});if(!res.ok)throw Error("HTTP "+res.status);return res.json()}
async function probe(map){
 return new Promise((resolve,reject)=>{
  const w=new WebSocket(wsUrl,{origin:site.origin,handshakeTimeout:15000});
  let timer=setTimeout(()=>{w.terminate();reject(Error("welcome timeout"))},18000);
  function done(err,value){clearTimeout(timer);w.terminate();if(err)reject(err);else resolve(value)}
  w.on("open",()=>w.send(JSON.stringify({type:"join",name:"QA35_"+randomBytes(4).toString("hex"),class_id:"hammer",map,movement_protocol:"input_v1",living_world:true,regional_combat:true,spatial_dungeon:true,batch_movement:true,dungeons:true,willowmere:true,companion_visual:true,chorling_authority:true})));
  w.on("message",raw=>{try{const m=JSON.parse(String(raw));if(m.type!=="welcome")return;
   if(m.map!==map)throw Error("Map mismatch: "+m.map);
   for(const cap of ["living_world_v1","movement_batch_v1","spatial_dungeon_v1",...(map==="willowmere_fen"?["willowmere_fen_v1","chorling_authority_v1"]:[]),...(args["--profile"]==="pseries"?["motion_sample_v2","native_static_collision_v1","silverwind_v1"]:[])])if(!m.features.includes(cap))throw Error("Missing "+cap);
   done(null,{map:m.map,capacity:m.capacity,instance:m.instance});
  }catch(e){done(e)}});
  w.on("error",e=>done(e));w.on("unexpected-response",(_,res)=>done(Error("HTTP "+res.statusCode)));
 });
}
(async()=>{
 await check("frontend_exact_commit",async()=>{const x=await json(new URL("/release.json",site));if(x.commit!==expected)throw Error("Frontend SHA "+(x.commit||"missing"));return {commit:x.commit}});
 await check("backend_health_and_commit",async()=>{const x=await json(new URL("/health",backend));if(x.status!=="ok")throw Error("Backend not healthy");if(x.commit!==expected)throw Error("Backend SHA "+(x.commit||"not exposed"));return {commit:x.commit}});
 for(const region of ["chimecross","cloudgrove","reedmarsh","willowmere_fen"])await check("guest_capability_"+region,()=>probe(region));
 const report={expected,checkedAt:new Date().toISOString(),passed:checks.every(c=>c.pass),checks,scope:"guest release checks only; database recovery, migrations, authenticated production and physical device gates separate"};
 const target=path.resolve(args["--json"]||"build/qa/m35/release_audit.json");fs.mkdirSync(path.dirname(target),{recursive:true});fs.writeFileSync(target,JSON.stringify(report,null,2)+"\n");
 if(!report.passed)process.exitCode=1;
})().catch(e=>{console.error("M35_AUDIT_FAIL",e.message);process.exitCode=1});
