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

test("all ten server note positions and both eligibility contracts match native authored field data",()=>{
 const fs=require("node:fs"),path=require("node:path");
 const root=path.resolve(__dirname,"../../..");
 const field=fs.readFileSync(path.join(root,"scripts/underroot/field_notes.gd"),"utf8");
 const discovery=fs.readFileSync(path.join(root,"scripts/underroot/companion_discovery.gd"),"utf8");
 const sql=fs.readFileSync(path.join(root,"multiplayer/server/candidates/underroot_bound_companions.sql"),"utf8");
 const {centers}=require("../content/underroot_routes_candidate.json");
 const {clearArrival}=require("../underroot_travel_candidate");
 const region="underroot_lumenwater",[cx,cz]=centers[region];
 const records=new Map([...field.matchAll(/"([a-z_]+)":\{"at":Vector3\(([-.0-9]+),0,([-.0-9]+)\)/g)].map(m=>[m[1],[cx+Number(m[2]),cz+Number(m[3])]]));
 const positions=new Map([...sql.matchAll(/\('([a-z_]+)',([-.0-9]+),([-.0-9]+)\)/g)].map(m=>[m[1],[Number(m[2]),Number(m[3])]]));
 a.equal(records.size,10);a.equal(positions.size,10);
 for(const [note,[x,z]] of records){a.deepEqual(positions.get(note),[x,z],note);a.ok(clearArrival(region,{x,z}),note);}
 const candidates=[...discovery.matchAll(/"id": "(chorling:[a-z]+)",[\s\S]*?"observations": \[([^\]]+)\]/g)];
 const claims=[...sql.matchAll(/WHEN '(chorling:[a-z]+)' THEN px:=([-.0-9]+); pz:=([-.0-9]+); need:=ARRAY\[([^\]]+)\]/g)];
 a.equal(candidates.length,2);a.equal(claims.length,2);
 for(const [,id,requires] of candidates){
  const row=claims.find(x=>x[1]===id);a.ok(row,id);
  const need=[...requires.matchAll(/"([a-z_]+)"/g)].map(m=>m[1]);
  a.deepEqual([...row[4].matchAll(/'([a-z_]+)'/g)].map(m=>m[1]),need);
  a.deepEqual([Number(row[2]),Number(row[3])],records.get(need.at(-1)));
 }
 a.ok(field.includes("var best:=1.6"));a.ok(sql.includes(">2.56"));
});
