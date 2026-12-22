"use strict";
// Offline report-by-handle: chat_report resolves online peers by id;
// when nobody resolves, msg.handle goes through the mail directory
// (existing character handles only) and files into the same shared
// store/dedupe/rate cap. Guest offenders stay unreportable.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,createReportStore}=require("../world_social");

function harness({directory=true}={}){
 let now=100000;const seen=[];
 const accounts=new Map([["alice",{account_id:"acct-a",handle:"Alice"}],
  ["bob",{account_id:"acct-b",handle:"Bob"}],["cara",{account_id:"acct-c",handle:"Cara"}],
  ["dana",{account_id:"acct-d",handle:"Dana"}],["erin",{account_id:"acct-e",handle:"Erin"}],
  ["faye",{account_id:"acct-f",handle:"Faye"}],["gwen",{account_id:"acct-g",handle:"Gwen"}]]);
 const peers=new Map();
 const store=createReportStore();
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,
  near:()=>true,clock:()=>now,reportStore:store,
  directory:directory?{async mailTarget(handle,actor){
   if(typeof handle!=="string"||!/^[a-zA-Z0-9_]{2,20}$/.test(handle))return null;
   const row=accounts.get(handle.toLowerCase());
   return !row||row.account_id===actor?null:row;
  }}:null});
 const join=(id,name,accountId)=>{const ws={},peer={id,name,joined:true,x:0,z:0,accountId};
  peers.set(ws,peer);return {ws,peer}};
 const of=(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const errors=ws=>of(ws,"error").map(m=>m.code);
 const flush=()=>new Promise(r=>setImmediate(r));
 return {seen,peers,store,social,join,of,errors,flush,advance:ms=>{now+=ms}};
}

test("offline account is reportable by handle; canonical name, no account id on wire",async()=>{
 const s=harness();const bob=s.join("b","Bob","acct-b");
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"alice",reason:"spam"});
 await s.flush();
 assert.deepEqual(s.of(bob.ws,"chat_report_ack"),[{type:"chat_report_ack",target_id:null}]);
 assert.equal(s.store.reports.length,1);
 const r=s.store.reports[0];
 assert.equal(r.target_id,null);assert.equal(r.target_key,"acct:acct-a");
 assert.equal(r.target_name,"Alice","canonical handle, not client casing");
 assert.equal(r.target_account,"acct-a");assert.equal(r.target_region,null);
 assert.equal(r.nearby,false);assert.equal(r.offline,true);
 assert.equal(r.source_key,"acct:acct-b");
});

test("recent lines survive logoff as context; whisper only for its recipient",async()=>{
 const s=harness();const alice=s.join("acct_hmacalice","Alice","acct-a");
 const bob=s.join("b","Bob","acct-b"),cara=s.join("c","Cara","acct-c");
 s.social.handle(alice.ws,alice.peer,{type:"chat",channel:"world",text:"world abuse"});
 s.advance(2000);
 s.social.handle(alice.ws,alice.peer,{type:"chat",channel:"whisper",target_id:"b",text:"whisper abuse"});
 s.peers.delete(alice.ws); // logs off before either report
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"harassment"});
 await s.flush();
 assert.deepEqual(s.store.reports[0].recent_lines.map(l=>l.text),
  ["world abuse","whisper abuse"]);
 s.advance(2000);
 s.social.handle(cara.ws,cara.peer,{type:"chat_report",handle:"Alice",reason:"harassment"});
 await s.flush();
 assert.deepEqual(s.store.reports[1].recent_lines.map(l=>l.text),["world abuse"],
  "bystander report must not extract Bob's whisper");
});

test("self/nonexistent/guest handles ack uniformly and file nothing; malformed shape invalid",async()=>{
 const s=harness();const bob=s.join("b","Bob","acct-b");
 // Well-formed handles ack immediately and uniformly, real or not.
 for(const handle of["Bob","Nobody","Guest Name","x".repeat(21)]){
  s.advance(2000);
  s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle,reason:"spam"});
  assert.deepEqual(s.seen.at(-1).msg,{type:"chat_report_ack",target_id:null},
   "ack before lookup, identical for "+handle);
  await s.flush();
 }
 // Shape-only refusals: malformed handle, bad reason, no target at all.
 for(const msg of[
  {type:"chat_report",handle:42,reason:"spam"},
  {type:"chat_report",handle:"Alice",reason:"rude"},
  {type:"chat_report",reason:"spam"},
 ]){s.advance(2000);s.social.handle(bob.ws,bob.peer,msg);await s.flush()}
 assert.deepEqual(s.errors(bob.ws),Array(3).fill("invalid_report"));
 assert.equal(s.store.reports.length,0);
 assert.equal(s.store.windows.size,0,"refusals spend no rate budget");
 // No directory (guest-only server): same generic refusal.
 const t=harness({directory:false});const dana=t.join("d","Dana","acct-d");
 t.social.handle(dana.ws,dana.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await t.flush();
 assert.deepEqual(t.errors(dana.ws),["invalid_report"]);
 assert.equal(t.store.reports.length,0);
});

test("online and offline reports of the same account dedupe both directions",async()=>{
 const s=harness();const alice=s.join("acct_hmacalice","Alice","acct-a");
 const bob=s.join("b","Bob","acct-b");
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",target_id:"acct_hmacalice",reason:"spam"});
 assert.equal(s.store.reports.length,1);
 s.peers.delete(alice.ws);s.advance(2000);
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"abuse"});
 await s.flush();
 assert.equal(s.of(bob.ws,"chat_report_ack").length,2,"duplicate acked identically");
 assert.equal(s.store.reports.length,1,"no double file across online/offline");
 // Reverse: offline first, then online under a fresh session id.
 const t=harness();const cara=t.join("c","Cara","acct-c");
 t.social.handle(cara.ws,cara.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await t.flush();assert.equal(t.store.reports.length,1);
 t.join("acct_hmacalice","Alice","acct-a");t.advance(2000);
 t.social.handle(cara.ws,cara.peer,{type:"chat_report",target_id:"acct_hmacalice",reason:"spam"});
 assert.equal(t.of(cara.ws,"chat_report_ack").length,2);
 assert.equal(t.store.reports.length,1);
});

test("offline reports share the 5-per-window budget; duplicates stay free",async()=>{
 const s=harness();const bob=s.join("b","Bob","acct-b");
 for(const handle of["Alice","Cara","Dana","Erin","Faye"]){
  s.advance(2000);
  s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle,reason:"spam"});
  await s.flush();
 }
 assert.equal(s.store.reports.length,5);
 s.advance(2000);
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Gwen",reason:"spam"});
 await s.flush();
 assert.deepEqual(s.errors(bob.ws),[],"over-cap acks like filed");
 assert.equal(s.store.reports.length,5);
 s.advance(2000); // duplicate of a filed report still acks
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 assert.equal(s.of(bob.ws,"chat_report_ack").length,7,"filed, over-cap and duplicate all ack");
 assert.equal(s.store.reports.length,5);
});

test("handle report of an online account files against the online peer",async()=>{
 const s=harness();s.join("acct_hmacalice","Alice","acct-a");
 const bob=s.join("b","Bob","acct-b");
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 const r=s.store.reports[0];
 assert.equal(r.target_id,"acct_hmacalice");
 assert.equal(r.target_key,"peer:acct_hmacalice");
 assert.equal(r.nearby,true);assert.equal(r.offline,undefined);
});

test("online same-name guest makes the handle ambiguous; ack, no file, until they leave",async()=>{
 const s=harness();const guest=s.join("g1","Alice",null);
 const bob=s.join("b","Bob","acct-b");
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 assert.deepEqual(s.errors(bob.ws),[]);
 assert.equal(s.of(bob.ws,"chat_report_ack").length,1);
 assert.equal(s.store.reports.length,0,"must not blame the account holder for a guest");
 s.peers.delete(guest.ws);s.advance(2000);
 s.social.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 assert.equal(s.store.reports.length,1);
});

test("guest reporter can report an offline account; lookup spacing bounds probing",async()=>{
 const s=harness();const guest=s.join("g1","Guest",null);
 s.social.handle(guest.ws,guest.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 assert.equal(s.store.reports.length,1);
 assert.equal(s.store.reports[0].source_key,"peer:g1");
 // Immediate second lookup acks and drops, spends nothing.
 s.social.handle(guest.ws,guest.peer,{type:"chat_report",handle:"Cara",reason:"spam"});
 await s.flush();
 assert.deepEqual(s.errors(guest.ws),[]);
 assert.equal(s.of(guest.ws,"chat_report_ack").length,2);
 assert.equal(s.store.reports.length,1);
 s.advance(2000);
 s.social.handle(guest.ws,guest.peer,{type:"chat_report",handle:"Cara",reason:"spam"});
 await s.flush();
 assert.equal(s.store.reports.length,2);
});

test("directory failure and reporter leaving mid-lookup file nothing",async()=>{
 const s=harness();const bob=s.join("b","Bob","acct-b");
 // Rebuild with a throwing directory via a fresh social on same store.
 const throwing=createWorldSocial({send:(ws,msg)=>s.seen.push({ws,msg}),peers:s.peers,
  near:()=>true,clock:()=>200000,reportStore:s.store,
  directory:{async mailTarget(){throw new Error("db down")}}});
 throwing.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 await s.flush();
 assert.deepEqual(s.errors(bob.ws),[],"directory failure acks uniformly");
 assert.equal(s.store.reports.length,0);
 // Deferred lookup; reporter disconnects before it resolves.
 let resolve;const deferred=createWorldSocial({send:(ws,msg)=>s.seen.push({ws,msg}),
  peers:s.peers,near:()=>true,clock:()=>300000,reportStore:s.store,
  directory:{mailTarget:()=>new Promise(r=>{resolve=r})}});
 deferred.handle(bob.ws,bob.peer,{type:"chat_report",handle:"Alice",reason:"spam"});
 s.peers.delete(bob.ws);
 resolve({account_id:"acct-a",handle:"Alice"});
 await s.flush();
 assert.equal(s.store.reports.length,0,"no filing for a departed reporter");
 assert.equal(s.of(bob.ws,"chat_report_ack").length,2,
  "uniform acks went out before the lookups resolved");
});
