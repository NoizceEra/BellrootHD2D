"use strict";
// Moderation ack oracle (queued by #753): peer ids are a stable HMAC,
// so chat_mute/chat_report ack-vs-error was a free online test, hidden
// players included. Uniform ack: every well-formed id acks identically
// (visible/hidden/offline/fabricated/self/alt), moderation still lands
// on real targets incl. hidden, phantom mutes session-record by id so
// cooldown/limit behaviour matches, and over-cap reports ack like
// filed ones. Shape-only refusals remain. Snapshot residual: only a
// visible target lands account/durable-keyed; hidden/home targets
// session-mute exactly like fabricated ids, or the ignore list in
// the next social_state confirms their presence and handle.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,createReportStore}=require("../world_social");

function fixture(){
 let now=100000;const seen=[],everyone=new Map(),store=createReportStore();
 const mk=(id,name,extra={})=>{const ws={},p={id,name,joined:true,characterId:"char-"+id,x:0,z:0,...extra};
  everyone.set(ws,p);return {ws,p}};
 const bob=mk("b","Bob",{accountId:"acct-b"});
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),
  peers:new Map([[bob.ws,bob.p]]),near:()=>true,clock:()=>now,everyone,reportStore:store});
 return {seen,everyone,store,bob,social,mk,advance:ms=>{now+=ms},
  last:()=>seen.at(-1).msg};
}

test("chat_mute ack identical for visible, hidden, offline, fabricated, self, alt",()=>{
 const f=fixture();
 f.mk("vis","Vis",{accountId:"acct-vis"});
 f.mk("hid","Hid",{accountId:"acct-hid",showPresence:false});
 f.mk("b-alt","BobAlt",{accountId:"acct-b"});
 for(const target_id of ["vis","hid","gone","acct_fabricated","b","b-alt"]){
  f.advance(600);
  f.social.handle(f.bob.ws,f.bob.p,{type:"chat_mute",target_id,muted:true});
  assert.deepEqual(f.last(),{type:"chat_mute_ack",id:target_id,muted:true},target_id);
 }
 // Only the visible target lands account-keyed; hidden, phantom,
 // self and alt session-mute by id only, indistinguishable in the
 // snapshot ignore list and on reconnect.
 assert(f.bob.p.mutedAccounts.has("acct-vis"));
 assert.equal(f.bob.p.mutedAccounts.size,1);
 assert(f.bob.p.muted.has("hid")&&f.bob.p.muted.has("gone"));
 // Cooldown parity: toggling a phantom inside the window refuses
 // exactly like toggling a real target; no-op re-mute acks free.
 f.social.handle(f.bob.ws,f.bob.p,{type:"chat_mute",target_id:"gone",muted:false});
 assert.equal(f.last().code,"mute_cooldown","phantom toggle cools down");
 f.social.handle(f.bob.ws,f.bob.p,{type:"chat_mute",target_id:"gone",muted:true});
 assert.deepEqual(f.last(),{type:"chat_mute_ack",id:"gone",muted:true},"phantom no-op free");
 // Self shadow entry never suppresses own echo.
 f.advance(2000);
 f.social.handle(f.bob.ws,f.bob.p,{type:"chat",channel:"world",text:"still heard"});
 assert(f.seen.some(e=>e.ws===f.bob.ws&&e.msg.type==="chat"&&e.msg.text==="still heard"));
});

test("chat_report ack identical across classes; hidden lands, phantom/self file nothing",()=>{
 const f=fixture();
 f.mk("vis","Vis",{accountId:"acct-vis"});
 f.mk("hid","Hid",{accountId:"acct-hid",showPresence:false});
 f.mk("b-alt","BobAlt",{accountId:"acct-b"});
 for(const target_id of ["vis","hid","gone","b","b-alt"]){
  f.social.handle(f.bob.ws,f.bob.p,{type:"chat_report",target_id,reason:"spam"});
  assert.deepEqual(f.last(),{type:"chat_report_ack",target_id},target_id);
 }
 assert.deepEqual(f.store.reports.map(r=>r.target_name).sort(),["Hid","Vis"],
  "only real targets filed, hidden included");
 // A well-formed target_id never falls back to a supplied handle.
 f.social.handle(f.bob.ws,f.bob.p,{type:"chat_report",target_id:"gone",handle:"Vis",reason:"spam"});
 assert.deepEqual(f.last(),{type:"chat_report_ack",target_id:"gone"});
 assert.equal(f.store.reports.length,2,"no handle fallback");
});
