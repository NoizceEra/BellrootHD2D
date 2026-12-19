"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,MARKERS,MARKER_COOLDOWN_MS}=require("../world_parties");
function setup(){
 let now=100000;const events=[],peers=new Map();
 const mk=(id,name,extra={})=>{const p={id,name,joined:true,x:12,z:-34,accountId:"acct-"+id,...extra};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob"),c=mk("c","Cara"),d=mk("d","Dana");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),
  near:()=>true,clock:()=>now});
 const join=(leader,member)=>{now+=3000;parties.handle(leader.ws,leader.p,{type:"party_invite",target_id:member.p.id});
  const inv=events.filter(e=>e.ws===member.ws&&e.msg.type==="party_invite").at(-1).msg;
  parties.handle(member.ws,member.p,{type:"party_accept",invite_id:inv.invite_id});};
 const mark=(who,msg)=>parties.handle(who.ws,who.p,{type:"party_marker",...msg});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,d,parties,events,join,mark,of,lastCode,advance:ms=>{now+=ms}};
}
test("leader tags members, markers unique/moving, names only",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.mark(s.a,{action:"set",target_id:"b",marker:"bell"});
 const rows=s.of(s.c.ws,"party_markers").at(-1).markers;
 assert.deepEqual(rows,[{id:"b",name:"Bob",marker:"bell"}]);
 assert(!JSON.stringify(rows).includes("acct-"),"no account ids");
 assert(!("x" in rows[0])&&!("z" in rows[0]),"no coordinates");
 // Same marker on Cara moves it off Bob; Bob retagged replaces his.
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.a,{action:"set",target_id:"c",marker:"bell"});
 assert.deepEqual(s.of(s.b.ws,"party_markers").at(-1).markers,
  [{id:"c",name:"Cara",marker:"bell"}]);
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.a,{action:"set",target_id:"c",marker:"moon"});
 assert.deepEqual(s.of(s.b.ws,"party_markers").at(-1).markers,
  [{id:"c",name:"Cara",marker:"moon"}]);
 assert.deepEqual(MARKERS,["bell","leaf","star","moon","acorn","feather"]);
});
test("only leader sets/clears others; anyone clears own; generic refusals",()=>{
 const s=setup();
 s.mark(s.a,{action:"set",target_id:"a",marker:"bell"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_unavailable","no party");
 s.join(s.a,s.b);s.join(s.a,s.c);
 s.mark(s.b,{action:"set",target_id:"b",marker:"bell"});
 assert.equal(s.lastCode(s.b.ws),"party_marker_unavailable","not leader");
 s.mark(s.a,{action:"set",target_id:"d",marker:"bell"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_unavailable","not a member");
 s.mark(s.a,{action:"set",target_id:"b",marker:"skull"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_unavailable","unknown marker");
 s.mark(s.a,{action:"bogus"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_unavailable","malformed action");
 s.mark(s.a,{action:"set",target_id:"b",marker:"leaf"});
 s.mark(s.c,{action:"clear",target_id:"b"});
 assert.equal(s.lastCode(s.c.ws),"party_marker_unavailable","cannot clear another's");
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.b,{action:"clear",target_id:"b"});
 assert.deepEqual(s.of(s.a.ws,"party_markers").at(-1).markers,[],"own marker cleared");
});
test("dedupe echoes self only, cooldown gates real changes, clear_all leader-only",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.mark(s.a,{action:"set",target_id:"b",marker:"star"});
 const before=s.events.length;
 s.mark(s.a,{action:"set",target_id:"b",marker:"star"}); // repeat: self echo
 assert.equal(s.events.length,before+1);
 assert.equal(s.events.at(-1).ws,s.a.ws);
 s.mark(s.a,{action:"set",target_id:"c",marker:"moon"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_cooldown");
 s.mark(s.b,{action:"clear_all"});
 assert.equal(s.lastCode(s.b.ws),"party_marker_unavailable");
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.a,{action:"clear_all"});
 assert.deepEqual(s.of(s.c.ws,"party_markers").at(-1).markers,[]);
});
test("mute/block of setter hides marker silently; list respects it too",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.c.p.muted=new Set(["a"]);
 s.mark(s.a,{action:"set",target_id:"b",marker:"bell"});
 assert.deepEqual(s.of(s.c.ws,"party_markers").at(-1).markers,[],"muted setter hidden");
 assert.deepEqual(s.of(s.b.ws,"party_markers").at(-1).markers,
  [{id:"b",name:"Bob",marker:"bell"}]);
 s.mark(s.c,{action:"list"});
 assert.deepEqual(s.of(s.c.ws,"party_markers").at(-1).markers,[],"list also filtered");
 s.c.p.muted.clear();s.c.p.blockedAccounts=new Set(["acct-a"]);
 s.mark(s.c,{action:"list"});
 assert.deepEqual(s.of(s.c.ws,"party_markers").at(-1).markers,[],"blocked setter hidden");
});
test("markers die on leave/disconnect; away member unmarkable; late joiner sees state",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.mark(s.a,{action:"set",target_id:"b",marker:"acorn"});
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.a,{action:"set",target_id:"c",marker:"feather"});
 s.parties.handle(s.b.ws,s.b.p,{type:"party_leave"});
 assert.deepEqual(s.of(s.a.ws,"party_markers").at(-1).markers,
  [{id:"c",name:"Cara",marker:"feather"}],"leaver unmarked");
 s.parties.onDisconnect(s.c.ws,s.c.p); // grace seat held
 assert.deepEqual(s.of(s.a.ws,"party_markers").at(-1).markers,[],"away seat unmarked");
 s.mark(s.a,{action:"set",target_id:"c",marker:"bell"});
 assert.equal(s.lastCode(s.a.ws),"party_marker_unavailable","away unmarkable");
 // Rejoin via fresh invite after seat expiry is covered elsewhere; a new
 // member joining sees current markers with the roster broadcast.
 s.join(s.a,s.d);
 s.advance(MARKER_COOLDOWN_MS);
 s.mark(s.a,{action:"set",target_id:"d",marker:"bell"});
 assert.deepEqual(s.of(s.d.ws,"party_markers").at(-1).markers,
  [{id:"d",name:"Dana",marker:"bell"}]);
});
