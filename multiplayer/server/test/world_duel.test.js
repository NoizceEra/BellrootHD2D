"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldDuel,CHALLENGE_TTL_MS,DUEL_MS,TAP_COOLDOWN_MS,
 CHALLENGE_COOLDOWN_MS,REMATCH_COOLDOWN_MS,DECLINE_COOLDOWN_MS}=require("../world_duel");
function setup(){
 let now=100000;const events=[],peers=new Map();
 const mk=(id,name,extra={})=>{const p={id,name,joined:true,x:0,z:0,accountId:"acct-"+id,...extra};
  const ws={};peers.set(ws,p);return{ws,p}};
 const a=mk("a","Alice"),b=mk("b","Bob",{x:3}),c=mk("c","Cara",{x:4});
 const duel=createWorldDuel({peers,send:(ws,msg)=>events.push({ws,msg}),
  near:(p,q,r)=>Math.hypot(p.x-q.x,p.z-q.z)<=r,clock:()=>now});
 const act=(who,action,extra={})=>duel.handle(who.ws,who.p,{type:"duel",action,...extra});
 const of=(ws,type)=>events.filter(e=>e.ws===ws&&e.msg.type===type).map(e=>e.msg);
 const lastCode=ws=>events.filter(e=>e.ws===ws&&e.msg.type==="error").at(-1)?.msg.code;
 const challenge=(from=a,to=b)=>{act(from,"challenge",{target_id:to.p.id});
  return of(to.ws,"duel_challenge").at(-1)};
 const start=(from=a,to=b)=>{const pending=challenge(from,to);
  act(to,"accept",{challenge_id:pending.challenge_id})};
 return {a,b,c,duel,events,act,of,lastCode,challenge,start,advance:ms=>{now+=ms}};
}
test("challenge, accept, first to 3 gentle taps wins; names only, no coords/account ids",()=>{
 const s=setup();s.start();
 const prompt=s.of(s.b.ws,"duel_challenge").at(-1);
 assert.equal(prompt.name,"Alice");assert.equal(prompt.target_taps,3);
 assert(!JSON.stringify(prompt).includes("acct-"),"account ids never sent");
 assert(!("x" in prompt)&&!("z" in prompt),"no coordinates");
 assert.equal(s.of(s.a.ws,"duel_started").at(-1).opponent,"Bob");
 assert.equal(s.of(s.b.ws,"duel_started").at(-1).opponent,"Alice");
 s.act(s.a,"tap");assert.equal(s.of(s.b.ws,"duel_tap").at(-1).opponent_taps,1);
 s.act(s.a,"tap");assert.equal(s.lastCode(s.a.ws),"duel_tap_cooldown","per-tap cooldown");
 s.advance(TAP_COOLDOWN_MS);s.act(s.b,"tap");
 s.advance(TAP_COOLDOWN_MS);s.act(s.a,"tap");
 s.advance(TAP_COOLDOWN_MS);s.act(s.a,"tap"); // third tap ends it
 const ended=s.of(s.a.ws,"duel_ended").at(-1);
 assert.deepEqual([ended.reason,ended.winner,ended.your_taps,ended.opponent_taps],
  ["taps","Alice",3,1]);
 assert.equal(s.of(s.b.ws,"duel_ended").at(-1).winner,"Alice");
 assert.equal(s.duel.duelCount(),0);
 // No death/loot/XP surface: ended payload carries only the friendly result.
 assert.deepEqual(Object.keys(ended).sort(),
  ["opponent","opponent_taps","reason","type","winner","your_taps"]);
 // Rematch rests, then works again.
 s.act(s.a,"challenge",{target_id:"b"});
 assert.equal(s.lastCode(s.a.ws),"duel_cooldown","rematch cooldown");
 s.advance(REMATCH_COOLDOWN_MS);s.start();
 assert.equal(s.duel.duelCount(),1,"rematch after cooldown");
});
test("decline is free and safe; pair rests before any re-challenge",()=>{
 const s=setup();const pending=s.challenge();
 s.act(s.b,"decline",{challenge_id:pending.challenge_id});
 assert.equal(s.of(s.a.ws,"duel_declined").at(-1).name,"Bob");
 assert.equal(s.of(s.b.ws,"duel_decline_sent").length,1);
 assert.equal(s.duel.duelCount(),0);
 s.advance(CHALLENGE_COOLDOWN_MS);
 s.act(s.a,"challenge",{target_id:"b"});
 assert.equal(s.lastCode(s.a.ws),"duel_cooldown","decline cooldown holds");
 assert.equal(s.of(s.b.ws,"duel_challenge").length,1,"no fresh challenge delivered");
 s.advance(DECLINE_COOLDOWN_MS);s.challenge();
 assert.equal(s.of(s.b.ws,"duel_challenge").length,2,"challenge allowed after rest");
 // Stale/foreign decline and accept reveal and delete nothing.
 const t=setup();const p2=t.challenge();
 t.act(t.c,"decline",{challenge_id:p2.challenge_id});
 assert.equal(t.lastCode(t.c.ws),"duel_unavailable");
 t.act(t.c,"accept",{challenge_id:p2.challenge_id});
 assert.equal(t.lastCode(t.c.ws),"duel_unavailable");
 t.act(t.b,"accept",{challenge_id:p2.challenge_id});
 assert.equal(t.duel.duelCount(),1,"real challenge untouched by probing");
});
test("far, self, unknown, busy, duplicate challenges all refuse generically",()=>{
 const s=setup();
 s.b.p.x=21;s.act(s.a,"challenge",{target_id:"b"});
 assert.equal(s.lastCode(s.a.ws),"duel_unavailable","beyond 20");
 assert.equal(s.of(s.b.ws,"duel_challenge").length,0);
 s.b.p.x=20;s.challenge();assert.equal(s.of(s.b.ws,"duel_challenge").length,1,"at 20 works");
 s.act(s.a,"challenge",{target_id:"b"}); // duplicate while pending
 assert.equal(s.lastCode(s.a.ws),"duel_unavailable","dedupe: no second challenge");
 assert.equal(s.of(s.b.ws,"duel_challenge").length,1);
 s.act(s.c,"challenge",{target_id:"b"}); // target busy with a pending challenge
 assert.equal(s.lastCode(s.c.ws),"duel_unavailable","busy target");
 const t=setup();
 t.act(t.a,"challenge",{target_id:"a"});assert.equal(t.lastCode(t.a.ws),"duel_unavailable","self");
 t.act(t.a,"challenge",{target_id:"nobody"});assert.equal(t.lastCode(t.a.ws),"duel_unavailable","unknown");
 t.act(t.a,"challenge",{target_id:42});assert.equal(t.lastCode(t.a.ws),"duel_unavailable","malformed");
 t.start();t.act(t.c,"challenge",{target_id:"a"});
 assert.equal(t.lastCode(t.c.ws),"duel_unavailable","already duelling");
});
test("mute/block/hidden presence are silent in both directions",()=>{
 for(const mutate of [
  s=>{s.b.p.muted=new Set(["a"])},                       // target session-muted challenger
  s=>{s.b.p.blockedIds=new Set(["a"])},                  // target session block shield (blockedIds only)
  s=>{s.a.p.blockedIds=new Set(["b"])},                  // challenger session block shield
  s=>{s.b.p.mutedAccounts=new Set(["acct-a"])},          // durable mute
  s=>{s.b.p.blockedAccounts=new Set(["acct-a"])},        // durable block
  s=>{s.a.p.blockedAccounts=new Set(["acct-b"])},        // challenger blocked target
  s=>{s.b.p.showPresence=false},                         // target hidden
  s=>{s.a.p.showPresence=false},                         // challenger hidden
 ]){
  const s=setup();mutate(s);
  s.act(s.a,"challenge",{target_id:"b"});
  assert.equal(s.lastCode(s.a.ws),"duel_unavailable","generic refusal only");
  assert.equal(s.of(s.b.ws,"duel_challenge").length,0,"target hears nothing");
 }
 // Muting after the challenge still stops the accept, unexplained.
 const s=setup();const pending=s.challenge();
 s.b.p.mutedAccounts=new Set(["acct-a"]);
 s.act(s.b,"accept",{challenge_id:pending.challenge_id});
 assert.equal(s.lastCode(s.b.ws),"duel_unavailable");
 assert.equal(s.duel.duelCount(),0);
 assert.equal(s.of(s.a.ws,"duel_ended").at(-1).reason,"unavailable");
});
test("challenge expiry, challenge cooldown, accept revalidates distance",()=>{
 const s=setup();const pending=s.challenge();
 s.advance(CHALLENGE_TTL_MS);
 s.act(s.b,"accept",{challenge_id:pending.challenge_id});
 assert.equal(s.lastCode(s.b.ws),"duel_unavailable","expired challenge");
 assert.equal(s.duel.duelCount(),0);
 const t=setup();const p2=t.challenge();t.b.p.x=25;
 t.act(t.b,"accept",{challenge_id:p2.challenge_id});
 assert.equal(t.lastCode(t.b.ws),"duel_unavailable","moved away before accept");
 assert.equal(t.duel.duelCount(),0);
 // One challenge per cooldown window across targets.
 const u=setup();u.act(u.a,"challenge",{target_id:"b"});
 u.act(u.b,"decline",{challenge_id:u.of(u.b.ws,"duel_challenge").at(-1).challenge_id});
 u.act(u.a,"challenge",{target_id:"c"});
 assert.equal(u.lastCode(u.a.ws),"duel_cooldown","challenge cooldown");
 u.advance(CHALLENGE_COOLDOWN_MS);u.challenge(u.a,u.c);
 assert.equal(u.of(u.c.ws,"duel_challenge").length,1);
});
test("tap range, distance auto-end, 90s cap with leader or draw",()=>{
 const s=setup();s.b.p.x=12;s.start(); // challenge range, beyond tap range
 s.act(s.a,"tap");assert.equal(s.lastCode(s.a.ws),"duel_too_far");
 assert.equal(s.duel.duelCount(),1,"too-far tap does not end the duel");
 s.b.p.x=3;s.act(s.a,"tap");
 assert.equal(s.of(s.a.ws,"duel_tap").length,1,"tap lands up close");
 s.b.p.x=21;s.duel.tick();
 assert.equal(s.of(s.a.ws,"duel_ended").at(-1).reason,"distance","wandered apart ends it");
 assert.equal(s.of(s.a.ws,"duel_ended").at(-1).winner,null);
 const t=setup();t.start();t.act(t.a,"tap");
 t.advance(DUEL_MS);t.duel.tick();
 const ended=t.of(t.a.ws,"duel_ended").at(-1);
 assert.deepEqual([ended.reason,ended.winner],["time","Alice"],"leader wins at the cap");
 const u=setup();u.start();u.advance(DUEL_MS);u.duel.tick();
 assert.equal(u.of(u.a.ws,"duel_ended").at(-1).winner,null,"level taps draw");
});
test("disconnect, leave, character switch end cleanly with no winner",()=>{
 for(const end of [
  s=>s.duel.onDisconnect(s.b.p),
  s=>s.duel.onLeave(s.b.p),
  s=>s.duel.onCharacterSwitch(s.b.p),
  s=>s.act(s.b,"leave"),
 ]){
  const s=setup();s.start();end(s);
  assert.equal(s.duel.duelCount(),0);
  const ended=s.of(s.a.ws,"duel_ended").at(-1);
  assert.deepEqual([ended.reason,ended.winner,ended.opponent],["left",null,"Bob"]);
 }
 // Pending challenges die silently on disconnect; nobody is notified.
 const s=setup();s.challenge();s.duel.onDisconnect(s.a.p);
 s.act(s.b,"accept",{challenge_id:"stale"});
 assert.equal(s.lastCode(s.b.ws),"duel_unavailable");
 assert.equal(s.of(s.b.ws,"duel_ended").length,0);
 // Leaving with only a pending challenge withdraws it.
 const t=setup();t.challenge();t.act(t.a,"leave");
 assert.equal(t.of(t.a.ws,"duel_left").length,1);
 t.act(t.b,"accept",{challenge_id:"stale"});
 assert.equal(t.duel.duelCount(),0);
 // Tap/leave with nothing running refuse generically; unknown actions too.
 const u=setup();u.act(u.a,"tap");assert.equal(u.lastCode(u.a.ws),"duel_unavailable");
 u.act(u.a,"leave");assert.equal(u.lastCode(u.a.ws),"duel_unavailable");
 u.act(u.a,"bogus");assert.equal(u.lastCode(u.a.ws),"duel_unavailable");
 assert.equal(u.duel.handle(u.a.ws,u.a.p,{type:"chat"}),false,"other types untouched");
});
test("real WebSocket guests duel end to end; duel_v1 advertised",async()=>{
 const {WebSocket}=require("ws"),{createApp}=require("../index");
 const connect=url=>new Promise((resolve,reject)=>{
  const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject)});
 const listen=ws=>{const msgs=[];ws.on("message",raw=>{
   try{msgs.push(JSON.parse(String(raw)))}catch{}});
  return async fn=>{const end=Date.now()+3500;
   while(Date.now()<end){const found=msgs.find(fn);if(found)return found;
    await new Promise(r=>setTimeout(r,15))}
   throw Error("Missing expected duel packet "+JSON.stringify(msgs.slice(-5)))}};
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b;
 try{
  app=createApp({host:"127.0.0.1",port:0});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  a=await connect(base);b=await connect(base);
  const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"DuelA",class_id:"bow"}));
  b.send(JSON.stringify({type:"join",name:"DuelB",class_id:"sage"}));
  const aa=await wa(m=>m.type==="welcome"),bb=await wb(m=>m.type==="welcome");
  assert(aa.features.includes("duel_v1"),"duel_v1 in join features");
  a.send(JSON.stringify({type:"duel",action:"challenge",target_id:bb.id}));
  const challenge=await wb(m=>m.type==="duel_challenge");
  assert.equal(challenge.name,"DuelA");
  b.send(JSON.stringify({type:"duel",action:"accept",challenge_id:challenge.challenge_id}));
  assert.equal((await wa(m=>m.type==="duel_started")).opponent,"DuelB");
  a.send(JSON.stringify({type:"duel",action:"tap"}));
  const tap=await wb(m=>m.type==="duel_tap");
  assert.deepEqual([tap.name,tap.opponent_taps],["DuelA",1]);
  b.terminate(); // disconnect auto-ends for the survivor, no winner
  const ended=await wa(m=>m.type==="duel_ended");
  assert.deepEqual([ended.reason,ended.winner],["left",null]);
 }finally{
  for(const ws of [a,b])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
  else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});

test("active duel consent is revocable: mute, block or hide ends both sides with no winner or later taps",()=>{
 for(const mutate of [
  s=>{s.b.p.muted=new Set(["a"])},
  s=>{s.a.p.mutedAccounts=new Set(["acct-b"])},
  s=>{s.b.p.blockedIds=new Set(["a"])},
  s=>{s.a.p.blockedAccounts=new Set(["acct-b"])},
  s=>{s.b.p.showPresence=false},
  s=>{s.a.p.showPresence=false},
 ]){
  for(const explicitTick of [false,true]){
   const s=setup();s.start();s.act(s.a,"tap");s.advance(TAP_COOLDOWN_MS);
   const aBefore=s.of(s.a.ws,"duel_tap").length,bBefore=s.of(s.b.ws,"duel_tap").length;
   mutate(s);if(explicitTick)s.duel.tick();
   s.act(s.a,"tap");
   assert.equal(s.lastCode(s.a.ws),"duel_unavailable");
   assert.equal(s.duel.duelCount(),0);
   assert.equal(s.of(s.a.ws,"duel_tap").length,aBefore);
   assert.equal(s.of(s.b.ws,"duel_tap").length,bBefore);
   const ae=s.of(s.a.ws,"duel_ended").at(-1),be=s.of(s.b.ws,"duel_ended").at(-1);
   assert.deepEqual([ae.reason,ae.winner,ae.your_taps,ae.opponent_taps],["unavailable",null,1,0]);
   assert.deepEqual([be.reason,be.winner,be.your_taps,be.opponent_taps],["unavailable",null,0,1]);
   assert.equal(s.of(s.a.ws,"duel_ended").length,1);
   assert.equal(s.of(s.b.ws,"duel_ended").length,1);
   s.start(s.c,s.a.p.showPresence===false?s.b:s.a);assert.equal(s.duel.duelCount(),1,"unrelated consented duel no longer blocked");
  }
 }
});
