"use strict";
// Party-invite anti-grief, mirroring world_duel.js / trade invites:
// mute/block/hidden presence in either direction refuses generically
// with nothing sent to the target, accept re-validates the filter, and
// a declined invite rests the pair for DECLINE_COOLDOWN_MS so decline
// cannot be answered with re-spam every 3s.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties,DECLINE_COOLDOWN_MS}=require("../world_parties");
function setup(){
 let now=100000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0,
  accountId:"acct-"+id,muted:new Set(),blockedAccounts:new Set(),
  mutedAccounts:new Set(),showPresence:true};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),
  near:()=>true,clock:()=>now});
 const invitesTo=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="party_invite");
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 return {a,b,c,parties,invitesTo,lastCode,advance:ms=>{now+=ms}};
}
test("muted/blocked/hidden either direction: generic refusal, target hears nothing",()=>{
 for(const mutate of [
  s=>s.b.p.muted.add("a"),                    // recipient session-muted inviter
  s=>{s.b.p.blockedIds=new Set(["a"])},       // recipient session block shield (blockedIds only)
  s=>{s.a.p.blockedIds=new Set(["b"])},       // inviter session block shield
  s=>s.b.p.mutedAccounts.add("acct-a"),       // recipient durable-muted inviter
  s=>s.b.p.blockedAccounts.add("acct-a"),     // recipient blocked inviter (cached)
  s=>s.a.p.muted.add("b"),                    // inviter muted recipient
  s=>s.a.p.mutedAccounts.add("acct-b"),       // inviter durable-muted recipient
  s=>s.a.p.blockedAccounts.add("acct-b"),     // inviter blocked recipient (cached)
  s=>{s.b.p.showPresence=false},              // recipient hidden presence
  s=>{s.a.p.showPresence=false},              // inviter hidden presence
 ]){
  const s=setup();mutate(s);
  s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
  assert.equal(s.lastCode(s.a.ws),"party_target_unavailable");
  assert.equal(s.invitesTo(s.b.ws).length,0,"target never notified");
  // Refusal spends no invite cooldown.
  assert(!s.a.p.lastPartyInvite,"refusal must not consume the cooldown");
 }
});
test("declined invite rests the pair both directions, then re-invite works",()=>{
 const s=setup();
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
 s.parties.handle(s.b.ws,s.b.p,{type:"party_decline",
  invite_id:s.invitesTo(s.b.ws)[0].msg.invite_id});
 s.advance(3000);
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
 assert.equal(s.lastCode(s.a.ws),"party_invite_cooldown");
 assert.equal(s.invitesTo(s.b.ws).length,1,"no fresh invite delivered");
 s.advance(3000);
 s.parties.handle(s.b.ws,s.b.p,{type:"party_invite",target_id:"a"});
 assert.equal(s.lastCode(s.b.ws),"party_invite_cooldown","reverse rests too");
 assert.equal(s.invitesTo(s.a.ws).length,0);
 // Other pairs unaffected; the freed slot serves them at once.
 s.advance(3000);
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"c"});
 assert.equal(s.invitesTo(s.c.ws).length,1);
 s.advance(DECLINE_COOLDOWN_MS);
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
 assert.equal(s.invitesTo(s.b.ws).length,2,"invite allowed after rest");
});
test("accept re-validates mute/hidden that landed after the invite",()=>{
 for(const mutate of [
  s=>s.b.p.muted.add("a"),
  s=>{s.b.p.blockedIds=new Set(["a"])},
  s=>{s.a.p.showPresence=false},
  s=>s.a.p.blockedAccounts.add("acct-b"),
 ]){
  const s=setup();
  s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
  const id=s.invitesTo(s.b.ws)[0].msg.invite_id;
  mutate(s);
  s.parties.handle(s.b.ws,s.b.p,{type:"party_accept",invite_id:id});
  assert.equal(s.lastCode(s.b.ws),"invalid_party_invite");
  assert.equal(s.parties.partyCount(),0,"no party formed");
  assert(!s.a.p.partyId&&!s.b.p.partyId);
 }
});
test("expired decline and foreign decline set no rest",()=>{
 const s=setup();
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
 const id=s.invitesTo(s.b.ws)[0].msg.invite_id;
 s.parties.handle(s.c.ws,s.c.p,{type:"party_decline",invite_id:id});
 assert.equal(s.lastCode(s.c.ws),"invalid_party_invite");
 s.advance(31000); // invite TTL passes
 s.parties.handle(s.b.ws,s.b.p,{type:"party_decline",invite_id:id});
 assert.equal(s.lastCode(s.b.ws),"invalid_party_invite");
 s.parties.handle(s.a.ws,s.a.p,{type:"party_invite",target_id:"b"});
 assert.equal(s.invitesTo(s.b.ws).length,2,"no rest from stale declines");
});
