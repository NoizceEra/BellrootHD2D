"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,WHO_CAP}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,map,extra={})=>({id,name,joined:true,x:0,z:0,classId:"bellstaff",inst:{map},accountId:"acct-"+id,...extra});
 const alice=mk("a","Alice","chimecross"),bob=mk("b","Bob","cloudgrove",{partyId:"p1"}),
  cara=mk("c","Cara","chimecross"),dana=mk("d","Dana","fogwood",{showPresence:false}),
  erin=mk("e","Erin","fogwood"),finn=mk("f","Finn","fogwood"),ghost=mk("g","Ghost","fogwood",{joined:false}),
  homey=mk("h","Homey","chimecross",{homePhase:true});
 const everyone=new Map([alice,bob,cara,dana,erin,finn,ghost,homey].map(p=>[{},p]));
 const peers=new Map([[...everyone][0],[...everyone][2]]); // Alice+Cara instance only
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,everyone,near:()=>false,clock:()=>now});
 const aws=[...everyone.keys()][0];
 return {alice,bob,cara,dana,erin,finn,everyone,social,seen,aws,advance:ms=>{now+=ms},
  who:()=>seen.filter(e=>e.msg.type==="who").at(-1)?.msg,
  errors:()=>seen.filter(e=>e.msg.type==="error").map(e=>e.msg.code)};
}
test("who lists server-wide with region/class/party/self, no coords or account ids",()=>{
 const s=setup();s.social.handle(s.aws,s.alice,{type:"who"});
 const w=s.who();assert.equal(w.total,5);assert.equal(w.truncated,false);
 const names=w.players.map(p=>p.name);
 assert(names.includes("Bob"),"cross-region player listed");
 assert(!names.includes("Dana"),"presence opt-out hidden");
 assert(!names.includes("Ghost")&&!names.includes("Homey"),"unjoined/home hidden");
 assert.equal(w.players[0].name,"Alice");assert.equal(w.players[0].self,true);
 const bob=w.players.find(p=>p.name==="Bob");
 assert.equal(bob.region,"cloudgrove");assert.equal(bob.in_party,true);assert.equal(bob.class_id,"bellstaff");
 assert(!JSON.stringify(w).includes("acct-"),"account ids never sent");
 assert(!("x" in bob)&&!("z" in bob),"no coordinates");
});
test("mute/block in either direction hides silently; self always visible",()=>{
 const s=setup();
 s.bob.blockedAccounts=new Set(["acct-a"]); // Bob blocked Alice
 s.alice.muted=new Set(["c"]); // Alice muted Cara
 s.alice.showPresence=false; // opted out, still sees self
 s.social.handle(s.aws,s.alice,{type:"who"});
 const names=s.who().players.map(p=>p.name);
 assert(!names.includes("Bob")&&!names.includes("Cara"),"filtered both directions");
 assert(names.includes("Alice")&&names.includes("Erin"));
 assert.deepEqual(s.errors(),[],"no signal");
});
test("filter matches name or region, injection refused, cooldown enforced",()=>{
 const s=setup();
 s.social.handle(s.aws,s.alice,{type:"who",filter:"fogwood"});
 assert.deepEqual(s.who().players.map(p=>p.name).sort(),["Erin","Finn"]);
 s.social.handle(s.aws,s.alice,{type:"who"});
 assert.deepEqual(s.errors(),["who_cooldown"]);
 s.advance(2000);
 for(const filter of ["<script>","a".repeat(21),42,{}])
  s.social.handle(s.aws,s.alice,{type:"who",filter});
 assert.deepEqual(s.errors().slice(1),Array(4).fill("invalid_who"));
 s.social.handle(s.aws,s.alice,{type:"who",filter:"bob"});
 assert.deepEqual(s.who().players.map(p=>p.name),["Bob"],"refusals did not spend cooldown");
});
test("list is capped with total + truncated flag",()=>{
 const s=setup();
 for(let i=0;i<WHO_CAP+10;i++){const p={id:"x"+i,name:"Extra"+i,joined:true,classId:"bellstaff",inst:{map:"chimecross"}};s.everyone.set({},p)}
 s.social.handle(s.aws,s.alice,{type:"who"});
 assert.equal(s.who().players.length,WHO_CAP);
 assert.equal(s.who().total,WHO_CAP+15);assert.equal(s.who().truncated,true);
});
test("whisper reaches a who-listed player in another instance",()=>{
 const s=setup();
 s.social.handle(s.aws,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"across the roots"});
 const delivered=s.seen.filter(e=>e.msg.type==="chat"&&e.msg.channel==="whisper");
 assert.equal(delivered.length,2,"sender echo + cross-instance recipient");
});
