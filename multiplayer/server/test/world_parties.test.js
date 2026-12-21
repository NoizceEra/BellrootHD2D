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
 // Abnormal disconnects hold grace seats; the party dissolves only when
 // the last held seat expires.
 parties.onDisconnect(a,alice);assert.equal(parties.partyCount(),1);
 parties.onDisconnect(b,bob);assert.equal(parties.partyCount(),1);
 now+=120001;parties.tick();assert.equal(parties.partyCount(),0);
});
test("party invites dedupe per target and cap at open party slots",()=>{
 let now=100000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d"),e=mk("e");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const invitesTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite");
 const lastCode=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="error").at(-1)?.msg.code;
 // Re-inviting the same target while one is pending mints nothing new,
 // does not re-notify the target, and the original invite still accepts.
 parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 const original=invitesTo(b.ws)[0].msg;
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 assert.equal(lastCode(a.ws),"party_invite_cooldown");
 assert.equal(invitesTo(b.ws).length,1);
 parties.handle(b.ws,b.p,{type:"party_accept",invite_id:original.invite_id});
 assert.equal(a.p.partyId,b.p.partyId);
 // Party of 2 has 2 open slots: two pending invites pass, a third is busy
 // and does not consume the invite cooldown.
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"c"});
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"d"});
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"e"});
 assert.equal(lastCode(a.ws),"party_invites_busy");
 assert.equal(invitesTo(e.ws).length,0);
 // After the pending invites expire, inviting works again immediately
 // (the busy rejection above left lastPartyInvite untouched).
 now+=30001;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"e"});
 assert.equal(invitesTo(e.ws).length,1);
 // Solo inviter: at most 3 pending (MAX_MEMBERS-1), 4th distinct is busy.
 const solo=mk("s"),t1=mk("t1"),t2=mk("t2"),t3=mk("t3"),t4=mk("t4");
 for(const t of [t1,t2,t3]){now+=3000;parties.handle(solo.ws,solo.p,{type:"party_invite",target_id:t.p.id})}
 now+=3000;parties.handle(solo.ws,solo.p,{type:"party_invite",target_id:"t4"});
 assert.equal(lastCode(solo.ws),"party_invites_busy");
 assert.equal(invitesTo(t4.ws).length,0);
});
test("dead invites are purged on disconnect/accept and stale partyId recovers",()=>{
 let now=200000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const invitesTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite");
 // Target disconnects (or switches character) with a pending invite: the
 // invite dies with them, so after rejoin the inviter is not dedupe-blocked.
 parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 assert.equal(invitesTo(b.ws).length,1);
 parties.onDisconnect(b.ws,b.p);
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 assert.equal(invitesTo(b.ws).length,2);
 // A competing invite to the same target is purged when they accept one:
 // after they leave, the other inviter can invite again immediately
 // instead of waiting out the dead invite's TTL.
 parties.handle(c.ws,c.p,{type:"party_invite",target_id:"b"});
 parties.handle(b.ws,b.p,{type:"party_accept",invite_id:invitesTo(b.ws)[1].msg.invite_id});
 assert.equal(a.p.partyId,b.p.partyId);
 parties.handle(b.ws,b.p,{type:"party_leave"});
 now+=3000;parties.handle(c.ws,c.p,{type:"party_invite",target_id:"b"});
 assert.equal(invitesTo(b.ws).length,4);
 // Source disconnect frees its open-slot invite budget at once.
 const solo=mk("s"),t1=mk("t1"),t2=mk("t2"),t3=mk("t3");
 for(const t of [t1,t2,t3]){now+=3000;parties.handle(solo.ws,solo.p,{type:"party_invite",target_id:t.p.id})}
 parties.onDisconnect(solo.ws,solo.p);
 now+=3000;parties.handle(solo.ws,solo.p,{type:"party_invite",target_id:"d"});
 assert.equal(invitesTo(d.ws).length,1);
 // Stale partyId (no live party) does not wedge invite/leave/accept.
 d.p.partyId="gone";
 parties.handle(d.ws,d.p,{type:"party_leave"});
 assert.equal(d.p.partyId,null);
 assert(events.some(e=>e.ws===d.ws&&e.msg.type==="party_left"));
 d.p.partyId="gone";
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"d"});
 const inv=invitesTo(d.ws).at(-1).msg;
 parties.handle(d.ws,d.p,{type:"party_accept",invite_id:inv.invite_id});
 assert.equal(a.p.partyId,d.p.partyId);
});

test("reconnect grace holds seat, acting leader invites, restore reclaims",()=>{
 let now=400000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d"),e=mk("e");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const inviteTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite").at(-1).msg;
 const lastState=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_state").at(-1).msg;
 const join=(from,to)=>{now+=3000;parties.handle(from.ws,from.p,{type:"party_invite",target_id:to.p.id});
  parties.handle(to.ws,to.p,{type:"party_accept",invite_id:inviteTo(to.ws).invite_id})};
 join(a,b);join(a,c);
 // Leader drops abnormally: seat held, roster shows them away, the first
 // online member acts as leader and can still invite.
 peers.delete(a.ws);parties.onDisconnect(a.ws,a.p);
 assert.equal(parties.partyCount(),1);
 assert.deepEqual(lastState(b.ws).members.map(m=>[m.id,m.online]),[["a",false],["b",true],["c",true]]);
 assert.equal(lastState(b.ws).leader,"b");
 assert.equal(parties.memberPeers(b.p).length,2);
 join(b,d);
 // Held seat counts toward the cap: party is full at 3 online + 1 away.
 now+=3000;parties.handle(b.ws,b.p,{type:"party_invite",target_id:"e"});
 assert.equal(events.filter(ev=>ev.ws===b.ws&&ev.msg.type==="error").at(-1).msg.code,"party_full");
 // Reconnect with the same identity reclaims the seat and leadership.
 const a2={id:"a",name:"A",joined:true,x:0,z:0},a2ws={};peers.set(a2ws,a2);
 assert.ok(parties.heldSeatFor("a"));
 assert.ok(parties.restore(a2ws,a2));
 assert.equal(a2.partyId,b.p.partyId);
 assert.equal(lastState(b.ws).leader,"a");
 assert.deepEqual(lastState(b.ws).members.map(m=>m.online),[true,true,true,true]);
 assert.equal(parties.restore(a2ws,a2),null);
});
test("grace expiry promotes leader; clean leave and no-grace create no seat",()=>{
 let now=600000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const inviteTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite").at(-1).msg;
 const lastState=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_state").at(-1).msg;
 const join=(from,to)=>{now+=3000;parties.handle(from.ws,from.p,{type:"party_invite",target_id:to.p.id});
  parties.handle(to.ws,to.p,{type:"party_accept",invite_id:inviteTo(to.ws).invite_id})};
 join(a,b);join(a,c);
 peers.delete(a.ws);parties.onDisconnect(a.ws,a.p);
 now+=120001;parties.tick();
 assert.equal(parties.heldSeatFor("a"),null);
 assert.deepEqual(lastState(b.ws).members.map(m=>m.id),["b","c"]);
 assert.equal(lastState(b.ws).leader,"b");
 // Explicit leave: no seat to reclaim.
 parties.handle(c.ws,c.p,{type:"party_leave"});
 assert.equal(parties.heldSeatFor("c"),null);
 // Clean close (grace:false): no seat either, solo party dissolves.
 peers.delete(b.ws);parties.onDisconnect(b.ws,b.p,{grace:false});
 assert.equal(parties.partyCount(),0);
 assert.equal(parties.heldSeatFor("b"),null);
});

test("party kick is leader-only, notifies the kicked peer and updates roster",()=>{
 let now=800000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const inviteTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite").at(-1).msg;
 const lastState=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_state").at(-1).msg;
 const lastCode=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="error").at(-1)?.msg.code;
 const join=(from,to)=>{now+=3000;parties.handle(from.ws,from.p,{type:"party_invite",target_id:to.p.id});
  parties.handle(to.ws,to.p,{type:"party_accept",invite_id:inviteTo(to.ws).invite_id})};
 join(a,b);join(a,c);
 // Non-leader, self-kick and non-member target all refuse identically.
 parties.handle(b.ws,b.p,{type:"party_kick",target_id:"c"});
 assert.equal(lastCode(b.ws),"party_kick_unavailable");
 parties.handle(a.ws,a.p,{type:"party_kick",target_id:"a"});
 assert.equal(lastCode(a.ws),"party_kick_unavailable");
 parties.handle(a.ws,a.p,{type:"party_kick",target_id:"d"});
 assert.equal(lastCode(a.ws),"party_kick_unavailable");
 parties.handle(d.ws,d.p,{type:"party_kick",target_id:"b"});
 assert.equal(lastCode(d.ws),"party_kick_unavailable");
 assert.deepEqual(lastState(a.ws).members.map(m=>m.id),["a","b","c"]);
 // Leader kick: kicked peer is told, detached, and the roster updates.
 parties.handle(a.ws,a.p,{type:"party_kick",target_id:"b"});
 const kicked=events.find(ev=>ev.ws===b.ws&&ev.msg.type==="party_kicked");
 assert.ok(kicked);assert.equal(kicked.msg.by,"a");assert.equal(kicked.msg.name,"A");
 assert.equal(b.p.partyId,null);
 assert.deepEqual(lastState(a.ws).members.map(m=>m.id),["a","c"]);
 assert.deepEqual(lastState(c.ws).members.map(m=>m.id),["a","c"]);
 assert.equal(events.filter(ev=>ev.ws===a.ws&&ev.msg.type==="party_kick_sent").at(-1).msg.name,"B");
 // A kicked peer can be re-invited and rejoin normally.
 join(a,b);assert.equal(b.p.partyId,a.p.partyId);
 assert.deepEqual(lastState(a.ws).members.map(m=>m.id),["a","c","b"]);
});
test("acting leader kicks; kicking an away seat drops it for good",()=>{
 let now=1000000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const inviteTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite").at(-1).msg;
 const lastState=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_state").at(-1).msg;
 const join=(from,to)=>{now+=3000;parties.handle(from.ws,from.p,{type:"party_invite",target_id:to.p.id});
  parties.handle(to.ws,to.p,{type:"party_accept",invite_id:inviteTo(to.ws).invite_id})};
 join(a,b);join(a,c);
 // Leader away: acting leader b may kick online member c.
 peers.delete(a.ws);parties.onDisconnect(a.ws,a.p);
 now+=3000;parties.handle(b.ws,b.p,{type:"party_invite",target_id:"d"});
 const staleInvite=inviteTo(d.ws).invite_id;
 parties.handle(b.ws,b.p,{type:"party_kick",target_id:"c"});
 assert.equal(c.p.partyId,null);
 assert.ok(events.some(ev=>ev.ws===c.ws&&ev.msg.type==="party_kicked"&&ev.msg.by==="b"));
 assert.deepEqual(lastState(b.ws).members.map(m=>[m.id,m.online]),[["a",false],["b",true]]);
 // Original leader returns and kicks b: b's pending invite to d dies too,
 // so d cannot accept into a resurrected party with the kicked sender.
 const a2={id:"a",name:"A",joined:true,x:0,z:0},a2ws={};peers.set(a2ws,a2);
 assert.ok(parties.restore(a2ws,a2));
 parties.handle(a2ws,a2,{type:"party_kick",target_id:"b"});
 parties.handle(d.ws,d.p,{type:"party_accept",invite_id:staleInvite});
 assert.equal(events.filter(ev=>ev.ws===d.ws&&ev.msg.type==="error").at(-1).msg.code,"invalid_party_invite");
 assert.equal(d.p.partyId,undefined);
 // Away-member kick: c rejoins, drops, and the leader kicks the held seat;
 // reconnecting afterwards restores nothing.
 join({ws:a2ws,p:a2},c);
 peers.delete(c.ws);parties.onDisconnect(c.ws,c.p);
 assert.ok(parties.heldSeatFor("c"));
 parties.handle(a2ws,a2,{type:"party_kick",target_id:"c"});
 assert.equal(parties.heldSeatFor("c"),null);
 assert.deepEqual(lastState(a2ws).members.map(m=>m.id),["a"]);
 const c2={id:"c",name:"C",joined:true,x:0,z:0},c2ws={};peers.set(c2ws,c2);
 assert.equal(parties.restore(c2ws,c2),null);
 assert.equal(c2.partyId,undefined);
});
test("invite decline frees the anti-spam slot and notifies the inviter",()=>{
 let now=1200000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d"),e=mk("e");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const invitesTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite");
 const declinedTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite_declined");
 const lastCode=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="error").at(-1)?.msg.code;
 // Solo inviter fills all 3 pending slots; a 4th invite is busy.
 for(const t of [b,c,d]){now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:t.p.id})}
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"e"});
 assert.equal(lastCode(a.ws),"party_invites_busy");
 // Decline notifies the inviter and frees the slot, but rests the pair:
 // the same target cannot be re-invited until the decline cooldown ends
 // (world_party_invite_antigrief.test.js covers the rest itself).
 parties.handle(b.ws,b.p,{type:"party_decline",invite_id:invitesTo(b.ws)[0].msg.invite_id});
 assert.equal(declinedTo(a.ws).length,1);
 assert.equal(declinedTo(a.ws)[0].msg.by,"b");assert.equal(declinedTo(a.ws)[0].msg.name,"B");
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 assert.equal(lastCode(a.ws),"party_invite_cooldown");
 assert.equal(invitesTo(b.ws).length,1);
 // The freed slot serves a different target immediately, without
 // waiting out the 30s TTL.
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"e"});
 assert.equal(invitesTo(e.ws).length,1);
 now+=30001;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"b"});
 assert.equal(invitesTo(b.ws).length,2);
 // Stale re-decline and foreign decline are harmless refusals: no extra
 // notice, and the real invitee's invite still accepts.
 parties.handle(b.ws,b.p,{type:"party_decline",invite_id:invitesTo(b.ws)[1].msg.invite_id});
 assert.equal(declinedTo(a.ws).length,2);
 parties.handle(b.ws,b.p,{type:"party_decline",invite_id:invitesTo(b.ws)[1].msg.invite_id});
 assert.equal(lastCode(b.ws),"invalid_party_invite");
 assert.equal(declinedTo(a.ws).length,2);
 parties.handle(d.ws,d.p,{type:"party_decline",invite_id:invitesTo(c.ws)[0].msg.invite_id});
 assert.equal(lastCode(d.ws),"invalid_party_invite");
 parties.handle(c.ws,c.p,{type:"party_accept",invite_id:invitesTo(c.ws)[0].msg.invite_id});
 assert.equal(c.p.partyId,a.p.partyId);
 // Expired invite decline: refused, inviter not notified.
 const s=mk("s"),t=mk("t");
 parties.handle(s.ws,s.p,{type:"party_invite",target_id:"t"});
 now+=31000;
 parties.handle(t.ws,t.p,{type:"party_decline",invite_id:invitesTo(t.ws)[0].msg.invite_id});
 assert.equal(lastCode(t.ws),"invalid_party_invite");
 assert.equal(declinedTo(s.ws).length,0);
});

test("sitting leader promotes online member; acting leader and away target refused",()=>{
 let now=1200000;const events=[],peers=new Map();
 const mk=id=>{const p={id,name:id.toUpperCase(),joined:true,x:0,z:0},ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a"),b=mk("b"),c=mk("c"),d=mk("d");
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),near:()=>true,clock:()=>now});
 const inviteTo=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_invite").at(-1).msg;
 const lastState=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="party_state").at(-1).msg;
 const lastCode=ws=>events.filter(ev=>ev.ws===ws&&ev.msg.type==="error").at(-1)?.msg.code;
 const join=(from,to)=>{now+=3000;parties.handle(from.ws,from.p,{type:"party_invite",target_id:to.p.id});
  parties.handle(to.ws,to.p,{type:"party_accept",invite_id:inviteTo(to.ws).invite_id})};
 join(a,b);join(a,c);
 // Non-leader, self-promote and non-member targets share one refusal.
 parties.handle(b.ws,b.p,{type:"party_promote",target_id:"b"});
 assert.equal(lastCode(b.ws),"party_promote_unavailable");
 parties.handle(a.ws,a.p,{type:"party_promote",target_id:"a"});
 assert.equal(lastCode(a.ws),"party_promote_unavailable");
 parties.handle(a.ws,a.p,{type:"party_promote",target_id:"d"});
 assert.equal(lastCode(a.ws),"party_promote_unavailable");
 // Outgoing leader's pending invite dies with the handover, not at TTL:
 // after promotion the new leader can invite the same target at once.
 now+=3000;parties.handle(a.ws,a.p,{type:"party_invite",target_id:"d"});
 const stale=inviteTo(d.ws).invite_id;
 parties.handle(a.ws,a.p,{type:"party_promote",target_id:"b"});
 assert.equal(lastState(c.ws).leader,"b");
 assert.ok(events.some(ev=>ev.ws===a.ws&&ev.msg.type==="party_promote_sent"&&ev.msg.name==="B"));
 parties.handle(d.ws,d.p,{type:"party_accept",invite_id:stale});
 assert.equal(lastCode(d.ws),"invalid_party_invite");
 join(b,d);
 // Away members cannot be promoted, and an acting leader cannot promote
 // anyone (no stealing the seat while the leader's grace seat is held).
 peers.delete(c.ws);parties.onDisconnect(c.ws,c.p);
 parties.handle(b.ws,b.p,{type:"party_promote",target_id:"c"});
 assert.equal(lastCode(b.ws),"party_promote_unavailable");
 peers.delete(b.ws);parties.onDisconnect(b.ws,b.p);
 assert.equal(lastState(a.ws).leader,"a");
 parties.handle(a.ws,a.p,{type:"party_promote",target_id:"a"});
 assert.equal(lastCode(a.ws),"party_promote_unavailable");
 // Returning leader resumes leadership and can hand it over again.
 const b2={id:"b",name:"B",joined:true,x:0,z:0},b2ws={};peers.set(b2ws,b2);
 assert.ok(parties.restore(b2ws,b2));
 assert.equal(lastState(a.ws).leader,"b");
 parties.handle(b2ws,b2,{type:"party_promote",target_id:"a"});
 assert.equal(lastState(d.ws).leader,"a");
});
