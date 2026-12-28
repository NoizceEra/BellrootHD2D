"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,PING_KINDS,PING_COOLDOWN_MS,PING_DEDUPE_MS}=require("../world_parties");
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
 const ping=(who,kind)=>parties.handle(who.ws,who.p,{type:"party_ping",kind});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,d,parties,events,join,ping,of,lastCode,advance:ms=>{now+=ms}};
}
test("any member pings the party; name + kind only on the wire",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.ping(s.b,"help"); // not the leader — pings are for everyone
 for(const who of [s.a,s.b,s.c])
  assert.deepEqual(s.of(who.ws,"party_ping").at(-1),{type:"party_ping",name:"Bob",kind:"help"});
 assert.equal(s.of(s.d.ws,"party_ping").length,0,"non-member hears nothing");
 const wire=JSON.stringify(s.of(s.a.ws,"party_ping"));
 assert(!wire.includes("acct-"),"no account ids");
 assert(!wire.includes('"x"')&&!wire.includes('"z"'),"no coordinates");
 assert.deepEqual(PING_KINDS,["here","help","look","ready","wait","go"]);
});
test("refusals: no party, unknown kind, free text, alone online",()=>{
 const s=setup();
 s.ping(s.a,"here");
 assert.equal(s.lastCode(s.a.ws),"party_ping_unavailable","no party");
 s.join(s.a,s.b);
 s.ping(s.a,"skull");
 assert.equal(s.lastCode(s.a.ws),"party_ping_unavailable","unknown kind");
 s.ping(s.a,"meet me at the bridge");
 assert.equal(s.lastCode(s.a.ws),"party_ping_unavailable","no free text");
 s.ping(s.a,42);
 assert.equal(s.lastCode(s.a.ws),"party_ping_unavailable","malformed kind");
 assert.equal(s.of(s.b.ws,"party_ping").length,0,"refusals broadcast nothing");
 // Partner's seat held away: nobody online to ring.
 s.parties.onDisconnect(s.b.ws,s.b.p);
 s.ping(s.a,"here");
 assert.equal(s.lastCode(s.a.ws),"party_ping_unavailable","alone online");
});
test("cooldown gates new kinds; same kind dedupes to a self echo",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.ping(s.a,"here");
 const before=s.events.length;
 s.ping(s.a,"here"); // repeat inside dedupe window: self echo only
 assert.equal(s.events.length,before+1);
 assert.equal(s.events.at(-1).ws,s.a.ws);
 s.ping(s.a,"go"); // different kind inside cooldown: friendly refusal
 assert.equal(s.lastCode(s.a.ws),"party_ping_cooldown");
 assert.equal(s.of(s.b.ws,"party_ping").length,1,"cooldown broadcast nothing");
 s.advance(PING_COOLDOWN_MS);
 s.ping(s.a,"here"); // past cooldown but inside dedupe: still self only
 assert.equal(s.of(s.b.ws,"party_ping").length,1,"dedupe window holds");
 s.advance(PING_DEDUPE_MS);
 s.ping(s.a,"here"); // window over: rings again
 assert.equal(s.of(s.b.ws,"party_ping").length,2);
 assert.deepEqual(s.of(s.c.ws,"party_ping").at(-1),{type:"party_ping",name:"Alice",kind:"here"});
});
test("mute/block and presence opt-out are respected silently",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.c.p.muted=new Set(["b"]);
 s.ping(s.b,"look");
 assert.equal(s.of(s.c.ws,"party_ping").length,0,"muted sender skipped");
 assert.equal(s.of(s.a.ws,"party_ping").length,1,"others still hear it");
 s.c.p.muted.clear();s.c.p.blockedIds=new Set(["b"]);
 s.advance(PING_DEDUPE_MS);
 s.ping(s.b,"look");
 assert.equal(s.of(s.c.ws,"party_ping").length,0,"session-blocked sender skipped");
 s.c.p.blockedIds.clear();s.c.p.blockedAccounts=new Set(["acct-b"]);
 s.advance(PING_DEDUPE_MS);
 s.ping(s.b,"look");
 assert.equal(s.of(s.c.ws,"party_ping").length,0,"blocked sender skipped");
 // Opted-out sender: self echo only, never broadcast, no error.
 s.a.p.showPresence=false;
 s.ping(s.a,"ready");
 assert.deepEqual(s.of(s.a.ws,"party_ping").at(-1),{type:"party_ping",name:"Alice",kind:"ready"});
 assert.equal(s.of(s.b.ws,"party_ping").filter(m=>m.name==="Alice").length,0,"opted-out sender not broadcast");
 assert.equal(s.lastCode(s.a.ws),undefined,"no error reveals the opt-out");
});
test("away seats receive nothing; pinging after leave is refused",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.parties.onDisconnect(s.c.ws,s.c.p); // grace seat held
 s.ping(s.a,"wait");
 assert.equal(s.of(s.b.ws,"party_ping").length,1);
 assert.equal(s.of(s.c.ws,"party_ping").length,0,"away seat hears nothing");
 s.parties.handle(s.b.ws,s.b.p,{type:"party_leave"});
 s.advance(PING_DEDUPE_MS);
 s.ping(s.b,"wait");
 assert.equal(s.lastCode(s.b.ws),"party_ping_unavailable","left the party");
});
