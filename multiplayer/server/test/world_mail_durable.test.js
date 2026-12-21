"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const fs=require("node:fs"),path=require("node:path");
const {createMailPresence,MAX_INBOX,EXPIRY_MS,MAX_UNREAD_PER_SENDER}=require("../world_mail");
const {createReportStore}=require("../world_social");

// Durable mail (schema 013): letters survive a server restart when the
// social_mail table exists, and degrade to the original in-memory store
// when it does not. A "restart" here is a brand-new repository +
// mailPresence over the same pg-mem database: nothing in memory carries.
async function setup({durable=true}={}){
 const {newDb,DataType}=require("pg-mem");
 const {createWorldRepository}=require("../world_repository");
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"char_length",args:[DataType.text],returns:DataType.integer,implementation:s=>String(s).length});
 const files=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql",
  ...(durable?["013_social_mail.sql"]:[])];
 const sql=files.map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n")
  .replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"")
  .replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);
 const {Pool}=db.adapters.createPg();
 let now=1000000;
 const accounts={};
 async function boot(){
  const repository=createWorldRepository(new Pool());
  const seen=[],everyone=new Map();
  const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),everyone,
   clock:()=>now,directory:repository.social});
  const join=name=>{
   const ws={name},peer={id:"id-"+name,name,joined:true,characterId:"char-"+name,
    accountId:accounts[name],socialEnabled:true};
   everyone.set(ws,peer);return {ws,peer};
  };
  return {repository,mail,seen,join,
   of:(ws,type)=>seen.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg),
   errors:ws=>seen.filter(e=>e.ws===ws&&e.msg.type==="error").map(e=>e.msg.code)};
 }
 const first=await boot();
 for(const name of ["Moss","Fern","Reed"]){
  accounts[name]=await first.repository.ensureAccount("https://qa.test",name);
  await first.repository.createCharacter(accounts[name],name,"hammer");
 }
 return {accounts,boot,first,advance:ms=>{now+=ms},
  async restart(prev){await prev.repository.close();return boot()}};
}
test("durable mail survives restart: notice, list, read flag and delete persist",async()=>{
 const s=await setup();
 let run=s.first;
 assert.equal(await run.repository.social.mailReady(),true,"schema 013 probed ready");
 const moss=run.join("Moss");
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"the roots remember"});
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"second letter"});
 assert.deepEqual(run.errors(moss.ws),["chat_cooldown"],"cooldown still shared");
 s.advance(2000);
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"second letter"});
 assert.equal(run.of(moss.ws,"mail_sent").length,2);
 // Restart: new repository + mailPresence, same database.
 run=await s.restart(run);
 const fern=run.join("Fern");
 await run.mail.onJoin(fern.ws,fern.peer);
 assert.deepEqual(run.of(fern.ws,"mail_notice"),[{type:"mail_notice",unread:2}],
  "unread notice after restart");
 await run.mail.handle(fern.ws,fern.peer,{type:"mail_list"});
 const letters=run.of(fern.ws,"mail_list")[0].letters;
 assert.deepEqual(letters.map(l=>l.preview),["the roots remember","second letter"]);
 assert(letters.every(l=>l.from==="Moss"&&l.read===false));
 assert(!JSON.stringify(letters).includes(s.accounts.Moss),"account ids never sent");
 await run.mail.handle(fern.ws,fern.peer,{type:"mail_read",id:letters[0].id});
 assert.equal(run.of(fern.ws,"mail_letter")[0].text,"the roots remember");
 // Restart again: read flag stuck, delete sticks.
 run=await s.restart(run);
 const fern2=run.join("Fern");
 await run.mail.onJoin(fern2.ws,fern2.peer);
 assert.deepEqual(run.of(fern2.ws,"mail_notice"),[{type:"mail_notice",unread:1}]);
 await run.mail.handle(fern2.ws,fern2.peer,{type:"mail_list"});
 assert.deepEqual(run.of(fern2.ws,"mail_list")[0].letters.map(l=>l.read),[true,false]);
 await run.mail.handle(fern2.ws,fern2.peer,{type:"mail_delete",id:letters[1].id});
 assert.equal(run.of(fern2.ws,"mail_deleted")[0].remaining,1);
 run=await s.restart(run);
 const fern3=run.join("Fern");
 await run.mail.handle(fern3.ws,fern3.peer,{type:"mail_list"});
 assert.deepEqual(run.of(fern3.ws,"mail_list")[0].letters.map(l=>l.preview),
  ["the roots remember"],"delete survived restart");
 await run.mail.handle(fern3.ws,fern3.peer,{type:"mail_read",id:"not-a-uuid"});
 assert.deepEqual(run.errors(fern3.ws),["mail_not_found"],"malformed id refused cleanly");
 await run.repository.close();
});
test("durable inbox cap and 14-day expiry prune the table",async()=>{
 const s=await setup();
 let run=s.first;const moss=run.join("Moss");
 // Per-sender unread cap: Moss alone cannot fill Fern's inbox.
 for(let i=0;i<MAX_UNREAD_PER_SENDER;i++){
  await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"letter "+i});
  s.advance(2000);
 }
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"one too many"});
 assert.deepEqual(run.errors(moss.ws),[],"per-sender cap swallowed silently, durably too");
 // Fill the rest from other accounts to reach the total cap.
 for(const name of ["Wren","Alder","Briar"]){
  s.accounts[name]=await run.repository.ensureAccount("https://qa.test",name);
  await run.repository.createCharacter(s.accounts[name],name,"hammer");
  const sender=run.join(name);
  for(let i=0;i<MAX_UNREAD_PER_SENDER;i++){
   await run.mail.handle(sender.ws,sender.peer,{type:"mail_send",handle:"Fern",text:name+" "+i});
   s.advance(2000);
  }
 }
 assert.equal(run.of(moss.ws,"mail_sent").length,MAX_UNREAD_PER_SENDER+1,"acks include the swallowed letter");
 s.advance(2000);
 // Moss is sender-capped, so even a full inbox stays silent for him;
 // Reed (uncapped) hears the explicit total-cap refusal.
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"still too many"});
 assert.deepEqual(run.errors(moss.ws),[],"capped sender cannot probe inbox fullness");
 const reed=run.join("Reed");
 await run.mail.handle(reed.ws,reed.peer,{type:"mail_send",handle:"Fern",text:"any room"});
 assert.deepEqual(run.errors(reed.ws),["mail_inbox_full"],"total cap enforced durably");
 // Restart at the cap: still full, nothing silently dropped.
 run=await s.restart(run);
 const moss2=run.join("Moss"),fern=run.join("Fern");
 await run.mail.handle(fern.ws,fern.peer,{type:"mail_list"});
 assert.equal(run.of(fern.ws,"mail_list")[0].letters.length,MAX_INBOX);
 // Past expiry every letter is pruned on access, table included.
 s.advance(EXPIRY_MS+1);
 await run.mail.handle(fern.ws,fern.peer,{type:"mail_list"});
 assert.equal(run.of(fern.ws,"mail_list")[1].letters.length,0,"letters expire");
 assert.deepEqual(await run.repository.social.mailInbox(s.accounts.Fern,0),[],
  "expired rows pruned from social_mail");
 await run.mail.handle(moss2.ws,moss2.peer,{type:"mail_send",handle:"Fern",text:"fresh start"});
 assert.equal(run.of(moss2.ws,"mail_sent").length,1,"room again after expiry");
 await run.repository.close();
});
test("blocked or muted sender mail is never stored durably",async()=>{
 const s=await setup();
 let run=s.first;const moss=run.join("Moss");
 await run.repository.social.mutate(s.accounts.Fern,"block",{handle:"Moss"});
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"can you hear me"});
 assert.deepEqual(run.of(moss.ws,"mail_sent"),[{type:"mail_sent",handle:"Fern"}],
  "ack identical, block not signalled");
 await run.repository.social.mutate(s.accounts.Fern,"unblock",{handle:"Moss"});
 await run.repository.social.setMute(s.accounts.Fern,s.accounts.Moss,true);
 s.advance(2000);
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"muted too"});
 assert.equal(run.of(moss.ws,"mail_sent").length,2);
 run=await s.restart(run);
 const fern=run.join("Fern");
 await run.mail.onJoin(fern.ws,fern.peer);
 assert.equal(run.of(fern.ws,"mail_notice").length,0,"no delivery notice");
 await run.mail.handle(fern.ws,fern.peer,{type:"mail_list"});
 assert.equal(run.of(fern.ws,"mail_list")[0].letters.length,0,"nothing was stored");
 await run.repository.close();
});
test("without schema 013 mail falls back to in-memory exactly as before",async()=>{
 const s=await setup({durable:false});
 let run=s.first;
 assert.equal(await run.repository.social.mailReady(),false,"probe reports not ready");
 const moss=run.join("Moss");
 await run.mail.handle(moss.ws,moss.peer,{type:"mail_send",handle:"Fern",text:"session letter"});
 assert.equal(run.of(moss.ws,"mail_sent").length,1,"in-memory delivery still works");
 const fern=run.join("Fern");
 await run.mail.onJoin(fern.ws,fern.peer);
 assert.deepEqual(run.of(fern.ws,"mail_notice"),[{type:"mail_notice",unread:1}]);
 // Restart without the table loses undelivered mail: pre-013 behavior.
 run=await s.restart(run);
 const fern2=run.join("Fern");
 await run.mail.onJoin(fern2.ws,fern2.peer);
 assert.equal(run.of(fern2.ws,"mail_notice").length,0);
 await run.mail.handle(fern2.ws,fern2.peer,{type:"mail_list"});
 assert.equal(run.of(fern2.ws,"mail_list")[0].letters.length,0);
 await run.repository.close();
});
test("in-memory letters merge in when the durable store appears mid-run",async()=>{
 // Fake directory whose store flips ready after the first letter, the
 // moment schema 013 lands under a running server.
 let now=5000000,ready=false;const stored=new Map(),seen=[];
 const directory={
  async mailTarget(handle,actor){
   const map={Alice:"acct-a",Bob:"acct-b"};
   return map[handle]&&map[handle]!==actor?{account_id:map[handle],handle}:null;
  },
  async mailFiltered(){return false},
  async mailReady(){return ready},
  async mailInbox(account,cutoff){
   return [...stored.values()].filter(m=>m.recipient===account&&m.at>cutoff)
    .map(({recipient,...m})=>m);
  },
  async mailInsert(letter,cutoff,limit,senderLimit){
   const box=await this.mailInbox(letter.recipient,cutoff);
   const mine=[...stored.values()].filter(m=>m.recipient===letter.recipient&&
    m.sender===letter.sender&&!m.read&&m.at>cutoff).length;
   if(senderLimit!==undefined&&mine>=senderLimit)return "sender_cap";
   if(box.length>=limit)return false;
   stored.set(letter.id,{...letter,read:false});return true;
  },
  async mailMarkRead(account,id){
   const m=stored.get(id);if(!m||m.recipient!==account)return null;
   m.read=true;const {recipient,...letter}=m;return letter;
  },
  async mailDelete(account,id){
   const m=stored.get(id);if(!m||m.recipient!==account)return null;
   stored.delete(id);return (await this.mailInbox(account,0)).length;
  }};
 const everyone=new Map();
 const reportStore=createReportStore();
 const mail=createMailPresence({send:(ws,msg)=>seen.push({ws,msg}),everyone,clock:()=>now,directory,reportStore});
 const alice={name:"Alice"},aPeer={id:"a",name:"Alice",joined:true,characterId:"ca",accountId:"acct-a",socialEnabled:true};
 const bob={name:"Bob"},bPeer={id:"b",name:"Bob",joined:true,characterId:"cb",accountId:"acct-b",socialEnabled:true};
 everyone.set(alice,aPeer);everyone.set(bob,bPeer);
 await mail.handle(alice,aPeer,{type:"mail_send",handle:"Bob",text:"before the schema"});
 ready=true;now+=2000;
 await mail.handle(alice,aPeer,{type:"mail_send",handle:"Bob",text:"after the schema"});
 assert.equal(stored.size,1,"second letter went durable");
 await mail.handle(bob,bPeer,{type:"mail_list"});
 const letters=seen.filter(e=>e.msg.type==="mail_list")[0].msg.letters;
 assert.deepEqual(letters.map(l=>l.preview),["before the schema","after the schema"],
  "both stores listed together");
 // A durable letter is reportable: sender resolves from the stored row.
 await mail.handle(bob,bPeer,{type:"mail_report",id:letters[1].id,reason:"spam"});
 assert.equal(seen.filter(e=>e.msg.type==="mail_report_ack").length,1);
 assert.equal(reportStore.reports[0].target_account,"acct-a");
 assert.equal(reportStore.reports[0].recent_lines[0].text,"after the schema");
 await mail.handle(bob,bPeer,{type:"mail_read",id:letters[0].id});
 await mail.handle(bob,bPeer,{type:"mail_delete",id:letters[1].id});
 assert.equal(seen.filter(e=>e.msg.type==="mail_deleted")[0].msg.remaining,1);
 assert.equal(stored.size,0,"durable delete hit the store");
 // A store that fails after probing ready must not fake a delivery.
 directory.mailInsert=async()=>{throw Error("db down")};
 now+=2000;
 await assert.rejects(mail.handle(alice,aPeer,{type:"mail_send",handle:"Bob",text:"will it land"}),
  /db down/);
 assert.equal(seen.filter(e=>e.msg.type==="mail_sent").length,2,"no false ack");
});
