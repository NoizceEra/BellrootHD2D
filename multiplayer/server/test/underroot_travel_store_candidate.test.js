"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {mkdtempSync,rmSync}=require("node:fs"),{tmpdir}=require("node:os"),{join}=require("node:path");
const {CandidateTravelStore}=require("../underroot_travel_store_candidate");
const {PROTOCOL,port}=require("../underroot_travel_candidate");
const peer=(id="A",instance="world-A")=>({authenticated:true,characterId:id,instanceId:instance,protocol:PROTOCOL,charter:true,memory:["boot","accord_ledger","memorial_register","annex_index"],revision:0,alive:true,inCombat:false,region:"underroot_archive",position:port("underroot_archive","east")});
const request=(requestId="req-1",target="underroot_annex",revision=0)=>({type:"underroot_travel",target,revision,requestId});
test("durable state and receipt survive connection/process-style reopen",()=>{
 const dir=mkdtempSync(join(tmpdir(),"bellroot-travel-test-")),file=join(dir,"candidate.sqlite");
 let s;
 try{
  s=new CandidateTravelStore(file);const A=peer();s.seed(A);
  const result=s.handle(A,request());a.equal(result.ok,true);a.equal(s.read("A").revision,1);s.close();
  s=new CandidateTravelStore(file);a.deepEqual(s.handle(A,request()),{...result,replayed:true});
  a.equal(s.handle(A,request("req-1","underroot_archive",1)).code,"request_id_conflict");
  a.equal(s.handle(A,request("req-2","underroot_archive",0)).code,"stale_revision");
  a.equal(s.handle(A,request("req-3","underroot_archive",1)).ok,true);a.equal(s.read("A").revision,2);
  a.equal(s.handle(A,request()).code,"stale_revision");
 }finally{if(s)s.close();rmSync(dir,{recursive:true,force:true})}
});
test("independent characters, forged fields and instance mismatch denied",()=>{
 const s=new CandidateTravelStore(":memory:");
 try{
  const A=peer(),B={...peer("B","world-B"),memory:[]};s.seed(A);s.seed(B);
  a.equal(s.handle({...A,instanceId:"world-B"},request()).code,"unauthorized");
  a.equal(s.handle({...A,authenticated:false},request()).code,"unauthorized");
  a.equal(s.handle(A,{...request(),characterId:"B"}).code,"invalid_request");
  a.equal(s.handle(B,request()).code,"locked_destination");
  a.equal(s.handle(A,request()).ok,true);a.equal(s.read("B").revision,0);
 }finally{s.close()}
});
test("failed receipt insert rolls back both movement and revision",()=>{
 const s=new CandidateTravelStore(":memory:");
 try{
  const A=peer();s.seed(A);
  s.db.exec("CREATE TRIGGER fault BEFORE INSERT ON receipts BEGIN SELECT RAISE(ABORT,'injected fault'); END;");
  a.equal(s.handle(A,request()).code,"transaction_failed");a.deepEqual(s.read("A"),A);
  s.db.exec("DROP TRIGGER fault");
  a.equal(s.handle(A,request()).ok,true);a.equal(s.read("A").revision,1);
 }finally{s.close()}
});
test("two storage connections cannot advance the same revision twice",()=>{
 const dir=mkdtempSync(join(tmpdir(),"bellroot-cas-test-")),file=join(dir,"candidate.sqlite");
 let s,t;
 try{
  s=new CandidateTravelStore(file);t=new CandidateTravelStore(file);const A=peer();s.seed(A);
  a.equal(s.handle(A,request()).ok,true);
  a.equal(t.handle(A,request("req-2")).code,"stale_revision");
  a.equal(t.handle(A,request()).replayed,true);a.equal(t.read("A").revision,1);
 }finally{if(t)t.close();if(s)s.close();rmSync(dir,{recursive:true,force:true})}
});

test("receipt retention is bounded and pruned revisions cannot move again",()=>{
 const {RECEIPT_WINDOW}=require("../underroot_travel_store_candidate");
 const s=new CandidateTravelStore(":memory:");
 try{
  const A=peer();s.seed(A);
  for(let i=0;i<RECEIPT_WINDOW+10;i++){
   const target=i%2===0?"underroot_annex":"underroot_archive";
   a.equal(s.handle(A,request("req-"+i,target,i)).ok,true);
  }
  a.equal(s.db.prepare("SELECT COUNT(*) AS n FROM receipts").get().n,RECEIPT_WINDOW);
  a.equal(s.handle(A,request("req-0")).code,"stale_revision");
  a.equal(s.read("A").revision,RECEIPT_WINDOW+10);
 }finally{s.close()}
});
