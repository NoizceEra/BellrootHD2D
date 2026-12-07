"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {newDb,DataType}=require("pg-mem");
const fs=require("node:fs"),path=require("node:path");
const {createApp}=require("../index");
const {createWorldRepository}=require("../world_repository");
const signingKey="test-server-long-signer-for-world-accounts";
function repository(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();
 return createWorldRepository(new Pool());
}
function open(url){return new Promise((resolve,reject)=>{const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)})}
function inbox(ws){
 const seen=[];ws.on("message",raw=>{try{seen.push(JSON.parse(String(raw)))}catch{}});
 const wait=async p=>{const till=Date.now()+4000;while(Date.now()<till){const r=seen.find(p);if(r)return r;await new Promise(done=>setTimeout(done,15))}throw Error("missing event "+JSON.stringify(seen.slice(-5)))};
 wait.seen=seen;return wait;
}
test("OIDC owner can create and load character; guest and second account cannot access it",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 const repo=repository();
 const verifier={verifyToken:async token=>{
  if(!["alpha-token","beta-token"].includes(token))throw Error("forged");
  return {issuer:"https://id.example.test",subject:token==="alpha-token"?"alpha":"beta",expiresAt:Math.floor(Date.now()/1000)+60};
 }};
 let app,alpha,beta,guest,wg;
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey,oidcVerifier:verifier,worldRepository:repo});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  alpha=await open(base);const wa=inbox(alpha);
  alpha.send(JSON.stringify({type:"join",name:"AlphaFrog",class_id:"bow",oidc_token:"alpha-token",movement_protocol:"input_v1"}));
  const alphaWelcome=await wa(m=>m.type==="welcome");
  assert.equal(alphaWelcome.movement_protocol,"input_v1");
  const ready=await wa(m=>m.type==="account_ready");
  alpha.send(JSON.stringify({type:"position",x:10,z:10}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="character_selection_required")).code,"character_selection_required");
  assert.deepEqual(ready.characters,[]);
  guest=await open(base);wg=inbox(guest);
  guest.send(JSON.stringify({type:"join",name:"Spectator",class_id:"bow"}));
  const spectatorWelcome=await wg(m=>m.type==="welcome");
  assert(!spectatorWelcome.players.some(p=>p.id===alphaWelcome.id),
   "unselected authenticated names are not visible in world presence");
  alpha.send(JSON.stringify({type:"character_create",handle:"RealFrog",calling:"sage"}));
  const created=await wa(m=>m.type==="character_created");
  assert.match(created.character.character_id,/^[a-f0-9-]{36}$/);
  const list=await wa(m=>m.type==="account_ready"&&m.characters.length===1);
  assert.equal(list.characters[0].handle,"RealFrog");
  alpha.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  const selected=await wa(m=>m.type==="character_selected");
  assert.equal(selected.character.handle,"RealFrog");
  const actualAppearance=await wg(m=>m.type==="player_join"&&m.player.id===alphaWelcome.id);
  assert.equal(actualAppearance.player.name,"RealFrog");
  await new Promise(done=>setTimeout(done,90));
  assert.equal(wg.seen.filter(m=>m.type==="player_join"&&m.player.id===alphaWelcome.id).length,1,
   "initial character select must only spawn one remote actor");
  alpha.send(JSON.stringify({type:"position",x:10,z:10}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="input_required")).code,"input_required");
  alpha.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  const ack=await wa(m=>m.type==="position_ack"&&m.seq===1&&m.x>0.6);
  assert(ack.x<2,"authenticated input is server velocity-bounded");
  alpha.send(JSON.stringify({type:"character_create",handle:"WallFrog",calling:"bow"}));
  const wallCharacter=await wa(m=>m.type==="character_created"&&m.character.handle==="WallFrog");
  const alphaAccountId=await repo.ensureAccount("https://id.example.test","alpha");
  await repo.persistPosition(alphaAccountId,wallCharacter.character.character_id,
    {x:4.1,z:7,regionId:"chimecross"});
  alpha.send(JSON.stringify({type:"character_select",character_id:wallCharacter.character.character_id}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="character_region_unavailable")).code,
    "character_region_unavailable","blocked saved positions must not teleport an authenticated character");
  alpha.send(JSON.stringify({type:"input",seq:2,dx:1,dz:0}));
  const stillActive=await wa(m=>m.type==="position_ack"&&m.seq===2&&m.x>ack.x);
  assert(stillActive.x<2,"invalid character selection must not replace active server state");
  guest.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  assert.equal((await wg(m=>m.type==="error")).code,"account_required");
  beta=await open(base);const wb=inbox(beta);
  beta.send(JSON.stringify({type:"join",name:"BetaFrog",class_id:"bow",oidc_token:"beta-token"}));
  const betaWelcome=await wb(m=>m.type==="welcome");
  assert.equal(betaWelcome.movement_protocol,"input_v1","auth cannot request legacy movement");
  await wb(m=>m.type==="account_ready");
  beta.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  assert.equal((await wb(m=>m.type==="error"&&m.code==="character_selection_required")).code,"character_selection_required");
  beta.send(JSON.stringify({type:"character_select",character_id:created.character.character_id}));
  assert.equal((await wb(m=>m.type==="error"&&m.code==="character_not_found")).code,"character_not_found");
 }finally{
  for(const ws of [alpha,beta,guest])if(ws)ws.terminate();
  if(app)await app.close();
  await repo.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
