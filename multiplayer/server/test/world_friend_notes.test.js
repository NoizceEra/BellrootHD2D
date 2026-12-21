"use strict";
// Friend notes slice (friend_notes_v1): private per-friend note only the
// owner ever sees, accepted friends only, sanitized + length-capped, no
// links, hidden while ignored, deleted on remove/block, in-memory until
// schema 015 is applied, no account ids on the wire.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createSocialController}=require("../world_social_controller");
async function fixture(withNotes=true){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"char_length",args:[DataType.text],returns:DataType.integer,implementation:s=>String(s).length});
 const files=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql",...(withNotes?["015_social_friend_notes.sql"]:[])];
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
 const s=repository.social;
 await s.mutate(accounts.Moss,"friend_request",{handle:"Fern"});
 await s.mutate(accounts.Fern,"friend_accept",{handle:"Moss"});
 return {repository,social:s,accounts};
}
function peer(accountId,name){
 return {joined:true,accountId,characterId:"char-"+name,name,socialEnabled:true,
  inst:{map:"chimecross",key:"chimecross#1",dungeons:{locked:()=>false}},
  muted:new Set(),mutedAccounts:new Set(),blockedAccounts:new Set(),selectionEpoch:0};
}
function harness(repository,peers){
 const everyone=new Map(peers.map(([ws,p])=>[ws,p])),sent=[];
 const controller=createSocialController({repository,everyone,send:(ws,m)=>sent.push({ws,m}),clock:()=>1000000});
 return {controller,sent,state:ws=>sent.filter(e=>e.ws===ws&&e.m.type==="social_state").at(-1)?.m};
}

test("note is durable, owner-only, sanitized and capped",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  const result=await s.setFriendNote(a.Moss,"fErN","  healer —\n runs Fen\tFridays  ");
  assert.equal(result.handle,"Fern","canonical handle returned");
  assert.equal(result.note,"healer — runs Fen Fridays","control chars collapsed");
  assert.equal(result.persisted,true);
  const mine=(await s.state(a.Moss)).friends.find(f=>f.handle==="Fern");
  assert.equal(mine.note,"healer — runs Fen Fridays");
  const theirs=(await s.state(a.Fern)).friends.find(f=>f.handle==="Moss");
  assert.equal(theirs.note,"","friend never sees the note");
  assert.equal((await s.friendNotes(a.Fern)).size,0);
  // Update in place, then clear with empty text.
  await s.setFriendNote(a.Moss,"Fern","tank alt");
  assert.equal((await s.friendNotes(a.Moss)).get(a.Fern),"tank alt");
  await s.setFriendNote(a.Moss,"Fern","");
  assert.equal((await s.friendNotes(a.Moss)).size,0,"empty clears");
  // Bounds: 120 ok, 121 / links / non-string refused, nothing stored.
  await s.setFriendNote(a.Moss,"Fern","x".repeat(120));
  await assert.rejects(s.setFriendNote(a.Moss,"Fern","x".repeat(121)),/social_note_invalid/);
  await assert.rejects(s.setFriendNote(a.Moss,"Fern","see https://example.test"),/social_note_invalid/);
  await assert.rejects(s.setFriendNote(a.Moss,"Fern",42),/social_note_invalid/);
  assert.equal((await s.friendNotes(a.Moss)).get(a.Fern),"x".repeat(120),"refusals keep old note");
 }finally{await r.close()}
});

test("notes need an accepted friendship; remove/block deletes both ways",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  await assert.rejects(s.setFriendNote(a.Moss,"Reed","hi"),/social_note_unavailable/,"not friends");
  await s.mutate(a.Moss,"friend_request",{handle:"Reed"});
  await assert.rejects(s.setFriendNote(a.Moss,"Reed","hi"),/social_note_unavailable/,"pending only");
  await assert.rejects(s.setFriendNote(a.Moss,"Moss","hi"),/social_target_unavailable/,"self");
  await assert.rejects(s.setFriendNote(a.Moss,"Nobody","hi"),/social_target_unavailable/,"unknown");
  await assert.rejects(s.setFriendNote(a.Moss,"bad handle!","hi"),/social_invalid_handle/,"injection-proof");
  await s.setFriendNote(a.Moss,"Fern","mine");
  await s.setFriendNote(a.Fern,"Moss","theirs");
  await s.mutate(a.Moss,"friend_remove",{handle:"Fern"});
  assert.equal((await s.friendNotes(a.Moss)).size,0,"remove deletes owner's");
  assert.equal((await s.friendNotes(a.Fern)).size,0,"remove deletes friend's too");
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  assert.equal((await s.state(a.Moss)).friends[0].note,"","no stale note resurrects");
  await s.setFriendNote(a.Moss,"Fern","again");
  await s.mutate(a.Fern,"block",{handle:"Moss"});
  assert.equal((await s.friendNotes(a.Moss)).size,0,"block deletes");
  await assert.rejects(s.setFriendNote(a.Moss,"Fern","hi"),/social_note_unavailable/,"blocked pair");
 }finally{await r.close()}
});

test("without schema 015 notes live in memory; wire hides ignored + ids",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture(false);
 try{
  const moss=peer(a.Moss,"Moss"),fern=peer(a.Fern,"Fern");
  const h=harness(r,[["ws-moss",moss],["ws-fern",fern]]);
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_note",handle:"Fern",text:"met at the bell"});
  assert(h.sent.some(e=>e.ws==="ws-moss"&&e.m.type==="social_notice"&&e.m.notice.includes("only you can see it")),"friendly notice");
  assert.equal(h.sent.filter(e=>e.ws==="ws-fern").length,0,"friend is never told");
  const state=h.state("ws-moss");
  assert.equal(state.friends.find(f=>f.handle==="Fern").note,"met at the bell","session note in state");
  const wire=JSON.stringify(state);
  for(const id of Object.values(a))assert(!wire.includes(id),"no account id on the wire");
  assert(!/https?:|@/.test(wire),"no links or emails on the wire");
  // Ignoring the friend hides the note until unignored (still stored).
  moss.lastSocial=0;
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"mute",handle:"Fern"});
  assert.equal(h.state("ws-moss").friends.find(f=>f.handle==="Fern").note,"","ignored: note hidden");
  moss.lastSocial=0;moss.lastMuteAt=0;
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"unmute",handle:"Fern"});
  assert.equal(h.state("ws-moss").friends.find(f=>f.handle==="Fern").note,"met at the bell","unignore restores");
  // Friendly error codes only, nothing half-applied.
  moss.lastSocial=0;
  await h.controller.handle("ws-moss",moss,{type:"social_action",action:"friend_note",handle:"Reed",text:"hi"});
  assert(h.sent.some(e=>e.m.type==="error"&&e.m.code==="social_note_unavailable"));
  assert.equal((await s.friendNotes(a.Moss)).size,1);
 }finally{await r.close()}
});
