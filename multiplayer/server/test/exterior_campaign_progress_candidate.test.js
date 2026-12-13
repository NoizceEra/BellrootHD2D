"use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const {SITES,grant,advance,commit}=require("../exterior_campaign_progress_candidate");
const base=()=>({authenticated:true,active:true,alive:true,inCombat:false,accountId:"a",characterId:"c",instanceId:"i",predecessorVerified:true,revision:0,story:[],records:{},region:SITES[0][0],position:{x:SITES[0][2],z:SITES[0][3]}});
test("ordered seven native reports and four Briarwood sites earn distinct grants",()=>{
 let s=base();assert.equal(grant(s).campaignComplete,false);
 for(const [region,site,x,z] of SITES){
  s={...s,region,position:{x,z}};
  const next=advance(s,{revision:s.revision,site});assert(next.ok);s={...s,...next};
 }
 assert.deepEqual(grant(s),{campaignComplete:true,briarwoodSurveyComplete:false});
 for(const [site,x,z] of [["squirrel_steward",1574,408],["trail_marker",1587,400],["fox_cartographer",1600,391],["squirrel_crafter",1626,408]]){
  s={...s,region:"briarwood_commons",position:{x,z}};const next=advance(s,{revision:s.revision,site});assert(next.ok);s={...s,...next};
 }
 assert.deepEqual(grant(s),{campaignComplete:true,briarwoodSurveyComplete:true});
});
test("missing predecessor, forged coordinates, order, stale revisions and combat fail closed",()=>{
 const s=base(),req={revision:0,site:SITES[0][1]};
 assert.equal(advance({...s,predecessorVerified:false},req).code,"unauthorized");
 assert.equal(advance(s,{...req,position:s.position}).code,"invalid_request");
 assert.equal(advance(s,{...req,site:SITES[1][1]}).code,"out_of_order");
 assert.equal(advance({...s,position:{x:0,z:0}},req).code,"out_of_range");
 assert.equal(advance(s,{...req,revision:1}).code,"stale_revision");
 assert.equal(advance({...s,inCombat:true},req).code,"unauthorized");
 assert.equal(grant({...s,story:["waystation"]}),null);
});
test("server transaction fences ownership and concurrent record replay",async()=>{
 let s=base();const identity={accountId:"a",characterId:"c",instanceId:"i"};
 const repo={read:async()=>structuredClone(s),compareAndSet:async(id,old,next)=>{if(s.revision!==old.revision||s.instanceId!==id.instanceId)return false;s={...s,...next};return true}};
 const req={revision:0,site:SITES[0][1]};
 assert.equal((await commit(repo,{...identity,characterId:"foreign"},req)).code,"unauthorized");
 const out=await Promise.all([commit(repo,identity,req),commit(repo,identity,req)]);
 assert.equal(out.filter(x=>x.ok).length,1);assert.equal(s.story.length,1);
 assert.equal((await commit(repo,identity,req)).code,"stale_revision");
 assert.equal((await commit({read:async()=>{throw Error("offline")}},identity,req)).code,"storage_unavailable");
});

test("durable repository validates exact canonical transition before issuing SQL",async()=>{
 const {createCampaignRepository}=require("../exterior_campaign_repository_candidate");
 let calls=0;const repo=createCampaignRepository({query:async()=>{calls++;return {rowCount:1}}});
 const s={...base(),proofId:"proof"},i={accountId:"a",characterId:"c",instanceId:"i"};
 const req={revision:0,site:SITES[0][1]},next=advance(s,req);
 assert.equal(await repo.compareAndSet(i,s,{...next,story:SITES.map(x=>x[1])},req),false);
 assert.equal(await repo.compareAndSet({...i,accountId:"other"},s,next,req),false);
 assert.equal(await repo.compareAndSet(i,s,next,{...req,site:"waystation"}),false);
 assert.equal(calls,0);
 assert(await repo.compareAndSet(i,s,next,req));assert.equal(calls,1);
});
