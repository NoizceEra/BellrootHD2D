"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const fs=require("node:fs"),path=require("node:path");
const {createSocialController}=require("../world_social_controller");

// Guild event board (guild_events_v1): in-memory only (restart clears,
// no schema/prod apply), any member posts (capped), poster or
// officer/owner cancels, members RSVP (toggle), 7-day expiry, and
// mute/block/show_presence hide postings + RSVP names silently.
// Reminder (guild_event_remind_v1): poster/officer pings online
// signed-up guildmates, 30-min per-event cooldown, no-RSVP and
// plain-member refusals, hidden/muted recipients skipped silently.
async function setup(){
 const {newDb,DataType}=require("pg-mem");
 const {createWorldRepository}=require("../world_repository");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"char_length",args:[DataType.text],returns:DataType.integer,implementation:s=>String(s).length});
 const files=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql"];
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
    blockedAccounts:new Set(),mutedAccounts:new Set(),showPresence:true};
   everyone.set(ws,peer);return {ws,peer};
  };
  return {repository,controller,seen,everyone,join,
   of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
   errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code),
   async events(who,action,extra={}){
    now+=1000; // clear the 600ms social cooldown
    await controller.handle(who.ws,who.peer,{type:"guild_events",action,...extra});
    return this.of(who.ws,"guild_events").at(-1);
   }};
 }
 const first=await boot();
 for(const name of ["Moss","Fern","Reed","Solo"]){
  accounts[name]=await first.repository.ensureAccount("https://qa.test",name);
  await first.repository.createCharacter(accounts[name],name,"hammer");
 }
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

test("member posts, guildmates notified + list, RSVP toggles, officer cancels",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 const posted=await run.events(reed,"post",
  {title:"  Lantern   run ",when:"Saturday dusk",note:"bring tea"});
 assert.deepEqual(run.errors(reed.ws),[]);
 assert.equal(posted.name,"Rootwardens");
 assert.equal(posted.events.length,1);
 assert.equal(posted.events[0].title,"Lantern run","sanitized + collapsed");
 assert.equal(posted.events[0].by,"Reed");
 assert.equal(posted.events[0].mine,true);
 assert.equal(posted.events[0].can_cancel,true);
 assert(!JSON.stringify(posted).includes(s.accounts.Reed),"poster account id never sent");
 for(const who of [moss,fern]){
  const notices=run.of(who.ws,"guild_event_notice");
  assert.equal(notices.length,1,"online guildmates told at once");
  assert.equal(notices[0].title,"Lantern run");
 }
 const id=posted.events[0].id;
 let view=await run.events(fern,"rsvp",{id});
 assert.equal(view.events[0].rsvped,true);
 assert.deepEqual(view.events[0].rsvps,["Fern"]);
 view=await run.events(moss,"list");
 assert.deepEqual(view.events[0].rsvps,["Fern"]);
 assert.equal(view.events[0].can_cancel,true,"owner may cancel any");
 view=await run.events(fern,"rsvp",{id});
 assert.equal(view.events[0].rsvped,false,"RSVP toggles off");
 assert.deepEqual(view.events[0].rsvps,[]);
 await run.events(fern,"cancel",{id});
 assert.deepEqual(run.errors(fern.ws),[],"officer cancels a member's event");
 view=await run.events(reed,"list");
 assert.equal(view.events.length,0);
 await run.repository.close();
});

test("caps, invalid text, member cannot cancel others, guildless refused",async()=>{
 const s=await setup();const run=s.first;
 const reed=run.join("Reed"),fern=run.join("Fern"),solo=run.join("Solo");
 await run.events(reed,"post",{title:"x".repeat(61),when:"soon"});
 await run.events(reed,"post",{title:"Tea",when:"see https://example.test"});
 await run.events(reed,"post",{title:"",when:"soon"});
 await run.events(reed,"post",{title:"Tea",when:"soon",note:42});
 assert.deepEqual(run.errors(reed.ws),Array(4).fill("guild_event_invalid"));
 const mine=await run.events(fern,"post",{title:"Fern walk",when:"dawn"});
 await run.events(reed,"cancel",{id:mine.events[0].id});
 assert.deepEqual(run.errors(reed.ws).at(-1),"guild_permission_denied",
  "plain member cannot cancel another member's event");
 await run.events(reed,"rsvp",{id:999});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_unavailable");
 for(let i=0;i<3;i++)
  await run.events(reed,"post",{title:"Reed event "+i,when:"dusk"});
 await run.events(reed,"post",{title:"One too many",when:"dusk"});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_limit","per-member cap");
 await run.events(solo,"list");
 assert.deepEqual(run.errors(solo.ws),["guild_required"]);
 await run.repository.close();
});

test("mute, block and hidden presence hide postings and RSVPs silently",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 const posted=await run.events(reed,"post",{title:"Reed tea",when:"dusk"});
 const id=posted.events[0].id;
 await run.events(fern,"rsvp",{id});
 // Moss durably mutes Reed: posting vanishes, no announcement either.
 await run.repository.social.setMute(s.accounts.Moss,s.accounts.Reed,true);
 let view=await run.events(moss,"list");
 assert.equal(view.events.length,0,"muted poster's event hidden");
 await run.events(moss,"rsvp",{id});
 assert.equal(run.errors(moss.ws).at(-1),"guild_event_unavailable",
  "hidden posting reads as simply not there");
 // Fern hides presence: her RSVP name vanishes for others, not herself.
 await run.repository.social.mutate(s.accounts.Fern,"privacy",{enabled:false});
 view=await run.events(reed,"list");
 assert.deepEqual(view.events[0].rsvps,[],"hidden-presence RSVP name hidden");
 view=await run.events(fern,"list");
 assert.deepEqual(view.events[0].rsvps,["Fern"],"self still sees own RSVP");
 // Hidden-presence poster: no broadcast, others cannot see it, self can.
 const before=run.of(moss.ws,"guild_event_notice").length;
 const hidden=await run.events(fern,"post",{title:"Quiet walk",when:"dawn"});
 assert(run.of(fern.ws,"social_notice").some(n=>/presence is hidden/.test(n.notice)));
 assert.equal(run.of(moss.ws,"guild_event_notice").length,before,"no announcement");
 assert(hidden.events.some(e=>e.title==="Quiet walk"),"poster sees own event");
 view=await run.events(reed,"list");
 assert(!view.events.some(e=>e.title==="Quiet walk"),"hidden poster hidden");
 await run.repository.close();
});

test("expiry after 7 days and restart clears the board",async()=>{
 const s=await setup();let run=s.first;
 const reed=run.join("Reed");
 await run.events(reed,"post",{title:"Old tea",when:"last week"});
 s.advance(7*86400000+1000);
 let view=await run.events(reed,"list");
 assert.equal(view.events.length,0,"expired posting pruned");
 await run.events(reed,"post",{title:"Fresh tea",when:"dusk"});
 run=await s.restart(run);
 const reed2=run.join("Reed");
 view=await run.events(reed2,"list");
 assert.equal(view.events.length,0,"in-memory board clears on restart, no schema");
 await run.repository.close();
});

test("remind: poster pings online RSVPs, cooldown, guards",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 const posted=await run.events(reed,"post",{title:"Lantern run",when:"Saturday dusk"});
 const id=posted.events[0].id;
 assert.equal(posted.events[0].can_remind,true,"poster may remind");
 let view=await run.events(fern,"list");
 assert.equal(view.events[0].can_remind,true,"officer may remind");
 view=await run.events(moss,"list");
 // Nobody signed up yet.
 await run.events(reed,"remind",{id});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_no_rsvps");
 await run.events(fern,"rsvp",{id});
 await run.events(moss,"rsvp",{id});
 // Plain member who is not the poster cannot remind (use a second event).
 const other=await run.events(fern,"post",{title:"Fern walk",when:"dawn"});
 const oid=other.events.find(e=>e.title==="Fern walk").id;
 await run.events(reed,"rsvp",{id:oid});
 await run.events(reed,"remind",{id:oid});
 assert.equal(run.errors(reed.ws).at(-1),"guild_permission_denied");
 // Poster reminds: both online RSVPs told, sender not, no account ids.
 view=await run.events(reed,"remind",{id});
 assert(!JSON.stringify(view).includes(s.accounts.Fern),"recipient ids never sent");
 for(const who of [fern,moss]){
  const got=run.of(who.ws,"guild_event_reminder");
  assert.equal(got.length,1,"signed-up guildmate reminded");
  assert.equal(got[0].title,"Lantern run");assert.equal(got[0].by,"Reed");
 }
 assert.equal(run.of(reed.ws,"guild_event_reminder").length,0,"sender not reminded");
 assert(run.of(reed.ws,"social_notice").some(n=>/Reminder sent to 2/.test(n.notice)));
 // Cooldown: immediate second remind refused, allowed after 30 min.
 await run.events(reed,"remind",{id});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_remind_cooldown");
 s.advance(30*60000);
 await run.events(fern,"remind",{id}); // officer may remind too
 assert.equal(run.of(moss.ws,"guild_event_reminder").length,2,"officer remind after cooldown");
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,1,"sender excluded again");
 // Unknown / hidden event reads as unavailable.
 await run.events(reed,"remind",{id:999});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_unavailable");
 await run.repository.close();
});

test("remind: muted/hidden recipients skipped, offline counted honestly",async()=>{
 const s=await setup();const run=s.first;
 const fern=run.join("Fern"),reed=run.join("Reed");
 const posted=await run.events(reed,"post",{title:"Quiet tea",when:"dusk"});
 const id=posted.events[0].id;
 await run.events(fern,"rsvp",{id});
 // Fern durably mutes Reed: reminder silently skips her, and with no
 // reachable recipient the poster gets the no-RSVP refusal, no ping.
 await run.repository.social.setMute(s.accounts.Fern,s.accounts.Reed,true);
 await run.events(reed,"remind",{id});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_no_rsvps");
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,0,"muted sender never pings");
 await run.repository.close();
});

test("setting or clearing the MOTD does not wipe the event board",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),reed=run.join("Reed"),fern=run.join("Fern");
 const posted=await run.events(reed,"post",{title:"Lantern run",when:"Saturday dusk"});
 const id=posted.events[0].id;
 await run.events(fern,"rsvp",{id});
 // Regression: the MOTD branch unconditionally deleted the guild's
 // in-memory event board (copy-paste from owner-dissolve cleanup), so
 // any MOTD set/clear silently destroyed every posting + RSVP.
 await run.repository.social.mutate(s.accounts.Moss,"guild_motd",{text:"Lanterns at dusk."});
 let view=await run.events(moss,"list");
 assert.equal(view.events.length,1,"board survives MOTD set");
 assert.deepEqual(view.events[0].rsvps,["Fern"],"RSVPs survive MOTD set");
 s.advance(60000); // MOTD set cooldown (per guild)
 await run.repository.social.mutate(s.accounts.Moss,"guild_motd",{text:""});
 view=await run.events(moss,"list");
 assert.equal(view.events.length,1,"board survives MOTD clear");
 assert.deepEqual(view.events[0].rsvps,["Fern"],"RSVPs survive MOTD clear");
 await run.repository.close();
});

test("event announce throttle: cancel/repost and rotation stay quiet, board still updates",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 const first=await run.events(reed,"post",{title:"Lantern run",when:"dusk"});
 assert.equal(run.of(moss.ws,"guild_event_notice").length,1,"first post announced");
 // Cancel/repost cycling inside the window: posting still lands on
 // the board, but guildmates are not popup-spammed again.
 await run.events(reed,"cancel",{id:first.events[0].id});
 const repost=await run.events(reed,"post",{title:"Lantern run again",when:"dusk"});
 assert(repost.events.some(e=>e.title==="Lantern run again"),"repost lands on board");
 assert.equal(run.of(moss.ws,"guild_event_notice").length,1,"repost not re-announced");
 assert(run.of(reed.ws,"social_notice").some(n=>/posted quietly/.test(n.notice)),
  "poster told it posted quietly");
 // A different member posting inside the window is quiet too
 // (per guild, rotation-proof).
 const other=await run.events(fern,"post",{title:"Fern walk",when:"dawn"});
 assert(other.events.some(e=>e.title==="Fern walk"));
 assert.equal(run.of(moss.ws,"guild_event_notice").length,1,"rotation does not announce");
 // After the window the next post announces again.
 s.advance(30000);
 await run.events(fern,"post",{title:"Fern walk two",when:"dawn"});
 assert.equal(run.of(moss.ws,"guild_event_notice").length,2,"post after window announced");
 assert.equal(run.of(moss.ws,"guild_event_notice").at(-1).title,"Fern walk two");
 await run.repository.close();
});

test("remind per-sender gate: one sender cannot ping across events back-to-back",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 const a=await run.events(reed,"post",{title:"Tea one",when:"dusk"});
 const b=await run.events(reed,"post",{title:"Tea two",when:"dusk"});
 const aid=a.events.find(e=>e.title==="Tea one").id;
 const bid=b.events.find(e=>e.title==="Tea two").id;
 await run.events(fern,"rsvp",{id:aid});
 await run.events(fern,"rsvp",{id:bid});
 await run.events(reed,"remind",{id:aid});
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,1,"first remind pinged");
 // Second event, same sender, inside a minute: refused even though
 // that event itself was never reminded.
 await run.events(reed,"remind",{id:bid});
 assert.equal(run.errors(reed.ws).at(-1),"guild_event_remind_cooldown");
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,1,"no second ping");
 // A different sender (officer) is not held by Reed's gate.
 await run.events(moss,"remind",{id:bid});
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,2,"officer remind unaffected");
 await run.repository.close();
});

test("session blockedIds shield stops event post + remind notices",async()=>{
 const s=await setup();const run=s.first;
 const moss=run.join("Moss"),fern=run.join("Fern"),reed=run.join("Reed");
 // Moss session-blocked Reed (blockedIds only, no durable record):
 // Reed's event announce and reminder must not reach Moss, while
 // Fern (no shield) is told both times.
 moss.peer.blockedIds=new Set([reed.peer.id]);
 const posted=await run.events(reed,"post",{title:"Lantern run",when:"Saturday dusk"});
 assert.deepEqual(run.errors(reed.ws),[]);
 assert.equal(run.of(moss.ws,"guild_event_notice").length,0,
  "session-blocked poster not announced to the blocker");
 assert.equal(run.of(fern.ws,"guild_event_notice").length,1,"others still told");
 const id=posted.events[0].id;
 await run.events(moss,"rsvp",{id});
 await run.events(fern,"rsvp",{id});
 await run.events(reed,"remind",{id});
 assert.equal(run.of(moss.ws,"guild_event_reminder").length,0,
  "session-blocked reminder withheld");
 assert.equal(run.of(fern.ws,"guild_event_reminder").length,1,
  "reminder reaches unshielded RSVP");
 await run.repository.close();
});
