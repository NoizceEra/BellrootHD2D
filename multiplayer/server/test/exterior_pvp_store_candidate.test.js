"use strict";
const test=require("node:test"),assert=require("node:assert/strict"),fs=require("node:fs"),os=require("node:os"),path=require("node:path");
const {ExteriorStore}=require("../exterior_pvp_store_candidate"),{PROTOCOL,IDS}=require("../exterior_pvp_candidate");
test("trusted exterior admission, owner fence, atomic travel, replay and restart",()=>{
 const dir=fs.mkdtempSync(path.join(os.tmpdir(),"bellroot-exterior-")),file=path.join(dir,"qa.db");
 let now=1000,store=new ExteriorStore(file,{clock:()=>now});
 const s={authenticated:true,protocol:PROTOCOL,accountId:"a",characterId:"c",instanceId:"exp#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:1495,z:400},expiresAt:10000};
 const req={type:"exterior_travel",requestId:"r1",target:IDS[1],revision:0};
 try{
  assert(!store.admit({...s,campaignComplete:false}));assert(store.admit(s));assert(!store.admit(s));
  assert.equal(store.travel({...s,accountId:"other"},req).code,"unauthorized");
  const r=store.travel(s,req);assert(r.ok);assert.equal(r.revision,1);assert.equal(store.travel(s,req).replayed,true);
  assert.equal(store.travel(s,{...req,target:IDS[2]}).code,"request_conflict");
  store.close();store=new ExteriorStore(file,{clock:()=>now});assert.equal(store.read(s).region,IDS[1]);
  assert.equal(store.travel(s,{...req,requestId:"stale"}).code,"stale_revision");
  const back=store.travel(s,{...req,requestId:"r2",target:IDS[0],revision:1});assert(back.ok);
  assert.equal(store.travel(s,req).code,"stale_revision");
  now=10000;assert.equal(store.read(s),null);
 }finally{store.close();fs.rmSync(dir,{recursive:true,force:true})}
});

test("trusted tick movement is collision bounded and revision fenced",()=>{
 let now=1000;const store=new ExteriorStore(":memory:",{clock:()=>now});
 const s={authenticated:true,protocol:PROTOCOL,accountId:"a",characterId:"c",instanceId:"exp#1",campaignComplete:true,briarwoodSurveyComplete:false,alive:true,inCombat:false,revision:0,region:IDS[0],position:{x:1499,z:400},expiresAt:100000};
 try{
  assert(store.admit(s));
  const req={type:"exterior_input",revision:0,seq:1,dx:1,dz:0};
  assert.equal(store.step(s,{...req,elapsedMs:200},200).code,"invalid_input");
  assert.equal(store.step(s,req,1000).code,"invalid_input");
  const first=store.step(s,req,200);assert(first.ok);assert(first.position.x<1500);
  assert.equal(store.step(s,req,200).code,"stale_revision");
  let revision=first.revision;
  for(let i=2;i<=20;i++){const next=store.step(s,{...req,revision,seq:i},200);assert(next.ok);assert(next.position.x<1500);revision=next.revision}
  assert.equal(store.read(s).revision,20);
 }finally{store.close()}
});
