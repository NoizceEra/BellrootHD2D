"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {createUnderrootCandidateAdapter,createUnderrootCandidateController}=require("../underroot_presence_candidate");
const {PROTOCOL}=require("../underroot_travel_candidate");

const snapshot={ok:true,characterId:"char",instanceId:"private",region:"underroot_lumenwater",position:{x:755,z:409},revision:7};
const request={type:"underroot_vault",revision:7,requestId:"vault-claim",operation:"claim",target:""};
const makePeer=()=>({id:"peer",accountId:"account",characterId:"char",selectionEpoch:1,underrootCandidate:true,underrootExclusive:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}}});

test("vault capability opt-in and SQL parameters are bound to authenticated identity",async()=>{
 const calls=[];
 const db={query:async(sql,args)=>{calls.push({sql,args});return {rows:[{result:{ok:true}}]}}};
 const off=createUnderrootCandidateAdapter(db),on=createUnderrootCandidateAdapter(db,{vault:true});
 a.equal(off.vault,undefined);
 a.equal(typeof on.vault,"function");
 await on.vault("account","char","private",request);
 a.deepEqual(calls,[{
  sql:"SELECT travel_qa.vault_action($1,$2,$3,$4,$5,$6,$7) AS result",
  args:["account","char","private",7,"vault-claim","claim",""]
 }]);
});

test("vault boundary requires snapshot, consent, authenticated exclusive access and exact fields",async()=>{
 const calls=[];
 const adapter={snapshot:async()=>snapshot,vault:async(...args)=>{calls.push(args);return {ok:true,revision:8}}};
 const c=createUnderrootCandidateController(adapter,{now:()=>0,clock:()=>0});
 const p=makePeer(),current=()=>true;
 a.equal(c.vaultEnabled,true);
 a.equal((await c.handle(p,request,current)).code,"snapshot_required");
 a.ok((await c.handle(p,{type:"underroot_snapshot",protocol:PROTOCOL},current)).ok);
 for(const operation of ["state","consent","strike","claim"]){
  const req={...request,operation,target:operation==="strike"?"vault_listener":"",requestId:`vault-${operation}`};
  a.ok((await c.handle(p,req,current)).ok,operation);
 }
 a.equal(calls.length,4);
 for(const [index,operation] of ["state","consent","strike","claim"].entries()){
  a.deepEqual(calls[index],["account","char","private",{...request,operation,target:operation==="strike"?"vault_listener":"",requestId:`vault-${operation}`}]);
 }
 for(const extra of [
  {stage:2},{contribution:10},{damage:999},{reward:"relic"},
  {accountId:"other"},{characterId:"other"},{instanceId:"other"},
  {position:{x:0,z:0}},{operation:"grant"},{target:[]}
 ])a.equal((await c.handle(p,{...request,...extra},current)).code,"invalid_request");
 a.equal(calls.length,4);
 p.underrootExclusive=false;
 a.equal((await c.handle(p,request,current)).code,"unauthorized");
 p.underrootExclusive=true;p.underrootAuthExpiry=0;
 a.equal((await c.handle(p,request,current)).code,"unauthorized");
 const off=createUnderrootCandidateController({snapshot:async()=>snapshot},{now:()=>0,clock:()=>0});
 a.equal(off.vaultEnabled,false);
 a.equal((await off.handle(makePeer(),request,current)).code,"unauthorized");
});

test("vault request is fenced when the authenticated identity becomes stale",async()=>{
 let releaseSnapshot;
 const waiting=new Promise(resolve=>{releaseSnapshot=resolve});
 const adapter={
  snapshot:async()=>{await waiting;return snapshot},
  vault:async()=>{throw Error("stale identity must not reach vault storage")}
 };
 const c=createUnderrootCandidateController(adapter,{now:()=>0,clock:()=>0});
 const p=makePeer();
 const pending=c.handle(p,{type:"underroot_snapshot",protocol:PROTOCOL},()=>true);
 p.selectionEpoch=2;
 releaseSnapshot();
 a.equal(await pending,null);
 a.equal(p.underrootBusy,false);
});

test("vault operations are process-locally fenced per character",async()=>{
 let releaseSnapshot;
 const waiting=new Promise(resolve=>{releaseSnapshot=resolve});
 const adapter={snapshot:async()=>{await waiting;return snapshot},vault:async()=>({ok:true})};
 const c=createUnderrootCandidateController(adapter,{now:()=>0,clock:()=>0});
 const first=makePeer(),replacement=makePeer();
 const pending=c.handle(first,{type:"underroot_snapshot",protocol:PROTOCOL},()=>true);
 a.equal((await c.handle(replacement,{type:"underroot_snapshot",protocol:PROTOCOL},()=>true)).code,"busy");
 releaseSnapshot();
 a.ok((await pending).ok);
});
