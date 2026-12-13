"use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const {PROTOCOL,IDS,allowed,clear,decide,createExteriorAuthority,configs,advance}=require("../exterior_pvp_candidate");
const data=require("../content/exterior_pvp_collision_candidate.json");
function state(){
 return {authenticated:true,protocol:PROTOCOL,accountId:"a",characterId:"c",instanceId:"expedition#1",campaignComplete:true,briarwoodSurveyComplete:true,alive:true,inCombat:false,revision:1,region:IDS[1],position:{x:1645,z:400},expiresAt:10000};
}
test("native geometry is standable and movement cannot tunnel outside",()=>{
 for(const id of IDS){
  const r=data.regions[id];assert(clear(id,configs[id].spawn));assert(!clear(id,{x:0,z:0}));assert(!clear(id,{x:NaN,z:0}));
  const p={mode:"input_v1",joined:true,x:r.center[0]+49,z:r.center[2],dx:1,dz:0,lastIntentAt:1000};
  for(let i=0;i<30;i++)advance(p,200,1000,configs[id]);assert(p.x<r.center[0]+50);
  const [a,b,c,d]=r.arena;for(let x=a;x<=b;x+=.25)for(let z=c;z<=d;z+=.25)assert(clear(id,{x,z}));
 }
});
test("exterior travel uses trusted progression, revision, adjacency and real ports",()=>{
 const s=state(),req={type:"exterior_travel",target:IDS[2],revision:1};
 assert.equal(decide({...s,campaignComplete:false},req).code,"locked_destination");
 assert.equal(decide({...s,briarwoodSurveyComplete:false},req).code,"locked_destination");
 assert.equal(decide(s,{...req,revision:0}).code,"stale_revision");
 assert.equal(decide(s,{...req,campaignComplete:true}).code,"invalid_request");
 assert.equal(decide({...s,position:{x:1600,z:400}},req).code,"out_of_range");
 assert.equal(decide(s,{...req,target:"great_plains_frontier"}).code,"locked_destination");
 const result=decide(s,req);assert(result.ok);assert.equal(result.region,IDS[2]);assert.deepEqual(result.position,{x:1705,z:400});assert.equal(result.revision,2);
 const next={...s,...result};const back=decide(next,{type:"exterior_travel",target:IDS[1],revision:2});assert(back.ok);assert.deepEqual(back.position,s.position);
});
test("arena requires trusted unexpired snapshot, exact identity, instance and position",()=>{
 let now=1;const auth=createExteriorAuthority({now:()=>now}),s=state(),[x,,z]=data.regions[IDS[1]].arena;
 const peer={accountId:"a",characterId:"c",selectionEpoch:1,inst:{map:IDS[1],key:s.instanceId},x,z};
 assert(!auth.arena(peer));assert(!auth.commit(peer,{...s,position:{x,z},campaignComplete:false},()=>true));
 assert(auth.commit(peer,{...s,position:{x,z}},()=>true));assert(auth.arena(peer));
 assert(!auth.commit(peer,{...s,position:{x,z}},()=>true));peer.x+=.5;assert(!auth.arena(peer));peer.x=x;
 peer.inst.key="wrong";assert(!auth.arena(peer));peer.inst.key=s.instanceId;peer.selectionEpoch++;assert(!auth.arena(peer));
 assert(auth.commit(peer,{...s,position:{x,z}},()=>true));now=10000;assert(!auth.arena(peer));
});

test("Windgrass entry and reverse route follow authored adjacent ports",()=>{
 const s={...state(),region:IDS[0],position:{x:1495,z:400},briarwoodSurveyComplete:false};
 const enter={type:"exterior_travel",target:IDS[1],revision:1};
 assert.equal(decide({...s,campaignComplete:false},enter).code,"locked_destination");
 assert.equal(decide({...s,briarwoodSurveyComplete:true},{...enter,target:IDS[2]}).code,"not_adjacent");
 const result=decide(s,enter);assert(result.ok);assert.deepEqual(result.position,{x:1555,z:400});
 const back=decide({...s,...result},{type:"exterior_travel",target:IDS[0],revision:2});
 assert(back.ok);assert.deepEqual(back.position,s.position);
 assert.equal(decide({...s,...result,position:{x:1645,z:400}},{type:"exterior_travel",target:IDS[2],revision:2}).code,"locked_destination");
});
