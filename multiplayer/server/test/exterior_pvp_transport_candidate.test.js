 "use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const {ExteriorStore}=require("../exterior_pvp_store_candidate"),{PROTOCOL,IDS}=require("../exterior_pvp_candidate"),{createExteriorTransport}=require("../exterior_pvp_transport_candidate");
test("private transport requires server resolver, blocks forged snapshot and fences movement/travel",async()=>{
 let now=1000,active=false;const store=new ExteriorStore(":memory:",{clock:()=>now});
 const s={authenticated:true,protocol:PROTOCOL,accountId:"a",characterId:"c",instanceId:"exp#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:1495,z:400},expiresAt:10000};
 const p={accountId:"a",characterId:"c",selectionEpoch:1};
 const t=createExteriorTransport({store,resolve:async(a,c)=>a==="a"&&c==="c"?s:null,clock:()=>now,now:()=>now,matchActive:()=>active});
 try{
  assert(store.admit(s));
  assert.equal((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL,campaignComplete:true},()=>true)).code,"invalid_request");
  assert((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true)).ok);
  const req={type:"exterior_travel",requestId:"r1",target:IDS[1],revision:0};
  active=true;assert.equal((await t.handle(p,req,()=>true)).code,"match_active");
  active=false;assert((await t.handle(p,req,()=>true)).ok);assert.equal(p.inst.map,IDS[1]);
  const step={type:"exterior_input",revision:1,seq:1,dx:1,dz:0};
  assert.equal((await t.handle(p,step,()=>true)).code,"input_rate");
  now+=100;assert((await t.handle(p,step,()=>true)).ok);
  p.selectionEpoch++;assert.equal((await t.handle(p,step,()=>true)).code,"snapshot_required");
  assert(!t.arena(p));t.forget(p);
 }finally{store.close()}
});

test("two trusted peers share instance identity, revocation removes arena authority",async()=>{
 const data=require("../content/exterior_pvp_collision_candidate.json");let now=1000;
 const store=new ExteriorStore(":memory:",{clock:()=>now}),[x,,z]=data.regions[IDS[0]].arena;
 const records=new Map(),peers=["a","b"].map(id=>({accountId:id,characterId:"c"+id,selectionEpoch:1}));
 for(const p of peers){
  const s={...p,authenticated:true,protocol:PROTOCOL,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:x+1,z:z+1},expiresAt:10000};assert(store.admit(s));records.set(p.accountId,s);
 }
 const t=createExteriorTransport({store,resolve:async a=>records.get(a),clock:()=>now,now:()=>now});
 try{
  for(const p of peers)assert((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true)).ok);
  assert.equal(peers[0].inst,peers[1].inst);assert(peers.every(t.arena));
  records.delete("a");now+=100;
  assert.equal((await t.handle(peers[0],{type:"exterior_input",revision:0,seq:1,dx:0,dz:0},()=>true)).code,"unauthorized");assert(!t.arena(peers[0]));
  for(const p of peers)t.forget(p);
 }finally{store.close()}
});
