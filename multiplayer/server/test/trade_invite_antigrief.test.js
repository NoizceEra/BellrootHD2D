"use strict";
// Trade-invite anti-grief, mirroring world_duel.js: mute/block/hidden
// presence in either direction refuses generically with nothing sent to
// the target, and a declined invite rests the pair for
// TRADE_DECLINE_COOLDOWN_MS so decline cannot be answered with re-spam.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createEconomyController,TRADE_DECLINE_COOLDOWN_MS}=require("../world_economy_controller");
function setup(){
 let now=100000;const out=[],everyone=new Map(),dbBlocks=new Set();
 const inst={map:"chimecross",dungeons:{locked:()=>false},progression:{onCharacterSelected:async()=>{}}};
 for(const name of ["Moss","Fern","Reed"])everyone.set(name,{id:name,name,joined:true,economyEnabled:true,
  accountId:"acct-"+name,characterId:"char-"+name,progressionCharacterId:"char-"+name,inst,x:.6,z:1.8,
  muted:new Set(),blockedAccounts:new Set(),mutedAccounts:new Set(),showPresence:true});
 const repository={economy:{validateOffer:o=>o},
  social:{ready:async()=>true,blockedAccounts:async()=>dbBlocks}};
 const ctl=createEconomyController({repository,everyone,clock:()=>now,send:(ws,msg)=>out.push({ws,msg})});
 const send=async(name,msg)=>{now+=500;await ctl.handle(name,everyone.get(name),msg)};
 const states=name=>out.filter(x=>x.ws===name&&x.msg.type==="trade_state");
 const lastCode=name=>out.filter(x=>x.ws===name&&x.msg.type==="error").at(-1)?.msg.code;
 return {out,everyone,dbBlocks,ctl,send,states,lastCode,advance:ms=>{now+=ms}};
}
test("muted/blocked/hidden either direction: generic refusal, target hears nothing",async()=>{
 for(const mutate of [
  s=>s.everyone.get("Fern").muted.add("Moss"),               // recipient session-muted inviter
  s=>{s.everyone.get("Fern").blockedIds=new Set(["Moss"])},  // recipient session block shield (blockedIds only)
  s=>{s.everyone.get("Moss").blockedIds=new Set(["Fern"])},  // inviter session block shield
  s=>s.everyone.get("Fern").mutedAccounts.add("acct-Moss"),  // recipient durable-muted inviter
  s=>s.everyone.get("Fern").blockedAccounts.add("acct-Moss"),// recipient blocked inviter (cached)
  s=>s.everyone.get("Moss").muted.add("Fern"),               // inviter muted recipient
  s=>s.everyone.get("Moss").blockedAccounts.add("acct-Fern"),// inviter blocked recipient (cached)
  s=>{s.everyone.get("Fern").showPresence=false},            // recipient hidden presence
  s=>{s.everyone.get("Moss").showPresence=false},            // inviter hidden presence
  s=>s.dbBlocks.add("acct-Fern"),                            // durable bidirectional block, cache cold
 ]){
  const s=setup();mutate(s);
  await s.send("Moss",{type:"trade_open",target_id:"Fern"});
  assert.equal(s.lastCode("Moss"),"economy_trade_unavailable");
  assert.equal(s.states("Fern").length,0,"target never notified");
  assert.equal(s.states("Moss").length,0,"no trade created");
 }
});
test("declined invite rests the pair both directions, then re-invite works",async()=>{
 const s=setup();
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 const id=s.states("Fern").at(-1).msg.id;assert(s.states("Fern").at(-1).msg.can_accept);
 await s.send("Fern",{type:"trade_cancel",trade_id:id}); // decline
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 assert.equal(s.lastCode("Moss"),"economy_trade_cooldown");
 assert.equal(s.states("Fern").length,1,"no fresh invite delivered");
 await s.send("Fern",{type:"trade_open",target_id:"Moss"}); // reverse direction rests too
 assert.equal(s.lastCode("Fern"),"economy_trade_cooldown");
 await s.send("Moss",{type:"trade_open",target_id:"Reed"}); // other pairs unaffected
 assert.equal(s.states("Reed").length,1);
 await s.send("Reed",{type:"trade_cancel",trade_id:s.states("Reed").at(-1).msg.id});
 s.advance(TRADE_DECLINE_COOLDOWN_MS);
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 assert.equal(s.states("Fern").length,2,"invite allowed after rest");
});
test("inviter withdraw and post-accept cancel carry no cooldown",async()=>{
 const s=setup();
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 await s.send("Moss",{type:"trade_cancel",trade_id:s.states("Moss").at(-1).msg.id}); // withdraw
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 assert.equal(s.states("Fern").length,2,"re-invite after withdraw");
 const id=s.states("Fern").at(-1).msg.id;
 await s.send("Fern",{type:"trade_accept",trade_id:id});
 await s.send("Fern",{type:"trade_cancel",trade_id:id}); // cancel after accept
 await s.send("Moss",{type:"trade_open",target_id:"Fern"});
 assert.equal(s.states("Fern").filter(x=>x.msg.phase==="invite").length,3,"re-invite after post-accept cancel");
});
test("mute/hide after invite blocks accept and closes the trade",async()=>{
 for(const mutate of [
  s=>s.everyone.get("Fern").muted.add("Moss"),
  s=>{s.everyone.get("Fern").blockedIds=new Set(["Moss"])},
  s=>{s.everyone.get("Moss").showPresence=false},
 ]){
  const s=setup();
  await s.send("Moss",{type:"trade_open",target_id:"Fern"});
  const id=s.states("Fern").at(-1).msg.id;mutate(s);
  await s.send("Fern",{type:"trade_accept",trade_id:id});
  assert.equal(s.lastCode("Fern"),"economy_trade_unavailable");
  assert(s.out.some(x=>x.ws==="Moss"&&x.msg.type==="trade_closed"),"inviter sees generic close");
  assert(!s.states("Fern").some(x=>x.msg.phase==="offer"),"never reaches offer phase");
 }
});
