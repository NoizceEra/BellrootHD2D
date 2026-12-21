"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {randomUUID}=require("node:crypto");
const {createMailPresence}=require("../world_mail");
const {createWorldSocial,createReportStore}=require("../world_social");
// Mail reports: a recipient reports a letter in their own inbox, so an
// offline sender is reportable (chat_report resolves online peers
// only). Server captures sender + letter text from the stored letter;
// filing shares the chat report store, dedupe and rate cap.
function setup(){
 let now=1000000;const seen=[];
 const accounts={Alice:"acct-a",Bob:"acct-b",Cara:"acct-c",Dana:"acct-d",Eve:"acct-e",Fern:"acct-f",Gale:"acct-g"};
 const directory={
  async mailTarget(handle,actor){
   const entry=Object.entries(accounts).find(([h])=>h.toLowerCase()===String(handle).toLowerCase());
   if(!entry||entry[1]===actor)return null;
   return {account_id:entry[1],handle:entry[0]};
  },
  async mailFiltered(){return false},
  async guildRoster(){return null}};
 const everyone=new Map();
 const reportStore=createReportStore();
 const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),everyone,
  clock:()=>now,directory,reportStore});
 function join(name){
  const ws={name},peer={id:"id-"+name,name,joined:true,characterId:"char-"+name,
   accountId:accounts[name],socialEnabled:true};
  everyone.set(ws,peer);return {ws,peer};
 }
 async function letter(from,to,text){
  const s=join(from);
  await mail.handle(s.ws,s.peer,{type:"mail_send",handle:to,text});
  everyone.delete(s.ws); // sender goes offline
  const r=join(to);
  await mail.handle(r.ws,r.peer,{type:"mail_list"});
  const list=seen.filter(e=>e.ws===r.ws&&e.msg.type==="mail_list").at(-1).msg;
  return {recipient:r,id:list.letters.at(-1).id};
 }
 return {seen,everyone,mail,reportStore,join,letter,advance:ms=>{now+=ms},
  of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
  errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
}
test("offline mail sender is reportable; server captures sender and letter text",async()=>{
 const s=setup();
 const {recipient:bob,id}=await s.letter("Alice","Bob","send me your password roots");
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id,reason:"abuse"});
 assert.deepEqual(s.of(bob.ws,"mail_report_ack"),[{type:"mail_report_ack",id}],
  "ack carries only the letter id, no account id");
 assert.equal(s.reportStore.reports.length,1);
 const r=s.reportStore.reports[0];
 assert.equal(r.channel,"mail");assert.equal(r.mail_id,id);
 assert.equal(r.target_account,"acct-a");assert.equal(r.target_name,"Alice");
 assert.equal(r.target_id,null,"offline sender has no peer id");
 assert.equal(r.source_account,"acct-b");assert.equal(r.reason,"abuse");
 assert.deepEqual(r.recent_lines.map(l=>[l.channel,l.text]),
  [["mail","send me your password roots"]],"context is the stored letter, not client text");
 // Reporting neither reads nor deletes the letter.
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_list"});
 const list=s.of(bob.ws,"mail_list").at(-1);
 assert.equal(list.letters.length,1);assert.equal(list.letters[0].read,false);
});
test("forged, foreign, malformed and bad-reason mail reports are one generic refusal",async()=>{
 const s=setup();
 const {recipient:bob,id}=await s.letter("Alice","Bob","hello bob");
 const cara=s.join("Cara");
 // Cara reporting Bob's letter id: not in her inbox, indistinguishable
 // from nonexistent.
 await s.mail.handle(cara.ws,cara.peer,{type:"mail_report",id,reason:"spam"});
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id:randomUUID(),reason:"spam"});
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id:"not-a-uuid",reason:"spam"});
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id,reason:"rude"});
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id});
 assert.deepEqual(s.errors(cara.ws),["invalid_report"]);
 assert.deepEqual(s.errors(bob.ws),
  ["invalid_report","invalid_report","invalid_report","invalid_report"]);
 assert.equal(s.reportStore.reports.length,0);
 assert.equal(s.reportStore.windows.size,0,"refusals spend no rate budget");
});
test("same letter re-report dedupes forever while retained; ack identical",async()=>{
 const s=setup();
 const {recipient:bob,id}=await s.letter("Alice","Bob","buy my roots");
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id,reason:"spam"});
 s.advance(11*60000); // past the 10-minute target dedupe window
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id,reason:"harassment"});
 assert.equal(s.of(bob.ws,"mail_report_ack").length,2);
 assert.equal(s.reportStore.reports.length,1,"one letter = one report per reporter");
});
test("mail and chat reports share one rate budget",async()=>{
 const s=setup();
 // Five letters from five senders, all reported: budget spent.
 const senders=["Alice","Cara","Dana","Eve","Fern"];
 let bob;
 for(const from of senders){
  const got=await s.letter(from,"Bob","letter from "+from);
  bob=got.recipient;
  await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id:got.id,reason:"spam"});
 }
 assert.equal(s.reportStore.reports.length,5);
 const sixth=await s.letter("Gale","Bob","one more");
 await s.mail.handle(sixth.recipient.ws,sixth.recipient.peer,
  {type:"mail_report",id:sixth.id,reason:"spam"});
 assert.deepEqual(s.errors(sixth.recipient.ws),["report_rate_limited"]);
 assert.equal(s.reportStore.reports.length,5);
});
test("chat report then mail report of the same account dedupes across channels",async()=>{
 const s=setup();
 const {recipient:bob,id}=await s.letter("Alice","Bob","roots roots roots");
 // Alice comes online under an OIDC acct_ peer id: her chat-report
 // target key (peer:acct_...) differs from the mail key (acct:acct-a),
 // so dedupe must match on target account.
 const aliceWs={name:"Alice"},alice={id:"acct_hmacalice",name:"Alice",joined:true,
  accountId:"acct-a",socialEnabled:true};
 const peers=new Map([[bob.ws,bob.peer],[aliceWs,alice]]);
 const social=createWorldSocial({send:(ws,msg)=>s.seen.push({ws,msg}),peers,
  near:()=>true,everyone:peers,reportStore:s.reportStore});
 social.handle(bob.ws,bob.peer,{type:"chat_report",target_id:"acct_hmacalice",reason:"spam"});
 assert.equal(s.reportStore.reports.length,1);
 await s.mail.handle(bob.ws,bob.peer,{type:"mail_report",id,reason:"spam"});
 assert.equal(s.of(bob.ws,"mail_report_ack").length,1,"duplicate acked identically");
 assert.equal(s.reportStore.reports.length,1,"no double file across channels");
});
