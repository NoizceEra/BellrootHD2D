"use strict";
// Friends/ignore UI slice (friends_ignore_v1): ignore = existing account
// mute by handle (online or offline), ignore list in social_state, friend
// last-seen, presence opt-out respected, no account ids on the wire.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createSocialController}=require("../world_social_controller");
async function fixture(withMutes=true){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const files=["001_world_foundation.sql","003_social_guilds.sql",...(withMutes?["012_social_mutes.sql"]:[])];
 const sql=files.map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"")
  .replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 const accounts={};
 for(const name of ["Moss","Fern","Reed"]){
  accounts[name]=await repository.ensureAccount("https://qa.test",name);
  await repository.createCharacter(accounts[name],name,"hammer");
 }
 assert(await repository.social.ready());
 return {repository,social:repository.social,accounts};
}
function peer(accountId,name){
 return {joined:true,accountId,characterId:"char-"+name,name,socialEnabled:true,
  inst:{map:"chimecross",key:"chimecross#1",dungeons:{locked:()=>false}},
  muted:new Set(),mutedAccounts:new Set(),blockedAccounts:new Set(),selectionEpoch:0};
}
function harness(repository,peers,now=1000000){
 const everyone=new Map(peers.map(([ws,p])=>[ws,p])),sent=[];
 const controller=createSocialController({repository,everyone,send:(ws,m)=>sent.push({ws,m}),clock:()=>now});
 return {controller,sent,state:ws=>sent.filter(e=>e.ws===ws&&e.m.type==="social_state").at(-1)?.m};
}

test("ignore by handle is durable, listed in state, and filters mail",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const result=await s.setMuteByHandle(a.Moss,"fErN",true);
  assert.equal(result.handle,"Fern","canonical handle returned");
  assert.equal(result.persisted,true);
  assert.deepEqual((await s.state(a.Moss)).mutes,["Fern"]);
  assert.equal((await s.state(a.Moss)).mutes_available,true);
  assert.deepEqual(await s.muteHandles(a.Moss),["Fern"]);
  assert.equal(await s.mailFiltered(a.Moss,a.Fern),true,"ignored sender mail filtered");
  assert.equal(await s.mailFiltered(a.Fern,a.Moss),false,"directional: ignorer still reaches them");
  assert.deepEqual((await s.state(a.Fern)).mutes,[],"ignored player sees nothing");
  await s.setMuteByHandle(a.Moss,"Fern",false);
  assert.deepEqual((await s.state(a.Moss)).mutes,[]);
  assert.equal(await s.mailFiltered(a.Moss,a.Fern),false,"unignore restores");
  await assert.rejects(s.setMuteByHandle(a.Moss,"Moss",true),/social_target_unavailable/,"self");
  await assert.rejects(s.setMuteByHandle(a.Moss,"Nobody",true),/social_target_unavailable/,"unknown");
  await assert.rejects(s.setMuteByHandle(a.Moss,"bad handle!",true),/social_invalid_handle/,"injection-proof");
 }finally{await r.close()}
});

test("without schema 012 the ignore still applies for the session and lists",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture(false);
 try{
  const moss=peer(a.Moss,"Moss"),h=harness(r,[["ws-moss",moss]]);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Fern"});
  assert(moss.mutedAccounts.has(a.Fern),"recipient-side filter set now");
  assert.deepEqual(h.state("ws-moss").mutes,["Fern"],"session ignore listed");
  assert.equal(h.state("ws-moss").mutes_available,false);
  assert(h.sent.some(e=>e.m.type==="social_notice"&&e.m.notice.includes("Ignoring Fern")),"friendly notice");
  moss.lastSocial=0;moss.lastMuteAt=0;
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"unmute",handle:"Fern"});
  assert(!moss.mutedAccounts.has(a.Fern));
  assert.deepEqual(h.state("ws-moss").mutes,[]);
 }finally{await r.close()}
});

test("snapshot: friend last-seen, opt-out hidden, mutes deduped, no account ids",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  await s.mutate(a.Moss,"friend_request",{handle:"Reed"});
  await s.mutate(a.Reed,"friend_accept",{handle:"Moss"});
  await s.mutate(a.Reed,"privacy",{enabled:false}); // opt-out friend
  await s.setMuteByHandle(a.Moss,"Reed",true);
  const moss=peer(a.Moss,"Moss");
  moss.ignoreHandles=new Map([[a.Reed,"Reed"]]); // session copy of durable row
  const h=harness(r,[["ws-moss",moss]],5000000);
  // Stamp last-seen for both friends via the logout hook.
  for(const name of ["Fern","Reed"])
   h.controller.presenceLeave({...peer(a[name],name),presenceAnnounced:true});
  await new Promise(res=>setImmediate(res));
  await h.controller.handle("ws-moss",moss,{type:"social_get"});
  const state=h.state("ws-moss");
  const fern=state.friends.find(f=>f.handle==="Fern"),reed=state.friends.find(f=>f.handle==="Reed");
  assert.equal(fern.online,false);assert.equal(fern.last_seen,5000000,"offline friend last-seen");
  assert.equal(reed.online,false);assert.equal(reed.last_seen,null,"opt-out: no last-seen");
  assert.deepEqual(state.mutes,["Reed"],"durable+session deduped");
  const wire=JSON.stringify(state);
  for(const id of Object.values(a))assert(!wire.includes(id),"no account id on the wire");
 }finally{await r.close()}
});

test("mute action bounds the list and refuses unknown handles quietly",async()=>{
 const {repository:r,accounts:a}=await fixture();
 try{
  const moss=peer(a.Moss,"Moss"),h=harness(r,[["ws-moss",moss]]);
  moss.ignoreHandles=new Map(Array.from({length:100},(_,i)=>["acct-"+i,"Name"+i]));
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Fern"});
  assert(h.sent.some(e=>e.m.type==="error"&&e.m.code==="social_mute_limit"),"bounded at 100");
  moss.ignoreHandles.clear();moss.lastSocial=0;
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Nobody"});
  assert(h.sent.some(e=>e.m.type==="error"&&e.m.code==="social_target_unavailable"));
  assert.equal(moss.mutedAccounts.size,0,"nothing half-applied");
 }finally{await r.close()}
});
