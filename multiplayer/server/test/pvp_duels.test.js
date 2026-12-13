"use strict";
const test=require("node:test"),assert=require("node:assert/strict");
const {createDuels,ARENA,RULES}=require("../world_duels");
const {mapConfig,standable}=require("../world_movement");
function fixture(enabled=true){
 let now=10000,deny=false;
 const inst={map:"chimecross"},everyone=new Map(),out=[];
 const player=(id,x=-30,z=19)=>({id,name:id,accountId:"acct_"+id,characterId:"char_"+id,joined:true,mode:"input_v1",inst,x,z,ready:true,localHP:77,coins:13});
 const a=player("a"),b=player("b",-28),c=player("c",-29);
 for(const p of [a,b,c])everyone.set(p.id,p);
 const d=createDuels({enabled,everyone,send:(ws,data)=>out.push({ws,...data}),ready:p=>p.ready,blocked:async()=>deny,clock:()=>now});
 const send=(p,type,extra={})=>d.handle(p.id,p,{type,...extra});
 const last=(type,ws)=>out.filter(x=>x.type===type&&(!ws||x.ws===ws)).at(-1);
 async function invite(){await send(a,"duel_challenge",{target_id:b.id});return last("duel_invite","b")?.invite_id}
 async function start(){const id=await invite();await send(b,"duel_accept",{invite_id:id});return last("duel_start","a").duel_id}
 return {a,b,c,d,everyone,out,send,last,invite,start,advance:n=>{now+=n;d.tick()},block:()=>deny=true};
}
test("feature gate disabled and no unsolicited damage",async()=>{
 const f=fixture(false);await f.send(f.a,"duel_challenge",{target_id:"b"});
 assert.equal(f.last("duel_error").code,"duels_disabled");assert.equal(f.d.stats().matches,0);
 const g=fixture();await g.send(g.a,"duel_strike",{duel_id:"fake"});assert.equal(g.last("duel_error").code,"no_duel");
});
test("arena sampled against server collision",()=>{
 const cfg=mapConfig(ARENA.map);
 for(let x=ARENA.minX;x<=ARENA.maxX;x+=.25)for(let z=ARENA.minZ;z<=ARENA.maxZ;z+=.25)assert.ok(standable(cfg,x,z),x+","+z);
});
test("guest, protected region, legacy movement, unready and cross-instance denied",async()=>{
 for(const change of [p=>p.accountId=null,p=>p.x=0,p=>p.mode="legacy",p=>p.ready=false,p=>p.pendingCharacter=true,p=>p.homePhase="inside"]){
  const f=fixture();change(f.a);await f.invite();assert.equal(f.d.stats().invites,0);
 }
 const f=fixture();f.b.inst={map:"chimecross"};await f.invite();assert.equal(f.d.stats().invites,0);
});
test("consent, wrong recipient, replay, countdown, damage spoof and cooldown",async()=>{
 const f=fixture();const i=await f.invite();
 await f.send(f.c,"duel_accept",{invite_id:i});assert.equal(f.d.stats().matches,0);
 await f.send(f.b,"duel_accept",{invite_id:i});const m=f.last("duel_start","a").duel_id;
 assert.equal(f.d.stats().matches,1);
 await f.send(f.b,"duel_accept",{invite_id:i});assert.equal(f.d.stats().matches,1);
 await f.send(f.a,"duel_strike",{duel_id:m});assert.equal(f.last("duel_error").code,"countdown");
 f.advance(RULES.countdown);
 await f.send(f.a,"duel_strike",{duel_id:m,damage:999});assert.equal(f.last("duel_error").code,"invalid_duel_action");
 await f.send(f.a,"duel_strike",{duel_id:m});assert.equal(f.last("duel_state","b").hp,80);
 await f.send(f.a,"duel_strike",{duel_id:m});assert.equal(f.last("duel_error").code,"strike_cooldown");
 for(let n=0;n<4;n++){f.advance(RULES.cooldown);await f.send(f.a,"duel_strike",{duel_id:m})}
 assert.equal(f.last("duel_end","b").reason,"knockout");assert.equal(f.last("duel_end","b").winner_id,"a");
 assert.equal(f.d.stats().matches,0);assert.equal(f.b.localHP,77);assert.equal(f.a.coins,13);
});
test("range and identity generation guards",async()=>{
 const f=fixture();const m=await f.start();f.advance(RULES.countdown);
 f.b.x=-26;await f.send(f.a,"duel_strike",{duel_id:m});assert.equal(f.last("duel_error").code,"out_of_range");
 f.b.characterId="different";f.advance(1);assert.equal(f.last("duel_end").reason,"unavailable");
});
test("social blocks, decline, timeout, surrender, arena exit, disconnect",async()=>{
 {const f=fixture();f.block();await f.invite();assert.equal(f.d.stats().invites,0)}
 {const f=fixture();const i=await f.invite();f.block();await f.send(f.b,"duel_accept",{invite_id:i});assert.equal(f.d.stats().matches,0)}
 {const f=fixture();const i=await f.invite();await f.send(f.b,"duel_decline",{invite_id:i});assert.equal(f.d.stats().invites,0)}
 {const f=fixture();const i=await f.invite();f.advance(RULES.inviteMs);await f.send(f.b,"duel_accept",{invite_id:i});assert.equal(f.d.stats().matches,0)}
 {const f=fixture();const m=await f.start();await f.send(f.b,"duel_surrender",{duel_id:m});assert.equal(f.last("duel_end").reason,"surrender");assert.equal(f.d.stats().matches,0)}
 {const f=fixture();await f.start();f.b.x=0;f.advance(1);assert.equal(f.d.stats().matches,0)}
 {const f=fixture();await f.start();f.everyone.delete("b");f.d.forget(f.b);assert.equal(f.d.stats().matches,0);assert.equal(f.last("duel_end","a").reason,"unavailable")}
 {const f=fixture();await f.start();f.advance(RULES.countdown+RULES.matchMs);assert.equal(f.last("duel_end").reason,"time_limit")}
});

test("actual world sockets: selected accounts duel to knockout, spectator cannot strike, rematch and disconnect clear",async()=>{
 const http=require("node:http"),{WebSocket}=require("ws"),{startWorldPresence}=require("../world_presence");
 const old=process.env.BELLROOT_PVP_DUELS_ENABLED;process.env.BELLROOT_PVP_DUELS_ENABLED="1";
 const oldCompetitive=process.env.BELLROOT_PVP_COMPETITIVE_ENABLED;process.env.BELLROOT_PVP_COMPETITIVE_ENABLED="1";
 const oldGuild=process.env.BELLROOT_PVP_GUILD_ENABLED;process.env.BELLROOT_PVP_GUILD_ENABLED="1";
 const oldTournament=process.env.BELLROOT_PVP_TOURNAMENT_ENABLED;process.env.BELLROOT_PVP_TOURNAMENT_ENABLED="1";
 const records=new Map(),saved=[];
 const repository={
  ensureAccount:async(_,subject)=>subject,
  listCharacters:async account=>[records.get(account)],
  characterForAccount:async(account,id)=>records.get(account)?.character_id===id?records.get(account):null,
  progressionForAccount:async()=>({level:1,xp:0,coins:0,inventory:{},quests:{}}),
  persistPosition:async(...args)=>{saved.push(args);return true},
  social:{ready:async()=>true,blockedAccounts:async()=>new Set(),pvpGuildFor:async a=>["Moss","Reed"].includes(a)?"guild-oak":["Fern","Lily"].includes(a)?"guild-fern":null}
 };
 for(const [name,x] of [["Moss",-30],["Fern",-28],["Reed",-30],["Lily",-28],["Ash",-30],["Oak",-28]])records.set(name,{character_id:"char_"+name,handle:name,calling:"bow",region_id:"chimecross",pos_x:x,pos_z:19});
 const verifier={verifyToken:async token=>({issuer:"https://test.invalid",subject:token,expiresAt:Math.floor(Date.now()/1000)+300})};
 let underrootCalls=0;
 const underrootCandidate={handle:async()=>{underrootCalls++;return {ok:false,code:"fixture_only"}},forget:()=>{},tick:()=>{}};
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository,oidcVerifier:verifier,underrootCandidate,signingKey:"isolated-pvp-test-key-long-enough-for-hmac"});
 const sockets=[];
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port;
 async function until(w,pred){const end=Date.now()+3500;while(Date.now()<end){const i=w.events.findIndex(pred);if(i>=0)return w.events.splice(i,1)[0];await new Promise(r=>setTimeout(r,15))}throw Error("missing packet "+JSON.stringify(w.events.slice(-3)))}
 const send=(w,type,extra={})=>w.send(JSON.stringify({type,...extra}));
 async function join(name){
  const w=new WebSocket(url);sockets.push(w);w.events=[];w.on("message",raw=>w.events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  send(w,"join",{name,class_id:"bow",oidc_token:name,movement_protocol:"input_v1"});
  const welcome=await until(w,m=>m.type==="welcome");assert.ok(welcome.features.includes("practice_duels_v1"));assert.ok(welcome.features.includes("pvp_guild_v1"));assert.ok(welcome.features.includes("pvp_tournament_v1"));
  await until(w,m=>m.type==="account_ready");
  send(w,"character_select",{character_id:"char_"+name});await until(w,m=>m.type==="character_selected");await until(w,m=>m.type==="progression_state");
  return [w,welcome.id];
 }
 try{
  const [a,aid]=await join("Moss"),[b,bid]=await join("Fern"),[c]=await join("Reed");
  send(a,"duel_challenge",{target_id:bid});const invite=await until(b,m=>m.type==="duel_invite");
  send(b,"duel_accept",{invite_id:invite.invite_id});const start=await until(a,m=>m.type==="duel_start");await until(b,m=>m.type==="duel_start");
  send(c,"duel_strike",{duel_id:start.duel_id});assert.equal((await until(c,m=>m.type==="duel_error")).code,"no_duel");
  await new Promise(r=>setTimeout(r,RULES.countdown+80));
  for(const type of ["encounter_strike","encounter_skill","world_interact","home_enter","dungeon_action","trade_offer","underroot_snapshot","underroot_input","underroot_attack","underroot_vault","underroot_transcribe"]){
   send(a,type);assert.equal((await until(a,m=>m.type==="error"&&m.code==="duel_active")).code,"duel_active");
  }
  assert.equal(underrootCalls,0);
  send(a,"duel_strike",{duel_id:start.duel_id});assert.equal((await until(b,m=>m.type==="duel_state")).hp,80);
  for(let hp=60;hp>=20;hp-=20){
   await new Promise(r=>setTimeout(r,RULES.cooldown+30));
   send(a,"duel_strike",{duel_id:start.duel_id});assert.equal((await until(b,m=>m.type==="duel_state")).hp,hp);
  }
  await new Promise(r=>setTimeout(r,RULES.cooldown+30));
  send(a,"duel_strike",{duel_id:start.duel_id});
  const result=await until(b,m=>m.type==="duel_end");assert.equal(result.hp,0);assert.equal(result.reason,"knockout");assert.equal(result.winner_id,aid);
  assert.equal((await until(a,m=>m.type==="duel_end")).winner_id,aid);
  send(a,"underroot_snapshot");assert.equal((await until(a,m=>m.type==="underroot_result")).code,"fixture_only");assert.equal(underrootCalls,1);
  send(a,"duel_challenge",{target_id:bid});const again=await until(b,m=>m.type==="duel_invite");
  send(b,"duel_accept",{invite_id:again.invite_id});const rematch=await until(a,m=>m.type==="duel_start");assert.notEqual(rematch.duel_id,start.duel_id);assert.equal(rematch.hp,100);
  b.close();assert.equal((await until(a,m=>m.type==="duel_end")).reason,"unavailable");
  const [fern]=await join("Fern"),[lily]=await join("Lily"),[ash]=await join("Ash"),[oak]=await join("Oak");
  // Explicit queue consent is transmitted through the real world socket.
  async function queued(mode,group){
   for(const w of group){send(w,"duel_queue_join",{mode});await until(w,m=>m.type==="duel_queue_state"&&m.queued===true)}
   const starts=await Promise.all(group.map(w=>until(w,m=>m.type==="duel_start"&&m.mode===mode)));
   assert.equal(new Set(starts.map(x=>x.duel_id)).size,1);
   assert.equal(starts.filter(x=>x.team===0).length,group.length/2);
   assert.equal(starts.filter(x=>x.team===1).length,group.length/2);
   assert(starts.every(x=>x.roster.length===group.length&&x.remaining_ms>0));
   if(mode==="guild2"){assert.equal(starts[0].team,starts[2].team);assert.equal(starts[1].team,starts[3].team);assert(!JSON.stringify(starts).includes("guild-oak"))}
   if(mode==="ranked")await new Promise(r=>setTimeout(r,RULES.countdown+30));
   for(let i=0;i<group.length;i++)if(starts[i].team===1)send(group[i],"duel_surrender",{duel_id:starts[i].duel_id});
   const ends=await Promise.all(group.map(w=>until(w,m=>m.type==="duel_end"&&m.duel_id===starts[0].duel_id)));
   assert(ends.every(x=>x.winner_team===0));
  }
  await queued("ranked",[a,fern]);
  send(a,"duel_ladder");const ranking=await until(a,m=>m.type==="duel_ladder");assert.equal(ranking.personal.wins,1);
  await queued("team2",[a,fern,c,lily]);
  await queued("team3",[a,fern,c,lily,ash,oak]);
  await queued("guild2",[a,fern,c,lily]);
  const entrants=[a,fern,c,lily];
  for(const w of entrants){send(w,"duel_queue_join",{mode:"tournament4"});await until(w,m=>m.type==="duel_queue_state"&&m.queued===true)}
  const semis=await Promise.all(entrants.map(w=>until(w,m=>m.type==="duel_start"&&m.mode==="tournament4")));
  assert.equal(new Set(semis.map(x=>x.duel_id)).size,2);
  await new Promise(r=>setTimeout(r,RULES.countdown+80));
  send(fern,"duel_surrender",{duel_id:semis[1].duel_id});send(lily,"duel_surrender",{duel_id:semis[3].duel_id});
  const finals=await Promise.all([a,c].map(w=>until(w,m=>m.type==="duel_start"&&m.mode==="tournament4")));
  assert.equal(finals[0].duel_id,finals[1].duel_id);
  await new Promise(r=>setTimeout(r,RULES.countdown+80));
  send(c,"duel_surrender",{duel_id:finals[1].duel_id});
  const champions=await Promise.all(entrants.map(w=>until(w,m=>m.type==="duel_tournament_end")));
  assert(champions.every(m=>m.reason==="complete"&&m.champion==="Moss"));
  repository.social.ready=async()=>false;
  const unavailable=new WebSocket(url);sockets.push(unavailable);unavailable.events=[];
  unavailable.on("message",raw=>unavailable.events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{unavailable.once("open",r);unavailable.once("error",j)});
  records.set("Juniper",{character_id:"char_Juniper",handle:"Juniper",calling:"bow",region_id:"chimecross",pos_x:-30,pos_z:19});
  send(unavailable,"join",{name:"Juniper",class_id:"bow",oidc_token:"Juniper",movement_protocol:"input_v1"});
  const offline=await until(unavailable,m=>m.type==="welcome");
  assert(!offline.features.includes("practice_duels_v1"));
  send(unavailable,"duel_queue_join",{mode:"ranked"});
  assert.equal((await until(unavailable,m=>m.type==="duel_error")).code,"pvp_unavailable");
 }finally{
  for(const w of sockets)w.terminate();await world.close();await new Promise(r=>server.close(r));
  if(old===undefined)delete process.env.BELLROOT_PVP_DUELS_ENABLED;else process.env.BELLROOT_PVP_DUELS_ENABLED=old;
  if(oldCompetitive===undefined)delete process.env.BELLROOT_PVP_COMPETITIVE_ENABLED;else process.env.BELLROOT_PVP_COMPETITIVE_ENABLED=oldCompetitive;
  if(oldGuild===undefined)delete process.env.BELLROOT_PVP_GUILD_ENABLED;else process.env.BELLROOT_PVP_GUILD_ENABLED=oldGuild;
  if(oldTournament===undefined)delete process.env.BELLROOT_PVP_TOURNAMENT_ENABLED;else process.env.BELLROOT_PVP_TOURNAMENT_ENABLED=oldTournament;
 }
});

test("same account, unselected character and simultaneous accept cannot create duplicate duels",async()=>{
 const f=fixture();f.b.accountId=f.a.accountId;await f.invite();assert.equal(f.d.stats().invites,0);
 f.b.accountId="acct_b";f.advance(3000);f.b.characterId=null;await f.invite();assert.equal(f.d.stats().invites,0);
 const g=fixture(),i=await g.invite();
 await Promise.all([g.send(g.b,"duel_accept",{invite_id:i}),g.send(g.b,"duel_accept",{invite_id:i})]);
 assert.equal(g.d.stats().matches,1);assert.equal(g.out.filter(x=>x.type==="duel_start").length,2);
});

test("all five calling signatures, guard reduction, energy and cooldown authority",async()=>{
 const {signatureFor}=require("../world_duels");
 for(const [calling,name] of [["bellstaff","Chime Strike"],["bow","Ricochet Shot"],["blades","Twin Clap"],["hammer","Toll"],["windhook","Hook Lash"]]){
  const f=fixture();f.a.classId=calling;const m=await f.start();assert.equal(f.last("duel_start","a").signature,name);
  f.advance(RULES.countdown);
  await f.send(f.b,"duel_guard",{duel_id:m});assert.equal(f.last("duel_state","b").energy,75);
  await f.send(f.a,"duel_signature",{duel_id:m});const dmg=signatureFor(f.a).damage;
  assert.equal(f.last("duel_state","b").hp,100-Math.ceil(dmg/2));assert.equal(f.last("duel_state","a").energy,70);
  f.advance(RULES.cooldown);await f.send(f.a,"duel_signature",{duel_id:m});assert.equal(f.last("duel_error").code,"signature_cooldown");
  await f.send(f.a,"duel_signature",{duel_id:m,damage:1000});assert.equal(f.last("duel_error").code,"invalid_duel_action");
  f.advance(RULES.signatureCooldown);await f.send(f.a,"duel_signature",{duel_id:m});assert.equal(f.last("duel_state","b").hp,100-Math.ceil(dmg/2)-dmg);
 }
});

test("queued ranked and group matches use shared authority",async()=>{
 for(const [mode,count] of [["ranked",2],["team2",4],["team3",6]]){
  let now=10000;const inst={map:"chimecross"},everyone=new Map(),out=[];
  const players=Array.from({length:count},(_,i)=>({id:"p"+i,name:"P"+i,accountId:"acct"+i,characterId:"char"+i,joined:true,mode:"input_v1",inst,x:-30+(i%2)*2,z:19,classId:"bow"}));
  for(const a of players)everyone.set(a.id,a);
  const d=createDuels({enabled:true,competitive:true,everyone,send:(ws,data)=>out.push({ws,...data}),ready:()=>true,clock:()=>now});
  const send=(a,type,extra={})=>d.handle(a.id,a,{type,...extra});
  const last=(a,type)=>out.filter(e=>e.ws===a.id&&e.type===type).at(-1);
  for(const a of players)await send(a,"duel_queue_join",{mode});
  assert.equal(d.stats().matches,1);assert.equal(d.stats().queued,0);
  const m=last(players[0],"duel_start").duel_id;
  assert.equal(out.filter(x=>x.type==="duel_start").length,count);
  now+=RULES.countdown;
  for(let i=1;i<count;i+=2){
   for(let n=0;n<5;n++){await send(players[0],"duel_strike",{duel_id:m});now+=RULES.cooldown}
   if(i+2<count){assert.equal(d.stats().matches,1);await send(players[i],"duel_strike",{duel_id:m});assert.equal(last(players[i],"duel_error").code,"eliminated")}
  }
  assert.equal(d.stats().matches,0);assert.equal(last(players[0],"duel_end").winner_team,0);
  await send(players[0],"duel_ladder");
  assert.equal(last(players[0],"duel_ladder").personal.wins,mode==="ranked"?1:0);
 }
});

test("competitive gate and pre-countdown withdrawal are unrated",async()=>{
 const f=fixture();await f.send(f.a,"duel_queue_join",{mode:"ranked"});assert.equal(f.last("duel_error").code,"competitive_disabled");
 let now=10000;const inst={map:"chimecross"},out=[],everyone=new Map();
 const players=["a","b"].map((id,i)=>({id,name:id,accountId:id,characterId:id,joined:true,mode:"input_v1",inst,x:-30+2*i,z:19,classId:"bow"}));
 for(const p of players)everyone.set(p.id,p);
 const d=createDuels({enabled:true,competitive:true,everyone,ready:()=>true,send:(ws,data)=>out.push({ws,...data}),clock:()=>now});
 for(const p of players)await d.handle(p.id,p,{type:"duel_queue_join",mode:"ranked"});
 const m=out.find(x=>x.type==="duel_start").duel_id;
 await d.handle("b",players[1],{type:"duel_surrender",duel_id:m});
 await d.handle("a",players[0],{type:"duel_ladder"});
 assert.equal(out.at(-1).personal.wins,0);assert.equal(out.at(-1).personal.rating,1000);
});

test("durable ranked storage rejects unavailable schema and emits one confirmed result",async()=>{
 let now=Date.UTC(2026,11,13);const inst={map:"chimecross"},out=[],everyone=new Map(),records=[];
 const players=["a","b"].map((id,i)=>({id,name:id,accountId:id,characterId:id,joined:true,mode:"input_v1",inst,x:-30+2*i,z:19,classId:"bow"}));
 for(const p of players)everyone.set(p.id,p);
 let available=false,attempts=0;
 const store={ready:async()=>available,standings:async(p,season)=>({season,personal:{rating:1000,wins:0,losses:0},leaders:[]}),record:async result=>{attempts++;records.push(result);if(attempts===1)throw Error("transient");return {rated:true,duplicate:false}}};
 const d=createDuels({enabled:true,competitive:true,durableRanked:true,rankedStore:store,everyone,ready:()=>true,send:(ws,data)=>out.push({ws,...data}),clock:()=>now});
 await d.handle("a",players[0],{type:"duel_queue_join",mode:"ranked"});assert.equal(d.stats().queued,0);assert.equal(out.at(-1).code,"ranked_storage_unavailable");
 available=true;
 for(const p of players)await d.handle(p.id,p,{type:"duel_queue_join",mode:"ranked"});
 const m=out.find(x=>x.type==="duel_start").duel_id;now+=RULES.countdown;
 await d.handle("b",players[1],{type:"duel_surrender",duel_id:m});
 await new Promise(r=>setImmediate(r));
 assert.equal(attempts,2);assert.deepEqual(records[0],records[1]);assert.equal(records[0].season,"2026-Q4");
 assert.equal(records[0].winner.characterId,"a");assert.equal(records[0].loser.characterId,"b");
 const receipts=out.filter(x=>x.type==="duel_rank_receipt");assert.equal(receipts.length,2);assert(receipts.every(x=>x.rated));
 await d.handle("a",players[0],{type:"duel_ladder"});assert.equal(out.at(-1).scope,"seasonal");
});

test("private exterior arena authority allows a trusted match, revokes on stale travel",async()=>{
 const {createExteriorAuthority,PROTOCOL,IDS}=require("../exterior_pvp_candidate");
 const data=require("../content/exterior_pvp_collision_candidate.json");
 for(const region of IDS){
  let now=10000;const inst={map:region,key:region+"#1"},everyone=new Map(),out=[],auth=createExteriorAuthority({now:()=>now});
  const [x,,z]=data.regions[region].arena;
  const players=["a","b","c"].map((id,i)=>({id,name:id,accountId:id,characterId:"char"+id,joined:true,mode:"input_v1",inst,x:x+i,z:z+1,classId:"bow",selectionEpoch:1}));
  for(const a of players)everyone.set(a.id,a);
  const d=createDuels({enabled:true,everyone,send:(ws,data)=>out.push({ws,...data}),ready:()=>true,arenaCheck:auth.arena,clock:()=>now});
  const send=(p,type,extra={})=>d.handle(p.id,p,{type,...extra});
  const [a,b,c]=players;
  await send(a,"duel_challenge",{target_id:b.id});assert.equal(d.stats().invites,0);
  for(const p of [a,b])assert(auth.commit(p,{authenticated:true,protocol:PROTOCOL,accountId:p.accountId,characterId:p.characterId,instanceId:inst.key,campaignComplete:true,briarwoodSurveyComplete:true,alive:true,inCombat:false,revision:1,region,position:{x:p.x,z:p.z},expiresAt:now+20000},()=>true));
  await send(a,"duel_challenge",{target_id:b.id});
  const invite=out.find(e=>e.type==="duel_invite");
  await send(b,"duel_accept",{invite_id:invite.invite_id});const m=out.find(e=>e.type==="duel_start").duel_id;
  now+=RULES.countdown;await send(a,"duel_strike",{duel_id:m});
  const effects=out.filter(e=>e.type==="duel_effect");assert.equal(effects.length,2);assert(effects.every(e=>e.ws!==c.id&&e.damage===20&&e.target_id===b.id));
  assert.equal(out.filter(e=>e.type==="duel_state"&&e.ws===b.id).at(-1).hp,80);
  b.selectionEpoch++;d.tick();assert.equal(d.stats().matches,0);assert.equal(out.filter(e=>e.type==="duel_end").at(-1).reason,"unavailable");
 }
});

test("integrated tournament completes semifinals and final through server combat",async()=>{
 let now=10000;const inst={map:"chimecross"},everyone=new Map(),out=[];
 const ps=["a","b","c","d"].map((id,i)=>({id,name:id,accountId:id,characterId:id,joined:true,mode:"input_v1",inst,x:-30+(i%2)*2,z:19,classId:"bow"}));
 for(const p of ps)everyone.set(p.id,p);
 const d=createDuels({enabled:true,competitive:true,tournaments:true,everyone,ready:()=>true,send:(ws,data)=>out.push({ws,...data}),clock:()=>now});
 const send=(p,type,extra={})=>d.handle(p.id,p,{type,...extra});
 const last=(p,type)=>out.filter(e=>e.ws===p.id&&e.type===type).at(-1);
 for(const p of ps)await send(p,"duel_queue_join",{mode:"tournament4"});
 assert.equal(d.stats().matches,2);now+=RULES.countdown;
 await send(ps[1],"duel_surrender",{duel_id:last(ps[1],"duel_start").duel_id});
 assert(d.active(ps[0]));await send(ps[0],"duel_queue_join",{mode:"ranked"});assert.equal(last(ps[0],"duel_error").code,"queue_unavailable");
 await send(ps[3],"duel_surrender",{duel_id:last(ps[3],"duel_start").duel_id});
 assert.equal(d.stats().matches,1);const final=last(ps[0],"duel_start");assert.equal(final.duel_id,last(ps[2],"duel_start").duel_id);
 now+=RULES.countdown;await send(ps[2],"duel_surrender",{duel_id:final.duel_id});
 assert.equal(d.stats().matches,0);assert(ps.every(p=>!d.active(p)));
 assert.equal(last(ps[0],"duel_tournament_end").champion,"a");
});
test("actual duel tactics snapshot the calling and cannot forge costs or bypass cooldown",async()=>{
 const f=fixture();f.a.classId="bow";const id=await f.start();
 f.advance(RULES.countdown);
 await f.send(f.a,"duel_tactic",{duel_id:id,cost:0});assert.equal(f.last("duel_error").code,"invalid_duel_action");
 await f.send(f.a,"duel_tactic",{duel_id:id});assert.equal(f.last("duel_state","a").energy,80);
 f.a.classId="hammer";f.advance(RULES.cooldown);await f.send(f.a,"duel_strike",{duel_id:id});assert.equal(f.last("duel_state","b").hp,75);
 assert.equal(f.last("duel_state","a").tactic,"Briar Mark");
});

test("private persistent transport drives real duel authority in all three exterior regions",async()=>{
 const {ExteriorStore}=require("../exterior_pvp_store_candidate"),{createExteriorTransport}=require("../exterior_pvp_transport_candidate"),{PROTOCOL,IDS}=require("../exterior_pvp_candidate");
 const data=require("../content/exterior_pvp_collision_candidate.json");
 for(const region of IDS){
  let now=10000;const everyone=new Map(),out=[],store=new ExteriorStore(":memory:",{clock:()=>now}),records=new Map();
  const [x,,z]=data.regions[region].arena;
  const players=["a","b"].map((id,i)=>({id,name:id,accountId:id,characterId:"c"+id,selectionEpoch:1,joined:true,mode:"input_v1",classId:"bow",x:x+i,z:z+1}));
  let d;
  const t=createExteriorTransport({store,resolve:async a=>records.get(a),clock:()=>now,now:()=>now,matchActive:p=>d?.active(p)});
  d=createDuels({enabled:true,everyone,send:(ws,data)=>out.push({ws,...data}),ready:()=>true,arenaCheck:t.arena,clock:()=>now});
  const send=(p,type,extra={})=>d.handle(p.id,p,{type,...extra});
  try{
   for(const p of players){
    const s={authenticated:true,protocol:PROTOCOL,accountId:p.accountId,characterId:p.characterId,instanceId:"shared#1",campaignComplete:true,briarwoodSurveyComplete:true,alive:true,inCombat:false,revision:0,region,position:{x:p.x,z:p.z},expiresAt:100000};
    assert(store.admit(s));records.set(p.accountId,s);everyone.set(p.id,p);
    assert((await t.handle(p,{type:"exterior_snapshot",protocol:PROTOCOL},()=>true)).ok);
   }
   const [a,b]=players;
   assert.equal(a.inst,b.inst);
   await send(a,"duel_challenge",{target_id:b.id});const i=out.find(e=>e.type==="duel_invite");
   await send(b,"duel_accept",{invite_id:i.invite_id});const m=out.find(e=>e.type==="duel_start").duel_id;
   assert.equal((await t.handle(a,{type:"exterior_travel",target:IDS[1],revision:0,requestId:"r"},()=>true)).code,"match_active");
   now+=RULES.countdown;
   await send(a,"duel_strike",{duel_id:m});assert.equal(out.filter(e=>e.type==="duel_state"&&e.ws==="b").at(-1).hp,80);
   for(let n=0;n<4;n++){now+=RULES.cooldown;await send(a,"duel_strike",{duel_id:m})}
   assert.equal(out.filter(e=>e.type==="duel_end").at(-1).winner_id,"a");assert(!d.active(a));
  }finally{for(const p of players)t.forget(p);store.close()}
 }
});

test("withdrawal while durable ranked admission is awaiting storage does not queue",async()=>{
 let release,entered;const gate=new Promise(r=>release=r),ready=new Promise(r=>entered=r);
 const p={id:"a",name:"A",accountId:"a",characterId:"c",joined:true,mode:"input_v1",inst:{map:"chimecross"},x:-30,z:19};
 const everyone=new Map([["a",p]]),out=[];
 const store={ready:async()=>true,standings:async()=>{entered();await gate;return {personal:{rating:1000},leaders:[]}}};
 const d=createDuels({enabled:true,competitive:true,durableRanked:true,rankedStore:store,everyone,ready:()=>true,send:(_,m)=>out.push(m)});
 const join=d.handle("a",p,{type:"duel_queue_join",mode:"ranked"});await ready;
 await d.handle("a",p,{type:"duel_queue_leave"});release();await join;
 assert.equal(d.stats().queued,0);assert(!out.some(m=>m.type==="duel_queue_state"&&m.queued));
});
test("character reselection during async challenge cannot resurrect an invitation",async()=>{
 let release,entered;const gate=new Promise(r=>release=r),ready=new Promise(r=>entered=r),inst={map:"chimecross"};
 const a={id:"a",name:"A",accountId:"a",characterId:"a",joined:true,mode:"input_v1",inst,x:-30,z:19,selectionEpoch:1},b={...a,id:"b",name:"B",accountId:"b",characterId:"b",x:-28};
 const d=createDuels({enabled:true,everyone:new Map([["a",a],["b",b]]),ready:()=>true,blocked:async()=>{entered();await gate;return false},send:()=>{}});
 const request=d.handle("a",a,{type:"duel_challenge",target_id:"b"});await ready;
 d.forget(a);a.selectionEpoch++;release();await request;assert.equal(d.stats().invites,0);
});
