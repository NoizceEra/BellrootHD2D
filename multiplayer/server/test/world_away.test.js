"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,AWAY_COOLDOWN_MS,AWAY_NOTICE_MS,AWAY_DEFAULT}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,extra={})=>({id,name,joined:true,x:0,z:0,classId:"bellstaff",inst:{map:"chimecross"},accountId:"acct-"+id,...extra});
 const alice=mk("a","Alice"),bob=mk("b","Bob",{x:5}),cara=mk("c","Cara",{x:6});
 const everyone=new Map([alice,bob,cara].map(p=>[{},p]));
 const wsOf=p=>[...everyone.keys()][[alice,bob,cara].indexOf(p)];
 const near=(a,b,r)=>Math.hypot(a.x-b.x,a.z-b.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers:new Map(everyone),everyone,near,clock:()=>now,lfgBoard:new Map()});
 return {alice,bob,cara,social,seen,wsOf,advance:ms=>{now+=ms},
  view:()=>seen.filter(e=>e.msg.type==="away").at(-1)?.msg,
  errors:()=>seen.filter(e=>e.msg.type==="error").map(e=>e.msg.code),
  away:(peer,msg)=>social.handle(wsOf(peer),peer,{type:"away",...msg}),
  whisper:(peer,target,text)=>social.handle(wsOf(peer),peer,{type:"chat",channel:"whisper",target_id:target.id,text})};
}
test("set with note, default note, list, and clear",()=>{
 const s=setup();
 s.away(s.alice,{action:"set",note:"making tea"});
 assert.deepEqual({away:s.view().away,msg:s.view().away_message},{away:true,msg:"making tea"});
 s.away(s.alice,{action:"list"});
 assert.equal(s.view().away_message,"making tea","list is free of cooldown");
 s.advance(AWAY_COOLDOWN_MS);
 s.away(s.alice,{action:"clear"});
 assert.equal(s.view().away,false);assert.equal(s.view().away_message,"");
 s.away(s.alice,{action:"clear"});
 assert.equal(s.view().away,false,"clearing when back is a friendly no-op");
 s.advance(AWAY_COOLDOWN_MS);
 s.away(s.alice,{action:"set"});
 assert.equal(s.view().away_message,AWAY_DEFAULT,"empty note gets cozy default");
 const raw=JSON.stringify(s.view());
 assert(!raw.includes("acct-")&&!raw.includes("@"),"no account ids or emails");
});
test("links, overlong, non-string and bogus actions refuse without spending cooldown",()=>{
 const s=setup();
 s.away(s.alice,{action:"set",note:"see https://example.com"});
 s.away(s.alice,{action:"set",note:"x".repeat(81)});
 s.away(s.alice,{action:"set",note:42});
 s.away(s.alice,{action:"bogus"});
 assert.deepEqual(s.errors(),["invalid_away","invalid_away","invalid_away","invalid_away"]);
 s.away(s.alice,{action:"set",note:"back soon"});
 assert.equal(s.view().away_message,"back soon","refusals did not spend cooldown");
});
test("identical note dedupes; cooldown paces changes, then recovers",()=>{
 const s=setup();
 s.away(s.alice,{action:"set",note:"tea"});
 s.advance(AWAY_COOLDOWN_MS);
 s.away(s.alice,{action:"set",note:"tea"});
 assert.deepEqual(s.errors(),["chat_duplicate"]);
 s.away(s.alice,{action:"set",note:"toast"});
 assert.equal(s.view().away_message,"toast","dedupe refusal did not spend cooldown");
 s.away(s.alice,{action:"clear"});
 assert.deepEqual(s.errors(),["chat_duplicate","away_cooldown"]);
 s.advance(AWAY_COOLDOWN_MS);
 s.away(s.alice,{action:"clear"});
 assert.equal(s.view().away,false);
});
test("broadcast is flag-only and skips mute/block; who/inspect carry the note",()=>{
 const s=setup();s.bob.muted=new Set(["a"]); // Bob muted Alice
 s.away(s.alice,{action:"set",note:"making tea"});
 const events=s.seen.filter(e=>e.msg.type==="away_event");
 assert.equal(events.length,1,"only Cara (not muted Bob, not self)");
 assert.deepEqual(events[0].msg,{type:"away_event",id:"a",name:"Alice",away:true});
 s.social.handle(s.wsOf(s.cara),s.cara,{type:"who"});
 const who=s.seen.filter(e=>e.msg.type==="who").at(-1).msg;
 const row=who.players.find(p=>p.id==="a");
 assert.equal(row.away,true);assert.equal(row.away_message,"making tea");
 assert.equal(who.players.find(p=>p.id==="b").away,false);
 s.social.handle(s.wsOf(s.cara),s.cara,{type:"inspect",target_id:"a"});
 const card=s.seen.filter(e=>e.msg.type==="inspect").at(-1).msg;
 assert.equal(card.away,true);assert.equal(card.away_message,"making tea");
 // Hidden presence hides the player (and note) from /who entirely.
 s.alice.showPresence=false;s.advance(3000);
 s.social.handle(s.wsOf(s.cara),s.cara,{type:"who"});
 const who2=s.seen.filter(e=>e.msg.type==="who").at(-1).msg;
 assert(!who2.players.some(p=>p.id==="a"),"opted-out player absent from /who");
});
test("whisper earns one away notice a minute; mute/block/hidden stay silent",()=>{
 const s=setup();
 s.away(s.alice,{action:"set",note:"making tea"});
 s.whisper(s.bob,s.alice,"hello?");
 let notices=s.seen.filter(e=>e.msg.type==="away_notice");
 assert.equal(notices.length,1);
 assert.deepEqual(notices[0].msg,{type:"away_notice",name:"Alice",message:"making tea"});
 s.advance(3000);
 s.whisper(s.bob,s.alice,"still there?");
 assert.equal(s.seen.filter(e=>e.msg.type==="away_notice").length,1,"notice rate-limited per pair");
 s.advance(AWAY_NOTICE_MS);
 s.whisper(s.bob,s.alice,"me again");
 assert.equal(s.seen.filter(e=>e.msg.type==="away_notice").length,2,"notice recovers after a minute");
 // Alice muted Bob: whisper drops silently, no notice leaks her note.
 const s2=setup();
 s2.away(s2.alice,{action:"set",note:"making tea"});
 s2.alice.muted=new Set(["b"]);
 s2.whisper(s2.bob,s2.alice,"hello?");
 assert.equal(s2.seen.filter(e=>e.msg.type==="away_notice").length,0,"muted sender gets no notice");
 assert.equal(s2.seen.filter(e=>e.ws===s2.wsOf(s2.alice)&&e.msg.type==="chat").length,0,"whisper not delivered");
 // Hidden presence: no notice either.
 const s3=setup();
 s3.away(s3.alice,{action:"set",note:"making tea"});
 s3.alice.showPresence=false;
 s3.whisper(s3.bob,s3.alice,"hello?");
 assert.equal(s3.seen.filter(e=>e.msg.type==="away_notice").length,0,"hidden presence gets no notice");
});
