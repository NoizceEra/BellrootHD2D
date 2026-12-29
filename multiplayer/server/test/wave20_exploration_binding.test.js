"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldProgression,rewardId}=require("../world_progression");
const {discoveriesAt}=require("../world_exploration");
const [landmark]=discoveriesAt("chimecross",28,28);
function fixture(){
 const peers=new Map(),out=[],issued=[],records=new Map();
 let unlock,entered;
 const barrier=new Promise(r=>unlock=r),pending=new Promise(r=>entered=r);
 const repo={
  applyEarnedReward:async args=>{
   issued.push({...args});
   if(args.characterId==="a-original"){entered();await barrier}
   if(records.has(args.mutationId))return {duplicate:true};
   records.set(args.mutationId,args);return {duplicate:false};
  },
  progressionForAccount:async(account,character)=>({level:1,xp:[...records.values()].filter(r=>r.accountId===account&&r.characterId===character).reduce((n,r)=>n+r.xp,0),coins:0,inventory:{},quests:{}}),
 };
 const mk=(id,partyId,x=28,z=28)=>{
  const p={id,name:id,partyId,accountId:id+"-account",characterId:id+"-original",selectionEpoch:1,joined:true,mode:"input_v1",x,z};
  const ws={id};peers.set(ws,p);return {p,ws};
 };
 const prog=createWorldProgression({send:(ws,m)=>out.push({ws,m}),peers,repository:repo});
 return {peers,out,issued,records,unlock,pending,mk,prog};
}
test("discovery-time immutable identities: two null party IDs cannot route the old share to an alternate character",async()=>{
 const s=fixture(),a=s.mk("a","p"),b=s.mk("b","p",35,28),stranger=s.mk("s","q",30,28);
 const result=s.prog.awardExploration(a.ws,a.p,landmark);
 await s.pending;
 a.p.partyId=null;a.p.name="different sender";
 b.p.characterId="b-alternate";b.p.selectionEpoch++;b.p.partyId=null;
 stranger.p.partyId="p";
 const late=s.mk("late","p",30,28);
 s.unlock();assert.equal(await result,true);
 assert.deepEqual(s.issued.map(r=>[r.accountId,r.characterId]),[["a-account","a-original"],["b-account","b-original"]]);
 assert.equal(s.records.get(rewardId("explore:"+landmark.id,0,"b-original")).xp,24);
 assert(!s.out.some(e=>e.ws===b.ws&&["progression_reward","progression_state","error"].includes(e.m.type)));
 assert(!s.out.some(e=>e.ws===late.ws||e.ws===stranger.ws));
 // Original once-ever receipt is still used on a new socket, without a toast.
 const reopened={...b.p,characterId:"b-original",selectionEpoch:1,partyId:null};
 delete reopened.explorationSeen;const newWs={id:"new-b"};s.peers.delete(b.ws);s.peers.set(newWs,reopened);
 assert.equal(await s.prog.awardExploration(newWs,reopened,landmark),false);
 assert.equal(s.records.size,2);
 assert(!s.out.some(e=>e.ws===newWs));
});
test("a disconnected verified recipient still earns for the discovery-time selected character; blocked or unselected peers do not",async()=>{
 const s=fixture(),a=s.mk("a","p"),b=s.mk("b","p",35,28),blocked=s.mk("blocked","p",31,28),lobby=s.mk("lobby","p",31,28);
 blocked.p.homePhase="home";lobby.p.characterId=null;
 const result=s.prog.awardExploration(a.ws,a.p,landmark);await s.pending;
 s.peers.delete(b.ws);b.p.joined=false;
 s.unlock();assert.equal(await result,true);
 assert.deepEqual(s.issued.map(r=>r.characterId),["a-original","b-original"]);
 assert(!s.out.some(e=>e.ws===b.ws||e.ws===blocked.ws||e.ws===lobby.ws));
});
