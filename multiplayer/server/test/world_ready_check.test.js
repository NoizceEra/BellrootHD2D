"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,READY_TTL_MS,READY_COOLDOWN_MS}=require("../world_parties");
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
 const start=(who=a)=>parties.handle(who.ws,who.p,{type:"party_ready_check",action:"start"});
 const respond=(who,ready)=>parties.handle(who.ws,who.p,{type:"party_ready_check",action:"respond",ready});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,d,parties,events,join,start,respond,of,lastCode,advance:ms=>{now+=ms}};
}
test("leader starts, members answer, all-ready result; no coords/account ids",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.start();
 const prompt=s.of(s.b.ws,"party_ready_check").at(-1);
 assert.equal(prompt.from,"a");assert.equal(prompt.name,"Alice");
 assert.deepEqual(prompt.members.map(m=>[m.name,m.ready]),
  [["Alice",true],["Bob",null],["Cara",null]],"starter counts ready");
 assert(!JSON.stringify(prompt).includes("acct-"),"account ids never sent");
 assert(!("x" in prompt.members[0])&&!("z" in prompt.members[0]),"no coordinates");
 s.respond(s.b,true);
 assert.equal(s.of(s.a.ws,"party_ready_result").length,0,"waits for Cara");
 s.respond(s.c,true);
 const result=s.of(s.a.ws,"party_ready_result").at(-1);
 assert.deepEqual([result.all_ready,result.ready_count,result.total,result.not_ready,result.expired],
  [true,3,3,[],false]);
 assert.equal(s.of(s.c.ws,"party_ready_result").length,1,"everyone asked hears the result");
 // Answering after the finish is the generic refusal.
 s.respond(s.b,true);assert.equal(s.lastCode(s.b.ws),"ready_check_unavailable");
});
test("not-ready + flip answers, repeat answer echoes self only",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);s.start();
 s.respond(s.b,false);
 const before=s.events.length;
 s.respond(s.b,false); // identical repeat: no party-wide rebroadcast
 assert.equal(s.events.length,before+1);
 assert.equal(s.events.at(-1).ws,s.b.ws);
 s.respond(s.b,true); // flip is allowed until finish
 s.respond(s.c,false);
 const result=s.of(s.a.ws,"party_ready_result").at(-1);
 assert.deepEqual([result.all_ready,result.ready_count,result.not_ready],[false,2,["Cara"]]);
});
test("only effective leader starts; solo/no party refused generically; cooldown + active",()=>{
 const s=setup();
 s.start();assert.equal(s.lastCode(s.a.ws),"ready_check_unavailable","no party");
 s.join(s.a,s.b);
 s.start(s.b);assert.equal(s.lastCode(s.b.ws),"ready_check_unavailable","not leader");
 s.start();s.start();
 assert.equal(s.lastCode(s.a.ws),"ready_check_active","one at a time");
 s.respond(s.b,true); // finishes
 s.start();assert.equal(s.lastCode(s.a.ws),"ready_check_cooldown");
 s.advance(READY_COOLDOWN_MS);s.start();
 assert.equal(s.of(s.b.ws,"party_ready_check").length,2,"cooldown lapses");
 // Malformed action / non-boolean answer refused, check untouched.
 s.parties.handle(s.a.ws,s.a.p,{type:"party_ready_check",action:"bogus"});
 assert.equal(s.lastCode(s.a.ws),"ready_check_unavailable");
 s.parties.handle(s.b.ws,s.b.p,{type:"party_ready_check",action:"respond",ready:"yes"});
 assert.equal(s.lastCode(s.b.ws),"ready_check_unavailable");
 s.respond(s.b,true);
 assert.equal(s.of(s.a.ws,"party_ready_result").at(-1).all_ready,true);
});
test("expiry via tick names the silent; away seat excluded from the ask",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.parties.onDisconnect(s.c.ws,s.c.p); // grace seat held, offline
 s.start();
 const prompt=s.of(s.b.ws,"party_ready_check").at(-1);
 assert.deepEqual(prompt.members.map(m=>m.name),["Alice","Bob"],"away member not asked");
 s.advance(READY_TTL_MS);s.parties.tick();
 const result=s.of(s.a.ws,"party_ready_result").at(-1);
 assert.deepEqual([result.all_ready,result.ready_count,result.total,result.not_ready,result.expired],
  [false,1,2,["Bob"],true]);
});
test("mute/block of the leader excludes silently; nobody-to-ask refused",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.b.p.mutedAccounts=new Set(["acct-a"]); // Bob muted Alice (durable)
 s.start();
 assert.equal(s.of(s.b.ws,"party_ready_check").length,0,"muted leader never prompts Bob");
 const prompt=s.of(s.c.ws,"party_ready_check").at(-1);
 assert.deepEqual(prompt.members.map(m=>m.name),["Alice","Cara"],"Bob not named anywhere");
 s.respond(s.c,true);
 const result=s.of(s.a.ws,"party_ready_result").at(-1);
 assert.deepEqual([result.all_ready,result.total,result.not_ready],[true,2,[]],
  "excluded member never blocks or is named not-ready");
 assert.equal(s.of(s.b.ws,"party_ready_result").length,0);
 // Session mute too, and when everyone left has muted the leader the
 // start is refused with the same generic code (nothing explained).
 const t=setup();t.join(t.a,t.b);
 t.b.p.muted=new Set(["a"]);
 t.start();assert.equal(t.lastCode(t.a.ws),"ready_check_unavailable");
 assert.equal(t.of(t.b.ws,"party_ready_check").length,0);
});
test("leave/kick/disconnect mid-check shrinks the required set and can finish it",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);s.start();
 s.respond(s.b,true);
 s.parties.handle(s.c.ws,s.c.p,{type:"party_leave"});
 const result=s.of(s.a.ws,"party_ready_result").at(-1);
 assert.deepEqual([result.all_ready,result.total],[true,2],"leaver no longer blocks");
 const t=setup();t.join(t.a,t.b);t.join(t.a,t.c);t.start();
 t.respond(t.b,true);
 t.parties.onDisconnect(t.c.ws,t.c.p); // grace seat, was still silent
 assert.equal(t.of(t.a.ws,"party_ready_result").at(-1).all_ready,true);
 const u=setup();u.join(u.a,u.b);u.join(u.a,u.c);u.start();
 u.respond(u.b,true);
 u.parties.handle(u.a.ws,u.a.p,{type:"party_kick",target_id:"c"});
 assert.equal(u.of(u.a.ws,"party_ready_result").at(-1).all_ready,true);
});
test("acting leader may start while the leader seat is away",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.parties.onDisconnect(s.a.ws,s.a.p); // leader away, Bob acts
 s.start(s.b);
 const prompt=s.of(s.c.ws,"party_ready_check").at(-1);
 assert.deepEqual(prompt.members.map(m=>[m.name,m.ready]),[["Bob",true],["Cara",null]]);
 s.respond(s.c,true);
 assert.equal(s.of(s.b.ws,"party_ready_result").at(-1).all_ready,true);
});
