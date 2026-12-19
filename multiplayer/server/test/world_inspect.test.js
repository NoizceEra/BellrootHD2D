"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,INSPECT_COOLDOWN_MS}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,map,extra={})=>({id,name,joined:true,x:0,z:0,classId:"bellstaff",inst:{map},accountId:"acct-"+id,...extra});
 const alice=mk("a","Alice","chimecross",{partyId:"p1"});
 const bob=mk("b","Bob","chimecross",{x:5,trialProgress:{level:12},companion:"mossbell"});
 const cara=mk("c","Cara","cloudgrove",{partyId:"p1",trialProgress:{level:9999},companion:"bogus"});
 const dana=mk("d","Dana","chimecross",{x:3,showPresence:false});
 const erin=mk("e","Erin","fogwood"); // far, other instance, no party
 const finn=mk("f","Finn","chimecross",{x:4,homePhase:true});
 const everyone=new Map([alice,bob,cara,dana,erin,finn].map(p=>[{},p]));
 const peers=new Map([[...everyone][0],[...everyone][1],[...everyone][3],[...everyone][5]]);
 const lfgBoard=new Map([["b",{note:"bell run",expiresAt:now+60000}]]);
 const near=(a,b,r)=>Math.hypot(a.x-b.x,a.z-b.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,everyone,near,clock:()=>now,lfgBoard});
 const aws=[...everyone.keys()][0];
 return {alice,bob,cara,dana,erin,social,seen,aws,advance:ms=>{now+=ms},
  card:()=>seen.filter(e=>e.msg.type==="inspect").at(-1)?.msg,
  errors:()=>seen.filter(e=>e.msg.type==="error").map(e=>e.msg.code),
  inspect:id=>social.handle(aws,alice,{type:"inspect",target_id:id})};
}
test("nearby card: name/calling/level/region/companion/LFG, no coords/account/email, target not notified",()=>{
 const s=setup();s.inspect("b");
 const c=s.card();
 assert.equal(c.name,"Bob");assert.equal(c.class_id,"bellstaff");assert.equal(c.level,12);
 assert.equal(c.region,"chimecross");assert.equal(c.companion,"mossbell");
 assert.equal(c.looking_for_group,true);assert.equal(c.in_party,false);assert.equal(c.self,false);
 const raw=JSON.stringify(c);
 assert(!raw.includes("acct-")&&!raw.includes("@"),"no account ids or emails");
 assert(!("x" in c)&&!("z" in c)&&!("id" in c),"no coordinates or peer id");
 assert.equal(s.seen.length,1,"only requester receives the card");
});
test("party member inspectable at any distance; level clamped, bogus companion dropped",()=>{
 const s=setup();s.inspect("c");
 const c=s.card();
 assert.equal(c.name,"Cara");assert.equal(c.region,"cloudgrove");
 assert.equal(c.same_party,true);assert.equal(c.in_party,true);
 assert.equal(c.level,999);assert.equal(c.companion,"");
});
test("self inspect works even with hidden presence",()=>{
 const s=setup();s.alice.showPresence=false;s.inspect("a");
 assert.equal(s.card().self,true);assert.deepEqual(s.errors(),[]);
});
test("far/hidden/home/unknown/non-string all refuse generically, refusals spend no cooldown",()=>{
 const s=setup();
 for(const id of ["e","d","f","nope",42,null,undefined])s.inspect(id);
 assert.deepEqual(s.errors(),Array(7).fill("inspect_unavailable"));
 s.inspect("b");assert.equal(s.card().name,"Bob","refusals did not spend cooldown");
});
test("mute/block in either direction refuses silently",()=>{
 const s=setup();s.bob.blockedAccounts=new Set(["acct-a"]); // Bob blocked Alice
 s.inspect("b");assert.deepEqual(s.errors(),["inspect_unavailable"]);
 const t=setup();t.alice.muted=new Set(["b"]); // Alice muted Bob
 t.inspect("b");assert.deepEqual(t.errors(),["inspect_unavailable"]);
 const u=setup();u.alice.mutedAccounts=new Set(["acct-b"]);
 u.inspect("b");assert.deepEqual(u.errors(),["inspect_unavailable"]);
});
test("cooldown dedupes repeat inspects, then recovers",()=>{
 const s=setup();s.inspect("b");s.inspect("b");s.inspect("c");
 assert.deepEqual(s.errors(),["inspect_cooldown","inspect_cooldown"]);
 s.advance(INSPECT_COOLDOWN_MS);s.inspect("c");
 assert.equal(s.card().name,"Cara");
});
test("expired LFG listing does not show on card; unjoined target refused",()=>{
 const s=setup();s.advance(61000);s.inspect("b");
 assert.equal(s.card().looking_for_group,false);
 const t=setup();t.bob.joined=false;t.inspect("b");
 assert.deepEqual(t.errors(),["inspect_unavailable"]);
});
