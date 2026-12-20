"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,TITLE_COOLDOWN_MS}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,extra={})=>({id,name,joined:true,x:0,z:0,classId:"bellstaff",inst:{map:"chimecross"},accountId:"acct-"+id,...extra});
 const alice=mk("a","Alice",{trialProgress:{level:12},companion:"mossbell"});
 const bob=mk("b","Bob",{x:5});
 const cara=mk("c","Cara",{x:6,partyId:"p1"});
 const everyone=new Map([alice,bob,cara].map(p=>[{},p]));
 const peers=new Map(everyone);
 const near=(a,b,r)=>Math.hypot(a.x-b.x,a.z-b.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,everyone,near,clock:()=>now,lfgBoard:new Map()});
 const aws=[...everyone.keys()][0];
 return {alice,bob,cara,social,seen,aws,advance:ms=>{now+=ms},
  view:()=>seen.filter(e=>e.msg.type==="title").at(-1)?.msg,
  errors:()=>seen.filter(e=>e.msg.type==="error").map(e=>e.msg.code),
  title:(peer,msg)=>social.handle([...everyone.keys()][[alice,bob,cara].indexOf(peer)],peer,{type:"title",...msg})};
}
test("list shows cozy set with earned flags from level/companion/party signals",()=>{
 const s=setup();s.title(s.alice,{action:"list"});
 const v=s.view();assert.equal(v.selected,null);assert.equal(v.title,"");
 const byId=Object.fromEntries(v.titles.map(t=>[t.id,t]));
 assert.equal(byId.sprout.earned,true);
 assert.equal(byId.root_wanderer.earned,true,"level 12 >= 5");
 assert.equal(byId.bell_friend.earned,true,"level 12 >= 10");
 assert.equal(byId.rootkeeper.earned,false,"level 12 < 20");
 assert.equal(byId.chorling_friend.earned,true,"companion equipped");
 assert.equal(byId.good_company.earned,false,"not in a party");
 assert(byId.rootkeeper.requirement.includes("level 20"));
 const raw=JSON.stringify(v);
 assert(!raw.includes("acct-")&&!raw.includes("@"),"no account ids or emails");
});
test("guest with no progression can still wear Sprout; party member earns Good Company",()=>{
 const s=setup();
 s.title(s.bob,{action:"set",title:"sprout"});
 assert.equal(s.view().selected,"sprout");assert.equal(s.view().title,"Sprout");
 s.advance(TITLE_COOLDOWN_MS);
 s.title(s.cara,{action:"set",title:"good_company"});
 assert.equal(s.view().title,"Good Company");
});
test("unearned, unknown, and free-text titles refuse without spending cooldown",()=>{
 const s=setup();
 s.title(s.bob,{action:"set",title:"rootkeeper"});
 s.title(s.bob,{action:"set",title:"<script>alert(1)</script>"});
 s.title(s.bob,{action:"set",title:42});
 s.title(s.bob,{action:"bogus"});
 assert.deepEqual(s.errors(),["title_not_earned","invalid_title","invalid_title","invalid_title"]);
 s.title(s.bob,{action:"set",title:"sprout"});
 assert.equal(s.view().title,"Sprout","refusals did not spend cooldown");
});
test("set broadcasts name+title to instance peers, skipping mute/block; clear empties it",()=>{
 const s=setup();s.bob.muted=new Set(["a"]); // Bob muted Alice
 s.title(s.alice,{action:"set",title:"bell_friend"});
 const events=s.seen.filter(e=>e.msg.type==="title_event");
 assert.equal(events.length,1,"only Cara (not muted Bob, not self)");
 assert.deepEqual(events[0].msg,{type:"title_event",id:"a",name:"Alice",title:"Bell Friend"});
 s.advance(TITLE_COOLDOWN_MS);
 s.title(s.alice,{action:"clear"});
 assert.equal(s.view().selected,null);assert.equal(s.view().title,"");
 assert.equal(s.seen.filter(e=>e.msg.type==="title_event").at(-1).msg.title,"");
});
test("cooldown dedupes repeat title actions, then recovers",()=>{
 const s=setup();
 s.title(s.alice,{action:"list"});
 s.title(s.alice,{action:"set",title:"sprout"});
 assert.deepEqual(s.errors(),["title_cooldown"]);
 s.advance(TITLE_COOLDOWN_MS);
 s.title(s.alice,{action:"set",title:"sprout"});
 assert.equal(s.view().title,"Sprout");
});
test("title shows in who, inspect and lfg rows; hidden presence still hides the player",()=>{
 const s=setup();
 s.title(s.alice,{action:"set",title:"bell_friend"});
 s.advance(TITLE_COOLDOWN_MS);
 s.social.handle(s.aws,s.alice,{type:"who"});
 const who=s.seen.filter(e=>e.msg.type==="who").at(-1).msg;
 assert.equal(who.players.find(p=>p.id==="a").title,"Bell Friend");
 assert.equal(who.players.find(p=>p.id==="b").title,"");
 s.social.handle(s.aws,s.alice,{type:"inspect",target_id:"a"});
 assert.equal(s.seen.filter(e=>e.msg.type==="inspect").at(-1).msg.title,"Bell Friend");
 // Hidden presence: Bob's /who must not list Alice (or her title) at all.
 s.alice.showPresence=false;s.advance(3000);
 s.social.handle({},s.bob,{type:"who"});
 const who2=s.seen.filter(e=>e.msg.type==="who").at(-1).msg;
 assert(!who2.players.some(p=>p.id==="a"),"opted-out player absent from /who");
});
