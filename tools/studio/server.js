"use strict";
// Private local editor. Never mount on the game's public web server.
const http=require("node:http"),fs=require("node:fs"),path=require("node:path"),crypto=require("node:crypto"),{spawnSync}=require("node:child_process");
const ROOT=path.resolve(__dirname,"../.."),CONTENT=path.join(ROOT,"multiplayer/server/content"),BUILD=path.join(ROOT,"build");
const {compile}=require("../../multiplayer/server/world_content"),{projection,extendLock,diff}=require("../bellroot_content");
const read=p=>JSON.parse(fs.readFileSync(p,"utf8")),json=x=>JSON.stringify(x,null,2)+"\n";
const draftName=process.env.BELLROOT_STUDIO_DRAFT||"studio-draft.json";
if(!/^[a-zA-Z0-9_-]+\.json$/.test(draftName))throw Error("Invalid draft name");
const draftPath=path.join(BUILD,draftName);
const regionTools=require("./region_draft"),pilot=regionTools.createPilot(ROOT);
const narrative=require("./narrative_draft").createNarrative(ROOT);
const source=()=>{const lock=read(path.join(CONTENT,"compatibility.json")),current=compile(read(path.join(CONTENT,"world.json")),lock);return {lock,current}};
function draft(){const {current}=source();return fs.existsSync(draftPath)?read(draftPath):{baseRevision:current.revision,world:current.data}}
function validate(d){const {current,lock}=source();if(d?.baseRevision!==current.revision)throw Error("Draft is stale. Reload source and reconcile changes.");
 const c=compile(d.world,lock);projection(c.data);compile(c.data,extendLock(c.data,lock));
 return {revision:c.revision,changes:diff(current.data,c.data)};
}
function save(d){validate(d);fs.mkdirSync(BUILD,{recursive:true});const tmp=draftPath+"."+process.pid+".tmp";try{fs.writeFileSync(tmp,json(d),{flag:"wx"});fs.renameSync(tmp,draftPath)}finally{if(fs.existsSync(tmp))fs.unlinkSync(tmp)}}
function summary(){const {current}=source();let git="unknown";try{git=spawnSync("git",["rev-parse","--short","HEAD"],{cwd:ROOT,encoding:"utf8",timeout:2000}).stdout.trim()}catch{}
 return {revision:current.revision,git,dbConfigured:!!process.env.BELLROOT_STUDIO_READONLY_DB,world:current.data,draft:draft(),draftSaved:fs.existsSync(draftPath)}}
async function release(){const urls={frontend:"https://www.bellroot.fun/release.json",backend:"https://bellroot-coop-alpha.onrender.com/health"};
 const entries=await Promise.all(Object.entries(urls).map(async([key,url])=>{try{const r=await fetch(url,{signal:AbortSignal.timeout(10000),redirect:"error"});if(!r.ok)throw Error("HTTP");const v=await r.json();return [key,{reachable:true,commit:typeof v.commit==="string"?v.commit.slice(0,64):null,status:v.status==="ok"?"ok":null}]}catch{return [key,{reachable:false}]}}));return Object.fromEntries(entries)}
async function database(){
 const uri=process.env.BELLROOT_STUDIO_READONLY_DB;
 if(!uri){
  const file=path.join(BUILD,"studio-db-snapshot.json"),snapshot=fs.existsSync(file)?read(file):null;
  return {connected:false,message:"Set BELLROOT_STUDIO_READONLY_DB to a dedicated restricted PostgreSQL login. No production credential is loaded by default.",snapshot};
 }
 const {Client}=require("../../multiplayer/server/node_modules/pg");
 // Do not accept connection parameters from HTTP; no arbitrary SQL endpoint.
 const u=new URL(uri);if(!["postgres:","postgresql:"].includes(u.protocol)||!u.hostname||!u.username)throw Error("Invalid read-only DSN");
 const ssl=u.hostname==="127.0.0.1"||u.hostname==="localhost"?false:{rejectUnauthorized:true,...(process.env.BELLROOT_STUDIO_DB_CA?{ca:fs.readFileSync(process.env.BELLROOT_STUDIO_DB_CA,"utf8")}:{})};
 // Construct explicit parameters so URI SSL query options cannot override TLS.
 const c=new Client({host:u.hostname,port:Number(u.port||5432),user:decodeURIComponent(u.username),password:decodeURIComponent(u.password),database:decodeURIComponent(u.pathname.slice(1)||"postgres"),ssl,connectionTimeoutMillis:3500,statement_timeout:3500,query_timeout:4500});
 try{await c.connect();await c.query("BEGIN READ ONLY");await c.query("SET LOCAL statement_timeout = '3s'");
  const allowed=["player_accounts","player_characters","character_inventory","character_quests","character_saves","mutation_receipts","world_objects","social_preferences","social_friends","social_blocks","social_guilds","social_guild_members","social_guild_invites","social_guild_receipts","social_guild_activity","economy_equipment","economy_stock"];
  const {rows}=await c.query("SELECT c.relname AS name,c.relrowsecurity AS rls,c.reltuples::bigint AS estimated_rows,has_table_privilege(c.oid,'SELECT') AS readable FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relkind IN ('r','p') AND c.relname=ANY($1) ORDER BY c.relname",[allowed]);
  await c.query("ROLLBACK");return {connected:true,tables:rows,mode:"Read-only schema inventory; approximate row counts"};
 }catch{return {connected:false,message:"Database unavailable or restricted login lacks metadata access. Check local configuration."}}finally{await c.end().catch(()=>{})}
}
function createStudio(){
 const token=crypto.randomBytes(32).toString("hex");let origin="",busy=false;
 const respond=(res,status,body)=>{res.writeHead(status,{"Content-Type":"application/json; charset=utf-8"});res.end(JSON.stringify(body))};
 const server=http.createServer(async(req,res)=>{
  res.setHeader("Cache-Control","no-store");res.setHeader("X-Content-Type-Options","nosniff");res.setHeader("Referrer-Policy","no-referrer");res.setHeader("X-Frame-Options","DENY");res.setHeader("Content-Security-Policy","default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'self'");
  try{
   if(req.headers.host!==new URL(origin).host||req.headers["sec-fetch-site"]==="cross-site"||(req.headers.origin&&req.headers.origin!==origin))return respond(res,403,{error:"Local origin required"});
   const url=new URL(req.url,origin),route=url.pathname;
   if(req.method==="GET"&&["/","/style.css","/app.js","/workbench.js"].includes(route)){const name=route==="/"?"index.html":route.slice(1);res.writeHead(200,{"Content-Type":name.endsWith(".html")?"text/html; charset=utf-8":name.endsWith(".css")?"text/css; charset=utf-8":"text/javascript; charset=utf-8"});return res.end(fs.readFileSync(path.join(__dirname,name)))}
   if(req.method==="GET"&&route==="/api/session")return respond(res,200,{token});
   if(req.headers["x-studio-token"]!==token)return respond(res,403,{error:"Studio session required"});
   if(req.method==="GET"&&route==="/api/performance"){
    const root=path.join(BUILD,"qa","pseries"),reports={};
    for(const id of ["stream","eager","pack","release-audit"]){
     const file=path.join(root,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id]=read(file);
    }
    const next=path.join(BUILD,"qa","pseries2");
    for(const id of ["rooms-stream","rooms-eager","index","release-audit"]){
     const file=path.join(next,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id==="release-audit"?"release-audit":id]=read(file);
    }
    const wave3=path.join(BUILD,"qa","pseries3");
    for(const id of ["regions-stream","regions-eager","release-audit"]){
     const file=path.join(wave3,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id]=read(file);
    }
    const wave4=path.join(BUILD,"qa","pseries4");
    for(const id of ["prefetch","browser","pack-delivery","release-audit"]){
     const file=path.join(wave4,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id]=read(file);
    }
    const wave5=path.join(BUILD,"qa","pseries5");
    for(const id of ["registry","prefetch","release-audit"]){
     const file=path.join(wave5,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id]=read(file);
    }
    const wave6=path.join(BUILD,"qa","pseries6");
    for(const id of ["module","release-audit","audit"]){
     const file=path.join(wave6,id+".json");
     if(fs.existsSync(file)&&fs.statSync(file).size<=256000)reports[id]=read(file);
    }
    return respond(res,200,{source:"Local QA snapshots; not live telemetry",reports});
   }
   if(req.method==="GET"&&route==="/api/state")return respond(res,200,summary());
   if(req.method==="GET"&&route==="/api/narrative-edit")return respond(res,200,narrative.current());
   if(req.method==="GET"&&route==="/api/pilot-draft")return respond(res,200,{draft:pilot.load(),source:pilot.current()});
   if(req.method==="GET"&&route==="/api/region-edit")return respond(res,200,regionTools.createRegion(ROOT,url.searchParams.get("id")).current());
   if(req.method==="GET"&&route==="/api/region-modules"){
    const file=path.join(ROOT,"content","regions","silverwind_gardens.json");
    return respond(res,200,{modules:[read(file),...regionTools.liveIds.map(id=>regionTools.createRegion(ROOT,id).current().layout)],editableRegions:regionTools.liveIds,pilot:read(path.join(ROOT,"tools","fixtures","willowmere_pilot.json")),readOnly:true});
   }
   if(req.method==="GET"&&route==="/api/geometry"){
    const {MAPS}=require("../../multiplayer/server/world_movement");return respond(res,200,MAPS);
   }
   if(req.method==="GET"&&route==="/api/solo"){
    const file=path.join(BUILD,"studio-solo-inspector.json");
    return respond(res,200,fs.existsSync(file)?{available:true,data:read(file),generatedAt:fs.statSync(file).mtime.toISOString()}:{available:false});
   }
   if(req.method==="GET"&&route==="/api/assets"){
    const kinds=["heroes","enemies","icons","vfx","field_wardrobe"],assets=[];
    function scan(dir,kind,depth){
     for(const e of fs.readdirSync(dir,{withFileTypes:true})){
      const f=path.join(dir,e.name);if(e.isDirectory()&&depth>0)scan(f,kind,depth-1);
      else if(e.isFile()&&/^[a-zA-Z0-9_.-]+\.png$/i.test(e.name)&&assets.length<6000)assets.push({id:path.relative(path.join(ROOT,"art"),f).split(path.sep).join("/"),kind,bytes:fs.statSync(f).size});
     }
    }
    for(const kind of kinds){const dir=path.join(ROOT,"art",kind);if(fs.existsSync(dir))scan(dir,kind,3)}
    return respond(res,200,assets);
   }
   if(req.method==="GET"&&route==="/api/asset"){
    const id=url.searchParams.get("id")||"";
    if(!/^(heroes|enemies|icons|vfx|field_wardrobe)\/(?:[a-zA-Z0-9_-]+\/)*[a-zA-Z0-9_.-]+\.png$/i.test(id)||id.split("/").some(x=>x===".."||x==="."))return respond(res,400,{error:"Invalid asset"});
    const base=fs.realpathSync(path.join(ROOT,"art")),file=path.join(base,...id.split("/"));
    if(!fs.existsSync(file))return respond(res,404,{error:"Missing asset"});
    const real=fs.realpathSync(file);if(!real.startsWith(base+path.sep)||!fs.statSync(real).isFile()||fs.statSync(real).size>12*1024*1024)return respond(res,400,{error:"Asset unavailable"});
    res.writeHead(200,{"Content-Type":"image/png"});return res.end(fs.readFileSync(real));
   }
   if(req.method==="GET"&&route==="/api/release")return respond(res,200,await release());
   if(req.method==="GET"&&route==="/api/database"){if(busy)return respond(res,429,{error:"Operation in progress"});busy=true;try{return respond(res,200,await database())}finally{busy=false}}
   if(req.method==="GET"&&route==="/api/sprite"){
    const kind=url.searchParams.get("kind"),id=url.searchParams.get("id");
    if(!["heroes","enemies"].includes(kind)||!(/^[a-z][a-z0-9_]{0,63}$/.test(id||"")))return respond(res,400,{error:"Invalid sprite"});
    const file=path.join(ROOT,"art",kind,id+".png");if(!fs.existsSync(file))return respond(res,404,{error:"Missing sprite"});
    res.writeHead(200,{"Content-Type":"image/png"});return res.end(fs.readFileSync(file));
   }
   if(req.method!=="POST"||!["/api/validate","/api/save","/api/apply","/api/reset","/api/pilot-validate","/api/pilot-save","/api/region-validate","/api/region-apply","/api/region-rollback","/api/narrative-validate","/api/narrative-apply","/api/narrative-rollback"].includes(route))return respond(res,404,{error:"Not found"});
   if(req.headers.origin!==origin||!/^application\/json(?:;|$)/i.test(req.headers["content-type"]||""))return respond(res,403,{error:"Same-origin JSON required"});
   let size=0;const chunks=[];for await(const part of req){size+=part.length;if(size>512000){return respond(res,413,{error:"Draft too large"})}chunks.push(part)}
   const body=JSON.parse(Buffer.concat(chunks).toString("utf8"));
   if(route.startsWith("/api/narrative-"))return respond(res,200,route.endsWith("validate")?narrative.validate(body.draft):route.endsWith("apply")?narrative.apply(body.draft,body.revision,body.confirm):narrative.rollback(body.revision,body.confirm));
   if(route.startsWith("/api/region-")){const r=regionTools.createRegion(ROOT,body.id);return respond(res,200,route.endsWith("validate")?r.validate(body.draft):route.endsWith("apply")?r.apply(body.draft,body.revision,body.confirm):r.rollback(body.revision,body.confirm))}
   if(route==="/api/pilot-validate")return respond(res,200,pilot.validate(body.draft));
   if(route==="/api/pilot-save")return respond(res,200,pilot.save(body.draft));
   if(route==="/api/reset"){const {current}=source();if(body.confirm!=="RESET DRAFT")throw Error("Reset confirmation required");save({baseRevision:current.revision,world:current.data});return respond(res,200,summary())}
   const result=validate(body.draft);
   if(route==="/api/save"){save(body.draft);return respond(res,200,result)}
   if(route==="/api/apply"){
    if(body.confirm!=="APPLY LOCALLY"||body.revision!==result.revision||!result.changes.length)throw Error("Validate and confirm the exact proposed revision first");
    save(body.draft);
    const run=spawnSync(process.execPath,[path.join(ROOT,"tools/bellroot_content.js"),"apply","--confirm-local"],{cwd:ROOT,env:{...process.env,BELLROOT_CONTENT_DRAFT:draftName},encoding:"utf8",timeout:15000});
    if(run.status!==0)throw Error("Local apply failed: "+(run.stderr||"Check CLI output").slice(0,500));
    // Applied changes are in source. Start a fresh matching draft.
    const {current}=source();save({baseRevision:current.revision,world:current.data});return respond(res,200,summary());
   }
   return respond(res,200,result);
  }catch(e){return respond(res,400,{error:req.url==="/api/database"?"Database configuration invalid. Check local settings.":String(e.message||"Request failed").slice(0,3000)})}
 });
 server.requestTimeout=20000;server.headersTimeout=10000;
 return {server,listen:(port=0)=>new Promise((resolve,reject)=>{server.once("error",reject);server.listen(port,"127.0.0.1",()=>{origin="http://127.0.0.1:"+server.address().port;resolve(origin)})})};
}
if(require.main===module){const app=createStudio();app.listen(Number(process.env.BELLROOT_STUDIO_PORT||4177)).then(url=>console.log("BELLROOT_STUDIO_READY "+url)).catch(e=>{console.error(e.message);process.exitCode=1})}
module.exports={createStudio};
