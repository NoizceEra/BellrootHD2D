"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createMailPresence,MAX_INBOX,EXPIRY_MS,MAX_UNREAD_PER_SENDER}=require("../world_mail");
const {createWorldSocial}=require("../world_social");
// Fake durable directory: Alice/Bob/Cara/Dana are known characters in one
// guild (Dana opted out of presence); Eve is known but guildless.
function setup(){
 let now=1000000;const seen=[];
 const accounts={Alice:"acct-a",Bob:"acct-b",Cara:"acct-c",Dana:"acct-d",Eve:"acct-e"};
 const filtered=new Set(); // "recipient>sender" mute/block pairs
 const directory={
  async mailTarget(handle,actor){
   const entry=Object.entries(accounts).find(([h])=>h.toLowerCase()===String(handle).toLowerCase());
   if(!entry||entry[1]===actor)return null;
   return {account_id:entry[1],handle:entry[0]};
  },
  async mailFiltered(recipient,sender){return filtered.has(recipient+">"+sender)},
  async guildRoster(account){
   if(account==="acct-e")return null;
   return {name:"Grove Keepers",members:[
    {account_id:"acct-a",handle:"Alice",role:"owner",show_presence:true},
    {account_id:"acct-b",handle:"Bob",role:"member",show_presence:true},
    {account_id:"acct-c",handle:"Cara",role:"member",show_presence:true},
    {account_id:"acct-d",handle:"Dana",role:"member",show_presence:false}]};
  }};
 const everyone=new Map();
 const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),everyone,clock:()=>now,directory});
 function join(name){
  const ws={name},peer={id:"id-"+name,name,joined:true,characterId:"char-"+name,
   accountId:accounts[name],socialEnabled:true};
  everyone.set(ws,peer);return {ws,peer};
 }
 return {seen,everyone,mail,filtered,join,advance:ms=>{now+=ms},
  of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
  errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
}
test("letter to an offline known player is stored and delivered as a notice on login",async()=>{
 const s=setup();const a=s.join("Alice");
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"bob",text:"the roots are singing"});
 assert.deepEqual(s.of(a.ws,"mail_sent"),[{type:"mail_sent",handle:"Bob"}]);
 assert.equal(s.mail.inboxSize("acct-b"),1);
 const b=s.join("Bob");await s.mail.onJoin(b.ws,b.peer);
 assert.deepEqual(s.of(b.ws,"mail_notice"),[{type:"mail_notice",unread:1}]);
 await s.mail.handle(b.ws,b.peer,{type:"mail_list"});
 const list=s.of(b.ws,"mail_list")[0];
 assert.equal(list.letters.length,1);
 assert.equal(list.letters[0].from,"Alice");
 assert.equal(list.letters[0].read,false);
 assert.equal(list.unread,1,"list carries unread count for the badge");
 assert.match(list.letters[0].preview,/roots are singing/);
 await s.mail.handle(b.ws,b.peer,{type:"mail_read",id:list.letters[0].id});
 const letter=s.of(b.ws,"mail_letter")[0];
 assert.equal(letter.text,"the roots are singing");assert.equal(letter.from,"Alice");
 assert.equal(letter.unread,0,"reading clears the unread count");
 await s.mail.handle(b.ws,b.peer,{type:"mail_list"});
 assert.equal(s.of(b.ws,"mail_list")[1].letters[0].read,true,"read flag sticks");
 assert.equal(s.of(b.ws,"mail_list")[1].unread,0,"list unread count stays cleared");
 await s.mail.handle(b.ws,b.peer,{type:"mail_delete",id:list.letters[0].id});
 assert.equal(s.of(b.ws,"mail_deleted")[0].remaining,0);
 assert.equal(s.of(b.ws,"mail_deleted")[0].unread,0,"delete carries unread count");
 assert.equal(s.mail.inboxSize("acct-b"),0);
 await s.mail.handle(b.ws,b.peer,{type:"mail_read",id:list.letters[0].id});
 assert.deepEqual(s.errors(b.ws),["mail_not_found"]);
});
test("unknown, self, malformed and link letters are refused without spending cooldown",async()=>{
 const s=setup();const a=s.join("Alice");
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Nobody",text:"hello?"});
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Alice",text:"note to self"});
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob Smith",text:"spaced handle"});
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"see https://example.com"});
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"x".repeat(281)});
 assert.deepEqual(s.errors(a.ws),["mail_target_unavailable","mail_target_unavailable",
  "mail_target_unavailable","invalid_mail","invalid_mail"]);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"still works"});
 assert.equal(s.of(a.ws,"mail_sent").length,1,"cooldown untouched by refusals");
});
test("mute/block silently swallow mail; sender ack is identical and nothing is stored",async()=>{
 const s=setup();const a=s.join("Alice");
 s.filtered.add("acct-b>acct-a"); // Bob blocked/muted Alice
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"can you hear me"});
 assert.deepEqual(s.of(a.ws,"mail_sent"),[{type:"mail_sent",handle:"Bob"}],"ack looks normal");
 assert.deepEqual(s.errors(a.ws),[],"block must not be signalled");
 assert.equal(s.mail.inboxSize("acct-b"),0,"nothing stored");
 const b=s.join("Bob");await s.mail.onJoin(b.ws,b.peer);
 assert.equal(s.of(b.ws,"mail_notice").length,0,"no delivery notice");
 // Directional: Alice blocking Bob does not stop Alice mailing Bob.
 s.filtered.clear();s.filtered.add("acct-a>acct-b");s.advance(2000);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"welcome back"});
 assert.equal(s.mail.inboxSize("acct-b"),1);
});
test("shared cooldown, per-recipient dedupe, inbox cap and expiry bound the store",async()=>{
 const s=setup();const a=s.join("Alice");
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"same letter"});
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Cara",text:"same letter"});
 assert.deepEqual(s.errors(a.ws),["chat_cooldown"],"burst mail rate-limited");
 s.advance(2000);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Cara",text:"same letter"});
 assert.equal(s.mail.inboxSize("acct-c"),1,"same line to another person is legal");
 s.advance(2000);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"Same letter!"});
 assert.equal(s.errors(a.ws).at(-1),"chat_duplicate");
 assert.equal(s.mail.inboxSize("acct-b"),1,"duplicate not stored twice");
 // Fill Bob's inbox from distinct senders, then one more is refused.
 for(let i=s.mail.inboxSize("acct-b");i<MAX_INBOX;i++){
  const sender={id:"s"+i,name:"Sender"+i,joined:true,characterId:"c"+i,accountId:"acct-s"+i,socialEnabled:true};
  await s.mail.handle({},sender,{type:"mail_send",handle:"Bob",text:"letter "+i});
 }
 assert.equal(s.mail.inboxSize("acct-b"),MAX_INBOX);
 s.advance(2000);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"one too many"});
 assert.equal(s.errors(a.ws).at(-1),"mail_inbox_full");
 s.advance(EXPIRY_MS+1);
 assert.equal(s.mail.inboxSize("acct-b"),0,"letters expire");
});
test("online recipient gets an immediate unread notice; letters never enter chat history",async()=>{
 const s=setup();const a=s.join("Alice"),b=s.join("Bob");
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"quiet letter"});
 assert.deepEqual(s.of(b.ws,"mail_notice"),[{type:"mail_notice",unread:1}]);
 // World chat history (separate module) contains no mail content.
 const peers=new Map([[a.ws,{...a.peer,x:0,z:0}],[b.ws,{...b.peer,x:0,z:0}]]);
 const social=createWorldSocial({send:(ws,msg)=>s.seen.push({ws,msg}),peers,near:()=>true,clock:()=>0});
 const d={},dana={id:"d",name:"Dana",joined:true,x:0,z:0};
 peers.set(d,dana);social.onJoin(d,dana);
 const history=s.seen.filter(e=>e.ws===d&&e.msg.type==="chat_history").at(-1).msg;
 assert(!history.messages.some(m=>/quiet letter/.test(m.text||"")),"mail leaked into history");
});
test("guild roster shows online, offline last-seen, and hides opted-out members",async()=>{
 const s=setup();const a=s.join("Alice"),b=s.join("Bob"),d=s.join("Dana");
 await s.mail.onJoin(a.ws,a.peer);await s.mail.onJoin(b.ws,b.peer);await s.mail.onJoin(d.ws,d.peer);
 s.everyone.delete(b.ws);await s.mail.onLeave(b.peer);s.advance(60000);
 await s.mail.handle(a.ws,a.peer,{type:"guild_presence"});
 const roster=s.of(a.ws,"guild_presence")[0];
 assert.equal(roster.name,"Grove Keepers");
 const byHandle=Object.fromEntries(roster.members.map(m=>[m.handle,m]));
 assert.equal(byHandle.Alice.online,true);
 assert.equal(byHandle.Bob.online,false);
 assert.equal(typeof byHandle.Bob.last_seen,"number","offline member has last-seen");
 assert.equal(byHandle.Cara.online,false);
 assert.equal(byHandle.Cara.last_seen,null,"never seen this run");
 assert.equal(byHandle.Dana.online,false,"opted-out member reads offline");
 assert.equal(byHandle.Dana.last_seen,null,"opted-out member hides last-seen");
 assert(!JSON.stringify(roster).includes("acct-"),"account ids never sent");
 // Dana still sees herself online.
 await s.mail.handle(d.ws,d.peer,{type:"guild_presence"});
 const own=s.of(d.ws,"guild_presence")[0].members.find(m=>m.handle==="Dana");
 assert.equal(own.online,true);
 // Guildless player gets a clean refusal.
 const e=s.join("Eve");
 await s.mail.handle(e.ws,e.peer,{type:"guild_presence"});
 assert.deepEqual(s.errors(e.ws),["guild_required"]);
});
test("login/logout broadcasts reach online guildmates only, respecting block and opt-out",async()=>{
 const s=setup();const a=s.join("Alice"),c=s.join("Cara"),e=s.join("Eve"),d=s.join("Dana");
 await s.mail.onJoin(a.ws,a.peer);await s.mail.onJoin(c.ws,c.peer);
 await s.mail.onJoin(e.ws,e.peer);await s.mail.onJoin(d.ws,d.peer);
 // Session shields count too: Alice session-muted Bob, Dana
 // session-blocked him (blockedIds only, no durable record).
 a.peer.muted=new Set(["id-Bob"]);d.peer.blockedIds=new Set(["id-Bob"]);
 s.seen.length=0;
 const b=s.join("Bob");await s.mail.onJoin(b.ws,b.peer);
 let events=s.seen.filter(x=>x.msg.type==="guild_presence_event");
 assert.deepEqual(events.map(x=>x.ws.name).sort(),["Cara"],
  "online guildmates only, session mute/block shield respected; Eve is guildless, Bob does not hear himself");
 a.peer.muted=new Set();d.peer.blockedIds=new Set();
 assert(events.every(x=>x.msg.handle==="Bob"&&x.msg.online===true));
 // A guildmate who blocked Bob does not receive his logout.
 c.peer.blockedAccounts=new Set(["acct-b"]);
 s.seen.length=0;s.everyone.delete(b.ws);await s.mail.onLeave(b.peer);
 events=s.seen.filter(x=>x.msg.type==="guild_presence_event");
 assert.deepEqual(events.map(x=>x.ws.name).sort(),["Alice","Dana"],"blocker filtered");
 assert(events.every(x=>x.msg.online===false));
 assert.equal(typeof s.mail.lastSeenAt("acct-b"),"number");
 // Dana opted out of being seen: her login/logout is never broadcast.
 const d2=s.join("Dana");s.seen.length=0;
 await s.mail.onJoin(d2.ws,d2.peer);
 s.everyone.delete(d2.ws);await s.mail.onLeave(d2.peer);
 assert.equal(s.seen.filter(x=>x.msg.type==="guild_presence_event").length,0,
  "opted-out member is never broadcast");
});
test("repository directory + controller routing over durable social storage",async()=>{
 const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
 const {createWorldRepository}=require("../world_repository");
 const {createSocialController}=require("../world_social_controller");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"]
  .map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"")
  .replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 try{
  const s=repository.social,accounts={};
  for(const name of ["Moss","Fern","Reed"]){
   accounts[name]=await repository.ensureAccount("https://qa.test",name);
   await repository.createCharacter(accounts[name],name,"hammer");
  }
  assert(await s.ready());
  // Directory: known handle resolves case-insensitively; self/unknown null.
  assert.equal((await s.mailTarget("fern",accounts.Moss)).handle,"Fern");
  assert.equal(await s.mailTarget("Moss",accounts.Moss),null);
  assert.equal(await s.mailTarget("Nobody",accounts.Moss),null);
  // Directional filter from durable block + mute rows.
  assert.equal(await s.mailFiltered(accounts.Fern,accounts.Moss),false);
  await s.mutate(accounts.Fern,"block",{handle:"Moss"});
  assert.equal(await s.mailFiltered(accounts.Fern,accounts.Moss),true);
  assert.equal(await s.mailFiltered(accounts.Moss,accounts.Fern),false,"one-way");
  await s.mutate(accounts.Fern,"unblock",{handle:"Moss"});
  await s.setMute(accounts.Fern,accounts.Moss,true);
  assert.equal(await s.mailFiltered(accounts.Fern,accounts.Moss),true,"durable mute filters mail");
  await s.setMute(accounts.Fern,accounts.Moss,false);
  // Guild roster + privacy opt-out.
  await s.mutate(accounts.Moss,"guild_create",{name:"Mail Keepers"});
  const guildId=(await s.state(accounts.Moss)).guild.guild_id;
  await s.mutate(accounts.Moss,"guild_invite",{handle:"Fern"});
  await s.mutate(accounts.Fern,"guild_accept",{guild_id:guildId});
  await s.mutate(accounts.Fern,"privacy",{enabled:false});
  const roster=await s.guildRoster(accounts.Moss);
  assert.equal(roster.name,"Mail Keepers");
  assert.equal(roster.members.find(m=>m.handle==="Fern").show_presence,false);
  assert.equal(await s.guildRoster(accounts.Reed),null,"guildless roster is null");
  // Controller: mail_send routes, snapshot guild members carry presence
  // and never account ids.
  let now=5000000;const events=[],everyone=new Map();
  const ctl=createSocialController({repository,everyone,clock:()=>now,send:(ws,m)=>events.push({ws,m})});
  const wsM={},moss={joined:true,accountId:accounts.Moss,characterId:"c-moss",name:"Moss",socialEnabled:true,id:"id-moss"};
  everyone.set(wsM,moss);
  await ctl.handle(wsM,moss,{type:"mail_send",handle:"Reed",text:"letter for Reed"});
  assert(events.some(e=>e.m.type==="mail_sent"&&e.m.handle==="Reed"));
  now+=1000;
  await ctl.handle(wsM,moss,{type:"social_get"});
  const state=events.filter(e=>e.m.type==="social_state").at(-1).m;
  const fern=state.guild.members.find(m=>m.handle==="Fern");
  assert.equal(fern.online,false);assert.equal(fern.last_seen,null,"opted out in snapshot too");
  assert.equal(state.guild.members.find(m=>m.handle==="Moss").online,true);
  assert(!JSON.stringify(state.guild).includes(accounts.Moss),"snapshot leaks account id");
  // Reed logs in: presenceJoin delivers the unread notice.
  const wsR={},reed={joined:true,accountId:accounts.Reed,characterId:"c-reed",name:"Reed",socialEnabled:true,id:"id-reed"};
  everyone.set(wsR,reed);ctl.presenceJoin(wsR,reed);
  await new Promise(r=>setTimeout(r,20));
  assert(events.some(e=>e.ws===wsR&&e.m.type==="mail_notice"&&e.m.unread===1));
 }finally{await repository.close()}
});
test("unread count on list/read/delete drives the badge and never goes negative",async()=>{
 const s=setup();const a=s.join("Alice"),b=s.join("Bob");
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"first letter"});
 a.peer.lastChatAt=0;
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"second letter"});
 await s.mail.handle(b.ws,b.peer,{type:"mail_list"});
 const list=s.of(b.ws,"mail_list")[0];
 assert.equal(list.unread,2);
 // Deleting an unread letter decrements the badge count.
 await s.mail.handle(b.ws,b.peer,{type:"mail_delete",id:list.letters[0].id});
 assert.equal(s.of(b.ws,"mail_deleted")[0].unread,1);
 // Reading the remaining letter clears it; re-reading stays at zero.
 await s.mail.handle(b.ws,b.peer,{type:"mail_read",id:list.letters[1].id});
 assert.equal(s.of(b.ws,"mail_letter")[0].unread,0);
 await s.mail.handle(b.ws,b.peer,{type:"mail_read",id:list.letters[1].id});
 assert.equal(s.of(b.ws,"mail_letter")[1].unread,0,"re-read does not go negative");
 await s.mail.handle(b.ws,b.peer,{type:"mail_list"});
 assert.equal(s.of(b.ws,"mail_list")[1].unread,0);
});

test("one sender cannot fill the inbox: unread cap per sender, reading frees a slot",async()=>{
 const s=setup();const a=s.join("Alice"),c=s.join("Cara");
 for(let i=0;i<MAX_UNREAD_PER_SENDER;i++){
  await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"letter "+i});
  s.advance(2000);
 }
 assert.equal(s.of(a.ws,"mail_sent").length,MAX_UNREAD_PER_SENDER);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"one too many"});
 assert.deepEqual(s.errors(a.ws),[],"capped send is silent, like mute/block");
 assert.equal(s.of(a.ws,"mail_sent").length,MAX_UNREAD_PER_SENDER+1,"ack identical, read state not probeable");
 assert.equal(s.mail.inboxSize("acct-b"),MAX_UNREAD_PER_SENDER,"nothing stored past the cap");
 // Other senders are unaffected: the inbox is not locked out.
 await s.mail.handle(c.ws,c.peer,{type:"mail_send",handle:"Bob",text:"cara can still write"});
 assert.equal(s.of(c.ws,"mail_sent").length,1);
 // A second character on Alice's account shares her cap.
 const alt={id:"alt",name:"AliceAlt",joined:true,characterId:"c-alt",accountId:"acct-a",socialEnabled:true};
 await s.mail.handle({},alt,{type:"mail_send",handle:"Bob",text:"alt character, same account"});
 assert.equal(s.mail.inboxSize("acct-b"),MAX_UNREAD_PER_SENDER+1,"alt did not bypass the cap");
 // Bob reading one of Alice's letters frees her slot.
 const b=s.join("Bob");
 await s.mail.handle(b.ws,b.peer,{type:"mail_list"});
 const first=s.of(b.ws,"mail_list")[0].letters.find(l=>l.from==="Alice");
 assert(!JSON.stringify(s.of(b.ws,"mail_list")[0]).includes("acct-"),"sender account never sent");
 await s.mail.handle(b.ws,b.peer,{type:"mail_read",id:first.id});
 s.advance(2000);
 await s.mail.handle(a.ws,a.peer,{type:"mail_send",handle:"Bob",text:"room again"});
 assert.equal(s.of(a.ws,"mail_sent").length,MAX_UNREAD_PER_SENDER+2,"reading freed a slot, letter stored");
 assert.equal(s.mail.inboxSize("acct-b"),MAX_UNREAD_PER_SENDER+2);
});
