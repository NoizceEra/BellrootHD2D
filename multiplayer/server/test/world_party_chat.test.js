"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {createWorldSocial}=require("../world_social");
test("party chat is member-only even while players move far apart",()=>{
 let now=10000;
 const a={},b={},c={},sent=[];
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,partyId:"group1"};
 const bob={id:"b",name:"Bob",joined:true,x:100,z:100,partyId:"group1"};
 const outsider={id:"c",name:"Eve",joined:true,x:0,z:0,partyId:"group2"};
 const peers=new Map([[a,alice],[b,bob],[c,outsider]]);
 const social=createWorldSocial({send:(ws,message)=>sent.push({ws,message}),peers,
   near:(left,right,r)=>Math.hypot(left.x-right.x,left.z-right.z)<=r,clock:()=>now});
 social.handle(a,alice,{type:"chat",channel:"party",text:"Meet at the old bridge"});
 assert(sent.some(x=>x.ws===b&&x.message.type==="chat"&&x.message.channel==="party"));
 assert(!sent.some(x=>x.ws===c&&x.message.type==="chat"));
 const guest={id:"d",name:"Solo",joined:true,x:0,z:0},d={};
 peers.set(d,guest);now+=2000;
 social.handle(d,guest,{type:"chat",channel:"party",text:"Give me your coordinates"});
 assert(sent.some(x=>x.ws===d&&x.message.code==="party_required"));
 social.onJoin(d,guest);
 assert(!sent.at(-1).message.messages.some(x=>x.channel==="party"));
});
