"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,LOOT_RULES,LOOT_COOLDOWN_MS,ROLL_COOLDOWN_MS}=require("../world_parties");
function setup(){
 let now=100000;const events=[],peers=new Map();
 const mk=(id,name,extra={})=>{const p={id,name,joined:true,x:12,z:-34,accountId:"acct-"+id,...extra};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob"),c=mk("c","Cara"),d=mk("d","Dana");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),
  near:()=>true,clock:()=>now,rng:()=>0.41});
 const join=(leader,member)=>{now+=3000;parties.handle(leader.ws,leader.p,{type:"party_invite",target_id:member.p.id});
  const inv=events.filter(e=>e.ws===member.ws&&e.msg.type==="party_invite").at(-1).msg;
  parties.handle(member.ws,member.p,{type:"party_accept",invite_id:inv.invite_id});};
 const loot=(who,msg)=>parties.handle(who.ws,who.p,{type:"party_loot",...msg});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,d,parties,events,join,loot,of,lastCode,advance:ms=>{now+=ms}};
}
test("leader sets rule, broadcast names only, default is free-for-all",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 assert.deepEqual(LOOT_RULES,["free_for_all","round_robin","need_greed"]);
 const sync=s.of(s.c.ws,"party_loot_rule").at(-1);
 assert.equal(sync.rule,"free_for_all");assert.equal(sync.announce,false,"roster sync is quiet");
 s.loot(s.a,{action:"set",rule:"round_robin"});
 const msg=s.of(s.c.ws,"party_loot_rule").at(-1);
 assert.deepEqual(msg,{type:"party_loot_rule",rule:"round_robin",by_name:"Alice",
  turn:{id:"a",name:"Alice"},announce:true});
 assert(!JSON.stringify(msg).includes("acct-"),"no account ids");
 assert(!("x" in msg)&&!("z" in msg),"no coordinates");
});
test("only leader sets; generic refusals; dedupe echoes self; cooldown gates changes",()=>{
 const s=setup();
 s.loot(s.a,{action:"set",rule:"need_greed"});
 assert.equal(s.lastCode(s.a.ws),"party_loot_unavailable","no party");
 s.join(s.a,s.b);s.join(s.a,s.c);
 s.loot(s.b,{action:"set",rule:"need_greed"});
 assert.equal(s.lastCode(s.b.ws),"party_loot_unavailable","not leader");
 s.loot(s.a,{action:"set",rule:"master_loot"});
 assert.equal(s.lastCode(s.a.ws),"party_loot_unavailable","unknown rule");
 s.loot(s.a,{action:"bogus"});
 assert.equal(s.lastCode(s.a.ws),"party_loot_unavailable","malformed action");
 s.loot(s.a,{action:"set",rule:"need_greed"});
 const before=s.events.length;
 s.loot(s.a,{action:"set",rule:"need_greed"}); // repeat: self echo only
 assert.equal(s.events.length,before+1);
 assert.equal(s.events.at(-1).ws,s.a.ws);
 s.loot(s.a,{action:"set",rule:"free_for_all"});
 assert.equal(s.lastCode(s.a.ws),"party_loot_cooldown");
 s.advance(LOOT_COOLDOWN_MS);
 s.loot(s.a,{action:"set",rule:"free_for_all"});
 assert.equal(s.of(s.b.ws,"party_loot_rule").at(-1).rule,"free_for_all");
});
test("round-robin turn advances by holder or leader, wraps, skips away seats",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.loot(s.a,{action:"set",rule:"round_robin"});
 s.loot(s.c,{action:"next"});
 assert.equal(s.lastCode(s.c.ws),"party_loot_unavailable","neither holder nor leader");
 s.advance(1000);s.loot(s.a,{action:"next"}); // leader advances Alice -> Bob
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).turn.name,"Bob");
 s.advance(1000);s.loot(s.b,{action:"next"}); // holder advances Bob -> Cara
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).turn.name,"Cara");
 s.parties.onDisconnect(s.c.ws,s.c.p); // holder away: turn passes to Alice
 assert.equal(s.of(s.a.ws,"party_loot_rule").at(-1).turn.name,"Alice");
 s.advance(1000);s.loot(s.a,{action:"next"}); // wraps past away Cara to Bob
 assert.equal(s.of(s.b.ws,"party_loot_rule").at(-1).turn.name,"Bob");
});
test("need/greed rolls are server-rolled, pass is 0, cooldown + rule gate",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.loot(s.b,{action:"roll",choice:"need"});
 assert.equal(s.lastCode(s.b.ws),"party_loot_unavailable","rolls need need_greed rule");
 s.loot(s.a,{action:"set",rule:"need_greed"});
 s.loot(s.b,{action:"roll",choice:"need"});
 assert.deepEqual(s.of(s.c.ws,"party_loot_roll").at(-1),
  {type:"party_loot_roll",id:"b",name:"Bob",choice:"need",roll:42});
 s.loot(s.b,{action:"roll",choice:"greed"});
 assert.equal(s.lastCode(s.b.ws),"party_roll_cooldown");
 s.advance(ROLL_COOLDOWN_MS);
 s.loot(s.b,{action:"roll",choice:"pass"});
 assert.equal(s.of(s.c.ws,"party_loot_roll").at(-1).roll,0);
 s.loot(s.c,{action:"roll",choice:"steal"});
 assert.equal(s.lastCode(s.c.ws),"party_loot_unavailable","unknown choice");
});
test("mute/block of setter hides rule and rolls silently; late joiner sees rule",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.c.p.muted=new Set(["a"]);
 s.loot(s.a,{action:"set",rule:"need_greed"});
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).rule,"free_for_all","muted setter hidden");
 assert.equal(s.of(s.b.ws,"party_loot_rule").at(-1).rule,"need_greed");
 s.loot(s.c,{action:"list"});
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).rule,"free_for_all","list also filtered");
 s.c.p.muted.clear();s.c.p.blockedAccounts=new Set(["acct-a"]);
 s.loot(s.c,{action:"list"});
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).rule,"free_for_all","blocked setter hidden");
 // Rolls from a muted roller are not sent to the muter.
 s.b.p.muted=new Set(["c"]);
 s.loot(s.c,{action:"roll",choice:"need"});
 assert.equal(s.of(s.b.ws,"party_loot_roll").length,0,"muted roller hidden");
 assert.equal(s.of(s.c.ws,"party_loot_roll").at(-1).name,"Cara","roller sees own roll");
 // A member joining later receives the current rule with the roster sync.
 s.join(s.a,s.d);
 const sync=s.of(s.d.ws,"party_loot_rule").at(-1);
 assert.equal(sync.rule,"need_greed");assert.equal(sync.announce,false);
});
test("turn holder leaving passes the turn; rule dies with the party",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.loot(s.a,{action:"set",rule:"round_robin"});
 s.advance(1000);s.loot(s.a,{action:"next"}); // turn: Bob
 s.parties.handle(s.b.ws,s.b.p,{type:"party_leave"});
 assert.equal(s.of(s.c.ws,"party_loot_rule").at(-1).turn.name,"Cara");
 s.parties.handle(s.c.ws,s.c.p,{type:"party_leave"});
 s.parties.handle(s.a.ws,s.a.p,{type:"party_leave"});
 assert.equal(s.parties.partyCount(),0);
 s.join(s.a,s.b); // fresh party starts from the default agreement
 assert.equal(s.of(s.b.ws,"party_loot_rule").at(-1).rule,"free_for_all");
});
