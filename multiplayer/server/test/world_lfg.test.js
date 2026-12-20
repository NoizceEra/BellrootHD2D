"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,LFG_CAP,LFG_TTL_MS}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,map,extra={})=>({id,name,joined:true,x:12,z:-34,classId:"bellstaff",
  inst:{map},accountId:"acct-"+id,lastChatAt:0,...extra});
 const alice=mk("a","Alice","chimecross",{trialProgress:{level:7}}),
  bob=mk("b","Bob","cloudgrove"),cara=mk("c","Cara","fogwood"),
  dana=mk("d","Dana","fogwood",{showPresence:false}),
  erin=mk("e","Erin","fogwood",{partyId:"p1"});
 const everyone=new Map([alice,bob,cara,dana,erin].map(p=>[{},p]));
 const wsOf=p=>[...everyone].find(([,q])=>q===p)[0];
 // Two instance socials sharing one board, as presence wires them.
 const lfgBoard=new Map();
 const peersA=new Map([[wsOf(alice),alice]]);
 const socialA=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers:peersA,everyone,lfgBoard,near:()=>false,clock:()=>now});
 const socialB=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers:new Map([[wsOf(bob),bob]]),everyone,lfgBoard,near:()=>false,clock:()=>now});
 return {alice,bob,cara,dana,erin,everyone,lfgBoard,socialA,socialB,seen,wsOf,
  advance:ms=>{now+=ms},
  list:()=>seen.filter(e=>e.msg.type==="lfg").at(-1)?.msg,
  ack:()=>seen.filter(e=>e.msg.type==="lfg_ack").at(-1)?.msg,
  errors:()=>seen.filter(e=>e.msg.type==="error").map(e=>e.msg.code)};
}
test("list yourself, browse server-wide across instances, no coords/account ids",()=>{
 const s=setup();
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"Harmony Bell run, need a rootwarden"});
 assert.equal(s.ack().listed,true);assert.equal(s.ack().minutes_left,30);assert.equal(s.ack().hidden,false);
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 const l=s.list();assert.equal(l.total,1);assert.equal(l.self_listed,false);
 const row=l.players[0];
 assert.equal(row.name,"Alice");assert.equal(row.region,"chimecross");
 assert.equal(row.class_id,"bellstaff");assert.equal(row.level,7);
 assert.equal(row.note,"Harmony Bell run, need a rootwarden");assert.equal(row.self,false);
 assert(!JSON.stringify(l).includes("acct-"),"account ids never sent");
 assert(!("x" in row)&&!("z" in row),"no coordinates");
 // Self sees own listing marked, generic note allowed.
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"set"});
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().self_listed,true);
 assert.equal(s.list().players[0].name,"Bob");assert.equal(s.list().players[0].self,true);
 assert.equal(s.list().players[0].note,"");assert.equal(s.list().players[0].level,null);
});
test("note bounds + injection refused, refusals spend no cooldown",()=>{
 const s=setup();
 for(const note of ["x".repeat(81),"see https://evil.example",42,{}])
  s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note});
 assert.deepEqual(s.errors(),Array(4).fill("invalid_lfg"));
 assert.equal(s.lfgBoard.size,0);
 // Control/bidi characters are stripped by the chat sanitizer, not stored.
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"bell\u0007 run\u202e now"});
 assert.equal(s.ack().note,"bell run now");
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"bogus"});
 assert.equal(s.errors().at(-1),"invalid_lfg");
});
test("shared chat cooldown + dedupe govern listing; list has its own 2s pace",()=>{
 const s=setup();
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"chat",channel:"world",text:"hello roots"});
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"bell run"});
 assert.deepEqual(s.errors(),["chat_cooldown"],"chat just sent blocks listing");
 s.advance(1800);
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"bell run"});
 assert.equal(s.ack().listed,true);
 s.advance(1800);
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"Bell Run!"});
 assert.equal(s.errors().at(-1),"chat_duplicate","identical re-list suppressed");
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"fen vault instead"});
 assert.equal(s.ack().note,"fen vault instead","rephrased update works");
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"list"});
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"list"});
 assert.equal(s.errors().at(-1),"lfg_cooldown");
 s.advance(2000);
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"list",filter:"<script>"});
 assert.equal(s.errors().at(-1),"invalid_lfg");
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"list",filter:"fen"});
 assert.equal(s.list().total,1,"filter matches note; refusal spent no cooldown");
});
test("expiry, clear, party join and disconnect all end a listing",()=>{
 const s=setup();
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"bell run"});
 s.advance(LFG_TTL_MS+1);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().total,0,"expired listing pruned");
 assert.equal(s.lfgBoard.size,0);
 // Clear is idempotent and immediate.
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"set",note:"vault"});
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"clear"});
 assert.deepEqual([s.ack().listed,s.ack().was_listed],[false,true]);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"clear"});
 assert.equal(s.ack().was_listed,false);
 // Already in a party: refused, and a stale listing is dropped.
 s.advance(2000);
 s.socialA.handle(s.wsOf(s.erin),s.erin,{type:"lfg",action:"set",note:"anyone?"});
 assert.equal(s.errors().at(-1),"lfg_in_party");
 s.lfgBoard.set("c",{note:"stale",expiresAt:Date.now()+LFG_TTL_MS});
 s.cara.partyId="p9"; // joined a party after listing
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().total,0,"party member pruned from board");
 assert(!s.lfgBoard.has("c"));
 // Disconnect: seeker gone from the world map, listing pruned on browse.
 s.lfgBoard.set("c",{note:"gone",expiresAt:Date.now()+LFG_TTL_MS});
 s.cara.partyId=null;s.everyone.delete(s.wsOf(s.cara));
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().total,0);assert.equal(s.lfgBoard.size,0);
});
test("presence opt-out and mute/block hide silently in both directions",()=>{
 const s=setup();
 s.socialA.handle(s.wsOf(s.dana),s.dana,{type:"lfg",action:"set",note:"quiet bell run"});
 assert.equal(s.ack().hidden,true,"opted-out seeker told only their own ack");
 s.advance(2000);
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"set",note:"bell run"});
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.deepEqual(s.list().players.map(p=>p.name),["Alice"],"opt-out hidden from others");
 s.advance(2000);
 s.socialA.handle(s.wsOf(s.dana),s.dana,{type:"lfg",action:"list"});
 assert(s.list().players.some(p=>p.name==="Dana"&&p.self),"opt-out still sees self");
 // Bob blocked Alice: her listing vanishes for him, no signal either way.
 s.bob.blockedAccounts=new Set(["acct-a"]);
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().total,0);
 // Alice muted Bob: Bob's listing vanishes for her.
 s.alice.muted=new Set(["b"]);
 s.advance(2000);
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"set",note:"vault"});
 s.advance(2000);
 s.socialA.handle(s.wsOf(s.alice),s.alice,{type:"lfg",action:"list"});
 assert(!s.list().players.some(p=>p.name==="Bob"),"muted seeker hidden");
 assert.deepEqual(s.errors(),[],"no signal");
});
test("board list is capped with total + truncated flag",()=>{
 const s=setup();
 for(let i=0;i<LFG_CAP+10;i++){
  const p={id:"x"+i,name:"Seeker"+i,joined:true,classId:"bellstaff",inst:{map:"chimecross"},lastChatAt:0};
  s.everyone.set({},p);
  s.lfgBoard.set(p.id,{note:"run "+i,expiresAt:100000+LFG_TTL_MS});
 }
 s.socialB.handle(s.wsOf(s.bob),s.bob,{type:"lfg",action:"list"});
 assert.equal(s.list().players.length,LFG_CAP);
 assert.equal(s.list().total,LFG_CAP+10);assert.equal(s.list().truncated,true);
});
