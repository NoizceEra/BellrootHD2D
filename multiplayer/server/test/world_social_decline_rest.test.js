"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {DECLINE_COOLDOWN_MS}=require("../world_social_repository");
// Friend/guild decline rest: the last invite surfaces without decline
// protection (party/meet/trade/duel/commission already rest). Declining
// a pending friend request rests that direction for a day; declining a
// guild invite rests that guild for that account, so rotating officers
// cannot bypass it. Cancelling your own outgoing request and removing
// an accepted friend stay uncooled; block still wins during a rest.
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg();
 let now=100000000;
 const repository=createWorldRepository(new Pool(),{clock:()=>now});
 const accounts={};
 for(const name of ["Moss","Fern","Reed","Lily","Wren"]){
  accounts[name]=await repository.ensureAccount("https://qa.test",name);
  await repository.createCharacter(accounts[name],name,"hammer");
 }
 assert(await repository.social.ready());
 return {repository,social:repository.social,accounts,advance:ms=>{now+=ms}};
}
test("declined friend request rests that direction for a day",async()=>{
 const f=await fixture(),s=f.social,a=f.accounts;
 try{
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  await s.mutate(a.Fern,"friend_remove",{handle:"Moss"}); // the decline
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Fern"}),/social_request_cooldown/);
  assert.equal((await s.state(a.Fern)).friends.length,0,"declined request does not reappear");
  // Directional: the decliner may still ask the other way.
  await s.mutate(a.Fern,"friend_request",{handle:"Moss"});
  await s.mutate(a.Moss,"friend_accept",{handle:"Fern"});
  // Removing an accepted friend sets no rest.
  await s.mutate(a.Fern,"friend_remove",{handle:"Moss"});
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  // Cancelling your own outgoing request sets no rest either.
  await s.mutate(a.Moss,"friend_remove",{handle:"Fern"});
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  // Block still wins over the rest, with the generic refusal.
  await s.mutate(a.Fern,"friend_remove",{handle:"Moss"});
  await s.mutate(a.Fern,"block",{handle:"Moss"});
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Fern"}),/social_target_unavailable/);
  await s.mutate(a.Fern,"unblock",{handle:"Moss"});
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Fern"}),/social_request_cooldown/,"rest survives unblock");
  f.advance(DECLINE_COOLDOWN_MS+1);
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  assert.equal((await s.state(a.Fern)).friends[0].status,"incoming","request works after the rest");
 }finally{await f.repository.close()}
});
test("declined guild invite rests the guild, not just the officer",async()=>{
 const f=await fixture(),s=f.social,a=f.accounts;
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Grove Keepers"});
  const id=(await s.state(a.Moss)).guild.guild_id;
  // Reed joins and is promoted so a second officer can try re-inviting.
  await s.mutate(a.Moss,"guild_invite",{handle:"Reed"});
  await s.mutate(a.Reed,"guild_accept",{guild_id:id});
  await s.mutate(a.Moss,"guild_promote",{handle:"Reed"});
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});
  await s.mutate(a.Fern,"guild_decline",{guild_id:id});
  await assert.rejects(s.mutate(a.Moss,"guild_invite",{handle:"Fern"}),/guild_invite_cooldown/);
  await assert.rejects(s.mutate(a.Reed,"guild_invite",{handle:"Fern"}),/guild_invite_cooldown/,"officer rotation cannot bypass");
  assert.equal((await s.state(a.Fern)).invites.length,0,"declined invite does not reappear");
  // A different guild may still invite, and other targets are unaffected.
  await s.mutate(a.Lily,"guild_create",{name:"Reedwatch"});
  await s.mutate(a.Lily,"guild_invite",{handle:"Fern"});
  await s.mutate(a.Moss,"guild_invite",{handle:"Wren"});
  // A foreign/expired decline sets no rest.
  await assert.rejects(s.mutate(a.Wren,"guild_decline",{guild_id:(await s.state(a.Lily)).guild.guild_id}),/guild_invite_unavailable/);
  f.advance(DECLINE_COOLDOWN_MS+1);
  await s.mutate(a.Reed,"guild_invite",{handle:"Fern"});
  assert((await s.state(a.Fern)).invites.some(i=>i.guild_id===id),"invite works after the rest");
 }finally{await f.repository.close()}
});
