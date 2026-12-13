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
 const records=new Map(),saved=[];
 const repository={
  ensureAccount:async(_,subject)=>subject,
  listCharacters:async account=>[records.get(account)],
  characterForAccount:async(account,id)=>records.get(account)?.character_id===id?records.get(account):null,
  progressionForAccount:async()=>({level:1,xp:0,coins:0,inventory:{},quests:{}}),
  persistPosition:async(...args)=>{saved.push(args);return true},
  social:{ready:async()=>true,blockedAccounts:async()=>new Set()}
 };
 for(const [name,x] of [["Moss",-30],["Fern",-28],["Reed",-29]])records.set(name,{character_id:"char_"+name,handle:name,calling:"bow",region_id:"chimecross",pos_x:x,pos_z:19});
 const verifier={verifyToken:async token=>({issuer:"https://test.invalid",subject:token,expiresAt:Math.floor(Date.now()/1000)+300})};
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,repository,oidcVerifier:verifier,signingKey:"isolated-pvp-test-key-long-enough-for-hmac"});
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
  const welcome=await until(w,m=>m.type==="welcome");assert.ok(welcome.features.includes("practice_duels_v1"));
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
  send(a,"duel_strike",{duel_id:start.duel_id});assert.equal((await until(b,m=>m.type==="duel_state")).hp,80);
  for(let hp=60;hp>=20;hp-=20){
   await new Promise(r=>setTimeout(r,RULES.cooldown+30));
   send(a,"duel_strike",{duel_id:start.duel_id});assert.equal((await until(b,m=>m.type==="duel_state")).hp,hp);
  }
  await new Promise(r=>setTimeout(r,RULES.cooldown+30));
  send(a,"duel_strike",{duel_id:start.duel_id});
  const result=await until(b,m=>m.type==="duel_end");assert.equal(result.hp,0);assert.equal(result.reason,"knockout");assert.equal(result.winner_id,aid);
  assert.equal((await until(a,m=>m.type==="duel_end")).winner_id,aid);
  send(a,"duel_challenge",{target_id:bid});const again=await until(b,m=>m.type==="duel_invite");
  send(b,"duel_accept",{invite_id:again.invite_id});const rematch=await until(a,m=>m.type==="duel_start");assert.notEqual(rematch.duel_id,start.duel_id);assert.equal(rematch.hp,100);
  b.close();assert.equal((await until(a,m=>m.type==="duel_end")).reason,"unavailable");
 }finally{
  for(const w of sockets)w.terminate();await world.close();await new Promise(r=>server.close(r));
  if(old===undefined)delete process.env.BELLROOT_PVP_DUELS_ENABLED;else process.env.BELLROOT_PVP_DUELS_ENABLED=old;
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
