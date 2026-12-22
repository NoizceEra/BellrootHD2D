"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const a={},b={},c={};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a"};
 const bob={id:"b",name:"Bob",joined:true,x:500,z:500,accountId:"acct-b"};
 const cara={id:"c",name:"Cara",joined:true,x:0,z:0,accountId:"acct-c"};
 const peers=new Map([[a,alice],[b,bob],[c,cara]]);
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near:()=>false,clock:()=>now});
 return {a,b,c,alice,bob,cara,peers,social,seen,advance:ms=>{now+=ms},
  whispers:(ws,text)=>seen.filter(e=>e.ws===ws&&e.msg.type==="chat"&&e.msg.channel==="whisper"&&(!text||e.msg.text===text)),
  errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
}
test("whisper reaches only the target (any distance) plus sender echo, never history",()=>{
 const s=setup();
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"meet at the roots"});
 assert.equal(s.whispers(s.b,"meet at the roots").length,1);
 assert.equal(s.whispers(s.a,"meet at the roots").length,1,"sender echo");
 assert.equal(s.whispers(s.c).length,0,"bystander hears nothing");
 const ev=s.whispers(s.b)[0].msg;
 assert.equal(ev.name,"Alice");assert.equal(ev.target_id,"b");assert.equal(ev.target_name,"Bob");
 const d={},dana={id:"d",name:"Dana",joined:true};
 s.peers.set(d,dana);s.social.onJoin(d,dana);
 assert(!s.seen.at(-1).msg.messages.some(m=>m.channel==="whisper"),"whisper leaked into history");
});
test("offline, unknown, self and malformed targets are refused without spending cooldown",()=>{
 const s=setup();
 for(const target_id of ["ghost","a",undefined,42])
  s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id,text:"anyone there?"});
 assert.deepEqual(s.errors(s.a),Array(4).fill("whisper_unavailable"));
 // Cooldown untouched: a real whisper immediately after still lands.
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"still here"});
 assert.equal(s.whispers(s.b,"still here").length,1);
});
test("mute and block silently swallow whispers; sender is never signalled",()=>{
 const s=setup();
 s.bob.blockedAccounts=new Set(["acct-a"]);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"blocked line"});
 assert.equal(s.whispers(s.b).length,0,"blocked recipient received whisper");
 assert.equal(s.whispers(s.a,"blocked line").length,1,"sender echo looks normal");
 assert.deepEqual(s.errors(s.a),[],"block must not be signalled");
 s.advance(2000);
 s.cara.muted=new Set(["a"]);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"c",text:"muted line"});
 assert.equal(s.whispers(s.c).length,0,"muted recipient received whisper");
 assert.equal(s.whispers(s.a,"muted line").length,1);
 // Unblock restores delivery.
 s.bob.blockedAccounts.clear();s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"welcome back"});
 assert.equal(s.whispers(s.b,"welcome back").length,1);
});
test("whisper shares the chat cooldown and dedupes per recipient",()=>{
 const s=setup();
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"same line"});
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"c",text:"same line"});
 assert.deepEqual(s.errors(s.a),["chat_cooldown"],"burst whisper rate-limited");
 s.advance(2000);
 // Same line to a different person is legal; repeat to Bob is suppressed.
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"c",text:"same line"});
 assert.equal(s.whispers(s.c,"same line").length,1);
 s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"Same line!"});
 assert.equal(s.errors(s.a).at(-1),"chat_duplicate");
 assert.equal(s.whispers(s.b,"same line").length,1,"duplicate not redelivered");
 // Sanitizer applies to whispers too (links refused).
 s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"see https://example.com"});
 assert.equal(s.errors(s.a).at(-1),"invalid_chat");
});
test("hidden presence refuses generically either direction; same party exempt",()=>{
 const s=setup();
 // Hidden target: indistinguishable from offline, nothing delivered
 // or echoed, and neither cooldown nor dedupe is spent.
 s.bob.showPresence=false;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"are you on?"});
 assert.deepEqual(s.errors(s.a),["whisper_unavailable"]);
 assert.equal(s.whispers(s.b).length,0,"hidden target received whisper");
 assert.equal(s.whispers(s.a).length,0,"no echo confirming the target");
 s.bob.showPresence=true;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"are you on?"});
 assert.equal(s.whispers(s.b,"are you on?").length,1,"refusal spent no cooldown/dedupe");
 // Hidden sender: no self-disclosure into an unreplyable line.
 s.advance(2000);s.alice.showPresence=false;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"secret hello"});
 assert.equal(s.errors(s.a).at(-1),"whisper_unavailable");
 assert.equal(s.whispers(s.b,"secret hello").length,0,"hidden sender disclosed");
 // Same party already shares presence via roster/party chat.
 s.alice.partyId="p1";s.bob.partyId="p1";s.bob.showPresence=false;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"party line"});
 assert.equal(s.whispers(s.b,"party line").length,1,"same-party whisper lands");
 // Leaving the party restores the generic refusal.
 s.advance(2000);s.bob.partyId=null;
 s.social.handle(s.a,s.alice,{type:"chat",channel:"whisper",target_id:"b",text:"still there?"});
 assert.equal(s.errors(s.a).at(-1),"whisper_unavailable");
 assert.equal(s.whispers(s.b,"still there?").length,0);
});
