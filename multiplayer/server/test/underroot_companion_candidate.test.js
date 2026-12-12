"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {createUnderrootCandidateAdapter,createUnderrootCandidateController}=require("../underroot_presence_candidate");
const {PROTOCOL}=require("../underroot_travel_candidate");
const snapshot={ok:true,characterId:"char",instanceId:"private",region:"underroot_lumenwater",position:{x:755,z:409},revision:0};
const request={type:"underroot_companion",revision:0,requestId:"claim",operation:"befriend",target:"chorling:gleamcoil"};
const makePeer=()=>({id:"peer",accountId:"account",characterId:"char",selectionEpoch:1,underrootCandidate:true,underrootExclusive:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}}});
test("companion capability opt-in and SQL parameters bound to authenticated identity",async()=>{
 const calls=[];
 const db={query:async(sql,args)=>{calls.push({sql,args});return {rows:[{result:{ok:true}}]}}};
 const off=createUnderrootCandidateAdapter(db),on=createUnderrootCandidateAdapter(db,{companions:true});
 a.equal(off.companion,undefined);a.equal(typeof on.companion,"function");
 await on.companion("account","char","private",request);
 a.deepEqual(calls,[{sql:"SELECT travel_qa.companion_action($1,$2,$3,$4,$5,$6,$7) AS result",args:["account","char","private",0,"claim","befriend","chorling:gleamcoil"]}]);
});
test("strict companion request boundary rejects forged position, journal, scope and rewards",async()=>{
 const calls=[],adapter={snapshot:async()=>snapshot,companion:async(...args)=>{calls.push(args);return {ok:false,code:"notes_required"}}};
 const c=createUnderrootCandidateController(adapter,{now:()=>0,clock:()=>0});
 const p=makePeer(),current=()=>true;
 a.equal(c.companionsEnabled,true);
 a.equal((await c.handle(p,request,current)).code,"snapshot_required");
 a.ok((await c.handle(p,{type:"underroot_snapshot",protocol:PROTOCOL},current)).ok);
 for(const extra of [{position:{x:755,z:409}},{observations:["spring","waterline","shell_imprint"]},{accountId:"other"},{characterId:"other"},{owned:true},{reward:1},{instanceId:"other"},{operation:"grant"},{target:[]}]){
  a.equal((await c.handle(p,{...request,...extra},current)).code,"invalid_request");
 }
 a.equal(calls.length,0);
 a.equal((await c.handle(p,request,current)).code,"notes_required");
 a.equal(calls.length,1);
 a.deepEqual(calls[0],["account","char","private",request]);
 p.underrootExclusive=false;
 a.equal((await c.handle(p,request,current)).code,"unauthorized");
 p.underrootExclusive=true;p.underrootAuthExpiry=0;
 a.equal((await c.handle(p,request,current)).code,"unauthorized");
 const off=createUnderrootCandidateController({snapshot:async()=>snapshot},{now:()=>0,clock:()=>0});
 a.equal(off.companionsEnabled,false);
 a.equal((await off.handle(makePeer(),request,current)).code,"unauthorized");
});
