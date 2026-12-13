"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {createUnderrootCandidateController,createUnderrootCandidateAdapter}=require("../underroot_presence_candidate");
const {PROTOCOL}=require("../underroot_travel_candidate");
const snap={type:"underroot_snapshot",protocol:PROTOCOL};
const travel={type:"underroot_travel",target:"underroot_annex",revision:0,requestId:"r1"};
const peer=()=>({accountId:"acct",characterId:"char",selectionEpoch:1,underrootCandidate:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}}});
const row={ok:true,characterId:"char",instanceId:"world",revision:0,region:"underroot_archive",position:{x:966,z:400}};
const deferred=()=>{let resolve,reject;const promise=new Promise((r,j)=>{resolve=r;reject=j});return {promise,resolve,reject}};
test("candidate fencing denies reconnect while predecessor mutation is outstanding",async()=>{
 const pending=deferred();let calls=0;
 const controller=createUnderrootCandidateController({snapshot:async()=>row,travel:async()=>{calls++;return pending.promise}},{now:()=>1});
 const old=peer(),replacement=peer();let connected=true;
 a.equal((await controller.handle(old,snap,()=>connected)).ok,true);
 const task=controller.handle(old,travel,()=>connected);
 await Promise.resolve();a.equal(calls,1);
 connected=false;
 a.equal((await controller.handle(replacement,snap,()=>true)).code,"busy");
 pending.resolve({...row,revision:1,region:"underroot_annex"});
 a.equal(await task,null);
 a.equal((await controller.handle(replacement,snap,()=>true)).ok,true);
 a.equal(old.underrootBusy,false);
});
test("expired or switched identity during awaited snapshot cannot begin mutation",async()=>{
 for(const change of ["expired","switched","disconnected"]){
  const p=peer(),hold=deferred();let time=1,connected=true,calls=0,reads=0;
  const c=createUnderrootCandidateController({snapshot:async()=>++reads===1?row:hold.promise,travel:async()=>{calls++;return row}},{now:()=>time});
  await c.handle(p,snap,()=>connected);
  const task=c.handle(p,travel,()=>connected);
  if(change==="expired")time=1000001;
  if(change==="switched")p.selectionEpoch++;
  if(change==="disconnected")connected=false;
  hold.resolve(row);
  a.equal(await task,null);a.equal(calls,0);a.equal(p.underrootBusy,false);
 }
});
test("database failure releases candidate fence; untrusted fields and missing capability denied",async()=>{
 const p=peer();let broken=true;
 const c=createUnderrootCandidateController({snapshot:async()=>{if(broken)throw Error("private");return row}},{now:()=>1});
 a.deepEqual(await c.handle(p,snap,()=>true),{ok:false,code:"storage_unavailable"});
 broken=false;a.equal((await c.handle(p,snap,()=>true)).ok,true);
 a.equal((await c.handle(p,{...travel,accountId:"other"},()=>true)).code,"invalid_request");
 p.underrootCandidate=false;a.equal((await c.handle(p,snap,()=>true)).code,"unauthorized");
});
test("adapter uses fixed parameterized statements and fails on malformed responses",async()=>{
 const seen=[];
 const db={query:async(sql,args)=>{seen.push({sql,args});return {rows:[{result:row}]}}};
 const adapter=createUnderrootCandidateAdapter(db);
 const account="untrusted'identifier";
 await adapter.snapshot(account,"char");
 await adapter.travel(account,"char","world",travel);
 await adapter.step(account,"char","world",0,1,0,50);
 a.equal(seen.length,3);
 a.ok(seen.every(x=>!x.sql.includes(account)&&x.args[0]===account));
 await a.rejects(createUnderrootCandidateAdapter({query:async()=>({rows:[]})}).snapshot("a","b"),/invalid database response/);
});

test("transcription dispatch is private, revision-bound, and uses trusted identity",async()=>{
 const p=peer();p.underrootExclusive=true;let calls=[];
 const c=createUnderrootCandidateController({snapshot:async()=>row,vault:async()=>row,transcribe:async(...args)=>{calls.push(args);return {ok:true,revision:0}}},{now:()=>1});
 const req={type:"underroot_transcribe",revision:0,choice:"share"};
 a.equal(c.transcriptionEnabled,true);
 a.equal((await c.handle(p,req,()=>true)).code,"snapshot_required");
 await c.handle(p,snap,()=>true);
 a.equal((await c.handle(p,{...req,accountId:"forged"},()=>true)).code,"invalid_request");
 a.equal((await c.handle(p,{...req,revision:1},()=>true)).code,"stale_revision");
 p.underrootExclusive=false;a.equal((await c.handle(p,req,()=>true)).code,"unauthorized");p.underrootExclusive=true;
 a.equal((await c.handle(p,req,()=>true)).ok,true);
 a.deepEqual(calls,[["acct","char","world",req]]);
});
test("transcription opt-in requires vault and parameterizes SQL",async()=>{
 const seen=[],db={query:async(sql,args)=>{seen.push({sql,args});return {rows:[{result:{ok:true}}]}}};
 a.equal(createUnderrootCandidateAdapter(db,{transcription:true}).transcribe,undefined);
 const adapter=createUnderrootCandidateAdapter(db,{vault:true,transcription:true});
 await adapter.transcribe("acct","char","world",{revision:4,choice:"preserve"});
 a.deepEqual(seen,[{sql:"SELECT exterior_qa.transcribe($1,$2,$3,$4,$5) AS result",args:["acct","char","world",4,"preserve"]}]);
});
