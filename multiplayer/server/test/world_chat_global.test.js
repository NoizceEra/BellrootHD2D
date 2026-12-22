"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {createWorldSocial}=require("../world_social");
// Two instances (different maps) sharing one server-wide `everyone` map
// and one world history, exactly as world_presence wires them.
function fixture(){
 let now=100000;
 const sent=[];
 const send=(ws,message)=>sent.push({ws,message});
 const near=(l,r,rad)=>Math.hypot(l.x-r.x,l.z-r.z)<=rad;
 const everyone=new Map(),worldHistory=[];
 const mk=(peers)=>createWorldSocial({send,peers,near,clock:()=>now,everyone,worldHistory});
 const peersA=new Map(),peersB=new Map();
 const aWs={},bWs={},homeWs={},muteWs={};
 const alice={id:"a",name:"Alice",joined:true,characterId:"char-a",x:0,z:0,accountId:"acct-a"};
 const bob={id:"b",name:"Bob",joined:true,characterId:"char-b",x:0,z:0,accountId:"acct-b"};
 const homie={id:"h",name:"Homie",joined:true,characterId:"char-h",x:0,z:0,accountId:"acct-h",homePhase:"inside"};
 const muter={id:"m",name:"Muter",joined:true,characterId:"char-m",x:0,z:0,accountId:"acct-m",mutedAccounts:new Set(["acct-a"])};
 peersA.set(aWs,alice);
 peersB.set(bWs,bob);peersB.set(homeWs,homie);peersB.set(muteWs,muter);
 for(const [ws,p] of [...peersA,...peersB])everyone.set(ws,p);
 return {sent,alice,bob,homie,muter,aWs,bWs,homeWs,muteWs,
  socialA:mk(peersA),socialB:mk(peersB),advance:ms=>{now+=ms}};
}
const chatsTo=(sent,ws)=>sent.filter(x=>x.ws===ws&&x.message.type==="chat");
test("world chat crosses maps/instances exactly once; nearby and party do not",()=>{
 const f=fixture();
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"world",text:"hello from chimecross"});
 assert.equal(chatsTo(f.sent,f.bWs).length,1);
 assert.equal(chatsTo(f.sent,f.bWs)[0].message.text,"hello from chimecross");
 assert.equal(chatsTo(f.sent,f.aWs).length,1); // sender echo, not doubled
 f.advance(2000);
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"nearby",text:"nearby only"});
 assert.equal(chatsTo(f.sent,f.bWs).length,1); // unchanged
 f.alice.partyId="p1";f.advance(2000);
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"party",text:"party only"});
 assert.equal(chatsTo(f.sent,f.bWs).length,1); // unchanged
});
test("world chat honours recipient mute and home exclusion across instances",()=>{
 const f=fixture();
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"world",text:"anyone there"});
 assert.equal(chatsTo(f.sent,f.muteWs).length,0); // muted sender's account
 assert.equal(chatsTo(f.sent,f.homeWs).length,0); // inside a home, hidden
 assert.equal(chatsTo(f.sent,f.bWs).length,1);
});
test("late joiner on another map gets shared world history, mute-filtered",()=>{
 const f=fixture();
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"world",text:"first bell"});
 f.advance(2000);
 f.socialB.handle(f.bWs,f.bob,{type:"chat",channel:"world",text:"second bell"});
 const lateWs={},late={id:"l",name:"Late",joined:true,characterId:"char-l",x:5,z:5,accountId:"acct-l"};
 f.socialB.onJoin(lateWs,late);
 const hist=f.sent.at(-1).message;
 assert.equal(hist.type,"chat_history");
 assert.deepEqual(hist.messages.map(m=>m.text),["first bell","second bell"]);
 const muteLateWs={},muteLate={id:"n",name:"Nope",joined:true,characterId:"char-n",x:5,z:5,accountId:"acct-n",mutedAccounts:new Set(["acct-a"])};
 f.socialA.onJoin(muteLateWs,muteLate);
 assert.deepEqual(f.sent.at(-1).message.messages.map(m=>m.text),["second bell"]);
});
test("without injected shared history, instances stay isolated (legacy wiring)",()=>{
 const sent=[],send=(ws,message)=>sent.push({ws,message});
 const near=()=>true;
 const aWs={},bWs={};
 const alice={id:"a",name:"Alice",joined:true,characterId:"char-a",x:0,z:0};
 const bob={id:"b",name:"Bob",joined:true,characterId:"char-b",x:0,z:0};
 const socialA=createWorldSocial({send,peers:new Map([[aWs,alice]]),near,clock:()=>100000});
 createWorldSocial({send,peers:new Map([[bWs,bob]]),near,clock:()=>100000});
 socialA.handle(aWs,alice,{type:"chat",channel:"world",text:"local only"});
 assert.equal(chatsTo(sent,bWs).length,0);
 assert.equal(chatsTo(sent,aWs).length,1);
});
test("chat_mute resolves cross-instance: mute, filter, unmute",()=>{
 const f=fixture();
 // Bob (instance B) mutes Alice (instance A) — previously invalid_target.
 f.socialB.handle(f.bWs,f.bob,{type:"chat_mute",target_id:"a",muted:true});
 assert.deepEqual(f.sent.at(-1).message,{type:"chat_mute_ack",id:"a",muted:true});
 assert.ok(f.bob.muted.has("a")&&f.bob.mutedAccounts.has("acct-a"));
 // Repeat mute is a free no-op ack (no cooldown spent).
 f.socialB.handle(f.bWs,f.bob,{type:"chat_mute",target_id:"a",muted:true});
 assert.deepEqual(f.sent.at(-1).message,{type:"chat_mute_ack",id:"a",muted:true});
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"world",text:"cross-map line"});
 assert.equal(chatsTo(f.sent,f.bWs).length,0); // muted across instances
 assert.equal(chatsTo(f.sent,f.aWs).length,1); // sender echo unaffected
 f.advance(600); // past mute cooldown
 f.socialB.handle(f.bWs,f.bob,{type:"chat_mute",target_id:"a",muted:false});
 assert.deepEqual(f.sent.at(-1).message,{type:"chat_mute_ack",id:"a",muted:false});
 assert.ok(!f.bob.muted.has("a")&&!f.bob.mutedAccounts.has("acct-a"));
 f.advance(2000);
 f.socialA.handle(f.aWs,f.alice,{type:"chat",channel:"world",text:"heard again"});
 assert.equal(chatsTo(f.sent,f.bWs).length,1);
});
test("chat_mute cross-instance: guest session-mutes; self/same-account/unknown ack uniformly",()=>{
 const sent=[],send=(ws,message)=>sent.push({ws,message});
 const near=(l,r,rad)=>Math.hypot(l.x-r.x,l.z-r.z)<=rad;
 const everyone=new Map(),worldHistory=[];
 let now=200000;
 const mk=peers=>createWorldSocial({send,peers,near,clock:()=>now,everyone,worldHistory});
 const guestWs={},altWs={},bobWs={};
 const guest={id:"g",name:"Guest",joined:true,characterId:"char-g",x:0,z:0}; // no accountId
 const alt={id:"b2",name:"BobAlt",joined:true,characterId:"char-b2",x:0,z:0,accountId:"acct-b"};
 const bob={id:"b",name:"Bob",joined:true,characterId:"char-b",x:0,z:0,accountId:"acct-b"};
 const peersA=new Map([[guestWs,guest],[altWs,alt]]);
 const peersB=new Map([[bobWs,bob]]);
 for(const [ws,p] of [...peersA,...peersB])everyone.set(ws,p);
 const socialB=mk(peersB);
 socialB.handle(bobWs,bob,{type:"chat_mute",target_id:"g",muted:true});
 assert.deepEqual(sent.at(-1).message,{type:"chat_mute_ack",id:"g",muted:true});
 assert.ok(bob.muted.has("g")&&bob.mutedAccounts.size===0); // session only
 // Uniform ack: same-account, self and unknown/offline are
 // indistinguishable from a landed mute (no presence oracle), and
 // none of them touches the durable account set.
 now+=600;
 socialB.handle(bobWs,bob,{type:"chat_mute",target_id:"b2",muted:true});
 assert.deepEqual(sent.at(-1).message,{type:"chat_mute_ack",id:"b2",muted:true});
 now+=600;
 socialB.handle(bobWs,bob,{type:"chat_mute",target_id:"b",muted:true});
 assert.deepEqual(sent.at(-1).message,{type:"chat_mute_ack",id:"b",muted:true});
 now+=600;
 socialB.handle(bobWs,bob,{type:"chat_mute",target_id:"nope",muted:true});
 assert.deepEqual(sent.at(-1).message,{type:"chat_mute_ack",id:"nope",muted:true});
 assert.equal(bob.mutedAccounts.size,0);
 // Malformed shape is the only invalid_target left.
 socialB.handle(bobWs,bob,{type:"chat_mute",target_id:42,muted:true});
 assert.equal(sent.at(-1).message.code,"invalid_target");
});
