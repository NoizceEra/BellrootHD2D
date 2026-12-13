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

test("revocation and disconnect during async resolver cannot restore old authority",async()=>{
 const data=require("../content/exterior_pvp_collision_candidate.json"),[x,,z]=data.regions[IDS[0]].arena;
 const store=new ExteriorStore(":memory:",{clock:()=>1000}),p={accountId:"a",characterId:"c",selectionEpoch:1};
 const s={...p,authenticated:true,protocol:PROTOCOL,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:x+1,z:z+1},expiresAt:10000};
 let revoked=false,release,entered,delay=false;
 const gate=new Promise(r=>release=r),ready=new Promise(r=>entered=r);
 const t=createExteriorTransport({store,resolve:async()=>{if(delay){entered();await gate}return revoked?null:s},now:()=>1000});
 try{
  assert(store.admit(s));assert((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true)).ok);assert(t.arena(p));
  revoked=true;assert.equal(await t.revalidate(p,()=>true),false);assert(!t.arena(p));
  revoked=false;delay=true;const request=t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true);await ready;
  t.forget(p);release();assert.equal(await request,null);assert(!t.arena(p));
 }finally{store.close()}
});

test("exterior admission allows only one live lease per account and character",async()=>{
 const data=require("../content/exterior_pvp_collision_candidate.json"),[x,,z]=data.regions[IDS[0]].arena;
 const store=new ExteriorStore(":memory:",{clock:()=>1000}),a={accountId:"a",characterId:"c",selectionEpoch:1},b={...a};
 const s={...a,authenticated:true,protocol:PROTOCOL,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:x+1,z:z+1},expiresAt:10000};
 let firstLive=true;
 const t=createExteriorTransport({store,resolve:async()=>s,now:()=>1000});
 try{
  assert(store.admit(s));const req={type:"exterior_snapshot",protocol:PROTOCOL};
  assert((await t.handle(a,req,()=>firstLive)).ok);assert(t.arena(a));
  assert.equal((await t.handle(b,req,()=>true)).code,"already_connected");assert(!t.arena(b));
  firstLive=false;assert((await t.handle(b,req,()=>true)).ok);assert(!t.arena(a));assert(t.arena(b));
  t.forget(a);assert(t.arena(b));t.forget(b);assert(!t.arena(b));
 }finally{store.close()}
});

test("current trusted grant revocation and expiry deny previously persisted permission",async()=>{
 const data=require("../content/exterior_pvp_collision_candidate.json"),[x,,z]=data.regions[IDS[2]].arena;
 let now=1000;
 const store=new ExteriorStore(":memory:",{clock:()=>now}),p={accountId:"a",characterId:"c",selectionEpoch:1};
 const s={...p,authenticated:true,protocol:PROTOCOL,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:true,alive:true,inCombat:false,revision:0,region:IDS[2],position:{x:x+1,z:z+1},expiresAt:10000};
 let grant={...s};const t=createExteriorTransport({store,resolve:async()=>grant,now:()=>now,clock:()=>now});
 try{
  assert(store.admit(s));const req={type:"exterior_snapshot",protocol:PROTOCOL};
  assert((await t.handle(p,req,()=>true)).ok);assert(t.arena(p));
  grant={...s,briarwoodSurveyComplete:false};assert.equal(await t.revalidate(p,()=>true),false);assert(!t.arena(p));
  grant={...s,expiresAt:1200};assert((await t.handle(p,req,()=>true)).ok);assert(t.arena(p));
  now=1200;assert(!t.arena(p));assert.equal(await t.revalidate(p,()=>true),false);
  grant={...s,campaignComplete:false};assert.equal((await t.handle(p,req,()=>true)).code,"unauthorized");
 }finally{t.forget(p);store.close()}
});

test("newly earned Briarwood permission synchronizes travel revision before Highwind",async()=>{
 let now=1000;const store=new ExteriorStore(":memory:",{clock:()=>now}),p={accountId:"a",characterId:"c",selectionEpoch:1};
 const s={...p,authenticated:true,protocol:PROTOCOL,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[1],position:{x:1645,z:400},expiresAt:10000};
 let grant={...s};const t=createExteriorTransport({store,resolve:async()=>grant,now:()=>now,clock:()=>now});
 try{
  assert(store.admit(s));assert((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true)).ok);
  const req={type:"exterior_travel",target:IDS[2],revision:0,requestId:"r"};
  assert.equal((await t.handle(p,req,()=>true)).code,"locked_destination");
  grant={...s,briarwoodSurveyComplete:true};const refresh=await t.handle(p,req,()=>true);
  assert.equal(refresh.code,"grant_changed");assert.equal(refresh.region,IDS[1]);assert.equal(refresh.revision,1);
  const moved=await t.handle(p,{...req,revision:1},()=>true);assert(moved.ok);assert.equal(moved.region,IDS[2]);assert.equal(moved.revision,2);
 }finally{t.forget(p);store.close()}
});
