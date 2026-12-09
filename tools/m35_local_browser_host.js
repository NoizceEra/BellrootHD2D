"use strict";
// Local-only TLS QA host for the actual Web export. Synthetic authentication,
// disposable in-memory database. Never connects to Supabase or Render.
const fs=require("node:fs"),path=require("node:path"),https=require("node:https"),{randomUUID}=require("node:crypto");
const {newDb,DataType}=require("../multiplayer/server/node_modules/pg-mem");
const {createWorldRepository}=require("../multiplayer/server/world_repository");
const {startWorldPresence}=require("../multiplayer/server/world_presence");
const [webArg,keyArg,certArg]=process.argv.slice(2);
const web=path.resolve(webArg),tokens=new Map();
const db=newDb();
db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
for(const file of ["001_world_foundation.sql","002_character_saves.sql","003_social_guilds.sql","004_economy.sql"]){
 const sql=fs.readFileSync(path.join(__dirname,"../multiplayer/server/schema",file),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"").replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 db.public.none(sql);
}
const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
const mime={".html":"text/html; charset=utf-8",".wasm":"application/wasm",".js":"text/javascript; charset=utf-8",".pck":"application/octet-stream",".png":"image/png",".ico":"image/x-icon",".woff2":"font/woff2"};
let origin;
const server=https.createServer({key:fs.readFileSync(keyArg),cert:fs.readFileSync(certArg)},(req,res)=>{
 res.setHeader("Cache-Control","no-store");
 res.setHeader("Cross-Origin-Opener-Policy","same-origin");
 res.setHeader("Cross-Origin-Embedder-Policy","require-corp");
 const url=new URL(req.url,origin||"https://127.0.0.1");
 if(req.method==="POST"&&url.pathname==="/auth/v1/signup"){
  const subject=randomUUID(),access_token="qa-"+randomUUID();tokens.set(access_token,subject);
  req.resume();res.writeHead(200,{"content-type":"application/json"});
  return res.end(JSON.stringify({access_token,refresh_token:"local-only",expires_in:3600}));
 }
 if(req.method==="GET"&&url.pathname==="/qa/status"){
  res.writeHead(200,{"content-type":"application/json"});return res.end(JSON.stringify(world.stats()));
 }
 if(req.method!=="GET"&&req.method!=="HEAD"){res.writeHead(405);return res.end()}
 const name=url.pathname==="/"? "index.html":url.pathname.slice(1);
 if(!/^index[\w.-]*\.(html|wasm|js|pck|png|ico|woff2)$/.test(name)&&!/^packs\/(fog|falling-leaves)-[a-f0-9]{64}\.pck$/.test(name)){res.writeHead(404);return res.end()}
 const target=path.join(web,name);if(!fs.existsSync(target)){res.writeHead(404);return res.end()}
 if(name==="index.html"){
  const body=fs.readFileSync(target,"utf8").replace("wss://bellroot-coop-alpha.onrender.com/world",origin.replace("https:","wss:")+"/world").replace("https://hjsxgctwgcwrgorrkdye.supabase.co",origin);
  res.writeHead(200,{"content-type":mime[".html"]});return res.end(body);
 }
 res.writeHead(200,{"content-type":mime[path.extname(name)],"content-length":fs.statSync(target).size});fs.createReadStream(target).pipe(res);
});
const verifier={verifyToken:async token=>{if(!tokens.has(token))throw Error("invalid local token");return {issuer:"https://m35.local.test",subject:tokens.get(token)}}};
const world=startWorldPresence({server,enabled:true,signingKey:"isolated-m35-browser-harness-only-not-production",repository,oidcVerifier:verifier});
server.on("upgrade",(req,sock,head)=>{if(req.url!=="/world"||req.headers.origin!==origin){sock.destroy();return}world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req))});
server.listen(0,"127.0.0.1",()=>{origin="https://127.0.0.1:"+server.address().port;console.log("M35_LOCAL_BROWSER_HOST "+origin)});
async function close(){await world.close();await repository.close();server.close()}
process.on("SIGTERM",close);process.on("SIGINT",close);
