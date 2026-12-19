"use strict";
// Party EXP/loot sharing: proximity-only, server-validated at the reward
// moment, anchored by a recent contributor. No AFK/cross-map leeching.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldProgression,REWARD,PARTY_SHARE_RADIUS,CONTRIBUTION_WINDOW_MS}=require("../world_progression");
const {createWorldParties,MAX_MEMBERS}=require("../world_parties");
const DEFEAT={x:5,z:4,at:100000};
function guest(id,x,z,partyId=null){return {id,joined:true,mode:"input_v1",name:id,classId:"bow",x,z,partyId}}
function setup(peers){
 const map=new Map(peers.map(p=>[{},p])),out=[];
 const prog=createWorldProgression({send:(ws,msg)=>out.push({ws,msg}),peers:map});
 return {prog,out,paid:id=>out.some(e=>e.msg.type==="progression_reward")&&
  peers.find(p=>p.id===id)?.trialProgress?.xp===REWARD.xp};
}
test("near recent contributor is paid; far and stale contributors are not",async()=>{
 const near=guest("near",5,4),far=guest("far",100,4),stale=guest("stale",5,4);
 const {prog}=setup([near,far,stale]);
 const contributors=new Map([
  ["near",{damage:10,lastHit:DEFEAT.at-1000}],
  ["far",{damage:10,lastHit:DEFEAT.at-1000}],
  ["stale",{damage:10,lastHit:DEFEAT.at-CONTRIBUTION_WINDOW_MS-1}],
 ]);
 const results=await prog.awardDefeat(contributors,1,"grove_sentinel",DEFEAT);
 assert.deepEqual(results.map(r=>r.id),["near"]);
 assert.equal(near.trialProgress.xp,REWARD.xp);
 assert.equal(far.trialProgress,undefined,"cross-map contributor must not collect");
 assert.equal(stale.trialProgress,undefined,"one-hit-and-AFK must not collect");
});
test("recent support counts as contribution",async()=>{
 const healer=guest("healer",6,4);
 const {prog}=setup([healer]);
 const results=await prog.awardDefeat(
  new Map([["healer",{support:12,lastHit:0,lastSupport:DEFEAT.at-500}]]),
  1,"grove_sentinel",DEFEAT);
 assert.deepEqual(results.map(r=>r.id),["healer"]);
});
test("nearby party members share; far party member and near bystander do not",async()=>{
 const fighter=guest("fighter",5,4,"party1");
 const mate=guest("mate",5+PARTY_SHARE_RADIUS,4,"party1"); // exactly at radius
 const farMate=guest("farmate",100,4,"party1");
 const bystander=guest("bystander",5,4,null);
 const otherParty=guest("other",5,4,"party2");
 const {prog}=setup([fighter,mate,farMate,bystander,otherParty]);
 const results=await prog.awardDefeat(
  new Map([["fighter",{damage:10,lastHit:DEFEAT.at-100}]]),
  1,"grove_sentinel",DEFEAT);
 assert.deepEqual(results.map(r=>r.id).sort(),["fighter","mate"]);
 assert.equal(results.find(r=>r.id==="mate").shared,true);
 assert.equal(farMate.trialProgress,undefined,"far party member gets no shared EXP/loot");
 assert.equal(bystander.trialProgress,undefined,"near non-party bystander gets nothing");
 assert.equal(otherParty.trialProgress,undefined,"unanchored party gets nothing");
});
test("party share needs a recent nearby anchor, not just membership",async()=>{
 const staleFighter=guest("stale",5,4,"party1"),mate=guest("mate",5,4,"party1");
 const {prog}=setup([staleFighter,mate]);
 const results=await prog.awardDefeat(
  new Map([["stale",{damage:10,lastHit:DEFEAT.at-CONTRIBUTION_WINDOW_MS-1}]]),
  1,"grove_sentinel",DEFEAT);
 assert.deepEqual(results,[]);
 assert.equal(mate.trialProgress,undefined);
});
test("defeat context is required so proximity can never be silently bypassed",async()=>{
 const {prog}=setup([guest("a",5,4)]);
 await assert.rejects(prog.awardDefeat(new Map(),1,"grove_sentinel"),/invalid_defeat_context/);
 await assert.rejects(prog.awardDefeat(new Map(),1,"grove_sentinel",{x:NaN,z:4,at:1}),/invalid_defeat_context/);
});
test("parties cap at 4: fifth member is rejected party_full",()=>{
 assert.equal(MAX_MEMBERS,4);
 let now=10000;const events=[],peers=new Map(),sockets={};
 const members=["a","b","c","d","e"].map(id=>{
  const p={id,name:id,joined:true,x:0,z:0};sockets[id]={};peers.set(sockets[id],p);return p});
 const parties=createWorldParties({peers,send:(ws,msg)=>events.push({ws,msg}),
  near:(p,q,limit=20)=>Math.hypot(p.x-q.x,p.z-q.z)<=limit,clock:()=>now});
 const inviteAccept=target=>{
  now+=4000; // clear invite cooldown
  parties.handle(sockets.a,members[0],{type:"party_invite",target_id:target});
  const invite=events.filter(e=>e.msg.type==="party_invite").at(-1)?.msg;
  if(invite)parties.handle(sockets[target],members.find(m=>m.id===target),
   {type:"party_accept",invite_id:invite.invite_id});
 };
 inviteAccept("b");inviteAccept("c");inviteAccept("d");
 assert.equal(parties.memberPeers(members[0]).length,4);
 inviteAccept("e");
 assert(events.some(e=>e.ws===sockets.a&&e.msg.code==="party_full"),
  "5th invite must be rejected");
 assert.equal(parties.memberPeers(members[0]).length,4);
 assert.equal(members[4].partyId,undefined);
});
