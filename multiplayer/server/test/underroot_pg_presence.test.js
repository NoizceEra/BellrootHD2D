"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {spawn}=require("node:child_process"),http=require("node:http");
const {generateKeyPairSync,sign}=require("node:crypto");
const fs=require("node:fs"),path=require("node:path"),{tmpdir}=require("node:os");
const {newDb,DataType}=require("pg-mem"),{WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
const {createWorldRepository}=require("../world_repository");
const {createOidcVerifier}=require("../oidc_verify");
const {createUnderrootCandidateAdapter,createUnderrootCandidateController}=require("../underroot_presence_candidate");
const {PROTOCOL}=require("../underroot_travel_candidate");
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const socket=process.env.UR_QA_SOCKET,user=process.env.UR_QA_USER;
const enabled=typeof socket==="string"&&/^\/tmp\/bellroot-ur24\.[a-zA-Z0-9]+\/socket$/.test(socket)&&/^[a-zA-Z0-9_-]+$/.test(user||"");
const literal=v=>"convert_from(decode('"+Buffer.from(String(v)).toString("hex")+"','hex'),'UTF8')";
function psql(statement,worker=true){
 if(!enabled)throw Error("isolated socket required");
 return new Promise((resolve,reject)=>{
  const child=spawn("wsl.exe",["-d","Ubuntu","--exec","/usr/lib/postgresql/16/bin/psql","-X","-qAt","-v","ON_ERROR_STOP=1","-h",socket,"-p","55521","-U",user,"-d","postgres"],{windowsHide:true});
  let out="",err="";
  const timeout=setTimeout(()=>{child.kill();reject(Error("fixture query timeout"))},12000);
  child.stdout.on("data",x=>out+=x);child.stderr.on("data",x=>err+=x);
  child.once("error",e=>{clearTimeout(timeout);reject(e)});
  child.once("close",code=>{clearTimeout(timeout);if(code===0)resolve(out.trim());else reject(Error("fixture SQL failed: "+err.slice(0,300)))});
  child.stdin.end((worker?"SET ROLE travel_worker;\n":"")+statement+"\n");
 });
}
// A deliberately narrow test-only bridge; all values hex-encoded and fixed casts.
// Production candidate adapter uses ordinary parameterized pg queries.
const bridge={async query(sql,args){
 const calls={
  "SELECT travel_qa.snapshot($1,$2) AS result":["snapshot",["text","text"]],
  "SELECT travel_qa.travel($1,$2,$3,$4,$5::jsonb) AS result":["travel",["text","text","text","text","jsonb"]],
  "SELECT travel_qa.step($1,$2,$3,$4,$5,$6,$7) AS result":["step",["text","text","text","bigint","float8","float8","integer"]]
 };
 const call=calls[sql];if(!call||args.length!==call[1].length)throw Error("unexpected fixture query");
 const values=args.map((x,i)=>literal(x)+"::"+call[1][i]);
 return {rows:[{result:JSON.parse(await psql("SELECT travel_qa."+call[0]+"("+values.join(",")+");"))}]};
}};
function repository(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.none(fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,""));
 const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
function auth(){
 const issuer="https://underroot-qa.invalid",audience="bellroot-qa";
 const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
 const jwk={...publicKey.export({format:"jwk"}),kid:"fixture",alg:"RS256",use:"sig"};
 let time=Date.now();
 const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",clock:()=>time,fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
 const token=(sub,ttl=300)=>{
  const encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
  const body=encode({alg:"RS256",kid:"fixture",typ:"JWT"})+"."+encode({iss:issuer,aud:audience,sub,iat:Math.floor(time/1000)-180,exp:Math.floor(time/1000)+ttl});
  return body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url");
 };
 return {issuer,verifier,token,now:()=>time,advance:ms=>time+=ms};
}
async function connection(url){
 const ws=new WebSocket(url),messages=[];
 ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});
 async function wait(pred){
  const deadline=Date.now()+18000;
  while(Date.now()<deadline){const i=messages.findIndex(pred);if(i>=0)return messages.splice(i,1)[0];await sleep(15)}
  throw Error("missing fixture event: "+JSON.stringify(messages.slice(-5)));
 }
 const send=msg=>ws.send(JSON.stringify(msg));
 const request=async msg=>{send(msg);return wait(x=>x.type==="underroot_result"&&x.action===msg.type)};
 return {ws,send,wait,request,messages};
}
test("selected-world account binds real PostgreSQL expedition state, movement and reconnect",{skip:!enabled,timeout:150000},async()=>{
 const repo=repository(),idp=auth(),adapter=createUnderrootCandidateAdapter(bridge);
 const controller=createUnderrootCandidateController(adapter,{now:idp.now});
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:repo,oidcVerifier:idp.verifier,signingKey:"isolated-wave24-world-test-signing-key",underrootCandidate:controller});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 const clients=[];
 let checks=0;
 function check(label,condition){a.ok(condition,label);checks++;console.log("PASS "+label)}
 async function connect(){const c=await connection("ws://127.0.0.1:"+server.address().port+"/world");clients.push(c);return c}
 const snap={type:"underroot_snapshot",protocol:PROTOCOL};
 const travel=(target,revision,requestId)=>({type:"underroot_travel",target,revision,requestId});
 async function login(c,sub,cap=true){
  c.send({type:"join",name:"TestFrog",class_id:"bow",movement_protocol:"input_v1",oidc_token:idp.token(sub),...(cap?{underroot_qa:PROTOCOL}:{})});
  const welcome=await c.wait(m=>m.type==="welcome");await c.wait(m=>m.type==="account_ready");return welcome;
 }
 async function create(c,handle){
  c.send({type:"character_create",handle,calling:"bow"});
  return (await c.wait(m=>m.type==="character_created")).character;
 }
 async function select(c,id){
  c.send({type:"character_select",character_id:id});
  return c.wait(m=>m.type==="character_selected"&&m.character.character_id===id);
 }
 async function seed(account,char,instance,memory){
  await psql("INSERT INTO travel_qa.characters(character_id,account_id,instance_id,revision,region,x,z,charter,memory) VALUES("+[char,account,instance].map(literal).join(",")+",0,'underroot_archive',966,400,true,"+literal(JSON.stringify(memory))+"::jsonb);",false);
 }
 try{
  await new Promise(r=>server.listen(0,"127.0.0.1",r));
  const A=await connect(),B=await connect(),guest=await connect(),bad=await connect();
  guest.send({type:"join",name:"GuestFrog",class_id:"bow",underroot_qa:PROTOCOL});
  check("guest capability absent",!(await guest.wait(m=>m.type==="welcome")).features.includes("underroot_qa_sidecar_v1"));
  check("guest denied",(await guest.request(snap)).code==="unauthorized");
  bad.send({type:"join",name:"FakeFrog",class_id:"bow",oidc_token:"forged",underroot_qa:PROTOCOL});
  check("forged OIDC denied",(await bad.wait(m=>m.type==="error")).code==="unauthorized");
  check("signed A capability",(await login(A,"a")).features.includes("underroot_qa_sidecar_v1"));
  await login(B,"b");
  check("unselected denied",(await A.request(snap)).code==="unauthorized");
  const ca=await create(A,"SurveyA"),cb=await create(B,"SurveyB");
  const aid=await repo.ensureAccount(idp.issuer,"a"),bid=await repo.ensureAccount(idp.issuer,"b");
  await seed(aid,ca.character_id,"world-A",["boot","accord_ledger","memorial_register","annex_index"]);
  await seed(bid,cb.character_id,"world-B",["boot"]);
  B.send({type:"character_select",character_id:ca.character_id});
  check("cross account selection denied",(await B.wait(m=>m.type==="error"&&m.code==="character_not_found")).code==="character_not_found");
  await select(A,ca.character_id);await select(B,cb.character_id);
  await sleep(150);
  check("snapshot required",(await A.request(travel("underroot_annex",0,"early"))).code==="snapshot_required");
  const [sa,sb]=await Promise.all([A.request(snap),B.request(snap)]);
  const aview=await A.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive");
  const bview=await B.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive");
  check("different instances never share actors",aview.players.length===0&&bview.players.length===0);
  check("bound selected A",sa.ok&&sa.characterId===ca.character_id&&sa.instanceId==="world-A");
  check("bound selected B",sb.ok&&sb.characterId===cb.character_id&&sb.instanceId==="world-B");
  check("spoof fields rejected",(await A.request({...travel("underroot_annex",0,"forged"),characterId:cb.character_id})).code==="invalid_request");
  const qa=travel("underroot_annex",0,"a1"),qb=travel("underroot_annex",0,"b1");
  const [ra,rb]=await Promise.all([A.request(qa),B.request(qb)]);
  await B.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_annex");
  check("concurrent A transition",ra.ok&&ra.region==="underroot_annex"&&ra.revision===1&&ra.position.x===1034);
  check("concurrent B transition",rb.ok&&rb.region==="underroot_annex"&&rb.instanceId==="world-B");
  check("current replay",(await A.request(qa)).replayed===true);
  check("locked vault",(await B.request(travel("underroot_vault",1,"locked"))).code==="locked_destination");
  check("client coordinate denied",(await A.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0,x:1140})).code==="invalid_input");
  await sleep(250);
  const move=await A.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0});
  check("bounded server step",move.ok&&move.revision===2&&move.position.x>1034&&move.position.x<=1034.801);
  check("replayed movement denied",(await A.request({type:"underroot_input",revision:2,seq:1,dx:1,dz:0})).code==="stale_input");
  check("snapshot preserves movement sequence",(await A.request(snap)).revision===2);
  check("snapshot cannot reset replay sequence",(await A.request({type:"underroot_input",revision:2,seq:1,dx:1,dz:0})).code==="stale_input");
  check("old travel receipt denied after movement",(await A.request(qa)).code==="stale_revision");
  const bstate=await B.request(snap);check("B state unaffected",bstate.revision===1&&bstate.position.x===1034);
  // Sidecar is not actual world movement. Mainland coordinates remain bounded.
  const ack=await A.wait(m=>m.type==="position_ack");
  check("mainland unaffected",Math.abs(ack.x)<34&&Math.abs(ack.z)<34);
  await new Promise(r=>{A.ws.once("close",r);A.ws.close()});await sleep(200);
  const again=await connect();await login(again,"a");await select(again,ca.character_id);await sleep(150);
  const resumed=await again.request(snap);
  check("real PostgreSQL reconnect",resumed.ok&&resumed.revision===2&&resumed.position.x===move.position.x);
  check("stale revision rejected",(await again.request(travel("underroot_archive",1,"stale"))).code==="stale_revision");
  const back=await again.request(travel("underroot_archive",2,"back"));check("return",back.ok&&back.revision===3&&back.region==="underroot_archive");
  const other=await create(again,"SurveyAlt");await select(again,other.character_id);await sleep(150);
  check("switch cannot use old charter",(await again.request(snap)).code==="unauthorized");
  await select(again,ca.character_id);await sleep(150);
  check("selection epoch requires snapshot",(await again.request(travel("underroot_annex",3,"switch"))).code==="snapshot_required");
  check("reselect correct persistent state",(await again.request(snap)).revision===3);
  const C=await connect();await login(C,"c");
  const cc=await create(C,"SurveyPeer"),cid=await repo.ensureAccount(idp.issuer,"c");
  await seed(cid,cc.character_id,"world-B",["boot"]);
  await select(C,cc.character_id);await sleep(150);
  await C.request(snap);
  check("same instance different region hidden",(await C.wait(m=>m.type==="underroot_presence"&&m.region==="underroot_archive")).players.length===0);
  const cgo=await C.request(travel("underroot_annex",0,"c1"));
  check("peer enters shared region",cgo.ok&&cgo.revision===1);
  const bnear=await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"));
  const cnear=await C.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyB"));
  check("mutual nearby avatars",bnear.players.length===1&&cnear.players.length===1);
  check("public avatar packet excludes account and character IDs",Object.keys(bnear.players[0]).sort().join(",")==="class_id,id,name,revision,x,z");
  await sleep(250);
  const cstep=await C.request({type:"underroot_input",revision:1,seq:1,dx:1,dz:0});
  const bmove=await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"&&p.revision===2));
  check("committed motion visible remotely",cstep.ok&&bmove.players[0].x===cstep.position.x);
  await C.request(travel("underroot_archive",2,"c2"));
  check("region departure removes avatar",(await B.wait(m=>m.type==="underroot_presence"&&m.players.length===0)).players.length===0);
  await C.request(travel("underroot_annex",3,"c3"));
  await B.wait(m=>m.type==="underroot_presence"&&m.players.some(p=>p.name==="SurveyPeer"));
  await new Promise(r=>{C.ws.once("close",r);C.ws.close()});
  check("disconnect removes actor",(await B.wait(m=>m.type==="underroot_presence"&&m.players.length===0)).players.length===0);
  const nativeAccount=await repo.ensureAccount(idp.issuer,"native");
  const nativeChar=await repo.createCharacter(nativeAccount,"NativeSurvey","bow");
  await seed(nativeAccount,nativeChar.character_id,"world-B",["boot"]);
  const nativeBefore=await repo.characterForAccount(nativeAccount,nativeChar.character_id);
  a.ok(process.env.GODOT_QA_BIN,"native executable required for rehearsal");
  async function runNative(subject,character,expectedPeer=null){
   const dir=fs.mkdtempSync(path.join(tmpdir(),"bellroot-pg-world-native-"));
   try{
    const file=path.join(dir,"fixture.json");
    const config={url:"ws://127.0.0.1:"+server.address().port+"/world",token:idp.token(subject),character};
    if(expectedPeer)config.peer=expectedPeer;
    fs.writeFileSync(file,JSON.stringify(config));
   const out=await new Promise((resolve,reject)=>{
    const child=spawn(process.env.GODOT_QA_BIN,["--headless","--path",path.resolve(__dirname,"../../.."),"--script","res://tools/underroot_pg_world_native.gd","--quit-after","7200","--","--qa-underroot-charter","--qa-underroot-routes","--qa-underroot-live-client"],{env:{...process.env,BELLROOT_QA_FIXTURE:file,BELLROOT_QA_SAVE_ROOT:dir,BELLROOT_WORLD_URL:""},windowsHide:true});
    let log="";
    child.stdout.on("data",x=>log+=x);child.stderr.on("data",x=>log+=x);
    const timer=setTimeout(()=>{child.kill();reject(Error("native probe timeout"))},45000);
    child.once("error",e=>{clearTimeout(timer);reject(e)});
    child.once("close",code=>{clearTimeout(timer);resolve({code,log})});
   });
    console.log(out.log.trim());
    return out.code===0&&/NATIVE_PG_WORLD_PRESENCE 13 checks, 0 failures/.test(out.log);
   }finally{fs.rmSync(dir,{recursive:true,force:true})}
  }
  check("native Godot via real world server and PostgreSQL",await runNative("native",nativeChar.character_id));
  check("native persisted movement",(await adapter.snapshot(nativeAccount,nativeChar.character_id)).revision===2);
  const nativeAfter=await repo.characterForAccount(nativeAccount,nativeChar.character_id);
  check("exclusive client does not overwrite mainland checkpoint",nativeAfter.pos_x===nativeBefore.pos_x&&nativeAfter.pos_z===nativeBefore.pos_z&&nativeAfter.region_id===nativeBefore.region_id);
  check("exclusive client never appears to mainland guest",!guest.messages.some(m=>m.type==="player_join"&&m.player.name==="NativeSurvey"));
  await psql("UPDATE travel_qa.characters SET charter=false WHERE character_id="+literal(nativeChar.character_id)+";",false);
  check("revoked charter denies snapshot",!(await adapter.snapshot(nativeAccount,nativeChar.character_id)).ok);
  await psql("UPDATE travel_qa.characters SET charter=true WHERE character_id="+literal(nativeChar.character_id)+";",false);
  check("database rejects oversized step",(await adapter.step(nativeAccount,nativeChar.character_id,"world-B",2,1,0,201)).code==="invalid_input");
  check("database rejects wrong owner",(await adapter.step(aid,nativeChar.character_id,"world-B",2,1,0,50)).code==="unauthorized");
  check("database rejects stale motion",(await adapter.step(nativeAccount,nativeChar.character_id,"world-B",1,1,0,50)).code==="stale_revision");
  // Place synthetic fixture just inside an authored wall, then request motion into it.
  await psql("UPDATE travel_qa.characters SET region='underroot_archive',x=969.45,z=400 WHERE character_id="+literal(nativeChar.character_id)+";",false);
  const wall=await adapter.step(nativeAccount,nativeChar.character_id,"world-B",2,1,0,200);
  check("authored wall blocks motion",wall.ok&&wall.position.x<=969.5&&wall.revision===2);
  for(const role of ["anon","authenticated"]){
   await a.rejects(psql("SET ROLE "+role+"; SELECT travel_qa.snapshot('a','b');",false),/fixture SQL failed/);checks++;console.log("PASS restricted snapshot "+role);
   await a.rejects(psql("SET ROLE "+role+"; SELECT travel_qa.step('a','b','c',0,1,0,50);",false),/fixture SQL failed/);checks++;console.log("PASS restricted step "+role);
  }
  const pair=[];
  for(const [subject,handle] of [["pair_a","PairSurveyA"],["pair_b","PairSurveyB"]]){
   const account=await repo.ensureAccount(idp.issuer,subject);
   const character=await repo.createCharacter(account,handle,"bow");
   await seed(account,character.character_id,"world-pair",["boot"]);
   pair.push({subject,handle,account,character:character.character_id});
  }
  const results=await Promise.allSettled(pair.map((p,i)=>runNative(p.subject,p.character,pair[1-i].handle)));
  check("two actual native gameplay clients share expedition",results.every(r=>r.status==="fulfilled"&&r.value===true));
  const persistent=await Promise.all(pair.map(p=>adapter.snapshot(p.account,p.character)));
  check("both real player movements persisted",persistent.every(r=>r.ok&&r.region==="underroot_annex"&&r.revision>=2&&r.position.x>1034));
  check("both real players excluded from mainland",!guest.messages.some(m=>m.type==="player_join"&&pair.some(p=>p.handle===m.player.name)));
  idp.advance(301000);
  check("expired session denied",(await again.request(snap)).code==="unauthorized");
  console.log("PG_WORLD_PRESENCE "+checks+" checks, 0 failures");
 }finally{
  for(const c of clients)c.ws.terminate();
  await world.close();await new Promise(r=>server.close(r));await repo.close();
 }
});
