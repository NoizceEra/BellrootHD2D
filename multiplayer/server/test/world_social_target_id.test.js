"use strict";
// Social target_id (social_target_id_v1): block/unblock/mute/unmute may
// carry the picked online peer's session id; the controller resolves the
// exact account server-side so duplicate display names cannot redirect
// the action. Handle remains the offline path; a supplied target_id
// never falls back to the handle, and a client-supplied target_account
// is never trusted. Moderation (mute/block) acks uniformly resolved or
// not (no presence oracle); solicitation (friend/guild invite) refuses
// hidden/home/filtered exactly like offline.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createSocialController}=require("../world_social_controller");
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const files=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"];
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
function peer(id,accountId,name){
 return {id,joined:true,accountId,characterId:"char-"+name,name,socialEnabled:true,
  inst:{map:"chimecross",key:"chimecross#1",dungeons:{locked:()=>false}},
  muted:new Set(),mutedAccounts:new Set(),blockedAccounts:new Set(),selectionEpoch:0};
}
function harness(repository,peers){
 const everyone=new Map(peers.map(([ws,p])=>[ws,p])),sent=[];
 let now=1000000;
 const controller=createSocialController({repository,everyone,send:(ws,m)=>sent.push({ws,m}),clock:()=>now});
 return {controller,sent,advance:ms=>{now+=ms},
  errors:ws=>sent.filter(e=>e.ws===ws&&e.m.type==="error").map(e=>e.m.code),
  state:ws=>sent.filter(e=>e.ws===ws&&e.m.type==="social_state").at(-1)?.m};
}

test("block by target_id hits the picked account, not the handle's",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern"),reed=peer("peer-reed",a.Reed,"Reed");
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern],["ws-reed",reed]]);
  // Handle says Fern, picked peer is Reed (duplicate-name scenario):
  // the exact picked account is blocked, Fern is untouched.
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"block",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual(h.errors("ws-moss"),[]);
  assert.deepEqual((await s.state(a.Moss)).blocks,["Reed"]);
  assert.equal(await s.mailFiltered(a.Moss,a.Reed),true);
  assert.equal(await s.mailFiltered(a.Moss,a.Fern),false);
  // Unblock by target_id restores exactly that account.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"unblock",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual((await s.state(a.Moss)).blocks,[]);
 }finally{await r.close()}
});

test("stale, self and guest block target_id ack uniformly, no handle fallback",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern");
  const guest=peer("peer-guest",null,"Fern");guest.characterId=null;
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern],["ws-guest",guest]]);
  for(const target_id of ["peer-gone","peer-moss","peer-guest"]){
   h.advance(1000);
   await h.controller.handle("ws-moss",moss,{type:"social_action",action:"block",handle:"Fern",target_id});
   assert.deepEqual(h.errors("ws-moss"),[],"uniform success for "+target_id);
   assert.deepEqual((await s.state(a.Moss)).blocks,[],"no handle fallback for "+target_id);
  }
  // Client-supplied target_account is stripped, never trusted.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"block",handle:"Fern",target_account:a.Reed});
  assert.deepEqual((await s.state(a.Moss)).blocks,["Fern"],"handle path only");
 }finally{await r.close()}
});

test("mute/unmute by target_id ignore the exact account",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern"),reed=peer("peer-reed",a.Reed,"Reed");
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern],["ws-reed",reed]]);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual(h.errors("ws-moss"),[]);
  assert.deepEqual((await s.state(a.Moss)).mutes,["Reed"]);
  assert.equal(moss.muted.has("peer-reed"),true,"session filter on picked peer");
  assert.equal(moss.mutedAccounts.has(a.Reed),true);
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"unmute",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual((await s.state(a.Moss)).mutes,[]);
  assert.equal(moss.muted.has("peer-reed"),false);
  // Repository guard: unknown/self account refuses generically.
  await assert.rejects(s.setMuteByAccount(a.Moss,a.Moss,true),/social_target_unavailable/);
  await assert.rejects(s.setMuteByAccount(a.Moss,"00000000-0000-4000-8000-000000000000",true),/social_target_unavailable/);
 }finally{await r.close()}
});

test("friend_request and guild_invite by target_id hit the picked account",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern"),reed=peer("peer-reed",a.Reed,"Reed");
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern],["ws-reed",reed]]);
  // Handle says Fern, picked peer is Reed: request lands on Reed only.
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_request",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual(h.errors("ws-moss"),[]);
  assert.deepEqual((await s.state(a.Reed)).friends.map(f=>[f.handle,f.status]),[["Moss","incoming"]]);
  assert.deepEqual((await s.state(a.Fern)).friends,[]);
  // Stale target_id refuses, no handle fallback; client target_account stripped.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_request",handle:"Fern",target_id:"peer-gone"});
  assert.equal(h.errors("ws-moss").at(-1),"social_target_unavailable");
  h.advance(1000);
  await h.controller.handle("ws-fern",fern,{type:"social_action",action:"friend_request",handle:"Moss",target_account:a.Reed});
  assert.deepEqual((await s.state(a.Reed)).friends.map(f=>f.handle),["Moss"],"stripped target_account never redirects");
  // Guild invite by target_id likewise; handle path untouched for Fern.
  await s.mutate(a.Moss,"guild_create",{name:"Reedwatch"});
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"guild_invite",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual(h.errors("ws-moss").length,1);
  assert.equal((await s.state(a.Reed)).invites.length,1);
  assert.equal((await s.state(a.Fern)).invites.length,0);
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"guild_invite",handle:"Fern",target_id:"peer-gone"});
  assert.equal(h.errors("ws-moss").at(-1),"social_target_unavailable");
  assert.equal((await s.state(a.Fern)).invites.length,0,"no handle fallback");
 }finally{await r.close()}
});

test("friend_meet by target_id rendezvous the exact friend account",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern"),reed=peer("peer-reed",a.Reed,"Reed");
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern],["ws-reed",reed]]);
  // Moss is friends with Reed only; handle says Fern, picked peer Reed.
  await s.mutate(a.Moss,"friend_request",{handle:"Reed"});
  await s.mutate(a.Reed,"friend_accept",{handle:"Moss"});
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_meet",handle:"Fern",target_id:"peer-reed"});
  assert.deepEqual(h.errors("ws-moss"),[]);
  const invite=h.sent.find(e=>e.m.type==="social_meet_invite");
  assert.equal(invite.ws,"ws-reed","invite delivered to picked account");
  // Non-friend picked peer refuses even with a friend's handle.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_meet",handle:"Reed",target_id:"peer-fern"});
  assert.equal(h.errors("ws-moss").at(-1),"social_target_unavailable");
  // Stale target_id refuses, no handle fallback.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_meet",handle:"Reed",target_id:"peer-gone"});
  assert.equal(h.errors("ws-moss").at(-1),"social_target_unavailable");
  assert.equal(h.sent.filter(e=>e.m.type==="social_meet_invite").length,1);
  // Repository guard: self/unknown account refuses generically.
  await assert.rejects(s.canMeetAccount(a.Moss,a.Moss),/social_target_unavailable/);
  await assert.rejects(s.canMeetAccount(a.Moss,"00000000-0000-4000-8000-000000000000"),/social_target_unavailable/);
 }finally{await r.close()}
});

test("hidden/home target: moderation session-only, snapshot parity with fabricated id",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const moss=peer("peer-moss",a.Moss,"Moss"),fern=peer("peer-fern",a.Fern,"Fern");
  fern.showPresence=false;
  const h=harness(r,[[ "ws-moss",moss],["ws-fern",fern]]);
  await s.mutate(a.Moss,"guild_create",{name:"Fernwatch"});
  // Solicitation by picked id: hidden refuses, nothing delivered.
  for(const action of ["friend_request","guild_invite"]){
   h.advance(1000);
   await h.controller.handle("ws-moss",moss,{type:"social_action",action,handle:"Fern",target_id:"peer-fern"});
   assert.equal(h.errors("ws-moss").at(-1),"social_target_unavailable",action+" hidden");
  }
  assert.deepEqual((await s.state(a.Fern)).friends,[]);
  assert.equal((await s.state(a.Fern)).invites.length,0);
  // Moderation by picked id: hidden and fabricated ids produce the
  // same wire snapshot (no named entry either way), the same generic
  // notice, and session-only shields; nothing lands durably, so a
  // reconnect snapshot cannot relocate the oracle either.
  const wire=[];
  for(const target_id of ["peer-fern","peer-gone"]){
   for(const action of ["mute","block"]){
    h.advance(1000);
    await h.controller.handle("ws-moss",moss,{type:"social_action",action,target_id});
    const st=h.state("ws-moss");
    wire.push({mutes:st.mutes,blocks:st.blocks,
     notice:h.sent.filter(e=>e.ws==="ws-moss"&&e.m.type==="social_notice").at(-1).m.notice
      .replace("Ignoring that player","Ignoring X").replace("Social records updated.","Social records updated.")});
   }
  }
  assert.deepEqual(wire[0].mutes,[]);assert.deepEqual(wire[0].blocks,[]);
  assert.deepEqual(wire[2].mutes,wire[0].mutes,"fabricated mute snapshot = hidden");
  assert.deepEqual(wire[3].blocks,wire[1].blocks,"fabricated block snapshot = hidden");
  assert(!wire.some(w=>w.notice.includes("Fern")),"notices name no handle");
  assert(moss.muted.has("peer-fern")&&moss.muted.has("peer-gone"),"session mute shield both");
  assert(moss.blockedIds.has("peer-fern")&&moss.blockedIds.has("peer-gone"),"session block shield both");
  assert.deepEqual((await s.state(a.Moss)).mutes,[],"hidden mute not durable");
  assert.deepEqual((await s.state(a.Moss)).blocks,[],"hidden block not durable");
  assert.deepEqual(h.errors("ws-moss").length,2,"only the two solicitation refusals errored");
  // The handle path remains the durable route to a named player,
  // hidden or offline: the caller already holds the name.
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Fern"});
  assert.deepEqual((await s.state(a.Moss)).mutes,["Fern"],"handle mute lands");
  h.advance(1000);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"block",handle:"Fern"});
  assert.deepEqual((await s.state(a.Moss)).blocks,["Fern"],"handle block lands");
  // Session block cap parity: at 100 session shields, hidden and
  // fabricated ids refuse identically (no limit-error oracle).
  moss.blockedIds=new Set(Array.from({length:100},(_,i)=>"peer-fill-"+i));
  for(const target_id of ["peer-fern","peer-gone2"]){
   h.advance(1000);
   await h.controller.handle("ws-moss",moss,{type:"social_action",action:"block",target_id});
   assert.equal(h.errors("ws-moss").at(-1),"social_block_limit",target_id+" at session cap");
  }
 }finally{await r.close()}
});

test("block cap: already-blocked at cap is a no-op success, new entry refuses",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const targets=[];
  for(let i=0;i<101;i++){
   const id=await r.ensureAccount("https://qa.test","Cap"+i);
   await r.createCharacter(id,"Cap"+i,"hammer");
   targets.push(id);
  }
  for(let i=0;i<100;i++)await s.mutate(a.Moss,"block",{target_account:targets[i]});
  await s.mutate(a.Moss,"block",{target_account:targets[0]}); // no throw at cap
  await assert.rejects(s.mutate(a.Moss,"block",{target_account:targets[100]}),/social_block_limit/);
 }finally{await r.close()}
});
