"use strict";
const http=require("node:http"),fs=require("node:fs"),path=require("node:path"),assert=require("node:assert/strict");
const {generateKeyPairSync,sign,randomBytes}=require("node:crypto"),{Pool}=require("pg");
const root=process.argv[2],out=process.argv[3];
const {startWorldPresence}=require(path.join(root,"world_presence.js"));
const {createWorldRepository}=require(path.join(root,"world_repository.js"));
const {createOidcVerifier}=require(path.join(root,"oidc_verify.js"));
const host=process.env.BELLROOT_PVP_QA_PG_HOST,port=Number(process.env.BELLROOT_PVP_QA_PG_PORT),password=process.env.BELLROOT_PVP_QA_PG_PASSWORD;
if(!/^192\.168\.\d{1,3}\.\d{1,3}$/.test(host||"")||!Number.isInteger(port)||port<1024||!password)throw Error("isolated QA database required");
const pool=new Pool({host,port,user:"bellroot_server",password,database:"bellroot_pvp_qa",max:6,connectionTimeoutMillis:3500});
const issuer="https://ranked-qa.invalid",audience="bellroot-qa";
const {privateKey,publicKey}=generateKeyPairSync("rsa",{modulusLength:2048});
const jwk={...publicKey.export({format:"jwk"}),kid:"qa",alg:"RS256",use:"sig"};
const verifier=createOidcVerifier({issuer,audience,jwksUrl:issuer+"/jwks",fetcher:async()=>({ok:true,text:async()=>JSON.stringify({keys:[jwk]})})});
function token(sub){
 const now=Math.floor(Date.now()/1000),encode=o=>Buffer.from(JSON.stringify(o)).toString("base64url");
 const body=encode({alg:"RS256",kid:"qa",typ:"JWT"})+"."+encode({iss:issuer,aud:audience,sub,iat:now,exp:now+600});
 return body+"."+sign("RSA-SHA256",Buffer.from(body),privateKey).toString("base64url");
}
(async()=>{
 const meta=(await pool.query("SELECT current_user AS role,current_database() AS db")).rows[0];assert.equal(meta.role,"bellroot_server");assert.equal(meta.db,"bellroot_pvp_qa");
 const repo=createWorldRepository(pool),tokens={};
 for(const [name,calling,x] of [["Moss","bow",-30],["Fern","hammer",-28]]){
  const a=await repo.ensureAccount(issuer,name);
  // Setup creates two reserved handles; rename those fixture-only records.
  await pool.query("UPDATE player_characters SET handle=handle||'_seed' WHERE handle=$1",[name]);
  const c=await repo.createCharacter(a,name,calling);
  await pool.query("UPDATE player_characters SET pos_x=$1,pos_z=14,region_id='chimecross' WHERE character_id=$2",[x,c.character_id]);
  tokens[name]=token(name);
 }
 assert(await repo.social.ready());assert(await repo.pvp.ready());
 process.env.BELLROOT_PVP_DUELS_ENABLED="1";process.env.BELLROOT_PVP_COMPETITIVE_ENABLED="1";process.env.BELLROOT_PVP_RANKED_DURABLE="1";
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:repo,oidcVerifier:verifier,signingKey:randomBytes(32).toString("hex")});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 server.listen(0,"127.0.0.1",()=>fs.writeFileSync(out,JSON.stringify({port:server.address().port,tokens})));
})().catch(e=>{console.error(e.message);process.exitCode=1;pool.end()});
