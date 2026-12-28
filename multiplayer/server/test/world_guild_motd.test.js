"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const fs=require("node:fs"),path=require("node:path");
const {createSocialController}=require("../world_social_controller");

// Guild message of the day (guild_motd_v1, schema 014): owner/officer
// set or clear, every member reads it in social_state, online guildmates
// are told at once, login shows it, and mute/block of the setter hides
// it silently. Durable once 014 is applied; bounded in-memory (restart
// clears) until then, like mutes (012) and mail (013).
async function setup({durable=true}={}){
 const {newDb,DataType}=require("pg-mem");
 const {createWorldRepository}=require("../world_repository");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"char_length",args:[DataType.text],returns:DataType.integer,implementation:s=>String(s).length});
 const files=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql",
  ...(durable?["014_social_guild_motd.sql"]:[])];
 const sql=files.map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"")
  .replace(/ALTER TABLE [\w.]+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();
 let now=1000000;
 const accounts={};
 async function boot(){
  const repository=createWorldRepository(new Pool(),{clock:()=>now});
  const seen=[],everyone=new Map();
  const controller=createSocialController({repository,everyone,
   send:(ws,msg)=>seen.push({ws,msg}),clock:()=>now});
  const join=name=>{
   const ws={name},peer={id:"id-"+name,name,joined:true,characterId:"char-"+name,
    accountId:accounts[name],socialEnabled:true,muted:new Set(),
    blockedAccounts:new Set(),mutedAccounts:new Set()};
   everyone.set(ws,peer);return {ws,peer};
  };
  return {repository,controller,seen,everyone,join,
   of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
   errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code),
   async act(who,action,extra={}){
    now+=1000; // clear the 600ms social cooldown
    await controller.handle(who.ws,who.peer,{type:"social_action",action,...extra});
   }};
 }
 const first=await boot();
 for(const name of ["Moss","Fern","Reed","Solo"]){
  accounts[name]=await first.repository.ensureAccount("https://qa.test",name);
  await first.repository.createCharacter(accounts[name],name,"hammer");
 }
 // Moss founds the guild; Fern joins and is promoted officer; Reed joins
 // as a plain member. Solo stays guildless.
 const social=first.repository.social;
 await social.mutate(accounts.Moss,"guild_create",{name:"Rootwardens"});
 for(const name of ["Fern","Reed"]){
  await social.mutate(accounts.Moss,"guild_invite",{handle:name});
  const invite=(await social.state(accounts[name])).invites[0];
  await social.mutate(accounts[name],"guild_accept",{guild_id:invite.guild_id});
 }
 await social.mutate(accounts.Moss,"guild_promote",{handle:"Fern"});
 return {accounts,boot,first,advance:ms=>{now+=ms},
  async restart(prev){await prev.repository.close();return boot()}};
}

test("officer sets MOTD: state, broadcast, /motd read and login notice",async()=>{
 const s=await setup();const run=s.first;
 assert.equal(await run.repository.social.motdReady(),true,"schema 014 probed ready");
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 await run.act(fern,"guild_motd",{text:"  Lanterns   at dusk, bring tea. "});
 assert.deepEqual(run.errors(fern.ws),[]);
 const state=run.of(fern.ws,"social_state").at(-1);
 assert.equal(state.guild.motd,"Lanterns at dusk, bring tea.","sanitized + collapsed");
 assert.equal(state.guild.motd_by,"Fern");
 assert.equal(state.guild.motd_durable,true);
 assert(!JSON.stringify(state.guild).includes(s.accounts.Fern),"setter account id never sent");
 // Online guildmates are told at once; the setter gets the ack notice.
 for(const who of [moss,reed]){
  const events=run.of(who.ws,"guild_motd_event");
  assert.equal(events.length,1);
  assert.equal(events[0].text,"Lanterns at dusk, bring tea.");
  assert.equal(events[0].by,"Fern");
 }
 assert(run.of(fern.ws,"social_notice").some(n=>/updated/.test(n.notice)));
 // /motd read for a member.
 s.advance(1000);
 await run.controller.handle(reed.ws,reed.peer,{type:"guild_motd"});
 assert.equal(run.of(reed.ws,"guild_motd_event").at(-1).name,"Rootwardens");
 // Login notice for a fresh session.
 const reed2=run.join("Reed");
 run.controller.presenceJoin(reed2.ws,reed2.peer);
 for(let i=0;i<100&&!run.of(reed2.ws,"guild_motd_event").length;i++)
  await new Promise(r=>setTimeout(r,20));
 const login=run.of(reed2.ws,"guild_motd_event").at(-1);
 assert.equal(login?.login,true);
 assert.equal(login.text,"Lanterns at dusk, bring tea.");
 await run.repository.close();
});

test("member cannot set, invalid text refused, clear works, guildless read is friendly",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),reed=run.join("Reed"),solo=run.join("Solo");
 await run.act(reed,"guild_motd",{text:"members rule"});
 assert.deepEqual(run.errors(reed.ws),["guild_permission_denied"]);
 await run.act(moss,"guild_motd",{text:"x".repeat(161)});
 await run.act(moss,"guild_motd",{text:"see https://example.test"});
 await run.act(moss,"guild_motd",{text:42});
 assert.deepEqual(run.errors(moss.ws),
  ["guild_motd_invalid","guild_motd_invalid","guild_motd_invalid"]);
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.motd,"",
  "refused text never stored");
 await run.act(moss,"guild_motd",{text:"Roots remember."});
 s.advance(60000); // MOTD set cooldown (per guild)
 await run.act(moss,"guild_motd",{text:""});
 const cleared=run.of(reed.ws,"guild_motd_event").at(-1);
 assert.equal(cleared.text,"","clear broadcast to online guildmates");
 assert.equal((await run.repository.social.state(s.accounts.Reed)).guild.motd,"");
 s.advance(1000);
 await run.controller.handle(solo.ws,solo.peer,{type:"guild_motd"});
 assert(run.of(solo.ws,"social_notice").some(n=>/no message of the day/.test(n.notice)),
  "guildless /motd reads as none set, no raw code");
 await run.act(solo,"guild_motd",{text:"solo motd"});
 assert.deepEqual(run.errors(solo.ws),["guild_required"]);
 await run.repository.close();
});

test("mute/block of the setter hides MOTD on login and broadcast",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 // Reed durably mutes Fern; Moss blocks Fern in-session (recipient-side).
 await run.repository.social.setMute(s.accounts.Reed,s.accounts.Fern,true);
 // Join loads durable mutes into the peer set (world_presence), exactly
 // like guild chat delivery; mirror that load here.
 reed.peer.mutedAccounts=await run.repository.social.mutedAccounts(s.accounts.Reed);
 moss.peer.mutedAccounts.add(s.accounts.Fern);
 await run.act(fern,"guild_motd",{text:"Fern was here"});
 assert.equal(run.of(moss.ws,"guild_motd_event").length,0,"muted setter not broadcast");
 assert.equal(run.of(reed.ws,"guild_motd_event").length,0,"durable mute not broadcast");
 assert.equal(await run.repository.social.guildMotd(s.accounts.Reed),null,
  "login MOTD hidden from a member who muted the setter");
 assert.equal((await run.repository.social.guildMotd(s.accounts.Moss)).text,"Fern was here",
  "session-only filter does not erase the stored MOTD");
 const reedState=(await run.repository.social.state(s.accounts.Reed)).guild;
 assert.equal(reedState.motd,"","state hides MOTD from durable muter, like login/read");
 assert.equal(reedState.motd_by,"","state hides setter name from durable muter");
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.motd,"Fern was here",
  "state still shows MOTD to unfiltered members");
 // The setter still sees their own MOTD.
 assert.equal((await run.repository.social.guildMotd(s.accounts.Fern)).text,"Fern was here");
 await run.repository.close();
});

test("durable MOTD survives restart; in-memory MOTD clears on restart",async()=>{
 let s=await setup({durable:true});let run=s.first;
 const moss=run.join("Moss");
 await run.act(moss,"guild_motd",{text:"Still here tomorrow."});
 run=await s.restart(run);
 const reed=run.join("Reed");
 run.controller.presenceJoin(reed.ws,reed.peer);
 for(let i=0;i<100&&!run.of(reed.ws,"guild_motd_event").length;i++)
  await new Promise(r=>setTimeout(r,20));
 assert.equal(run.of(reed.ws,"guild_motd_event").at(-1)?.text,"Still here tomorrow.",
  "schema 014 MOTD survives restart");
 await run.repository.close();

 s=await setup({durable:false});run=s.first;
 assert.equal(await run.repository.social.motdReady(),false,"no 014, probe degrades");
 const moss2=run.join("Moss");
 await run.act(moss2,"guild_motd",{text:"Session only."});
 const held=(await run.repository.social.state(s.accounts.Moss)).guild;
 assert.equal(held.motd,"Session only.");
 assert.equal(held.motd_durable,false,"client can tell it is not durable yet");
 run=await s.restart(run);
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.motd,"",
  "in-memory MOTD cleared by restart until 014 is applied");
 await run.repository.close();
});

test("MOTD set cooldown is per guild; identical re-set is a silent no-op",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 await run.act(fern,"guild_motd",{text:"Lanterns at dusk."});
 assert.equal(run.of(reed.ws,"guild_motd_event").length,1,"first set broadcast");
 const activity=(await run.repository.social.state(s.accounts.Moss)).guild.activity.length;
 // A different officer inside the window is still cooled: rotation
 // cannot multiply the guild-wide popup/DB/activity rate.
 await run.act(moss,"guild_motd",{text:"Changed my mind."});
 assert.deepEqual(run.errors(moss.ws),["guild_motd_cooldown"]);
 assert.equal((await run.repository.social.state(s.accounts.Reed)).guild.motd,
  "Lanterns at dusk.","refused set never stored");
 assert.equal(run.of(reed.ws,"guild_motd_event").length,1,"no second broadcast");
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.activity.length,
  activity,"refused set writes no activity row");
 // Identical re-set succeeds as a no-op: no broadcast, no activity.
 await run.act(moss,"guild_motd",{text:"Lanterns at dusk."});
 assert.deepEqual(run.errors(moss.ws),["guild_motd_cooldown"],"no new error");
 assert.equal(run.of(reed.ws,"guild_motd_event").length,1,"identical re-set not re-broadcast");
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.activity.length,
  activity,"identical re-set writes no activity row");
 // After the window the next real change lands and broadcasts.
 s.advance(60000);
 await run.act(moss,"guild_motd",{text:"Changed my mind."});
 assert.equal(run.of(reed.ws,"guild_motd_event").length,2,"set after cooldown broadcast");
 assert.equal(run.of(reed.ws,"guild_motd_event").at(-1).text,"Changed my mind.");
 await run.repository.close();
});

test("session blockedIds shield stops guild broadcasts; hidden setter unnamed",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 // Reed session-blocked Fern while she was hidden/offline (#758
 // shield: blockedIds only, no durable record). It must stop her
 // guild broadcasts exactly like chat/history, not just durable sets.
 reed.peer.blockedIds=new Set([fern.peer.id]);
 await run.act(fern,"guild_motd",{text:"Fern was here"});
 assert.equal(run.of(reed.ws,"guild_motd_event").length,0,
  "session-blocked setter not broadcast to the blocker");
 assert.equal(run.of(moss.ws,"guild_motd_event").length,1,"others still told");
 assert.equal(run.of(moss.ws,"guild_motd_event")[0].by,"Fern","visible setter named");
 // Guild chat takes the same shield; the sender's own echo survives.
 s.advance(2000);
 await run.controller.handle(fern.ws,fern.peer,
  {type:"social_guild_chat",text:"Guild hello"});
 const chats=ws=>run.of(ws,"chat").filter(m=>m.channel==="guild");
 assert.equal(chats(reed.ws).length,0,"session-blocked guild chat withheld");
 assert.equal(chats(moss.ws).length,1,"guild chat reaches others");
 assert.equal(chats(fern.ws).length,1,"sender echo never filtered");
 // Hidden officer: MOTD text still reaches the guild, but she is
 // not named in the announce, /motd read, login, or state.
 await run.repository.social.mutate(s.accounts.Fern,"privacy",{enabled:false});
 fern.peer.showPresence=false;
 s.advance(60000); // MOTD set cooldown
 await run.act(fern,"guild_motd",{text:"Quiet lanterns."});
 const announced=run.of(moss.ws,"guild_motd_event").at(-1);
 assert.equal(announced.text,"Quiet lanterns.","hidden setter text still announced");
 assert.equal(announced.by,"","hidden setter not named in announce");
 assert.equal(run.of(reed.ws,"guild_motd_event").length,0,"shield still holds");
 assert(run.of(fern.ws,"social_notice").some(n=>/announced without your name/.test(n.notice)),
  "setter told the announce is unnamed");
 const read=await run.repository.social.guildMotd(s.accounts.Moss);
 assert.equal(read.text,"Quiet lanterns.");
 assert.equal(read.by,"","hidden setter not named on read/login");
 assert.equal((await run.repository.social.state(s.accounts.Moss)).guild.motd_by,"",
  "hidden setter not named in state");
 assert.equal((await run.repository.social.state(s.accounts.Fern)).guild.motd_by,"Fern",
  "setter still sees their own name");
 // Showing presence again restores attribution on the next set.
 await run.repository.social.mutate(s.accounts.Fern,"privacy",{enabled:true});
 fern.peer.showPresence=true;
 s.advance(60000);
 await run.act(fern,"guild_motd",{text:"Lanterns again."});
 assert.equal(run.of(moss.ws,"guild_motd_event").at(-1).by,"Fern",
  "visible setter named again");
 await run.repository.close();
});
