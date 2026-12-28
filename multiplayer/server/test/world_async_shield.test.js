"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createMailPresence}=require("../world_mail");
// Async solicitation shield parity (after #854 invite shields):
// handle friend/guild invites checked durable block only, so a muted
// inviter's request still landed in the recipient's inbox; mail_send
// checked the durable directory only, so an online recipient's
// session mute / blockedIds shield did not swallow the letter.
async function fixture(){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg();
 const repository=createWorldRepository(new Pool());
 const accounts={};
 for(const name of ["Moss","Fern","Reed","Lily"]){
  accounts[name]=await repository.ensureAccount("https://qa.test",name);
  await repository.createCharacter(accounts[name],name,"hammer");
 }
 assert(await repository.social.ready());
 return {repository,social:repository.social,accounts};
}
test("durable mute either direction refuses handle friend requests generically",async()=>{
 const f=await fixture(),s=f.social,a=f.accounts;
 try{
  // Recipient muted inviter: request must not land.
  await s.setMute(a.Fern,a.Moss,true);
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Fern"}),/social_target_unavailable/);
  assert.equal((await s.state(a.Fern)).friends.length,0,"muted inviter request does not land");
  // Inviter muted recipient: same generic refusal.
  await s.setMute(a.Moss,a.Reed,true);
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Reed"}),/social_target_unavailable/);
  // Unmute restores; a third party is unaffected.
  await s.setMute(a.Fern,a.Moss,false);
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  assert.equal((await s.state(a.Fern)).friends[0].status,"incoming");
  // Accepting is explicit consent: a mute set after the request
  // does not block accept (creation gate only).
  await s.setMute(a.Fern,a.Moss,true);
  await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  assert.equal((await s.state(a.Fern)).friends[0].status,"friend");
 }finally{await f.repository.close()}
});
test("durable mute either direction refuses guild invites",async()=>{
 const f=await fixture(),s=f.social,a=f.accounts;
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Grove Keepers"});
  const id=(await s.state(a.Moss)).guild.guild_id;
  await s.setMute(a.Fern,a.Moss,true); // recipient muted inviter
  await assert.rejects(s.mutate(a.Moss,"guild_invite",{handle:"Fern"}),/social_target_unavailable/);
  assert.equal((await s.state(a.Fern)).invites.length,0,"muted inviter invite does not land");
  await s.setMute(a.Moss,a.Reed,true); // inviter muted recipient
  await assert.rejects(s.mutate(a.Moss,"guild_invite",{handle:"Reed"}),/social_target_unavailable/);
  await s.setMute(a.Fern,a.Moss,false);
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});
  // Accepting is explicit consent, as with friend requests.
  await s.setMute(a.Fern,a.Moss,true);
  await s.mutate(a.Fern,"guild_accept",{guild_id:id});
  assert.equal((await s.state(a.Fern)).guild.guild_id,id);
 }finally{await f.repository.close()}
});
test("online recipient session shields silently swallow mail",async()=>{
 const accounts={Alice:"acct-a",Bob:"acct-b"};
 const directory={
  async mailTarget(handle,actor){
   const entry=Object.entries(accounts).find(([h])=>h.toLowerCase()===String(handle).toLowerCase());
   return !entry||entry[1]===actor?null:{account_id:entry[1],handle:entry[0]};
  },
  async mailFiltered(){return false}}; // no durable block/mute
 let now=1000000;const seen=[],everyone=new Map();
 const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),everyone,clock:()=>now,directory});
 const wsA={},alice={id:"id-Alice",name:"Alice",joined:true,characterId:"char-Alice",accountId:"acct-a",socialEnabled:true};
 const wsB={},bob={id:"id-Bob",name:"Bob",joined:true,characterId:"char-Bob",accountId:"acct-b",socialEnabled:true,
  muted:new Set(),blockedIds:new Set(),blockedAccounts:new Set(),mutedAccounts:new Set()};
 everyone.set(wsA,alice);everyone.set(wsB,bob);
 const sent=()=>seen.filter(e=>e.ws===wsA&&e.msg.type==="mail_sent").length;
 const notices=()=>seen.filter(e=>e.ws===wsB&&e.msg.type==="mail_notice").length;
 // Session mute by peer id.
 bob.muted.add("id-Alice");
 await mail.handle(wsA,alice,{type:"mail_send",handle:"Bob",text:"session muted"});
 assert.equal(sent(),1,"ack looks normal");
 assert.equal(mail.inboxSize("acct-b"),0,"session mute swallows the letter");
 assert.equal(notices(),0,"no delivery notice leaks past the shield");
 // blockedIds shield (unresolved picked-id block, #758).
 bob.muted.clear();bob.blockedIds.add("id-Alice");now+=2000;
 await mail.handle(wsA,alice,{type:"mail_send",handle:"Bob",text:"session blocked"});
 assert.equal(sent(),2);
 assert.equal(mail.inboxSize("acct-b"),0,"blockedIds swallows the letter");
 assert.equal(notices(),0);
 // A shield on a second session of the same account also protects
 // the shared inbox, and hidden presence alone never swallows mail
 // (mail is the async route to hidden/offline players).
 bob.blockedIds.clear();
 const wsB2={},bobAlt={...bob,id:"id-Bob2",muted:new Set(["id-Alice"]),blockedIds:new Set()};
 everyone.set(wsB2,bobAlt);now+=2000;
 await mail.handle(wsA,alice,{type:"mail_send",handle:"Bob",text:"alt session shield"});
 assert.equal(mail.inboxSize("acct-b"),0,"second-session shield swallows");
 everyone.delete(wsB2);bob.showPresence=false;
 // Shield lifted: delivery resumes. Sender-side shield is directional
 // and does not stop the sender mailing.
 alice.muted=new Set(["id-Bob"]);now+=2000;
 await mail.handle(wsA,alice,{type:"mail_send",handle:"Bob",text:"welcome back"});
 assert.equal(mail.inboxSize("acct-b"),1);
 assert.equal(notices(),1);
});
test("schema 012 unapplied: invites still work (probe degrades, tx intact)",async()=>{
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql"].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg();
 const repository=createWorldRepository(new Pool()),accounts={};
 try{
  for(const name of ["Moss","Fern"]){
   accounts[name]=await repository.ensureAccount("https://qa.test",name);
   await repository.createCharacter(accounts[name],name,"hammer");
  }
  const s=repository.social;
  await s.mutate(accounts.Moss,"friend_request",{handle:"Fern"});
  await s.mutate(accounts.Moss,"guild_create",{name:"Grove Keepers"});
  await s.mutate(accounts.Moss,"guild_invite",{handle:"Fern"});
  assert.equal((await s.state(accounts.Fern)).invites.length,1);
 }finally{await repository.close()}
});
