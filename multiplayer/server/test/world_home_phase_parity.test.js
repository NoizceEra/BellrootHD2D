"use strict";
// Home-phase parity for spatial surfaces: a peer in the async home
// "entering" window still sits in inst.peers at the cottage-door coords
// (home-inside peers leave the instance entirely via hideForHome).
// Nearby chat, emotes and duel challenges must not reach them there,
// matching world chat / who / inspect, which already skip homePhase.
// Whisper also refuses: inside a cottage the recipient cannot reply,
// mute or report, so home is do-not-disturb and mail is the async
// route. Dungeon-locked peers stay whisper-reachable (coordination).
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial}=require("../world_social");
const {createWorldDuel}=require("../world_duel");
function setup(){
 let now=100000;const seen=[],peers=new Map();
 const mk=(id,name,extra={})=>{const p={id,name,joined:true,x:0,z:0,accountId:"acct-"+id,...extra};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob",{x:2,homePhase:"entering"}),c=mk("c","Cara",{x:3});
 const near=(p,q,r)=>Math.hypot(p.x-q.x,p.z-q.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near,clock:()=>now});
 const duel=createWorldDuel({peers,send:(ws,msg)=>seen.push({ws,msg}),near,clock:()=>now});
 return {a,b,c,social,duel,seen,advance:ms=>{now+=ms},
  of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
  codes:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
}
test("nearby chat, emotes and whisper skip the home-entering peer",()=>{
 const s=setup();
 s.social.handle(s.a.ws,s.a.p,{type:"chat",channel:"nearby",text:"at the door?"});
 assert.equal(s.of(s.c.ws,"chat").length,1,"present bystander hears nearby");
 assert.equal(s.of(s.b.ws,"chat").length,0,"home-entering peer hears no nearby");
 s.advance(2000);
 s.social.handle(s.a.ws,s.a.p,{type:"emote",emote:"wave"});
 assert.equal(s.of(s.c.ws,"emote").length,1,"present bystander sees emote");
 assert.equal(s.of(s.b.ws,"emote").length,0,"home-entering peer sees no emote");
 // Targeted emote at the entering peer is refused generically, free.
 s.advance(2000);
 s.social.handle(s.a.ws,s.a.p,{type:"emote",emote:"wave",target_id:"b"});
 assert.deepEqual(s.codes(s.a.ws),["emote_target_unavailable"]);
 // Whisper refuses generically like offline (no delivery, no echo,
 // no cooldown spent): home is do-not-disturb, mail reaches home async.
 s.social.handle(s.a.ws,s.a.p,{type:"chat",channel:"whisper",target_id:"b",text:"inside soon?"});
 assert.equal(s.of(s.b.ws,"chat").filter(m=>m.channel==="whisper").length,0,
  "whisper must not land inside the cottage phase");
 assert.deepEqual(s.codes(s.a.ws),["emote_target_unavailable","whisper_unavailable"]);
 // Once homePhase clears, surfaces reach them again. Whisper first:
 // the refusal spent no cooldown, so it lands without waiting.
 s.b.p.homePhase=null;
 s.social.handle(s.a.ws,s.a.p,{type:"chat",channel:"whisper",target_id:"b",text:"welcome back"});
 assert.equal(s.of(s.b.ws,"chat").filter(m=>m.channel==="whisper").length,1,
  "whisper reaches peer again after homePhase clears");
 s.advance(2000);
 s.social.handle(s.a.ws,s.a.p,{type:"chat",channel:"nearby",text:"back outside"});
 assert.equal(s.of(s.b.ws,"chat").filter(m=>m.channel==="nearby").length,1,
  "nearby reaches peer again after homePhase clears");
});
test("dungeon-locked (not in overworld) peer still receives whisper",()=>{
 const seen=[],peers=new Map();
 const mk=(id,name)=>{const p={id,name,joined:true,x:0,z:0,accountId:"acct-"+id};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob");
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,
  near:()=>true,inOverworld:p=>p.id!=="b",clock:()=>100000});
 social.handle(a.ws,a.p,{type:"chat",channel:"whisper",target_id:"b",text:"attune now"});
 assert.equal(seen.filter(e=>e.ws===b.ws&&e.msg.channel==="whisper").length,1,
  "dungeon coordination whisper unchanged");
});
test("duel challenge/accept refuse home-phase peers; live duel ends on home entry",()=>{
 const s=setup();
 s.duel.handle(s.a.ws,s.a.p,{type:"duel",action:"challenge",target_id:"b"});
 assert.deepEqual(s.codes(s.a.ws),["duel_unavailable"],"generic refusal, no probe signal");
 assert.equal(s.of(s.b.ws,"duel_challenge").length,0,"entering peer never notified");
 // Challenge issued while present, target starts entering before accept.
 s.b.p.homePhase=null;
 s.duel.handle(s.a.ws,s.a.p,{type:"duel",action:"challenge",target_id:"b"});
 const pending=s.of(s.b.ws,"duel_challenge").at(-1);
 assert(pending,"challenge lands while present");
 s.b.p.homePhase="entering";
 s.duel.handle(s.b.ws,s.b.p,{type:"duel",action:"accept",challenge_id:pending.challenge_id});
 assert.equal(s.of(s.a.ws,"duel_started").length,0,"accept refused while entering");
 assert.equal(s.duel.duelCount(),0);
 // Live duel ends cleanly if a duelist starts entering a home.
 const t=setup();t.b.p.homePhase=null;
 t.duel.handle(t.a.ws,t.a.p,{type:"duel",action:"challenge",target_id:"b"});
 const p2=t.of(t.b.ws,"duel_challenge").at(-1);
 t.duel.handle(t.b.ws,t.b.p,{type:"duel",action:"accept",challenge_id:p2.challenge_id});
 assert.equal(t.duel.duelCount(),1,"duel started");
 t.b.p.homePhase="entering";t.duel.tick();
 assert.equal(t.duel.duelCount(),0,"duel ended on home entry");
 assert.equal(t.of(t.a.ws,"duel_ended").at(-1).reason,"left");
});
