"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createSocialController}=require("../world_social_controller");
// Friend-meet anti-grief parity with party (#575) / trade (#557):
// mute/block/hidden in either direction refuses generically with the
// target never notified, one pending invite per source+target, at
// most 3 pending per source, and a recipient decline rests the pair
// 30s both directions.
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 const accounts={},chars={};
 for(const name of ["Moss","Fern","Reed","Lily","Wren"]){
  accounts[name]=await repository.ensureAccount("https://qa.test",name);
  chars[name]=await repository.createCharacter(accounts[name],name,"hammer");
 }
 // Moss is accepted friends with everyone else.
 for(const name of ["Fern","Reed","Lily","Wren"]){
  await repository.social.mutate(accounts.Moss,"friend_request",{handle:name});
  await repository.social.mutate(accounts[name],"friend_accept",{handle:"Moss"});
 }
 let now=100000;const events=[],everyone=new Map();
 for(const name of Object.keys(accounts))everyone.set(name,{id:name,name,joined:true,accountId:accounts[name],characterId:chars[name].character_id,socialEnabled:true,showPresence:true,muted:new Set(),blockedAccounts:new Set(),mutedAccounts:new Set(),inst:{map:"chimecross",key:"chimecross#1",dungeons:{locked:()=>false}}});
 const ctl=createSocialController({repository,everyone,clock:()=>now,send:(ws,m)=>events.push({ws,m})});
 const send=async(name,msg)=>{now+=2000;await ctl.handle(name,everyone.get(name),msg);return events.at(-1).m};
 const meet=(from,to)=>send(from,{type:"social_action",action:"friend_meet",handle:to});
 const invitesTo=name=>events.filter(e=>e.ws===name&&e.m.type==="social_meet_invite");
 return {repository,accounts,everyone,events,ctl,send,meet,invitesTo,advance:ms=>{now+=ms}};
}
test("duplicate meet invite is refused and the original stays acceptable",async()=>{
 const f=await fixture();
 try{
  await f.meet("Moss","Fern");
  assert.equal(f.invitesTo("Fern").length,1);
  const again=await f.meet("Moss","Fern");
  assert.equal(again.code,"social_meet_cooldown");
  assert.equal(f.invitesTo("Fern").length,1,"target is not re-notified");
  const invite=f.invitesTo("Fern")[0].m;
  await f.send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id});
  assert(f.events.some(e=>e.ws==="Moss"&&e.m.type==="social_rendezvous"),"original invite still acceptable");
 }finally{await f.repository.close()}
});
test("mute or hidden presence either direction refuses generically, target never notified",async()=>{
 const f=await fixture();
 try{
  f.everyone.get("Fern").mutedAccounts.add(f.accounts.Moss);
  assert.equal((await f.meet("Moss","Fern")).code,"social_target_unavailable");
  assert.equal(f.invitesTo("Fern").length,0);
  f.everyone.get("Fern").mutedAccounts.clear();
  f.everyone.get("Moss").showPresence=false;
  assert.equal((await f.meet("Moss","Fern")).code,"social_target_unavailable","hidden source cannot pop invites");
  assert.equal(f.invitesTo("Fern").length,0);
  f.everyone.get("Moss").showPresence=true;
  // Accept re-validates: muting after the invite lands kills the accept.
  await f.meet("Moss","Fern");
  const invite=f.invitesTo("Fern")[0].m;
  f.everyone.get("Fern").muted.add("Moss");
  assert.equal((await f.send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id})).code,"social_target_unavailable");
  assert(!f.events.some(e=>e.m.type==="social_rendezvous"));
 }finally{await f.repository.close()}
});
test("decline rests the pair 30s both directions; other targets still work",async()=>{
 const f=await fixture();
 try{
  await f.meet("Moss","Fern");
  const invite=f.invitesTo("Fern")[0].m;
  // A foreign decline neither deletes nor rests the real invite.
  assert.equal((await f.send("Reed",{type:"social_action",action:"meet_decline",invite_id:invite.invite_id})).code,"social_target_unavailable");
  await f.send("Fern",{type:"social_action",action:"meet_decline",invite_id:invite.invite_id});
  assert(f.events.some(e=>e.ws==="Moss"&&e.m.type==="social_notice"&&/declined/.test(e.m.notice)),"source is told");
  assert.equal((await f.meet("Moss","Fern")).code,"social_meet_cooldown");
  assert.equal((await f.meet("Fern","Moss")).code,"social_meet_cooldown","rest is both directions");
  assert.equal(f.invitesTo("Fern").length,1,"no fresh popup during the rest");
  await f.meet("Moss","Reed");
  assert.equal(f.invitesTo("Reed").length,1,"freed slot serves other targets at once");
  f.advance(31000);
  await f.meet("Moss","Fern");
  assert.equal(f.invitesTo("Fern").length,2,"pair can meet again after the rest");
 }finally{await f.repository.close()}
});
test("at most three pending meet invites per source",async()=>{
 const f=await fixture();
 try{
  for(const name of ["Fern","Reed","Lily"])await f.meet("Moss",name);
  assert.equal((await f.meet("Moss","Wren")).code,"social_busy");
  assert.equal(f.invitesTo("Wren").length,0);
 }finally{await f.repository.close()}
});

test("rendezvous cannot outlive either selected actor or be redeemed twice",async()=>{
 const f=await fixture();
 try{
  // Freeze the real repository lookup while the picked actor disconnects.
  const original=f.repository.social.canMeetAccount;
  let release,entered;
  const gate=new Promise(r=>{release=r}),started=new Promise(r=>{entered=r});
  f.repository.social.canMeetAccount=async(...args)=>{entered();await gate;return original(...args)};
  const pending=f.send("Moss",{type:"social_action",action:"friend_meet",target_id:"Fern"});
  await started;
  const fern=f.everyone.get("Fern");
  f.everyone.delete("Fern");release();await pending;
  assert.equal(f.invitesTo("Fern").length,0);
  f.repository.social.canMeetAccount=original;
  f.everyone.set("Fern",fern);
  await f.meet("Moss","Fern");
  let invite=f.invitesTo("Fern").at(-1).m;
  fern.selectionEpoch=1;
  assert.equal((await f.send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id})).code,"social_target_unavailable");
  await f.meet("Moss","Fern");
  invite=f.invitesTo("Fern").at(-1).m;
  await f.send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id});
  let ticket=f.events.filter(e=>e.m.type==="social_rendezvous").at(-1).m.ticket;
  fern.selectionEpoch=2;
  assert.equal(await f.ctl.redeem(f.accounts.Moss,ticket,"chimecross"),null);
  await f.meet("Moss","Fern");
  invite=f.invitesTo("Fern").at(-1).m;
  await f.send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id});
  ticket=f.events.filter(e=>e.m.type==="social_rendezvous").at(-1).m.ticket;
  // Concurrent arrival attempts cannot both consume the same ticket.
  const spends=await Promise.all([f.ctl.redeem(f.accounts.Moss,ticket,"chimecross"),f.ctl.redeem(f.accounts.Moss,ticket,"chimecross")]);
  assert.equal(spends.filter(v=>v==="chimecross#1").length,1);
  assert.equal(spends.filter(v=>v===null).length,1);
 }finally{await f.repository.close()}
});
