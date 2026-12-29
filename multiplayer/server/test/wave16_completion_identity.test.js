"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldProgression,REWARD,BELL_REWARD}=require("../world_progression");
const DEFEAT={x:5,z:4,at:100000};
const BELL={x:2.2,z:1.8,at:100000};
function player(id,character=id+"-old",partyId="party",at=DEFEAT){
 return {id,accountId:id+"-account",characterId:character,selectionEpoch:4,partyId,joined:true,mode:"input_v1",x:at.x,z:at.z};
}
function input(p){return {damage:10,lastHit:DEFEAT.at-100,accountId:p.accountId,characterId:p.characterId}}
function deferred(){let resolve;const promise=new Promise(r=>resolve=r);return {promise,resolve}}
function fixture(entries){
 const peers=new Map(entries),calls=[],reads=[],sent=[],states=new Map(),seen=new Set(),block=deferred(),started=deferred();
 const repo={
  async applyEarnedReward(a){
   calls.push({...a});
   if(calls.length===1){started.resolve();await block.promise}
   if(seen.has(a.mutationId))return {duplicate:true};
   seen.add(a.mutationId);
   const key=a.accountId+"/"+a.characterId;
   const prior=states.get(key)||{level:1,xp:0,coins:0,inventory:{},quests:{},revision:"0"};
   const update={...prior,xp:prior.xp+a.xp,coins:prior.coins+a.coins,inventory:{...prior.inventory},quests:{...prior.quests},revision:String(+prior.revision+1)};
   for(const [i,n] of Object.entries(a.items))update.inventory[i]=(update.inventory[i]||0)+n;
   for(const [q,n] of Object.entries(a.quests))update.quests[q]=(update.quests[q]||0)+n;
   states.set(key,update);return {duplicate:false};
  },
  async progressionForAccount(account,character){reads.push({account,character});return states.get(account+"/"+character)||{level:1,xp:0,coins:0,inventory:{},quests:{}}}
 };
 const progress=createWorldProgression({repository:repo,peers,send:(ws,msg)=>sent.push({ws,msg})});
 return {peers,calls,reads,sent,states,block,started,progress};
}
test("Sentinel defeat snapshots reward recipients before any storage await; later character switch cannot redirect party credit",async()=>{
 const a=player("a"),b=player("b"),c=player("c"),late=player("late"),wa={},wb={},wc={},wl={};
 const f=fixture([[wa,a],[wb,b],[wc,c]]);
 const call=f.progress.awardDefeat(new Map([[a.id,input(a)]]),3,"grove_sentinel",DEFEAT);
 await f.started.promise;
 const oldB=b.characterId,oldC=c.characterId;
 b.characterId="b-new";b.selectionEpoch++;b.partyId=null;
 c.joined=false;f.peers.delete(wc);
 f.peers.set(wl,late);
 f.block.resolve();
 await call;
 assert.deepEqual(f.calls.map(({accountId,characterId})=>[accountId,characterId]),[[a.accountId,a.characterId],[b.accountId,oldB],[c.accountId,oldC]]);
 assert.deepEqual([...f.states.keys()],[a.accountId+"/"+a.characterId,b.accountId+"/"+oldB,c.accountId+"/"+oldC]);
 assert.equal(f.states.get(b.accountId+"/"+oldB).inventory.sentinel_leaf,1);
 assert.equal(f.states.get(c.accountId+"/"+oldC).quests.grove_vigil,1);
 assert.equal(f.states.get(a.accountId+"/"+a.characterId).xp,REWARD.xp);
 assert(!f.sent.some(e=>e.ws===wb||e.ws===wc||e.ws===wl),"no stale reward or state packets");
 assert(!f.reads.some(r=>r.character===b.characterId||r.character===oldB||r.character===oldC),"no stale projection read");
});
test("Harmony Bell captures both eligible accounts at activation; switch or disconnect during earlier payout cannot lose or redirect credit",async()=>{
 const a=player("a",undefined,null,BELL),b=player("b",undefined,null,BELL),wa={},wb={},wl={};
 const f=fixture([[wa,a],[wb,b]]);
 const who=new Map([[a.id,input(a)],[b.id,input(b)]]);
 const call=f.progress.awardBellActivation(who,4,BELL);
 await f.started.promise;
 const old=b.characterId;
 b.characterId="b-new";b.selectionEpoch++;
 f.peers.set(wl,player("late",undefined,null,BELL));
 f.block.resolve();await call;
 assert.deepEqual(f.calls.map(x=>x.characterId),[a.characterId,old]);
 assert.equal(f.states.get(b.accountId+"/"+old).coins,BELL_REWARD.coins);
 assert.equal(f.states.get(b.accountId+"/"+old).quests.harmony_vigil,1);
 assert(!f.sent.some(e=>e.ws===wb||e.ws===wl),"no new-character or late-peer packet");
});
test("same server defeat receipt replay leaves durable totals unchanged",async()=>{
 const a=player("a"),wa={},f=fixture([[wa,a]]);
 const event=new Map([[a.id,input(a)]]);
 const first=f.progress.awardDefeat(event,7,"grove_sentinel",DEFEAT);
 await f.started.promise;f.block.resolve();await first;
 await f.progress.awardDefeat(event,7,"grove_sentinel",DEFEAT);
 assert.equal(f.calls.length,2);assert.equal(f.calls[0].mutationId,f.calls[1].mutationId);
 const state=f.states.get(a.accountId+"/"+a.characterId);
 assert.equal(state.xp,REWARD.xp);assert.equal(state.coins,REWARD.coins);
 assert.equal(state.inventory.sentinel_leaf,1);assert.equal(state.quests.grove_vigil,1);
 assert(f.sent.some(e=>e.msg.type==="progression_reward"&&e.msg.duplicate===true));
});
