"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),path=require("node:path"),{randomUUID}=require("node:crypto");
const {newDb,DataType}=require("pg-mem");
const {createWorldRepository}=require("../world_repository");
const {startWorldPresence}=require("../world_presence");
const {festivalAt}=require("../world_lw_festival");
const http=require("node:http"),{WebSocket}=require("ws");
function setup(){
 const db=newDb({autoCreateForeignKeyIndices:true});
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const root=path.join(__dirname,"../schema");
 const sql=["001_world_foundation.sql","002_character_saves.sql","003_social_guilds.sql","004_economy.sql"].map(f=>fs.readFileSync(path.join(root,f),"utf8")).join("\n")
 .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"").replace(/CHECK\(length\(data\) <= 200000\)/g,"");
 db.public.none(sql);
 db.public.none(fs.readFileSync(path.join(root,"010_festival_discoveries.sql"),"utf8").split("DO $$")[0].replace("BEGIN;","").replace(/CHECK\(length\((festival_id|item_id)\) BETWEEN \d+ AND \d+\)/g,""));
 const {Pool}=db.adapters.createPg();return createWorldRepository(new Pool());
}
test("LB10 two authenticated capital sockets persist independent activity across reconnect and prevent forged rewards",async()=>{
 const old=process.env.BELLROOT_CAPITAL_FESTIVAL_ENABLED;process.env.BELLROOT_CAPITAL_FESTIVAL_ENABLED="1";
 let world=null,server=null,repo=null;const sockets=[];
 try{
  repo=setup();
  const rec={};
  for(const name of ["CivicA","CivicB"]){const accountId=await repo.ensureAccount("https://lb13.test",name),character=await repo.createCharacter(accountId,name,"hammer");
   rec[name]={accountId,characterId:character.character_id};await repo.persistPosition(accountId,character.character_id,{x:382,z:32,regionId:"lebellia"})}
  server=http.createServer();world=startWorldPresence({server,enabled:true,lebelliaEnabled:true,repository:repo,signingKey:"lb13-capital-festival-integration-key-0123456789",oidcVerifier:{verifyToken:async token=>({issuer:"https://lb13.test",subject:token})}});
  server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
  await new Promise(r=>server.listen(0,"127.0.0.1",r));
  async function join(name){
   const w=new WebSocket("ws://127.0.0.1:"+server.address().port),events=[];sockets.push(w);
   w.on("message",buf=>events.push(JSON.parse(String(buf))));
   await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
   const send=m=>w.send(JSON.stringify(m));
   const wait=async(pred,label)=>{const end=Date.now()+7000;while(Date.now()<end){const found=events.find(pred);if(found)return found;await new Promise(r=>setTimeout(r,20))}
    throw Error("missing "+label+"; seen "+events.slice(-12).map(x=>x.type+":"+x.code).join(","))};
   send({type:"join",name,class_id:"hammer",oidc_token:name,map:"lebellia",lebellia:true,field_guide:true,movement_protocol:"input_v1"});
   const welcome=await wait(x=>x.type==="welcome","welcome");assert.equal(welcome.map,"lebellia");
   await wait(x=>x.type==="account_ready","account");
   send({type:"character_select",character_id:rec[name].characterId});
   await wait(x=>x.type==="character_selected","selection");
   await wait(x=>x.type==="progression_state"&&x.scope==="verified_character","progress");
   return {w,events,send,wait};
  }
  const a=await join("CivicA"),b=await join("CivicB"),fest=festivalAt(Date.now()).id;
  await a.wait(x=>x.type==="living_state"&&x.field_guide?.calendar?.activity?.loading===false,"hydrated A");
  await b.wait(x=>x.type==="living_state"&&x.field_guide?.calendar?.activity?.loading===false,"hydrated B");
  a.send({type:"living_festival",festival_id:fest,step:0,coins:9999});
  await a.wait(x=>x.type==="error"&&x.code==="festival_request","forged");
  a.send({type:"living_festival",festival_id:fest,step:0});
  await a.wait(x=>x.type==="living_festival_result"&&x.stage===1,"A advance");
  assert.equal((await repo.festival.progress({...rec.CivicA,festivalId:fest})).stage,1);
  assert.equal(await repo.festival.progress({...rec.CivicB,festivalId:fest}),null);
  b.send({type:"living_festival",festival_id:fest,step:0});
  await b.wait(x=>x.type==="living_festival_result"&&x.stage===1,"B independent");
  await new Promise(resolve=>{a.w.once("close",resolve);a.w.close()});
  const again=await join("CivicA");
  const hydrated=await again.wait(x=>x.type==="living_state"&&x.field_guide?.calendar?.activity?.stage===1,"restored");
  assert.equal(hydrated.field_guide.calendar.activity.persistence,"server_durable");
  assert(!a.events.some(x=>x.type==="progression_reward"));
  assert(!b.events.some(x=>x.type==="progression_reward"));
 }finally{
  if(old===undefined)delete process.env.BELLROOT_CAPITAL_FESTIVAL_ENABLED;else process.env.BELLROOT_CAPITAL_FESTIVAL_ENABLED=old;
  for(const s of sockets)s.terminate();
  if(world)await world.close();
  if(server)await new Promise(r=>server.close(r));
  if(repo)await repo.close();
 }
});
