"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,createReportStore,REPORT_CAP,REPORT_MAX,REPORT_WINDOW_MS}=require("../world_social");

// Two instances (maps) sharing everyone/history/reportStore exactly as
// world_presence wires them: a report filed on one map about a player
// on another must land in the one shared store with server context.
function fixture(){
 let now=1000000;const seen=[];
 const store=createReportStore(),history=[],everyone=new Map();
 const chime={map:"chimecross"},cloud={map:"cloudgrove"};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a",inst:cloud};
 const bob={id:"b",name:"Bob",joined:true,x:0,z:0,accountId:"acct-b",inst:chime};
 const wa={},wb={};everyone.set(wa,alice);everyone.set(wb,bob);
 const send=(ws,msg)=>seen.push({ws,msg});
 const near=(p,q,r)=>Math.hypot(p.x-q.x,p.z-q.z)<=r;
 const socialChime=createWorldSocial({send,peers:new Map([[wb,bob]]),near,clock:()=>now,everyone,worldHistory:history,reportStore:store});
 const socialCloud=createWorldSocial({send,peers:new Map([[wa,alice]]),near,clock:()=>now,everyone,worldHistory:history,reportStore:store});
 return {seen,store,history,everyone,alice,bob,wa,wb,socialChime,socialCloud,
  advance:ms=>{now+=ms},now:()=>now};
}

test("cross-instance report lands in the shared store with server-captured context",()=>{
 const f=fixture();
 // Alice speaks in world chat from Cloudgrove; Bob reports from Chimecross.
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"buy my bells"});
 f.advance(2000);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"cheap bells here"});
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.equal(f.store.reports.length,1);
 assert.equal(f.socialChime.reportCount(),1);
 assert.equal(f.socialCloud.reportCount(),1,"shared store, not per-instance");
 const [r]=f.socialChime.reportSnapshot();
 assert.equal(r.source_name,"Bob");assert.equal(r.target_name,"Alice");
 assert.equal(r.source_region,"chimecross");assert.equal(r.target_region,"cloudgrove");
 assert.equal(r.nearby,false,"different instances are never nearby");
 assert.deepEqual(r.recent_lines.map(l=>l.text),["buy my bells","cheap bells here"]);
 assert.equal(r.target_account,"acct-a","account kept server-side for moderators");
 // The ack carries no account ids or context, and Alice hears nothing.
 const ack=f.seen.find(e=>e.msg.type==="chat_report_ack");
 assert.deepEqual(Object.keys(ack.msg).sort(),["target_id","type"]);
 assert(!f.seen.some(e=>e.ws===f.wa&&e.msg.type!=="chat"),"target is never notified");
 // Snapshot is a copy: mutating it cannot rewrite stored evidence.
 r.recent_lines[0].text="forged";r.target_name="Forged";
 assert.equal(f.store.reports[0].recent_lines[0].text,"buy my bells");
 assert.equal(f.store.reports[0].target_name,"Alice");
});

test("dedupe and rate cap are identity-keyed and survive reconnect",()=>{
 const f=fixture();
 const report=(ws,peer,target_id,reason)=>f.socialChime.handle(ws,peer,{type:"chat_report",target_id,reason});
 report(f.wb,f.bob,"a","spam");
 // Bob reconnects (new peer id, same account): same report dedupes.
 const bob2={...f.bob,id:"b2"},wb2={};f.everyone.set(wb2,bob2);
 report(wb2,bob2,"a","harassment");
 assert.equal(f.store.reports.length,1,"reason cycling does not multiply reports");
 assert.deepEqual(f.seen.at(-1).msg,{type:"chat_report_ack",target_id:"a"},"duplicate ack identical to fresh");
 // Alice reconnects too: dedupe keys on her account, not the session id.
 const alice2={...f.alice,id:"a2"},wa2={};f.everyone.set(wa2,alice2);
 report(wb2,bob2,"a2","spam");
 assert.equal(f.store.reports.length,1,"target account dedupe across sessions");
 // Fill the rest of Bob's budget with distinct targets; the cap then
 // holds for the reconnected session as well.
 for(const id of["c","d","e","f"]){
  f.everyone.set({},{id,name:id.toUpperCase(),joined:true,x:0,z:0,accountId:"acct-"+id,inst:f.bob.inst});
  report(wb2,bob2,id,"spam");
 }
 assert.equal(f.store.reports.length,REPORT_MAX);
 f.everyone.set({},{id:"g",name:"G",joined:true,x:0,z:0,accountId:"acct-g",inst:f.bob.inst});
 report(wb2,bob2,"g","spam");
 assert.equal(f.store.reports.length,REPORT_MAX);
 assert.deepEqual(f.seen.at(-1).msg,{type:"chat_report_ack",target_id:"g"},
  "over-cap ack identical to filed");
 // After the window, Bob may report again (dedupe has expired too).
 f.advance(REPORT_WINDOW_MS+1);
 report(wb2,bob2,"a","spam");
 assert.equal(f.store.reports.length,REPORT_MAX+1);
 assert.deepEqual(f.seen.at(-1).msg,{type:"chat_report_ack",target_id:"a"});
});

test("uniform ack: self, same-account alt, unknown ack and file nothing; bad shape invalid",()=>{
 const f=fixture();
 const alt={...f.bob,id:"b-alt"},walt={};f.everyone.set(walt,alt);
 // Self, alt and unknown ids ack exactly like a filed report (no
 // presence oracle) but store nothing and spend no rate budget.
 for(const target_id of["b","b-alt","nobody"]){
  f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id,reason:"spam"});
  assert.deepEqual(f.seen.at(-1).msg,{type:"chat_report_ack",target_id});
 }
 // Shape-only refusals remain: bad reason, malformed id with no handle.
 for(const msg of[
  {type:"chat_report",target_id:"a",reason:"rudeness"},
  {type:"chat_report",target_id:42,reason:"spam"},
 ]){
  f.socialChime.handle(f.wb,f.bob,msg);
  assert.equal(f.seen.at(-1).msg.code,"invalid_report");
 }
 assert.equal(f.store.reports.length,0);
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.equal(f.store.reports.length,1);
});

test("guest reports key on peer id and capture lines by session id",()=>{
 const f=fixture();
 const guest={id:"g1",name:"Guest",joined:true,x:1,z:0,inst:f.bob.inst},wg={};
 f.everyone.set(wg,guest);
 f.socialChime.handle(wg,guest,{type:"chat",channel:"world",text:"guest line"});
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"g1",reason:"other"});
 const [r]=f.store.reports;
 assert.equal(r.target_account,null);
 assert.equal(r.nearby,true,"same instance within 22u");
 assert.deepEqual(r.recent_lines.map(l=>l.text),["guest line"]);
 // A guest reporter dedupes on their peer id.
 f.socialChime.handle(wg,guest,{type:"chat_report",target_id:"a",reason:"abuse"});
 f.socialChime.handle(wg,guest,{type:"chat_report",target_id:"a",reason:"abuse"});
 assert.equal(f.store.reports.length,2);
 assert.deepEqual(f.seen.at(-1).msg,{type:"chat_report_ack",target_id:"a"});
});

test("shared store stays bounded at the cap, evicting oldest",()=>{
 const f=fixture();
 for(let i=0;i<REPORT_CAP+5;i++){
  const src={id:"s"+i,name:"Src"+i,joined:true,x:0,z:0,accountId:"acct-s"+i,inst:f.bob.inst};
  f.everyone.set({},src);
  f.socialChime.handle({},src,{type:"chat_report",target_id:"a",reason:"spam"});
 }
 assert.equal(f.store.reports.length,REPORT_CAP);
 assert.equal(f.store.reports[0].source_id,"s5","oldest evicted first");
 assert.equal(f.store.reports.at(-1).source_id,"s"+(REPORT_CAP+4));
});

test("context lines are age-bounded and invisible targets are generic-invalid",()=>{
 const f=fixture();
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"old line"});
 f.advance(600001);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"fresh line"});
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>l.text),["fresh line"],
  "stale world lines are not attached as evidence");
 // A target the presence layer considers not receivable (underroot-
 // exclusive / pre-character) acks like everyone else, files nothing.
 const seen=[];
 const social=createWorldSocial({send:(ws,msg)=>seen.push(msg),peers:new Map([[f.wb,f.bob]]),
  near:()=>true,clock:f.now,everyone:f.everyone,worldHistory:f.history,
  reportStore:createReportStore(),canReceive:p=>p.id!=="a"});
 social.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.deepEqual(seen.at(-1),{type:"chat_report_ack",target_id:"a"});
});

test("eviction is fair: prolific source loses its oldest before lone reporters",()=>{
 const f=fixture();
 // Prefill at cap: one source holding half, lone reporters the rest,
 // with a lone report oldest overall.
 for(let i=0;i<REPORT_CAP;i++){
  const prolific=i%2===1;
  f.store.reports.push({source_id:prolific?"p":"lone"+i,source_key:prolific?"acct:p":"acct:lone"+i,
   target_id:"x",target_key:"acct:x",reason:"spam",at:f.now()-1000+i,recent_lines:[]});
 }
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.equal(f.store.reports.length,REPORT_CAP);
 assert.equal(f.store.reports[0].source_id,"lone0","oldest lone report survives");
 assert(!f.store.reports.some(r=>r.source_id==="p"&&r.at===f.now()-999),
  "prolific source's oldest was evicted instead");
});
