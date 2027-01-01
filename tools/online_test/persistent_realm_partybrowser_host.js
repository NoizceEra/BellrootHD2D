"use strict";
// Test-only loopback host for actual exported Godot browser client. Never run with
// hosted configuration or actual identity; synthetic RS256 JWT, restricted real PG.
const assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),http=require("node:http");
const {generateKeyPairSync,sign,randomUUID,randomBytes}=require("node:crypto");
const {Client,Pool}=require("../../multiplayer/server/node_modules/pg");
const {WebSocket,WebSocketServer}=require("../../multiplayer/server/node_modules/ws");
const {run}=require("../../multiplayer/server/migrate_world");
const {createApp}=require("../../multiplayer/server/index");
const {createWorldRepository}=require("../../multiplayer/server/world_repository");
const {createOidcVerifier}=require("../../multiplayer/server/oidc_verify");
const WATCHDOG_QA=false;
const slot=process.env.BELLROOT_REALM_PARTYBROWSER_SLOT||"one";
assert(["one","two","three","four","five","six","seven","eight","nine","ten","eleven","twelve","thirteen","fourteen","fifteen","sixteen","seventeen","eighteen","nineteen","twenty","twentyone","twentytwo","twentythree","twentyfour","twentyfive","twentysix","twentyseven","twentyeight","twentynine","thirty","thirtyone","thirtytwo","thirtythree","thirtyfour","thirtyfive","thirtysix","thirtyseven","thirtyeight","thirtynine","forty","fortyone","fortytwo","fortythree","fortyfour","fortyfive","fortysix","fortyseven","fortyeight","fortynine","fifty","fiftyone","fiftytwo","fiftythree","fiftyfour","fiftyfive","fiftysix"].includes(slot),"Unknown disposable party fixture slot");
const MARKER=slot==="fiftysix"?"bellroot-wave33-ledger-retry-disposable-20270101":slot==="fiftyfive"?"bellroot-wave33-ledger-integrated-disposable-20270101":slot==="fiftyfour"?"bellroot-wave33-ledger-candidate-disposable-20270101":slot==="fiftythree"?"bellroot-wave32-loot-retry-disposable-20261230":slot==="fiftytwo"?"bellroot-wave32-loot-integrated-disposable-20261230":slot==="fiftyone"?"bellroot-wave32-loot-candidate-disposable-20261230":slot==="fifty"?"bellroot-wave29-ready-retry-disposable-20261229":slot==="fortynine"?"bellroot-wave29-ready-integrated-disposable-20261229":slot==="fortyeight"?"bellroot-wave29-ready-candidate-disposable-20261229":slot==="fortyseven"?"bellroot-wave29-ready-base-disposable-20261229":slot==="fortysix"?"bellroot-wave28-duel-retry-disposable-20261229":slot==="fortyfive"?"bellroot-wave28-duel-integrated-disposable-20261229":slot==="fortyfour"?"bellroot-wave28-duel-candidate-disposable-20261229":slot==="fortythree"?"bellroot-wave28-duel-base-disposable-20261229":slot==="thirtynine"?"bellroot-wave27-quick-base-disposable-20261229":slot==="forty"?"bellroot-wave27-quick-candidate-disposable-20261229":slot==="fortyone"?"bellroot-wave27-quick-integrated-disposable-20261229":slot==="fortytwo"?"bellroot-wave27-quick-retry-disposable-20261229":slot==="thirtyeight"?"bellroot-wave26-title-retry-disposable-20261229":slot==="thirtyseven"?"bellroot-wave26-title-integrated-disposable-20261229":slot==="thirtysix"?"bellroot-wave26-title-candidate-disposable-20261229":slot==="thirtyfive"?"bellroot-wave26-title-base-disposable-20261229":slot==="thirtyfour"?"bellroot-wave25-menu-paged-retry-disposable-20261229":slot==="thirtythree"?"bellroot-wave25-menu-paged-disposable-20261229":slot==="thirtytwo"?"bellroot-wave25-menu-modal-retry-disposable-20261229":slot==="thirtyone"?"bellroot-wave25-menu-modal-disposable-20261229":slot==="thirty"?"bellroot-wave25-menu-retry-disposable-20261229":slot==="twentynine"?"bellroot-wave25-menu-integrated-disposable-20261229":slot==="twentyeight"?"bellroot-wave25-menu-candidate-disposable-20261229":slot==="twentyseven"?"bellroot-wave25-menu-base-disposable-20261229":slot==="twentysix"?"bellroot-wave24-settings-centered-disposable-20261229":slot==="twentyfive"?"bellroot-wave24-settings-candidate-retry-disposable-20261229":slot==="twentyfour"?"bellroot-wave24-settings-base-retry-disposable-20261229":slot==="twentyone"?"bellroot-wave24-settings-base-disposable-20261229":slot==="twentytwo"?"bellroot-wave24-settings-candidate-disposable-20261229":slot==="twentythree"?"bellroot-wave24-settings-integrated-disposable-20261229":slot==="twenty"?"bellroot-wave23-social-final-disposable-20261229":slot==="seventeen"?"bellroot-wave23-social-base-disposable-20261229":slot==="eighteen"?"bellroot-wave23-social-candidate-disposable-20261229":slot==="nineteen"?"bellroot-wave23-social-integrated-disposable-20261229":slot==="sixteen"?"bellroot-wave22-map-final-integrated-disposable-20261229":slot==="thirteen"?"bellroot-wave22-map-base-disposable-20261229":slot==="fourteen"?"bellroot-wave22-map-candidate-disposable-20261229":slot==="fifteen"?"bellroot-wave22-map-integrated-disposable-20261229":slot==="ten"?"bellroot-wave21-touch-base-disposable-20261228":slot==="eleven"?"bellroot-wave21-touch-candidate-disposable-20261228":slot==="twelve"?"bellroot-wave21-touch-integrated-disposable-20261228":slot==="nine"?"bellroot-wave20-exploration-integrated-disposable-20261228":slot==="eight"?"bellroot-wave20-gather-integrated-disposable-20261228":slot==="seven"?"bellroot-wave20-gather-disposable-20261228":slot==="six"?"bellroot-wave19-party-lifecycle-integrated-disposable-20261228":slot==="five"?"bellroot-wave19-party-lifecycle-retry-disposable-20261228":slot==="four"?"bellroot-wave19-party-lifecycle-disposable-20261228":slot==="three"?"bellroot-wave18-partybrowser-integrated-disposable-20261228":slot==="two"?"bellroot-wave18-partybrowser-hardware-disposable-20261228":"bellroot-wave18-partybrowser-disposable-20261228", MODE="persistent_realm_v1";
const ISSUER="https://bellroot-browserqa.invalid",AUD="bellroot-browserqa";
const pg=user=>({host:"127.0.0.1",port:slot==="fiftysix"?55588:slot==="fiftyfive"?55587:slot==="fiftyfour"?55586:slot==="fiftythree"?55585:slot==="fiftytwo"?55584:slot==="fiftyone"?55583:slot==="fifty"?55582:slot==="fortynine"?55581:slot==="fortyeight"?55580:slot==="fortyseven"?55579:slot==="fortysix"?55578:slot==="fortyfive"?55577:slot==="fortyfour"?55576:slot==="fortythree"?55575:slot==="thirtynine"?55571:slot==="forty"?55572:slot==="fortyone"?55573:slot==="fortytwo"?55574:slot==="thirtyeight"?55570:slot==="thirtyseven"?55569:slot==="thirtysix"?55568:slot==="thirtyfive"?55567:slot==="thirtyfour"?55566:slot==="thirtythree"?55565:slot==="thirtytwo"?55564:slot==="thirtyone"?55563:slot==="thirty"?55562:slot==="twentynine"?55561:slot==="twentyeight"?55560:slot==="twentyseven"?55559:slot==="twentysix"?55558:slot==="twentyfive"?55557:slot==="twentyfour"?55556:slot==="twentyone"?55553:slot==="twentytwo"?55554:slot==="twentythree"?55555:slot==="twenty"?55552:slot==="seventeen"?55549:slot==="eighteen"?55550:slot==="nineteen"?55551:slot==="sixteen"?55548:slot==="thirteen"?55545:slot==="fourteen"?55546:slot==="fifteen"?55547:slot==="ten"?55542:slot==="eleven"?55543:slot==="twelve"?55544:slot==="nine"?55541:slot==="eight"?55540:slot==="seven"?55539:slot==="six"?55531:slot==="five"?55530:slot==="four"?55529:slot==="three"?55521:slot==="two"?55520:55519,user,database:"realmqa_browser",connectionTimeoutMillis:5000,statement_timeout:12000});
function guard(env=process.env) {
 if(env.BELLROOT_PERSISTENT_REALM_QA!=="1"||env.BELLROOT_REALM_BROWSERCOMBAT_QA!=="1"||env.NODE_ENV==="production"||env.RENDER||env.VERCEL||env.RAILWAY_ENVIRONMENT) throw Error("Disposable browser realm test only");
 for(const name of ["BELLROOT_DATABASE_URL","DATABASE_URL","BELLROOT_OIDC_ISSUER","BELLROOT_OIDC_AUDIENCE","BELLROOT_OIDC_JWKS_URL"]) if(env[name]) throw Error("Refuse hosted/ambient setting "+name);
}
function idp() {
 const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
 const jwk={...publicKey.export({format:"jwk"}),kid:"browserqa",alg:"RS256",use:"sig"};
 const verifier=createOidcVerifier({issuer:ISSUER,audience:AUD,jwksUrl:ISSUER+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
 const refresh=new Map();
 const session=sub=>{
  const enc=x=>Buffer.from(JSON.stringify(x)).toString("base64url"),now=Math.floor(Date.now()/1000);
  const body=enc({kid:jwk.kid,alg:jwk.alg})+"."+enc({iss:ISSUER,aud:AUD,sub,iat:now-10,exp:now+3600,is_anonymous:false});
  const access_token=body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url");
  const refresh_token=randomBytes(24).toString("hex");refresh.set(refresh_token,sub);
  return {access_token,refresh_token,expires_in:3600,user:{id:sub},token_type:"bearer"};
 };
 return {verifier,session,refresh};
}
function replaceOne(s,old,replacement) {
 if(s.split(old).length!==2)throw Error("Expected exact shell contract: "+old.slice(0,80));
 return s.replace(old,()=>replacement);
}
// The baseline shell is staged locally, not the published source. Toggle only
// original non-persistent settings and auth URL to the fixture; do not inject
// realm_mode into its outbound protocol. Actual old browser must be refused.
function baselineShell(html,origin) {
 let p=replaceOne(html,"const soloQA = true; // dedicated","const soloQA = false; // dedicated");
 p=replaceOne(p,"wss://bellroot-coop-alpha.onrender.com/world",origin.replace(/^http/,"ws")+"/world");
 p=replaceOne(p,"https://hjsxgctwgcwrgorrkdye.supabase.co",origin);
 return p;
}
function candidateShell(html,origin) {
 // Dedicated local-only served copy. Keep release soloQA true (no real
 // Supabase calls). Pass the explicit candidate Godot arguments, with the host
 // and name derived from this isolated loopback fixture / actual landing UI.
 if(!html.includes("const soloQA = true;"))throw Error("Refuse non-preview export");
 return replaceOne(html,"const args = soloQA ? ['--world-url=off'] : ['--world-url=' + worldEndpoint, '--world-name=' + name];",
  "const args = ['--realm-mode="+MODE+"','--world-url="+origin.replace(/^http/,"ws")+"/world','--world-name=' + name];");
}
async function start({webDir,variant="baseline",delayMs=80,pageTransform=null}) {
 guard();
 assert(["baseline","candidate","solo"].includes(variant));assert(Number.isInteger(delayMs)&&delayMs>=0&&delayMs<=250);
 const root=path.resolve(webDir),html=fs.readFileSync(path.join(root,"index.html"),"utf8");
 const admin=new Client(pg("qa_admin")); await admin.connect();
 const marker=(await admin.query("SELECT value FROM realmqa_fixture.marker")).rows;
 assert.deepEqual(marker,[{value:MARKER}]);const migrations=await run({client:admin});
 const pool=new Pool(pg("bellroot_server")); const auth=idp();
 const repository=createWorldRepository(pool,{saveRules:{mode:"enforce",importUntil:null}});
 let origin="",app=null,backend=null;
 const peers=new Set(),timers=new Set(),wss=new WebSocketServer({noServer:true,maxPayload:200000});
 const counts={authSignups:0,authRefresh:0,connections:0};
 if(WATCHDOG_QA)Object.assign(counts,{withheldAcks:0,stalledSocketsClosed:0});
 const json=(res,status,data)=>{res.writeHead(status,{"content-type":"application/json","cache-control":"no-store"});res.end(JSON.stringify(data));};
 const mime={".html":"text/html; charset=utf-8",".wasm":"application/wasm",".js":"text/javascript; charset=utf-8",".css":"text/css",".png":"image/png",".webp":"image/webp",".ico":"image/x-icon",".svg":"image/svg+xml",".ttf":"font/ttf",".json":"application/json",".pck":"application/octet-stream"};
 const front=http.createServer(async(req,res)=>{
  try{
   const url=new URL(req.url,"http://127.0.0.1");
   res.setHeader("Cross-Origin-Opener-Policy","same-origin");res.setHeader("Cross-Origin-Embedder-Policy","require-corp");
   res.setHeader("Cache-Control","no-store");
   if(req.method==="GET"&&url.pathname==="/qa/status"){
    const rows=(await admin.query("SELECT character_id,handle,calling,level,xp,coins,pos_x,pos_z FROM player_characters ORDER BY handle")).rows;
    const count=async table=>Number((await admin.query("SELECT count(*)::int AS n FROM public."+table)).rows[0].n);

    const inventory=(await admin.query("SELECT p.handle,i.item_id,i.quantity FROM character_inventory i JOIN player_characters p USING(character_id) ORDER BY p.handle,i.item_id")).rows;
    const quests=(await admin.query("SELECT p.handle,q.quest_id,q.stage FROM character_quests q JOIN player_characters p USING(character_id) ORDER BY p.handle,q.quest_id")).rows;
    const rewardReceipts=(await admin.query("SELECT p.handle,m.kind,m.mutation_id FROM mutation_receipts m JOIN player_characters p USING(character_id) ORDER BY p.handle,m.mutation_id")).rows;
    return json(res,200,{migrations,counts,characters:rows,inventory,quests,rewardReceipts,legacySaves:await count("character_saves"),receipts:await count("mutation_receipts")});
   }
   if(WATCHDOG_QA&&req.method==="POST"&&url.pathname==="/qa/stall_acks"){
    let target=0;for(const pair of peers)if(pair.front.readyState===WebSocket.OPEN&&pair.back.readyState===WebSocket.OPEN){pair.stallAcks=true;target++;}
    return json(res,200,{target});
   }
   if(req.method==="POST"&&url.pathname==="/qa/drop"){
    for(const pair of peers){pair.front.close(1012,"Fixture reconnect");pair.back.close(1012,"Fixture reconnect");}
    return json(res,200,{dropped:peers.size});
   }
   if(req.method==="POST"&&url.pathname.startsWith("/auth/v1/")){
    let raw="";for await(const chunk of req){raw+=chunk;if(raw.length>4096)return json(res,413,{});}
    const body=JSON.parse(raw||"{}");
    if(url.pathname==="/auth/v1/signup"){counts.authSignups++;return json(res,200,auth.session(randomUUID()));}
    if(url.pathname==="/auth/v1/token"){const sub=auth.refresh.get(body.refresh_token);if(!sub)return json(res,400,{});counts.authRefresh++;return json(res,200,auth.session(sub));}
    return json(res,404,{});
   }
   if(req.method!=="GET"&&req.method!=="HEAD")return json(res,405,{});
   const file=path.resolve(root,"."+decodeURIComponent(url.pathname==="/"?"/index.html":url.pathname));
   if(!file.startsWith(root+path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile())return json(res,404,{});
   if(path.basename(file)==="index.html"){
    let payload=variant==="solo"?html:(variant==="baseline"?baselineShell(html,origin):candidateShell(html,origin));
    if(pageTransform)payload=pageTransform(payload,origin,variant);
    res.writeHead(200,{"content-type":mime[".html"]});return res.end(payload);
   }
   res.writeHead(200,{"content-type":mime[path.extname(file)]||"application/octet-stream","content-length":fs.statSync(file).size});
   if(req.method==="HEAD")return res.end();fs.createReadStream(file).pipe(res);
  }catch(err){console.error("fixture request failed:",err.message);if(!res.headersSent)json(res,500,{error:"fixture request failed"});else res.destroy();}
 });
 const defer=(fn)=>{const t=setTimeout(()=>{timers.delete(t);fn()},delayMs);timers.add(t)};
 front.on("upgrade",(req,sock,head)=>{
  if(!backend||req.url!=="/world"||req.headers.origin!==origin)return sock.destroy();
  wss.handleUpgrade(req,sock,head,client=>{
   const upstream=new WebSocket(backend,{origin});const pair={front:client,back:upstream};peers.add(pair);counts.connections++;
   const pending=[];
   const send=(ws,data,isBinary)=>{if(ws.readyState===WebSocket.OPEN)ws.send(data,{binary:isBinary})};
   client.on("message",(data,isBinary)=>{if(upstream.readyState===WebSocket.CONNECTING)pending.push([data,isBinary]);else defer(()=>send(upstream,data,isBinary));});
   upstream.on("open",()=>{for(const [d,b] of pending)defer(()=>send(upstream,d,b));pending.length=0;});
   upstream.on("message",(data,isBinary)=>defer(()=>{
    // Test-only blackhole: never close the socket, never withhold other
    // traffic; newly connected generations are not stalled.
    if(WATCHDOG_QA&&pair.stallAcks&&!isBinary){
     try{if(JSON.parse(data.toString()).type==="position_ack"){counts.withheldAcks++;return}}catch{}
    }
    send(client,data,isBinary)
   }));
   const finish=()=>{peers.delete(pair);if(client.readyState===WebSocket.OPEN)client.close();if(upstream.readyState===WebSocket.OPEN)upstream.close();};
   client.on("close",()=>{if(WATCHDOG_QA&&pair.stallAcks)counts.stalledSocketsClosed++;finish()});upstream.on("close",finish);client.on("error",finish);upstream.on("error",finish);
  });
 });
 try {
  await new Promise((r,j)=>{front.once("error",j);front.listen(0,"127.0.0.1",r)});
  origin="http://127.0.0.1:"+front.address().port;
  process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";process.env.BELLROOT_REQUIRE_ACCOUNT="1";process.env.BELLROOT_ALLOWED_ORIGINS=origin;process.env.BELLROOT_PERSISTENT_REALM_ENABLED="1";
  app=createApp({host:"127.0.0.1",port:0,signingKey:randomBytes(48).toString("hex"),oidcVerifier:auth.verifier,worldRepository:repository,drainMs:0,persistentRealm:true});
  const address=await app.start();backend="ws://127.0.0.1:"+address.port+"/world";
  let ready=false;for(let i=0;i<30;i++){const res=await fetch("http://127.0.0.1:"+address.port+"/ready");if(res.status===200){const body=await res.json();assert.deepEqual(body,{status:"ready",mode:MODE});ready=true;break;}await new Promise(r=>setTimeout(r,200));}
  assert(ready,"real restricted PostgreSQL readiness");
  return {origin,delayMs,async close(){for(const t of timers)clearTimeout(t);for(const pair of peers){pair.front.terminate();pair.back.terminate()}front.closeAllConnections();await new Promise(r=>front.close(r));wss.close();await app.close();await pool.end();await admin.end();}};
 }catch(err){front.closeAllConnections();front.close();if(app)await app.close();await pool.end();await admin.end();throw err}
}
if(require.main===module){
 const [webDir,variant,latency]=process.argv.slice(2);
 start({webDir,variant,delayMs:Number(latency||80)}).then(host=>{
  console.log("BR_BROWSER_QA_READY "+host.origin);
  // Python driver performs an orderly shutdown using stdin, not global signals.
  process.stdin.resume();process.stdin.once("data",async()=>{await host.close();process.exit(0)});
 }).catch(err=>{console.error(err.stack);process.exitCode=1});
}
module.exports={start,baselineShell,candidateShell,guard};
