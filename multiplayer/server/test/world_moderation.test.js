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
 // Repeat reports of the same target dedupe (any reason): stored once,
 // acked identically to a fresh report, and spend no rate budget.
 for(let i=0;i<10;i++)social.handle(b,bob,{type:"chat_report",target_id:"a",reason:"harassment"});
 assert.equal(social.reportCount(),1);
 assert(seen.filter(e=>e.msg.type==="chat_report_ack").every(e=>Object.keys(e.msg).length===2));
 // Distinct targets still hit the 5-per-window cap.
 for(const id of["c","d","e","f","g"])peers.set({},{id,name:id.toUpperCase(),joined:true,x:0,z:0});
 for(const target_id of["c","d","e","f"])
  social.handle(b,bob,{type:"chat_report",target_id,reason:"spam"});
 assert.equal(social.reportCount(),5);
 social.handle(b,bob,{type:"chat_report",target_id:"g",reason:"spam"});
 assert.equal(social.reportCount(),5,"over-cap report silently not filed");
 assert.deepEqual(seen.at(-1).msg,{type:"chat_report_ack",target_id:"g"},
  "over-cap ack identical to filed (no budget oracle)");
 now+=500;social.handle(b,bob,{type:"chat_mute",target_id:"a",muted:false});
 now+=2000;social.handle(a,alice,{type:"chat",channel:"world",text:"hello again",name:"Admin"});
 assert(seen.some(e=>e.ws===b&&e.msg.type==="chat"&&e.msg.name==="Alice"));
});

test("persistent block and account mute are directional recipient-side filters",()=>{
 let now=50000;const a={},b={},c={},seen=[];
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a",partyId:"g1",
   blockedAccounts:new Set(["acct-b"]),mutedAccounts:new Set()};
 const bob={id:"b",name:"Bob",joined:true,characterId:"char-b",x:0,z:0,accountId:"acct-b",partyId:"g1"};
 const cara={id:"c",name:"Cara",joined:true,x:0,z:0,accountId:"acct-c",partyId:"g1"};
 const peers=new Map([[a,alice],[b,bob],[c,cara]]);
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,near:()=>true,clock:()=>now});
 const got=(ws,text)=>seen.some(e=>e.ws===ws&&e.msg.type==="chat"&&e.msg.text===text);
 // Alice blocked Bob: Bob is filtered for Alice in every channel, but
 // Cara and Bob himself still receive, and Alice is not silenced for Bob.
 for(const channel of ["world","nearby","party"]){
  now+=2000;social.handle(b,bob,{type:"chat",channel,text:"bob "+channel});
  assert(!got(a,"bob "+channel),channel+" leaked to blocker");
  assert(got(c,"bob "+channel)&&got(b,"bob "+channel),channel+" over-filtered");
 }
 now+=2000;social.handle(a,alice,{type:"chat",channel:"world",text:"alice world"});
 assert(got(b,"alice world"),"one-way block silenced the blocker");
 // History on join is filtered the same way.
 const d={},dana={id:"d",name:"Dana",joined:true,x:0,z:0,accountId:"acct-d",
   blockedAccounts:new Set(["acct-b"]),mutedAccounts:new Set(["acct-a"])};
 peers.set(d,dana);social.onJoin(d,dana);
 const history=seen.at(-1).msg.messages.map(m=>m.text);
 assert(!history.includes("bob world")&&!history.includes("alice world"));
 // Account mute via chat_mute keys on the target account, so it survives a
 // new session id for the same account; unmute clears both keys.
 social.handle(c,cara,{type:"chat_mute",target_id:"b"});
 assert(cara.mutedAccounts.has("acct-b"));
 const bobRejoined={...bob,id:"b2"};peers.set({},bobRejoined);
 now+=2000;social.handle(b,bobRejoined,{type:"chat",channel:"world",text:"bob rejoined"});
 assert(!got(c,"bob rejoined"),"account mute lost on reconnect");
 social.handle(c,cara,{type:"chat_mute",target_id:"b",muted:false});
 assert(!cara.mutedAccounts.has("acct-b")&&!cara.muted.has("b"));
 // Unblock restores delivery to the former blocker.
 alice.blockedAccounts.delete("acct-b");now+=2000;
 social.handle(b,bob,{type:"chat",channel:"world",text:"bob unblocked"});
 assert(got(a,"bob unblocked"));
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
