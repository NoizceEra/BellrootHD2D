"use strict";
// Party exploration sharing: a fresh landmark discovery shares its XP with
// party members (max 4) within PARTY_SHARE_RADIUS of the landmark at the
// discovery moment. Far party members and nearby non-party players get
// nothing; each recipient's once-ever receipt still applies.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {discoveriesAt}=require("../world_exploration");
const {createWorldProgression,PARTY_SHARE_RADIUS}=require("../world_progression");

function setup(){
 const out=[];
 const mk=(id,x,z,extra={})=>({id,name:id,joined:true,mode:"input_v1",x,z,...extra});
 const peers=new Map();
 const add=peer=>{const ws={id:peer.id};peers.set(ws,peer);return ws};
 const prog=createWorldProgression({send:(ws,m)=>out.push({ws,m}),peers});
 const [landmark]=discoveriesAt("chimecross",28,28);
 const rewards=id=>out.filter(e=>e.ws.id===id&&e.m.type==="progression_reward");
 return {out,peers,add,mk,prog,landmark,rewards};
}

test("nearby party member shares discovery; far member and nearby stranger do not",async()=>{
 const s=setup();
 const alice=s.mk("alice",28,28,{partyId:"p1"});
 const bob=s.mk("bob",28+PARTY_SHARE_RADIUS-1,28,{partyId:"p1"}); // inside share radius, outside 4u discovery
 const cara=s.mk("cara",28+PARTY_SHARE_RADIUS+5,28,{partyId:"p1"}); // party, too far
 const dan=s.mk("dan",29,28); // nearby, not in party
 const wsA=s.add(alice);s.add(bob);s.add(cara);s.add(dan);
 assert.equal(await s.prog.awardExploration(wsA,alice,s.landmark),true);
 assert.equal(s.rewards("alice").length,1);
 assert.equal(s.rewards("alice")[0].m.shared,undefined);
 assert.equal(s.rewards("bob").length,1,"nearby party member shares");
 assert.equal(s.rewards("bob")[0].m.shared,true);
 assert.equal(s.rewards("bob")[0].m.discovered_by,"alice");
 assert.equal(s.rewards("bob")[0].m.earned.xp,s.landmark.xp);
 assert.equal(bob.trialProgress.xp,s.landmark.xp);
 assert.equal(s.rewards("cara").length,0,"far party member gets nothing");
 assert.equal(s.rewards("dan").length,0,"nearby non-party gets nothing");
});

test("shared discovery is once-ever per recipient and never re-shares",async()=>{
 const s=setup();
 const alice=s.mk("alice",28,28,{partyId:"p1"});
 const bob=s.mk("bob",35,28,{partyId:"p1"});
 const wsA=s.add(alice);const wsB=s.add(bob);
 await s.prog.awardExploration(wsA,alice,s.landmark);
 assert.equal(s.rewards("bob").length,1);
 // Bob walks to the landmark himself: already discovered via share.
 assert.equal(await s.prog.awardExploration(wsB,bob,s.landmark),false);
 assert.equal(s.rewards("bob").length,1,"no double payout");
 assert.equal(bob.trialProgress.xp,s.landmark.xp);
 // Alice re-triggering (already seen) does not re-share to a late joiner.
 const eve=s.mk("eve",30,28,{partyId:"p1"});s.add(eve);
 assert.equal(await s.prog.awardExploration(wsA,alice,s.landmark),false);
 assert.equal(s.rewards("eve").length,0,"duplicate discovery does not share");
});

test("member who left the party before payout snapshot is skipped; solo discovery unchanged",async()=>{
 const s=setup();
 const alice=s.mk("alice",28,28,{partyId:"p1"});
 const bob=s.mk("bob",30,28,{partyId:"other"});
 const wsA=s.add(alice);s.add(bob);
 await s.prog.awardExploration(wsA,alice,s.landmark);
 assert.equal(s.rewards("bob").length,0);
 const solo=s.mk("solo",-28,-28);
 const wsS=s.add(solo);
 const [lm]=discoveriesAt("chimecross",-28,-28);
 assert.equal(await s.prog.awardExploration(wsS,solo,lm),true);
 assert.equal(s.rewards("solo").length,1);
});
