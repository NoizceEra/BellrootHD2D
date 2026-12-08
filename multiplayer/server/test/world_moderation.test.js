"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial}=require("../world_social");
test("self-mute filters chat and report rate is capped, without accepting forged identity",()=>{
 let now=10000;const a={},b={},seen=[];
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0},bob={id:"b",name:"Bob",joined:true,x:0,z:0};
 const peers=new Map([[a,alice],[b,bob]]);
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near:()=>true,clock:()=>now});
 assert(social.handle(b,bob,{type:"chat_mute",target_id:"a"}));
 social.handle(a,alice,{type:"chat",channel:"world",text:"hello",name:"Staff"});
 assert(!seen.some(e=>e.ws===b&&e.msg.type==="chat"));
 social.onJoin(b,bob);
 assert.equal(seen.at(-1).msg.messages.length,0);
 social.handle(b,bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.equal(social.reportCount(),1);
 for(let i=0;i<10;i++)social.handle(b,bob,{type:"chat_report",target_id:"a",reason:"spam"});
 assert.equal(social.reportCount(),5);
 assert(seen.some(e=>e.ws===b&&e.msg.code==="report_rate_limited"));
 social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 now+=2000;social.handle(a,alice,{type:"chat",channel:"world",text:"hello again",name:"Admin"});
 assert(seen.some(e=>e.ws===b&&e.msg.type==="chat"&&e.msg.name==="Alice"));
});

test("invalid party chat does not consume the normal chat cooldown",()=>{
 let now=20000;const ws={},out=[];
 const peer={id:"solo",name:"Solo",joined:true,x:0,z:0};
 const social=createWorldSocial({send:(to,msg)=>out.push(msg),peers:new Map([[ws,peer]]),near:()=>true,clock:()=>now});
 social.handle(ws,peer,{type:"chat",channel:"party",text:"anyone?"});
 assert.equal(out.at(-1).code,"party_required");
 social.handle(ws,peer,{type:"chat",channel:"world",text:"hello grove"});
 assert(out.some(m=>m.type==="chat"&&m.text==="hello grove"));
});
