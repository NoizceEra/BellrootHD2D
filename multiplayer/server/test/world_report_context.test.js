"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,createReportStore,createChatContextStore,CONTEXT_CAP,CONTEXT_WHISPER_CAP,REPORT_CONTEXT_MS}=require("../world_social");

// Two instances sharing everyone/history/reportStore/contextStore exactly
// as world_presence wires them: nearby/party delivery is per-instance,
// but retained context and reports are server-wide.
function fixture(){
 let now=1000000;const seen=[];
 const store=createReportStore(),context=createChatContextStore(),history=[],everyone=new Map();
 const chime={map:"chimecross"},cloud={map:"cloudgrove"};
 const alice={id:"a",name:"Alice",joined:true,x:0,z:0,accountId:"acct-a",inst:cloud};
 const bob={id:"b",name:"Bob",joined:true,x:0,z:0,accountId:"acct-b",inst:chime};
 const wa={},wb={};everyone.set(wa,alice);everyone.set(wb,bob);
 const send=(ws,msg)=>seen.push({ws,msg});
 const near=(p,q,r)=>Math.hypot(p.x-q.x,p.z-q.z)<=r;
 const opts={send,near,clock:()=>now,everyone,worldHistory:history,reportStore:store,contextStore:context};
 const peersChime=new Map([[wb,bob]]),peersCloud=new Map([[wa,alice]]);
 const socialChime=createWorldSocial({...opts,peers:peersChime});
 const socialCloud=createWorldSocial({...opts,peers:peersCloud});
 return {seen,store,context,history,everyone,alice,bob,wa,wb,peersChime,peersCloud,socialChime,socialCloud,
  advance:ms=>{now+=ms},now:()=>now};
}
const report=(f)=>f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a",reason:"harassment"});

test("nearby and party lines are captured as report context across instances",()=>{
 const f=fixture();
 // Bob stood in Cloudgrove (audience), then reports after hopping away.
 f.peersCloud.set(f.wb,f.bob);f.bob.partyId="party-1";
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"nearby jab"});
 f.advance(2000);
 f.alice.partyId="party-1";
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"party",text:"party jab"});
 report(f);
 assert.equal(f.store.reports.length,1);
 const [r]=f.socialChime.reportSnapshot();
 assert.deepEqual(r.recent_lines.map(l=>[l.channel,l.text]),
  [["nearby","nearby jab"],["party","party jab"]]);
 assert.equal(r.recent_lines[0].region,"cloudgrove","line region is server-captured");
 // Target is never notified and the ack leaks no context.
 assert(!f.seen.some(e=>e.ws===f.wa&&e.msg.type==="chat_report_ack"));
 assert.deepEqual(Object.keys(f.seen.at(-1).msg).sort(),["target_id","type"]);
});

test("world, nearby and party lines merge chronologically, capped at three",()=>{
 const f=fixture();f.alice.partyId="party-1";f.bob.partyId="party-1";f.peersCloud.set(f.wb,f.bob);
 const say=(channel,text)=>{f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel,text});f.advance(2000)};
 say("world","w1");say("nearby","n1");say("party","p1");say("nearby","n2");
 report(f);
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>l.text),["n1","p1","n2"]);
});

test("delivered whisper attaches only to the recipient's report",()=>{
 const f=fixture();
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"whisper",target_id:"b",text:"private jab"});
 assert.equal(f.context.lines.length,1,"delivered whisper retained for report context");
 assert.deepEqual(f.context.lines[0].audience,["acct:acct-b"],"audience is the recipient alone");
 // A third party reporting the sender extracts nothing private.
 const carol={id:"c",name:"Carol",joined:true,x:0,z:0,accountId:"acct-c",inst:f.bob.inst},wc={};
 f.everyone.set(wc,carol);
 f.socialChime.handle(wc,carol,{type:"chat_report",target_id:"a",reason:"harassment"});
 assert.deepEqual(f.store.reports[0].recent_lines,[],"bystander report gets no whisper line");
 // The recipient's own report carries the line they received.
 report(f);
 assert.deepEqual(f.store.reports[1].recent_lines.map(l=>[l.channel,l.text,l.region]),
  [["whisper","private jab","cloudgrove"]]);
 // Ack still leaks nothing; target never notified.
 assert(!f.seen.some(e=>e.ws===f.wa&&e.msg.type==="chat_report_ack"));
 assert.deepEqual(Object.keys(f.seen.at(-1).msg).sort(),["target_id","type"]);
});

test("filtered whisper is never retained; sender cannot attach own whisper",()=>{
 const f=fixture();
 f.bob.blockedAccounts=new Set(["acct-a"]);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"whisper",target_id:"b",text:"blocked jab"});
 assert.equal(f.context.lines.length,0,"undelivered whisper seeds no evidence");
 report(f);
 assert.deepEqual(f.store.reports[0].recent_lines,[]);
 // Delivered the other way: Alice reporting Bob gets Bob's line to
 // her (she was its recipient), never her own line to Bob.
 f.bob.blockedAccounts.clear();
 f.socialChime.handle(f.wb,f.bob,{type:"chat",channel:"whisper",target_id:"a",text:"reply jab"});
 f.socialCloud.handle(f.wa,f.alice,{type:"chat_report",target_id:"b",reason:"harassment"});
 assert.deepEqual(f.store.reports[1].recent_lines.map(l=>l.text),["reply jab"]);
});

test("whisper lines hold at most their sub-cap of the context ring",()=>{
 const f=fixture();
 // Seed non-whisper evidence, then flood whispers past the sub-cap.
 f.peersCloud.set(f.wb,f.bob);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"nearby evidence"});
 for(let i=0;i<CONTEXT_WHISPER_CAP+5;i++){
  const p={id:"w"+i,name:"W"+i,joined:true,x:0,z:0,accountId:"acct-w"+i,inst:f.alice.inst};
  f.everyone.set({},p);
  f.socialCloud.handle({},p,{type:"chat",channel:"whisper",target_id:"b",text:"whisper "+i});
 }
 const whispers=f.context.lines.filter(l=>l.channel==="whisper");
 assert.equal(whispers.length,CONTEXT_WHISPER_CAP);
 assert.equal(whispers[0].text,"whisper 5","oldest whisper evicted first");
 assert(f.context.lines.some(l=>l.text==="nearby evidence"),
  "whisper flood cannot evict nearby/party/guild evidence");
});

test("only the target's fresh lines attach; account match survives reconnect",()=>{
 const f=fixture();f.peersCloud.set(f.wb,f.bob);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"stale jab"});
 f.advance(REPORT_CONTEXT_MS+1);
 f.socialChime.handle(f.wb,f.bob,{type:"chat",channel:"nearby",text:"bob's own line"});
 f.advance(2000);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"fresh jab"});
 // Alice reconnects under a new peer id; her account keeps the evidence.
 const alice2={...f.alice,id:"a2"},wa2={};f.everyone.set(wa2,alice2);
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"a2",reason:"harassment"});
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>l.text),["fresh jab"]);
});

test("retained context never leaks into join history",()=>{
 const f=fixture();
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"nearby secret"});
 f.advance(2000);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"world hello"});
 const carol={id:"c",name:"Carol",joined:true,x:0,z:0,inst:f.alice.inst},wc={};
 f.socialCloud.onJoin(wc,carol);
 const hist=f.seen.find(e=>e.ws===wc&&e.msg.type==="chat_history");
 assert.deepEqual(hist.msg.messages.map(m=>m.text),["world hello"],
  "join backlog is world-only; nearby context is report-only");
});

test("context ring is hard-capped and ages out",()=>{
 const f=fixture();
 for(let i=0;i<CONTEXT_CAP+5;i++){
  const p={id:"s"+i,name:"Src"+i,joined:true,x:0,z:0,accountId:"acct-s"+i,inst:f.alice.inst};
  f.everyone.set({},p);
  f.socialCloud.handle({},p,{type:"chat",channel:"nearby",text:"line "+i});
 }
 assert.equal(f.context.lines.length,CONTEXT_CAP);
 assert.equal(f.context.lines[0].text,"line 5","oldest evicted first");
 // One fresh line past the window prunes everything stale.
 f.advance(REPORT_CONTEXT_MS+1);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"after the window"});
 assert.deepEqual(f.context.lines.map(l=>l.text),["after the window"]);
});

test("guest nearby lines capture by session id",()=>{
 const f=fixture();
 const guest={id:"g1",name:"Guest",joined:true,x:1,z:0,inst:f.bob.inst},wg={};
 f.everyone.set(wg,guest);
 f.socialChime.handle(wg,guest,{type:"chat",channel:"nearby",text:"guest jab"});
 f.socialChime.handle(f.wb,f.bob,{type:"chat_report",target_id:"g1",reason:"abuse"});
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>[l.channel,l.text]),
  [["nearby","guest jab"]]);
});

test("strangers and filtered peers cannot attach nearby/party lines",()=>{
 const f=fixture();f.peersCloud.set(f.wb,f.bob);
 f.alice.partyId="party-1";f.bob.partyId="party-1";
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"party",text:"party secret"});
 f.advance(2000);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"world",text:"world jab"});
 // Carol never saw the party line: her report gets world context only.
 const carol={id:"c",name:"Carol",joined:true,x:0,z:0,accountId:"acct-c",inst:f.bob.inst},wc={};
 f.everyone.set(wc,carol);
 f.socialChime.handle(wc,carol,{type:"chat_report",target_id:"a",reason:"harassment"});
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>l.text),["world jab"],
  "non-audience reporter cannot extract party lines");
 // Bob was audience and attaches both.
 report(f);
 assert.deepEqual(f.store.reports[1].recent_lines.map(l=>l.text),
  ["party secret","world jab"]);
});

test("a muted sender's lines are not audience-captured for the muter",()=>{
 const f=fixture();f.peersCloud.set(f.wb,f.bob);
 f.bob.muted=new Set(["a"]);
 f.socialCloud.handle(f.wa,f.alice,{type:"chat",channel:"nearby",text:"unheard jab"});
 assert(!f.seen.some(e=>e.ws===f.wb&&e.msg.text==="unheard jab"),"muted: not delivered");
 report(f);
 assert.deepEqual(f.store.reports[0].recent_lines,[],
  "never delivered means never attachable");
});

test("guild lines are retained audience-gated via the social controller",async()=>{
 const {createSocialController}=require("../world_social_controller");
 const f=fixture();
 // Alice (acct-a) + Bob (acct-b) + muted guildmate Carol + stranger Dan.
 const carol={id:"c",name:"Carol",joined:true,x:0,z:0,accountId:"acct-c",characterId:"char-c",
  socialEnabled:true,inst:f.bob.inst,muted:new Set(["a"])};
 const dan={id:"d",name:"Dan",joined:true,x:0,z:0,accountId:"acct-d",inst:f.bob.inst};
 const wc={},wd={};f.everyone.set(wc,carol);f.everyone.set(wd,dan);
 Object.assign(f.alice,{characterId:"char-a",socialEnabled:true});
 Object.assign(f.bob,{characterId:"char-b",socialEnabled:true});
 const repository={social:{guildRecipients:async()=>["acct-a","acct-b","acct-c"]}};
 const controller=createSocialController({repository,everyone:f.everyone,
  send:(ws,msg)=>f.seen.push({ws,msg}),clock:f.now,contextStore:f.context});
 await controller.handle(f.wa,f.alice,{type:"social_guild_chat",text:"guild jab"});
 assert(f.seen.some(e=>e.ws===f.wb&&e.msg.channel==="guild"&&e.msg.text==="guild jab"),
  "guildmate receives the line");
 assert(!f.seen.some(e=>e.ws===wc&&e.msg.text==="guild jab"),"muted guildmate does not");
 assert.equal(f.context.lines.length,1);
 assert.equal(f.context.lines[0].channel,"guild");
 // Audience guildmate's report attaches the guild line.
 report(f);
 assert.deepEqual(f.store.reports[0].recent_lines.map(l=>[l.channel,l.text]),
  [["guild","guild jab"]]);
 // Muted guildmate and non-guild stranger attach nothing.
 f.socialChime.handle(wc,carol,{type:"chat_report",target_id:"a",reason:"harassment"});
 assert.deepEqual(f.store.reports[1].recent_lines,[],"never delivered, never attachable");
 f.socialChime.handle(wd,dan,{type:"chat_report",target_id:"a",reason:"harassment"});
 assert.deepEqual(f.store.reports[2].recent_lines,[],"stranger cannot extract guild lines");
});
