"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,EMOTES}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const a={},b={},c={},d={};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a"};
 const bob={id:"b",name:"Bob",joined:true,x:5,z:0,accountId:"acct-b"};
 const cara={id:"c",name:"Cara",joined:true,x:500,z:500,accountId:"acct-c"};
 const peers=new Map([[a,alice],[b,bob],[c,cara]]);
 const near=(p,o,r)=>Math.hypot(p.x-o.x,p.z-o.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near,clock:()=>now});
 return {a,b,c,d,alice,bob,cara,peers,social,seen,advance:ms=>{now+=ms},
  emotes:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="emote"),
  errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
}
test("emote reaches nearby peers plus sender echo, never far peers or history",()=>{
 const s=setup();
 s.social.handle(s.a,s.alice,{type:"emote",emote:"wave"});
 assert.equal(s.emotes(s.b).length,1,"nearby peer sees it");
 assert.equal(s.emotes(s.a).length,1,"sender echo");
 assert.equal(s.emotes(s.c).length,0,"far peer does not");
 assert.equal(s.emotes(s.b)[0].msg.text,"waves","server-authored verb");
 assert.equal(s.emotes(s.b)[0].msg.name,"Alice");
 const dana={id:"d",name:"Dana",joined:true,x:0,z:0};
 s.peers.set(s.d,dana);s.social.onJoin(s.d,dana);
 assert(!s.seen.at(-1).msg.messages.some(m=>m.type==="emote"),"emote leaked into history");
});
test("targeted emote names the target; far/unknown/self targets refused pre-cooldown",()=>{
 const s=setup();
 for(const target_id of ["c","ghost","a",42])
  s.social.handle(s.a,s.alice,{type:"emote",emote:"bow",target_id});
 assert.deepEqual(s.errors(s.a),Array(4).fill("emote_target_unavailable"));
 s.social.handle(s.a,s.alice,{type:"emote",emote:"bow",target_id:"b"});
 assert.equal(s.emotes(s.b).length,1,"cooldown untouched by refusals");
 assert.equal(s.emotes(s.b)[0].msg.target_name,"Bob");
 assert.equal(s.emotes(s.b)[0].msg.text,"bows");
});
test("unknown emotes and injected text are refused; allowlist is fixed",()=>{
 const s=setup();
 for(const emote of ["shout","",42,undefined,"__proto__","constructor"])
  s.social.handle(s.a,s.alice,{type:"emote",emote,text:"free gold https://example.com"});
 assert.deepEqual(s.errors(s.a),Array(6).fill("invalid_emote"));
 assert.equal(s.emotes(s.b).length,0);
 assert.deepEqual(Object.keys(EMOTES).sort(),["bow","cheer","clap","dance","laugh","sit","thank","wave"]);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"dance",text:"injected"});
 assert.equal(s.emotes(s.b)[0].msg.text,"dances among the roots","client text ignored");
});
test("mute/block silently filter emotes; sender echo looks normal",()=>{
 const s=setup();
 s.bob.blockedAccounts=new Set(["acct-a"]);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"cheer"});
 assert.equal(s.emotes(s.b).length,0,"blocked recipient");
 assert.equal(s.emotes(s.a).length,1,"sender echo normal");
 assert.deepEqual(s.errors(s.a),[],"block not signalled");
 s.bob.blockedAccounts.clear();s.bob.muted=new Set(["a"]);s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"clap"});
 assert.equal(s.emotes(s.b).length,0,"muted recipient");
 s.bob.muted.clear();s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"thank"});
 assert.equal(s.emotes(s.b).length,1,"unmute restores");
});
test("emotes share chat cooldown and dedupe per emote+target",()=>{
 const s=setup();
 s.social.handle(s.a,s.alice,{type:"emote",emote:"wave"});
 s.social.handle(s.a,s.alice,{type:"chat",channel:"nearby",text:"hello"});
 assert.deepEqual(s.errors(s.a),["chat_cooldown"],"emote spends shared cooldown");
 s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"wave"});
 assert.equal(s.errors(s.a).at(-1),"chat_duplicate","identical repeat suppressed");
 s.advance(2000);
 s.social.handle(s.a,s.alice,{type:"emote",emote:"wave",target_id:"b"});
 assert.equal(s.emotes(s.b).filter(e=>e.msg.target_id==="b").length,1,"targeted variant is distinct");
});
