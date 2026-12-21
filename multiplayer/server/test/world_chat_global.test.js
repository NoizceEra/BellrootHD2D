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
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a"};
 const bob={id:"b",name:"Bob",joined:true,x:0,z:0,accountId:"acct-b"};
 const homie={id:"h",name:"Homie",joined:true,x:0,z:0,accountId:"acct-h",homePhase:"inside"};
 const muter={id:"m",name:"Muter",joined:true,x:0,z:0,accountId:"acct-m",mutedAccounts:new Set(["acct-a"])};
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
 const lateWs={},late={id:"l",name:"Late",joined:true,x:5,z:5,accountId:"acct-l"};
 f.socialB.onJoin(lateWs,late);
 const hist=f.sent.at(-1).message;
 assert.equal(hist.type,"chat_history");
 assert.deepEqual(hist.messages.map(m=>m.text),["first bell","second bell"]);
 const muteLateWs={},muteLate={id:"n",name:"Nope",joined:true,x:5,z:5,accountId:"acct-n",mutedAccounts:new Set(["acct-a"])};
 f.socialA.onJoin(muteLateWs,muteLate);
 assert.deepEqual(f.sent.at(-1).message.messages.map(m=>m.text),["second bell"]);
});
test("without injected shared history, instances stay isolated (legacy wiring)",()=>{
 const sent=[],send=(ws,message)=>sent.push({ws,message});
 const near=()=>true;
 const aWs={},bWs={};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0};
 const bob={id:"b",name:"Bob",joined:true,x:0,z:0};
 const socialA=createWorldSocial({send,peers:new Map([[aWs,alice]]),near,clock:()=>100000});
 createWorldSocial({send,peers:new Map([[bWs,bob]]),near,clock:()=>100000});
 socialA.handle(aWs,alice,{type:"chat",channel:"world",text:"local only"});
 assert.equal(chatsTo(sent,bWs).length,0);
 assert.equal(chatsTo(sent,aWs).length,1);
});
