"use strict";
// Local fixture only. Never registered with the production world server.
const {test}=require("node:test"),a=require("node:assert/strict");
const {generateKeyPairSync,sign}=require("node:crypto");
const {spawn}=require("node:child_process"),http=require("node:http");
const {WebSocketServer}=require("ws");
const {mkdtempSync,writeFileSync,rmSync}=require("node:fs");
const {tmpdir}=require("node:os"),{join,resolve}=require("node:path");
const {createOidcVerifier}=require("../oidc_verify");
const {CandidateTravelStore}=require("../underroot_travel_store_candidate");
const {PROTOCOL,port}=require("../underroot_travel_candidate");

test("native Godot sockets use signed OIDC fixture claims and server-bound travel state",{skip:!process.env.GODOT_QA_BIN,timeout:60000},async()=>{
 const issuer="https://underroot-qa.invalid",audience="bellroot-qa";
 const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
 const jwk={...publicKey.export({format:"jwk"}),kid:"fixture",alg:"RS256",use:"sig"};
 const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
 const now=Math.floor(Date.now()/1000);
 const jwt=(sub,expired=false)=>{
  const encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
  const body=encode({alg:"RS256",kid:"fixture",typ:"JWT"})+"."+encode({iss:issuer,aud:audience,sub,iat:now-180,exp:expired?now-120:now+180});
  return body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url");
 };
 const peers=new Map([["fixture-a",{characterId:"A",instanceId:"world-A",memory:["boot","accord_ledger","memorial_register","annex_index"]}],["fixture-b",{characterId:"B",instanceId:"world-B",memory:["boot"]}]]);
 const store=new CandidateTravelStore(":memory:");
 for(const s of peers.values())store.seed({...s,authenticated:true,protocol:PROTOCOL,charter:true,revision:0,alive:true,inCombat:false,region:"underroot_archive",position:port("underroot_archive","east")});
 const server=http.createServer(),wss=new WebSocketServer({server,maxPayload:4096});
 const exact=(o,keys)=>o&&typeof o==="object"&&!Array.isArray(o)&&Object.keys(o).length===keys.length&&keys.every(k=>Object.hasOwn(o,k));
 wss.on("connection",ws=>{
  let session=null,chain=Promise.resolve();
  ws.on("message",raw=>{
   chain=chain.then(async()=>{
    let msg;try{msg=JSON.parse(String(raw))}catch{ws.send(JSON.stringify({ok:false,code:"invalid_json"}));return}
    let result={ok:false,code:"unauthorized"};
    if(msg?.type==="join"){
     if(!session&&exact(msg,["type","token","characterId","protocol"])&&msg.protocol===PROTOCOL){
      try{
       const c=await verifier.verifyToken(msg.token),peer=peers.get(c.subject);
       if(peer&&c.expiresAt>Math.floor(Date.now()/1000)&&peer.characterId===msg.characterId){
        session={authenticated:true,characterId:peer.characterId,instanceId:peer.instanceId,protocol:PROTOCOL,expiresAt:c.expiresAt};
        const state=store.read(session.characterId);
        result={ok:true,characterId:session.characterId,instanceId:session.instanceId,revision:state.revision,region:state.region};
       }
      }catch{}
     }
    }else if(session&&session.expiresAt>Math.floor(Date.now()/1000)){result=store.handle(session,msg)}
    if(ws.readyState===ws.OPEN)ws.send(JSON.stringify(result));
   }).catch(()=>ws.close(1011));
  });
 });
 const dir=mkdtempSync(join(tmpdir(),"bellroot-native-oidc-"));
 try{
  await new Promise(r=>server.listen(0,"127.0.0.1",r));
  const token=jwt("fixture-a");
  const file=join(dir,"fixture.json");
  const parts=token.split(".");
  // Replace the first significant signature character, not padding bits.
  parts[2]=(parts[2][0]==="A"?"B":"A")+parts[2].slice(1);
  writeFileSync(file,JSON.stringify({url:"ws://127.0.0.1:"+server.address().port,a:token,b:jwt("fixture-b"),expired:jwt("fixture-a",true),forged:parts.join(".")}));
  const root=resolve(__dirname,"../../..");
  const output=await new Promise((r,j)=>{
   const child=spawn(process.env.GODOT_QA_BIN,["--headless","--path",root,"--script","res://tools/underroot_oidc_native_handoff.gd","--quit-after","3600"],{env:{...process.env,BELLROOT_QA_FIXTURE:file,BELLROOT_WORLD_URL:""},windowsHide:true});
   let log="";
   child.stdout.on("data",x=>log+=x);child.stderr.on("data",x=>log+=x);
   const timer=setTimeout(()=>{child.kill();j(Error("native fixture timeout"))},45000);
   child.once("error",e=>{clearTimeout(timer);j(e)});
   child.once("close",code=>{clearTimeout(timer);r({code,log})});
  });
  console.log(output.log.trim());
  a.equal(output.code,0);
  a.match(output.log,/OIDC_NATIVE_HANDOFF 18 checks, 0 failures/);
  a.equal(store.read("A").revision,2);a.equal(store.read("B").revision,1);
  a.equal(store.read("A").region,"underroot_archive");a.equal(store.read("B").region,"underroot_annex");
 }finally{
  for(const ws of wss.clients)ws.terminate();
  await new Promise(r=>wss.close(r));await new Promise(r=>server.close(r));
  store.close();rmSync(dir,{recursive:true,force:true});
 }
});
