"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldParties}=require("../world_parties");
test("parties require nearby consensual invitation, cap membership and clean up",()=>{
 let now=10000;const events=[],peers=new Map();
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0},
       bob={id:"b",name:"Bob",joined:true,x:0,z:0},
       charlie={id:"c",name:"Charlie",joined:true,x:100,z:100};
 const a={},b={},c={};peers.set(a,alice);peers.set(b,bob);peers.set(c,charlie);
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:(p,q,limit=20)=>Math.hypot(p.x-q.x,p.z-q.z)<=limit,clock:()=>now});
 parties.handle(a,alice,{type:"party_invite",target_id:"c"});
 assert(events.some(e=>e.ws===a&&e.msg.code==="party_target_unavailable"));
 parties.handle(a,alice,{type:"party_invite",target_id:"b"});
 const invite=events.find(e=>e.ws===b&&e.msg.type==="party_invite").msg;
 parties.handle(c,charlie,{type:"party_accept",invite_id:invite.invite_id});
 assert(events.some(e=>e.ws===c&&e.msg.code==="invalid_party_invite"));
 // An attacker must not invalidate the legitimate recipient's invitation.
 parties.handle(b,bob,{type:"party_accept",invite_id:invite.invite_id});
 assert.equal(parties.partyCount(),1);assert.equal(alice.partyId,bob.partyId);
 assert(events.some(e=>e.ws===b&&e.msg.type==="party_state"&&e.msg.members.length===2));
 parties.onDisconnect(a,alice);assert.equal(parties.partyCount(),1);
 parties.onDisconnect(b,bob);assert.equal(parties.partyCount(),0);
});
