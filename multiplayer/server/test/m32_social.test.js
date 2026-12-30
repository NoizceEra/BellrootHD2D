"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {randomUUID}=require("node:crypto"),{newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
const {createWorldRepository}=require("../world_repository");
const {createSocialController}=require("../world_social_controller");
async function fixture(housing=false){
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 const sql=["001_world_foundation.sql","003_social_guilds.sql","012_social_mutes.sql",...(housing?["005_housing.sql"]:[])].map(f=>fs.readFileSync(path.join(__dirname,"../schema",f),"utf8").split("DO $$")[0]).join("\n").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,"").replace(/ALTER TABLE \w+ ENABLE ROW LEVEL SECURITY;/g,"");
 db.public.none(sql);const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 const accounts={},chars={};
 for(const name of ["Moss","Fern","Reed","Lily"]){
  accounts[name]=await repository.ensureAccount("https://qa.test",name);
  chars[name]=await repository.createCharacter(accounts[name],name,"hammer");
 }
 assert(await repository.social.ready());
 return {repository,social:repository.social,accounts,chars};
}
test("friend consent, persisted state, visibility and blocking",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  await s.mutate(a.Moss,"friend_request",{handle:"fErN"});
  assert.equal((await s.state(a.Fern)).friends[0].status,"incoming");
  await assert.rejects(s.mutate(a.Moss,"friend_accept",{handle:"Fern"}),/social_request_unavailable/);
  await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  assert.equal(await s.canMeet(a.Moss,"Fern"),a.Fern);
  await s.mutate(a.Fern,"privacy",{enabled:false});
  await assert.rejects(s.canMeet(a.Moss,"Fern"),/social_target_unavailable/);
  await s.mutate(a.Fern,"block",{handle:"Moss"});
  assert.equal((await s.state(a.Moss)).friends.length,0);
  await assert.rejects(s.mutate(a.Moss,"friend_request",{handle:"Fern"}),/social_target_unavailable/);
  await s.mutate(a.Fern,"unblock",{handle:"Moss"});
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});
  await s.mutate(a.Fern,"friend_remove",{handle:"Moss"});
  assert.equal((await s.state(a.Moss)).friends.length,0);
 }finally{await r.close()}
});
test("directional blockedBy, durable account mutes and directional guild recipients",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  await s.mutate(a.Moss,"block",{handle:"Reed"});
  assert((await s.blockedBy(a.Moss)).has(a.Reed));
  assert(!(await s.blockedBy(a.Reed)).has(a.Moss),"blockedBy must be one-way");
  assert((await s.blockedAccounts(a.Reed)).has(a.Moss),"mutual set kept for party/trade");
  assert.equal(await s.setMute(a.Moss,a.Fern,true),true);
  assert((await s.mutedAccounts(a.Moss)).has(a.Fern));
  assert(!(await s.mutedAccounts(a.Fern)).has(a.Moss));
  assert.equal(await s.setMute(a.Moss,a.Moss,true),false);
  assert.equal(await s.setMute(a.Moss,a.Fern,false),true);
  assert(!(await s.mutedAccounts(a.Moss)).has(a.Fern));
  await s.mutate(a.Moss,"guild_create",{name:"Mute Guild"});
  const id=(await s.state(a.Moss)).guild.guild_id;
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});await s.mutate(a.Fern,"guild_accept",{guild_id:id});
  await s.mutate(a.Fern,"block",{handle:"Moss"});
  const recipients=await s.guildRecipients(a.Moss);
  assert(recipients.includes(a.Moss)&&!recipients.includes(a.Fern),"member who blocked sender is skipped");
  const fernRecipients=await s.guildRecipients(a.Fern);
  assert(fernRecipients.includes(a.Moss),"sender's own block does not silence them");
 }finally{await r.close()}
});
test("guild consent, case-insensitive names, leadership and membership authorization",async()=>{
 const {repository:r,social:s,accounts:a}=await fixture();
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Grove Keepers"});
  await assert.rejects(s.mutate(a.Reed,"guild_create",{name:"grove keepers"}),/guild_name_taken/);
  const id=(await s.state(a.Moss)).guild.guild_id;
  await assert.rejects(s.mutate(a.Fern,"guild_accept",{guild_id:id}),/guild_invite_unavailable/);
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});
  await s.mutate(a.Fern,"guild_accept",{guild_id:id});
  await assert.rejects(s.mutate(a.Fern,"guild_invite",{handle:"Reed"}),/guild_permission_denied/);
  await assert.rejects(s.mutate(a.Moss,"guild_leave"),/guild_transfer_required/);
  await s.mutate(a.Moss,"guild_promote",{handle:"Fern"});
  await s.mutate(a.Fern,"guild_invite",{handle:"Reed"});
  await s.mutate(a.Reed,"guild_accept",{guild_id:id});
  await assert.rejects(s.mutate(a.Fern,"guild_transfer",{handle:"Reed"}),/guild_permission_denied/);
  await s.mutate(a.Moss,"guild_transfer",{handle:"Fern"});
  assert.equal((await s.state(a.Fern)).guild.role,"owner");
  assert((await s.state(a.Fern)).guild.activity.some(e=>e.event_kind==="transfer"));
  await s.mutate(a.Fern,"guild_kick",{handle:"Reed"});
  assert.equal((await s.state(a.Reed)).guild,null);
  await s.mutate(a.Moss,"guild_leave");await s.mutate(a.Fern,"guild_leave");
  assert.equal((await s.state(a.Fern)).guild,null);
 }finally{await r.close()}
});
test("weekly festivals rotate on Monday UTC with a bounded repeating schedule",()=>{
 const {festivalWindow}=require("../world_social_repository");
 const before=festivalWindow(Date.UTC(2026,11,6,23,59,59));
 const after=festivalWindow(Date.UTC(2026,11,7));
 assert.equal(before.end_ms,after.start_ms);assert.notEqual(before.id,after.id);
 assert.notEqual(before.name,after.name);
 assert.equal(festivalWindow(Date.UTC(2026,11,28)).name,after.name);
});
test("server-earned guild renown is atomic with reward receipt and cannot replay",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Root Guild"});
  const args={accountId:a.Moss,characterId:c.Moss.character_id,mutationId:randomUUID(),xp:30,coins:6,quests:{grove_vigil:1}};
  assert.equal((await s.state(a.Moss)).guild.festival.progress,0);
  await r.applyEarnedReward(args);await r.applyEarnedReward(args);
  assert.equal((await s.state(a.Moss)).guild.festival.progress,1);
  assert.equal((await s.state(a.Moss)).guild.renown,2);
  await r.applyEarnedReward({...args,mutationId:randomUUID(),quests:{underroot_clear:1}});
  assert.equal((await s.state(a.Moss)).guild.renown,7);
  assert.equal((await s.state(a.Moss)).guild.festival.progress,2);
  assert.equal((await s.state(a.Moss)).guild.festival.complete,false);
  assert.equal((await s.state(a.Moss)).guild.activity.filter(e=>e.event_kind==="renown").length,2);
  await assert.rejects(r.applyEarnedReward({...args,accountId:a.Fern,mutationId:randomUUID()}),/character_not_found/);
 }finally{await r.close()}
});
test("controller private guild chat, guest rejection, consented one-use rendezvous and no account ID leak",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 try{
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  await s.mutate(a.Moss,"guild_create",{name:"Grove Guard"});
  const id=(await s.state(a.Moss)).guild.guild_id;
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});await s.mutate(a.Fern,"guild_accept",{guild_id:id});
  let now=10000;const events=[],everyone=new Map();
  for(const name of ["Moss","Fern","Reed"])everyone.set(name,{id:name,name,joined:true,accountId:a[name],characterId:c[name].character_id,socialEnabled:true,inst:{map:name==="Fern"?"cloudgrove":"chimecross",key:name==="Fern"?"cloudgrove#2":"chimecross#1",dungeons:{locked:()=>false}}});
  const ctl=createSocialController({repository:r,everyone,clock:()=>now,send:(ws,m)=>events.push({ws,m})});
  const send=async(name,msg)=>{now+=2000;return ctl.handle(name,everyone.get(name),msg)};
  await send("Moss",{type:"social_get"});
  const state=events.at(-1).m;assert.equal(state.friends[0].region,"cloudgrove");assert(!JSON.stringify(state).includes(a.Fern));
  await send("Moss",{type:"social_guild_chat",text:"Greetings"});
  assert(events.some(e=>e.ws==="Fern"&&e.m.type==="chat"));assert(!events.some(e=>e.ws==="Reed"&&e.m.type==="chat"));
  await send("Moss",{type:"social_action",action:"friend_meet",handle:"Fern"});
  const invite=events.find(e=>e.m.type==="social_meet_invite").m;
  await send("Reed",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id});
  assert.equal(events.at(-1).m.code,"social_target_unavailable");
  await send("Fern",{type:"social_action",action:"meet_accept",invite_id:invite.invite_id});
  const ticket=events.find(e=>e.m.type==="social_rendezvous").m.ticket;
  assert.equal(await ctl.redeem(a.Reed,ticket,"cloudgrove"),null);
  assert.equal(await ctl.redeem(a.Moss,ticket,"cloudgrove"),"cloudgrove#2");
  assert.equal(await ctl.redeem(a.Moss,ticket,"cloudgrove"),null);
  await s.mutate(a.Fern,"block",{handle:"Moss"});events.length=0;
  await send("Moss",{type:"social_guild_chat",text:"Blocked"});assert(!events.some(e=>e.ws==="Fern"&&e.m.type==="chat"));
  await ctl.handle("guest",{joined:true},{type:"social_get"});assert.equal(events.at(-1).m.code,"social_account_required");
 }finally{await r.close()}
});

test("real authenticated sockets: cross-region guild chat, private presence, persistent blocks and reconnect",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:r,signingKey:"m32-local-test-signing-key-not-production",oidcVerifier:{verifyToken:async token=>({issuer:"https://qa.test",subject:token})}});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 async function join(name,map="chimecross"){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+5000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(resolve=>setTimeout(resolve,15))}throw Error("missing event: "+events.slice(-5).map(m=>m.type))};
  send({type:"join",name,class_id:"hammer",oidc_token:name,map,social:true,movement_protocol:"input_v1"});
  const welcome=await wait(m=>m.type==="welcome");
  assert(welcome.features.includes("persistent_social_v1"));
  await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:c[name].character_id});await wait(m=>m.type==="progression_state");
  return {w,events,send,wait,welcome};
 }
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Moss Guild"});const id=(await s.state(a.Moss)).guild.guild_id;
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});await s.mutate(a.Fern,"guild_accept",{guild_id:id});
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  const moss=await join("Moss"),fern=await join("Fern","cloudgrove"),reed=await join("Reed");
  moss.send({type:"social_get"});const state=await moss.wait(m=>m.type==="social_state");
  assert.equal(state.friends[0].region,"cloudgrove");
  assert(!JSON.stringify(state).includes(a.Fern));
  await new Promise(resolve=>setTimeout(resolve,650));
  moss.send({type:"social_guild_chat",text:"Guild greeting"});
  await fern.wait(m=>m.type==="chat"&&m.channel==="guild");
  assert(!reed.events.some(m=>m.type==="chat"&&m.channel==="guild"));
  // Account-keyed mute persists across reconnect (schema 012 applied here).
  moss.send({type:"chat_mute",target_id:reed.welcome.id});
  await moss.wait(m=>m.type==="chat_mute_ack"&&m.muted===true);
  await new Promise(resolve=>setTimeout(resolve,250));
  await new Promise(resolve=>{moss.w.once("close",resolve);moss.w.close()});
  const again=await join("Moss");
  reed.send({type:"chat",channel:"world",text:"Muted across reconnect"});
  await reed.wait(m=>m.type==="chat"&&m.text==="Muted across reconnect");
  await new Promise(resolve=>setTimeout(resolve,200));
  assert(!again.events.some(m=>m.type==="chat"&&m.text==="Muted across reconnect"));
  again.send({type:"chat_mute",target_id:reed.welcome.id,muted:false});
  await again.wait(m=>m.type==="chat_mute_ack"&&m.muted===false);
  await new Promise(resolve=>setTimeout(resolve,1850));
  reed.send({type:"chat",channel:"world",text:"Unmuted hello"});
  await again.wait(m=>m.type==="chat"&&m.text==="Unmuted hello");
  // Mid-session block via the real social_action path refreshes the
  // recipient-side filter without reconnect, and chat block is directional:
  // Reed still hears Moss, Moss no longer hears Reed, party stays mutual.
  again.send({type:"social_action",action:"block",handle:"Reed"});
  await again.wait(m=>m.type==="social_notice");
  again.send({type:"chat",channel:"world",text:"Blocker still heard"});
  await reed.wait(m=>m.type==="chat"&&m.text==="Blocker still heard");
  await new Promise(resolve=>setTimeout(resolve,1850));
  reed.send({type:"chat",channel:"world",text:"Blocked sender"});
  await reed.wait(m=>m.type==="chat"&&m.text==="Blocked sender");
  await new Promise(resolve=>setTimeout(resolve,200));
  assert(!again.events.some(m=>m.type==="chat"&&m.text==="Blocked sender"));
  again.send({type:"party_invite",target_id:reed.welcome.id});await again.wait(m=>m.code==="party_target_unavailable");
  await new Promise(resolve=>{again.w.once("close",resolve);again.w.close()});
  const third=await join("Moss");third.send({type:"social_get"});
  const persisted=await third.wait(m=>m.type==="social_state");
  assert.equal(persisted.guild.name,"Moss Guild");assert(persisted.blocks.includes("Reed"));
 }finally{for(const w of all)w.terminate();await world.close();server.close();await r.close()}
});

test("shared cottage deed, placement, stale edits and visitor permissions survive durable storage",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture(true);
 try{
  const id=c.Moss.character_id,actor=a.Moss;
  assert.equal((await s.homeState(actor,id)).owned,false);
  await assert.rejects(s.homeAction(actor,id,"home_claim",{}),/social_home_not_earned/);
  await assert.rejects(s.homeAction(a.Fern,id,"home_claim",{}),/social_housing_unavailable/);
  for(let i=0;i<3;i++)await r.applyEarnedReward({accountId:actor,characterId:id,mutationId:randomUUID(),quests:{grove_vigil:1}});
  await s.homeAction(actor,id,"home_claim",{});await s.homeAction(actor,id,"home_claim",{});
  let home=await s.homeState(actor,id);assert(home.owned);assert.equal(home.privacy,"private");
  await assert.rejects(s.homeView(a.Fern,"Moss"),/social_home_unavailable/);
  await assert.rejects(s.homeAction(actor,id,"home_decor",{revision:0,item:"relic",slot:0}),/social_home_not_earned/);
  await s.homeAction(actor,id,"home_decor",{revision:0,item:"lantern",slot:1});
  await assert.rejects(s.homeAction(actor,id,"home_decor",{revision:0,item:"lantern",slot:0}),/social_home_stale/);
  await assert.rejects(s.homeAction(actor,id,"home_decor",{revision:1,item:"__proto__",slot:0}),/social_invalid_action/);
  await s.mutate(actor,"friend_request",{handle:"Fern"});await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  await s.homeAction(actor,id,"home_privacy",{revision:1,privacy:"friends"});
  assert.deepEqual(await s.homeView(a.Fern,"Moss"),{handle:"Moss",layout:{lantern:1},read_only:true});
  await assert.rejects(s.homeView(a.Reed,"Moss"),/social_home_unavailable/);
  await s.mutate(a.Fern,"block",{handle:"Moss"});await assert.rejects(s.homeView(a.Fern,"Moss"),/social_home_unavailable/);
  await s.mutate(actor,"guild_create",{name:"Bellkeepers"});
  const guild=(await s.state(actor)).guild.guild_id;
  await s.mutate(actor,"guild_invite",{handle:"Reed"});await s.mutate(a.Reed,"guild_accept",{guild_id:guild});
  await s.homeAction(actor,id,"home_privacy",{revision:2,privacy:"guild"});
  assert.equal((await s.homeView(a.Reed,"Moss")).layout.lantern,1);
  await s.mutate(a.Reed,"guild_leave",{});await assert.rejects(s.homeView(a.Reed,"Moss"),/social_home_unavailable/);
  await s.homeAction(actor,id,"home_decor",{revision:3,item:"lantern",slot:-1});
  home=await s.homeState(actor,id);assert.deepEqual(home.layout,{});assert.equal(home.revision,4);
 }finally{await r.close()}
});
test("Fen guild restoration credits are replay safe and cross thresholds once",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 try{
  await s.mutate(a.Moss,"guild_create",{name:"Lantern Order"});
  const args={accountId:a.Moss,characterId:c.Moss.character_id,quests:{fen_vault_clear:1}};
  for(let i=0;i<5;i++){const reward={...args,mutationId:randomUUID()};await r.applyEarnedReward(reward);await r.applyEarnedReward(reward)}
  const guild=(await s.state(a.Moss)).guild;assert.equal(guild.renown,25);assert(guild.restoration[0].complete);
  assert.equal(guild.restoration[1].complete,false);assert.equal(guild.activity.filter(e=>e.event_kind==="restoration").length,1);
  assert.equal(guild.activity.filter(e=>e.event_kind==="renown").length,5);
 }finally{await r.close()}
});
test("W21 room runtime: shared cottage, bounded movement, permission revocation and cleanup",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture(true);
 const {createHomeRooms,ROOM}=require("../world_home_rooms"),{standable}=require("../world_movement");
 let now=10000;const peers=new Map();
 const ctl=createHomeRooms({social:s,isCurrent:(socket,p)=>peers.get(socket)===p,clock:()=>now,roomCap:2,maxRooms:1});
 const peer=name=>{const p={name,classId:"hammer",joined:true,socialEnabled:true,mode:"input_v1",accountId:a[name],characterId:c[name].character_id,selectionEpoch:1};peers.set(name,p);return p};
 const moss=peer("Moss"),fern=peer("Fern"),reed=peer("Reed"),lily=peer("Lily");
 try{
  for(let i=0;i<3;i++)await r.applyEarnedReward({accountId:a.Moss,characterId:c.Moss.character_id,mutationId:randomUUID(),quests:{grove_vigil:1}});
  await s.homeAction(a.Moss,c.Moss.character_id,"home_claim",{});
  await assert.rejects(ctl.enter("Fern",fern,"Moss"),/social_home_unavailable/);
  const own=await ctl.enter("Moss",moss,"Moss");assert.equal(own.occupants.length,0);
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  await s.mutate(a.Moss,"friend_request",{handle:"Reed"});await s.mutate(a.Reed,"friend_accept",{handle:"Moss"});
  await s.homeAction(a.Moss,c.Moss.character_id,"home_privacy",{revision:0,privacy:"friends"});
  const visit=await ctl.enter("Fern",fern,"mOSS");assert.equal(visit.room_id,own.room_id);
  assert.equal(visit.occupants[0].name,"Moss");
  assert(!JSON.stringify(visit).includes(a.Moss));assert(!JSON.stringify(visit).includes(c.Moss.character_id));
  await assert.rejects(ctl.enter("Reed",reed,"Moss"),/social_home_capacity/);
  await assert.rejects(ctl.enter("Lily",lily,"Moss"),/social_home_unavailable/);
  assert(ctl.input("Fern",{seq:1,dx:1,dz:0}));assert(!ctl.input("Fern",{seq:1,dx:-1,dz:0}));
  assert(!ctl.input("Fern",{seq:2,dx:5,dz:0}));
  for(let i=0;i<40;i++){now+=50;assert(ctl.input("Fern",{seq:i+2,dx:1,dz:0}));ctl.tick(50,now)}
  const moved=await ctl.snapshot("Fern");assert(moved.self.x>0);assert(standable(ROOM,moved.self.x,moved.self.z));assert(moved.self.x<=ROOM.bounds.maxX);
  now+=1000;ctl.tick(200,now);assert.equal((await ctl.snapshot("Fern")).self.x,moved.self.x);
  await s.homeAction(a.Moss,c.Moss.character_id,"home_decor",{revision:1,item:"lantern",slot:1});
  assert.deepEqual((await ctl.snapshot("Fern")).layout,{lantern:1});
  await s.mutate(a.Moss,"block",{handle:"Fern"});
  assert.equal((await ctl.snapshot("Moss")).occupants.length,0);assert.equal(await ctl.snapshot("Fern"),null);
  const second=await ctl.enter("Reed",reed,"Moss");assert.equal(second.room_id,own.room_id);
  reed.selectionEpoch++;assert.equal(await ctl.snapshot("Reed"),null);
  assert.equal(ctl.size(),1);
  assert(await ctl.leave("Moss"));assert.equal(ctl.roomCount(),0);assert.equal(ctl.size(),0);
  assert.equal(await ctl.snapshot("Moss"),null);
 }finally{await r.close()}
});
test("W21 room runtime fails closed for lost storage and stale async selections",async()=>{
 const {createHomeRooms}=require("../world_home_rooms");
 let failStorage=false,resolveAccess,delay=false;
 const access={ownerAccount:"owner",ownerCharacter:"home",handle:"Moss",revision:0,layout:{}};
 const social={homeAccess:async()=>{if(failStorage)throw Error("storage");if(delay)await new Promise(r=>{resolveAccess=r});return access},blockedAccounts:async()=>new Set()};
 const peer={joined:true,socialEnabled:true,mode:"input_v1",accountId:"visitor",characterId:"character",selectionEpoch:1,name:"Fern",classId:"hammer"};
 const ctl=createHomeRooms({social,isCurrent:()=>true});
 delay=true;const pending=ctl.enter("socket",peer,"Moss");await new Promise(r=>setImmediate(r));peer.selectionEpoch++;resolveAccess();
 await assert.rejects(pending,/social_home_unavailable/);assert.equal(ctl.size(),0);
 delay=false;await ctl.enter("socket",peer,"Moss");failStorage=true;assert.equal(await ctl.snapshot("socket"),null);assert.equal(ctl.roomCount(),0);
});

// Real sockets, isolated pg-mem storage: an opt-in client can enter, move,
// receive a shared layout, leave safely and be evicted on access revocation.
test("W21 authenticated cottage transport isolates visitors and restores the overworld",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture(true);
 const {startWorldPresence}=require("../world_presence"),{mapConfig,standable}=require("../world_movement");
 const http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:r,signingKey:"w21-test-only-signing-key-for-local-sockets",oidcVerifier:{verifyToken:async token=>({issuer:"https://qa.test",subject:token})}});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 const sleep=ms=>new Promise(resolve=>setTimeout(resolve,ms));
 const cfg=mapConfig("chimecross"),door=[[-9,12],[-9,13],[-9,14],[-8,12],[-10,12]].find(([x,z])=>standable(cfg,x,z));
 async function join(name,housing=true){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async(pred,from=0)=>{const end=Date.now()+7000;while(Date.now()<end){const m=events.slice(from).find(pred);if(m)return m;await sleep(20)}throw Error(name+" missing event: "+JSON.stringify(events.slice(-6)))};
  send({type:"join",name,class_id:"hammer",oidc_token:name,map:"chimecross",social:true,shared_housing:housing,movement_protocol:"input_v1"});
  const welcome=await wait(m=>m.type==="welcome");
  assert.equal(welcome.features.includes("shared_housing_v1"),housing);
  await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:c[name].character_id});await wait(m=>m.type==="progression_state");await sleep(200);
  return {w,events,send,wait,welcome};
 }
 try{
  assert(door,"cottage doorway must be reachable on verified world collision");
  for(const n of ["Moss","Fern","Reed","Lily"])await r.persistPosition(a[n],c[n].character_id,{x:door[0],z:door[1],regionId:"chimecross"});
  for(let i=0;i<3;i++)await r.applyEarnedReward({accountId:a.Moss,characterId:c.Moss.character_id,mutationId:randomUUID(),quests:{grove_vigil:1}});
  await s.homeAction(a.Moss,c.Moss.character_id,"home_claim",{});
  await s.mutate(a.Moss,"friend_request",{handle:"Fern"});await s.mutate(a.Fern,"friend_accept",{handle:"Moss"});
  await s.homeAction(a.Moss,c.Moss.character_id,"home_privacy",{revision:0,privacy:"friends"});
  const moss=await join("Moss"),fern=await join("Fern"),reed=await join("Reed"),lily=await join("Lily",false);
  lily.send({type:"home_enter",handle:"Moss"});await lily.wait(m=>m.code==="social_home_unavailable");
  reed.send({type:"home_enter",handle:"Moss"});await reed.wait(m=>m.code==="social_home_unavailable");
  const worldIndex=reed.events.length;
  moss.send({type:"home_enter",handle:"Moss"});const owner=await moss.wait(m=>m.type==="home_entered");
  assert.equal(owner.read_only,false);
  await reed.wait(m=>m.type==="player_leave"&&m.id===moss.welcome.id,worldIndex);
  fern.send({type:"home_enter",handle:"Moss"});const visitor=await fern.wait(m=>m.type==="home_entered");
  assert.equal(visitor.room_id,owner.room_id);assert.equal(visitor.read_only,true);assert.equal(visitor.occupants[0].name,"Moss");
  const indoorIndex=moss.events.length;
  fern.send({type:"home_input",seq:1,dx:1,dz:0});
  await moss.wait(m=>m.type==="home_state"&&m.occupants.some(o=>o.name==="Fern"&&o.x>0),indoorIndex);
  fern.send({type:"world_interact",target:"harmony_bell"});await fern.wait(m=>m.code==="social_home_active");
  fern.send({type:"trade_open",target_id:moss.welcome.id});await fern.wait(m=>m.code==="social_home_active");
  fern.send({type:"character_select",character_id:c.Fern.character_id});await fern.wait(m=>m.code==="social_home_active");
  await s.homeAction(a.Moss,c.Moss.character_id,"home_decor",{revision:1,item:"lantern",slot:1});
  await fern.wait(m=>m.type==="home_state"&&m.layout.lantern===1);
  assert(!reed.events.some(m=>m.type.startsWith("home_")));
  await s.homeAction(a.Moss,c.Moss.character_id,"home_privacy",{revision:2,privacy:"private"});
  const left=await fern.wait(m=>m.type==="home_left"&&m.reason==="access_revoked");
  assert.equal(left.x,door[0]);assert.equal(left.z,door[1]);assert.equal(left.map,"chimecross");
  const stored=await r.characterForAccount(a.Fern,c.Fern.character_id);assert.equal(Number(stored.pos_x),door[0]);assert.equal(Number(stored.pos_z),door[1]);
  moss.send({type:"home_leave"});await moss.wait(m=>m.type==="home_left"&&m.reason==="left");
  assert.equal(world.stats().housing_rooms,0);
  moss.send({type:"home_enter",handle:"Moss"});await moss.wait(m=>m.type==="home_entered",indoorIndex);
  moss.w.terminate();await sleep(250);assert.equal(world.stats().housing_rooms,0);
  const again=await join("Moss");const selected=await again.wait(m=>m.type==="character_selected");
  assert.equal(Number(selected.character.pos_x),door[0]);assert.equal(Number(selected.character.pos_z),door[1]);
 }finally{for(const w of all)w.terminate();await world.close();server.close();await r.close()}
});

test("W22 physical guild hall: membership, restoration, festival and eviction on real sockets",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 const {startWorldPresence}=require("../world_presence"),{mapConfig,standable}=require("../world_movement");
 const http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository:r,signingKey:"w22-local-test-signing-key-only-for-sockets",oidcVerifier:{verifyToken:async token=>({issuer:"https://qa.test",subject:token})}});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(resolve=>server.listen(0,"127.0.0.1",resolve));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 const sleep=ms=>new Promise(resolve=>setTimeout(resolve,ms));
 const cfg=mapConfig("cloudgrove"),door=[[21,-177.4],[21,-176.4],[21,-175.4],[20,-177],[22,-177],[21,-174.5]].find(([x,z])=>standable(cfg,x,z));
 async function join(name){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((resolve,reject)=>{w.once("open",resolve);w.once("error",reject)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async(pred,from=0)=>{const end=Date.now()+7000;while(Date.now()<end){const m=events.slice(from).find(pred);if(m)return m;await sleep(20)}throw Error(name+" missing event: "+JSON.stringify(events.slice(-4)))};
  send({type:"join",name,class_id:"hammer",oidc_token:name,map:"cloudgrove",social:true,guild_hall:true,movement_protocol:"input_v1"});
  const welcome=await wait(m=>m.type==="welcome");
  assert(welcome.features.includes("guild_hall_v1"));assert(!welcome.features.includes("shared_housing_v1"));
  await wait(m=>m.type==="account_ready");send({type:"character_select",character_id:c[name].character_id});await wait(m=>m.type==="progression_state");await sleep(200);
  return {w,events,send,wait,welcome};
 }
 try{
  assert(door,"guild doorway must be reachable on world collision");
  for(const n of ["Moss","Fern","Reed"])await r.persistPosition(a[n],c[n].character_id,{x:door[0],z:door[1],regionId:"cloudgrove"});
  await s.mutate(a.Moss,"guild_create",{name:"Lantern Order"});const guild=(await s.state(a.Moss)).guild.guild_id;
  await s.mutate(a.Moss,"guild_invite",{handle:"Fern"});await s.mutate(a.Fern,"guild_accept",{guild_id:guild});
  const moss=await join("Moss"),fern=await join("Fern"),reed=await join("Reed");
  reed.send({type:"guild_hall_enter"});await reed.wait(m=>m.code==="social_home_unavailable");
  moss.send({type:"guild_hall_enter",guild_id:guild});await moss.wait(m=>m.code==="social_home_unavailable");
  moss.send({type:"guild_hall_enter"});const owner=await moss.wait(m=>m.type==="home_entered");
  assert.equal(owner.kind,"guild");assert.equal(owner.guild.role,"owner");assert.equal(owner.read_only,true);assert.deepEqual(owner.layout,{rug:0});assert(!JSON.stringify(owner).includes(guild));
  fern.send({type:"guild_hall_enter"});const member=await fern.wait(m=>m.type==="home_entered");
  assert.equal(member.room_id,owner.room_id);assert.equal(member.guild.role,"member");assert(member.occupants.some(o=>o.name==="Moss"));
  const reward={accountId:a.Moss,characterId:c.Moss.character_id,quests:{fen_vault_clear:1}};
  for(let i=0;i<5;i++)await r.applyEarnedReward({...reward,mutationId:randomUUID()});
  await fern.wait(m=>m.type==="home_state"&&m.guild.renown===25&&m.layout.lantern===0);
  for(let i=0;i<15;i++)await r.applyEarnedReward({...reward,mutationId:randomUUID()});
  await fern.wait(m=>m.type==="home_state"&&m.guild.renown===100&&m.guild.festival.complete&&m.layout.chime===1&&m.layout.archive===1);
  const start=moss.events.length;
  fern.send({type:"home_input",seq:1,dx:1,dz:0});await moss.wait(m=>m.type==="home_state"&&m.occupants.some(o=>o.name==="Fern"&&o.x>0),start);
  fern.send({type:"world_interact",target:"harmony_bell"});await fern.wait(m=>m.code==="social_home_active");
  assert(!reed.events.some(m=>m.type.startsWith("home_")));
  await s.mutate(a.Moss,"guild_kick",{handle:"Fern"});
  const left=await fern.wait(m=>m.type==="home_left"&&m.reason==="access_revoked");assert.equal(left.map,"cloudgrove");assert.equal(left.x,door[0]);assert.equal(left.z,door[1]);
  moss.send({type:"home_leave"});await moss.wait(m=>m.type==="home_left"&&m.reason==="left");assert.equal(world.stats().housing_rooms,0);
 }finally{for(const w of all)w.terminate();await world.close();server.close();await r.close()}
});

test("committed moderation deltas identify exact repository-resolved target and stay off wire",async()=>{
 const {repository:r,social:s,accounts:a,chars:c}=await fixture();
 try{
  const actor={accountId:a.Moss,characterId:c.Moss.character_id,joined:true,socialEnabled:true,id:"moss-id",name:"Moss",selectionEpoch:1};
  const peer={accountId:a.Fern,characterId:c.Fern.character_id,joined:true,socialEnabled:true,id:"fern-id",name:"Fern",selectionEpoch:1};
  const everyone=new Map([["moss",actor],["fern",peer]]),events=[],deltas=[];
  let now=1000;
  const controller=createSocialController({repository:r,everyone,clock:()=>now,send:(ws,p)=>events.push(p),onMutate:(p,action,result)=>deltas.push({actor:p.accountId,action,result})});
  await controller.handle("moss",actor,{type:"social_action",action:"block",target_id:"fern-id",target_account:a.Reed,handle:"Reed"});
  assert.deepEqual(deltas,[{actor:a.Moss,action:"block",result:{policy:{blockedAccount:a.Fern}}}]);
  assert((await s.blockedBy(a.Moss)).has(a.Fern));assert(!(await s.blockedBy(a.Moss)).has(a.Reed));
  assert(!JSON.stringify(events).includes(a.Fern));assert(events.every(e=>!e.policy));
  now+=1000;await controller.handle("moss",actor,{type:"social_action",action:"privacy",enabled:false});
  assert.deepEqual(deltas[1],{actor:a.Moss,action:"privacy",result:{policy:{showPresence:false}}});
  assert.equal(await s.showPresence(a.Moss),false);assert(events.every(e=>!e.policy));
 }finally{await r.close()}
});
