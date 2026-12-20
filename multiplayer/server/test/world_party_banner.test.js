"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,BANNER_MAX,BANNER_COOLDOWN_MS}=require("../world_parties");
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
 const banner=(who,msg)=>parties.handle(who.ws,who.p,{type:"party_banner",...msg});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,d,parties,events,join,banner,of,lastCode,advance:ms=>{now+=ms}};
}
test("leader pins a goal; party + joiner sync see text and name only",()=>{
 const s=setup();s.join(s.a,s.b);
 s.banner(s.a,{action:"set",text:"  Rootside   errands, slow pace "});
 for(const who of [s.a,s.b])
  assert.deepEqual(s.of(who.ws,"party_banner").at(-1),
   {type:"party_banner",text:"Rootside errands, slow pace",by_name:"Alice",announce:true});
 assert.equal(s.of(s.d.ws,"party_banner").length,0,"non-member hears nothing");
 const wire=JSON.stringify(s.of(s.b.ws,"party_banner"));
 assert(!wire.includes("acct-"),"no account ids");
 assert(!wire.includes('"x"')&&!wire.includes('"z"'),"no coordinates");
 // Joiner sync: banner rides the roster broadcast (announce:false),
 // sent before party_state so the roster line can carry it.
 s.join(s.a,s.c);
 const sync=s.of(s.c.ws,"party_banner").at(-1);
 assert.equal(sync.text,"Rootside errands, slow pace");
 assert.equal(sync.announce,false);
 const types=s.events.filter(e=>e.ws===s.c.ws).map(e=>e.msg.type);
 assert(types.lastIndexOf("party_banner")<types.lastIndexOf("party_state"),"banner precedes roster");
 // Anyone may re-read it.
 s.banner(s.b,{action:"list"});
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).announce,true);
 assert.equal(BANNER_MAX,80);
});
test("refusals: no party, non-leader, links, overlong, malformed",()=>{
 const s=setup();
 s.banner(s.a,{action:"set",text:"goal"});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","no party");
 s.banner(s.a,{action:"list"});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","list needs a party");
 s.join(s.a,s.b);
 s.banner(s.b,{action:"set",text:"my goal"});
 assert.equal(s.lastCode(s.b.ws),"party_banner_unavailable","not leader");
 s.banner(s.b,{action:"clear"});
 assert.equal(s.lastCode(s.b.ws),"party_banner_unavailable","non-leader clear");
 s.banner(s.a,{action:"set",text:"meet at https://example.com"});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","no links");
 s.banner(s.a,{action:"set",text:"x".repeat(BANNER_MAX+1)});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","overlong");
 s.banner(s.a,{action:"set",text:42});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","malformed text");
 s.banner(s.a,{action:"dance"});
 assert.equal(s.lastCode(s.a.ws),"party_banner_unavailable","malformed action");
 s.banner(s.b,{action:"list"});
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"","refusals pinned nothing");
});
test("dedupe echoes to self; cooldown gates changes; clear works",()=>{
 const s=setup();s.join(s.a,s.b);
 s.banner(s.a,{action:"set",text:"Bell run"});
 const before=s.events.length;
 s.banner(s.a,{action:"set",text:"Bell run"}); // same line: self echo only
 assert.equal(s.events.length,before+1);
 assert.equal(s.events.at(-1).ws,s.a.ws);
 s.banner(s.a,{action:"set",text:"Other goal"});
 assert.equal(s.lastCode(s.a.ws),"party_banner_cooldown");
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"Bell run","cooldown broadcast nothing");
 s.advance(BANNER_COOLDOWN_MS);
 s.banner(s.a,{action:"clear"});
 assert.deepEqual(s.of(s.b.ws,"party_banner").at(-1),
  {type:"party_banner",text:"",by_name:"",announce:true});
 const afterClear=s.events.length;
 s.banner(s.a,{action:"clear"}); // clearing nothing dedupes, no cooldown error
 assert.equal(s.events.length,afterClear+1);
 assert.equal(s.events.at(-1).ws,s.a.ws);
});
test("mute/block and presence opt-out hide the banner silently",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.c.p.muted=new Set(["a"]);
 s.banner(s.a,{action:"set",text:"Quiet goal"});
 assert.equal(s.of(s.c.ws,"party_banner").at(-1).text,"","muted setter hidden");
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"Quiet goal","others still see it");
 s.c.p.muted.clear();s.c.p.blockedAccounts=new Set(["acct-a"]);
 s.banner(s.c,{action:"list"});
 assert.equal(s.of(s.c.ws,"party_banner").at(-1).text,"","blocked setter hidden on list");
 // Presence opt-out setter: self view only, no error reveals it.
 s.advance(BANNER_COOLDOWN_MS);
 s.a.p.showPresence=false;
 s.banner(s.a,{action:"set",text:"Hidden goal"});
 assert.equal(s.of(s.a.ws,"party_banner").at(-1).text,"Hidden goal","setter sees own banner");
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"","opted-out setter not shown");
 assert.equal(s.lastCode(s.a.ws),undefined,"no error reveals the opt-out");
 // Opting back in makes the same banner visible on the next sync/list.
 s.a.p.showPresence=true;
 s.banner(s.b,{action:"list"});
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"Hidden goal");
});
test("banner survives leader away seat; acting leader may re-pin",()=>{
 const s=setup();s.join(s.a,s.b);s.join(s.a,s.c);
 s.banner(s.a,{action:"set",text:"Hold the road"});
 s.parties.onDisconnect(s.a.ws,s.a.p); // grace seat held, Bob acts as leader
 s.banner(s.b,{action:"list"});
 assert.equal(s.of(s.b.ws,"party_banner").at(-1).text,"Hold the road");
 s.advance(BANNER_COOLDOWN_MS);
 s.banner(s.b,{action:"set",text:"Bob's road"});
 assert.equal(s.of(s.c.ws,"party_banner").at(-1).by_name,"Bob");
 s.parties.handle(s.c.ws,s.c.p,{type:"party_leave"});
 s.banner(s.c,{action:"list"});
 assert.equal(s.lastCode(s.c.ws),"party_banner_unavailable","left the party");
});
