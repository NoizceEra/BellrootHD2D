"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createDungeons}=require("../world_dungeons");
const {questJournal}=require("../world_quests");
const {createWorldProgression}=require("../world_progression");
const {createWorldRepository}=require("../world_repository");
const {newDb,DataType}=require("pg-mem"),fs=require("node:fs"),path=require("node:path");
function fixture(onClear){
 let now=10000;const a={},b={},c={},out=[];
 const mk=(id,partyId)=>({id,name:id,partyId,joined:true,mode:"input_v1",dungeonEnabled:true,classId:"hammer",x:.6,z:1.8});
 const p=mk("a","party"),q=mk("b","party"),other=mk("c","stranger"),peers=new Map([[a,p],[b,q],[c,other]]);
 const d=createDungeons({peers,send:(ws,m)=>out.push({ws,m}),clock:()=>now,onClear});
 return {a,b,c,p,q,other,peers,d,out,tick:ms=>{now+=ms;d.update()},send:(ws,p,type,action)=>d.handle(ws,p,{type,...(action?{action}:{})}),state:ws=>out.filter(e=>e.ws===ws&&e.m.type==="dungeon_state").at(-1)?.m};
}
test("quest journal derives only bounded ledger objectives",()=>{
 const j=questJournal({quests:{grove_vigil:8,harmony_vigil:1,sky_warden_vigil:-3}});
 assert(j[0].complete);assert.equal(j[0].steps[0].progress,3);assert.equal(j[1].steps[0].progress,0);assert(!j[2].complete);
});
test("private roster consent, two distinct runes, two waves and reward exactly once",async()=>{
 const clears=[];const f=fixture((id,entries)=>clears.push({id,entries}));
 const {a,b,c,p,q,other,d,send,state,tick,out}=f;
 send(a,p,"dungeon_open");assert.equal(state(a).phase,"invite");assert.equal(state(c),undefined);
 send(c,other,"dungeon_accept");assert.equal(out.at(-1).m.code,"dungeon_not_found");
 send(a,p,"dungeon_action","attune");assert.equal(out.at(-1).m.code,"dungeon_combat_unavailable");
 send(b,q,"dungeon_accept");assert.equal(state(a).phase,"runes");assert(d.locked(p));
 send(a,p,"dungeon_action","attune");send(a,p,"dungeon_action","attune");assert.equal(state(a).phase,"runes");
 send(b,q,"dungeon_action","attune");assert.equal(state(a).hp,90);
 for(let i=0;i<3;i++){send(a,p,"dungeon_action","strike");send(b,q,"dungeon_action","strike");tick(1200)}
 assert.equal(state(a).phase,"checkpoint");
 send(a,p,"dungeon_action","rally");
 for(let i=0;i<5;i++){send(a,p,"dungeon_action","strike");send(b,q,"dungeon_action","strike");tick(1200)}
 assert.equal(state(a).phase,"complete");assert.equal(clears.length,1);assert.equal(clears[0].entries.length,2);
 send(a,p,"dungeon_action","strike");assert.equal(clears.length,1);assert(!d.locked(p));
 await Promise.resolve();send(a,p,"dungeon_leave");assert.equal(d.count(),0);
});
test("vault companions require earned ownership, engagement and shared cooldown",()=>{
 const {a,b,p,q,send,state,tick,out}=fixture();
 p.companionAuthority=true;p.companion="drizzlet";
 send(a,p,"dungeon_open");send(b,q,"dungeon_accept");send(a,p,"dungeon_action","attune");send(b,q,"dungeon_action","attune");
 send(a,p,"dungeon_action","chorling");assert.equal(out.at(-1).m.code,"chorling_engage_first");
 send(a,p,"dungeon_action","strike");tick(1200);
 p.companion="lilychime";send(a,p,"dungeon_action","chorling");assert.equal(out.at(-1).m.code,"chorling_not_owned");
 p.companion="drizzlet";send(a,p,"dungeon_action","chorling");assert.equal(state(a).hp,60);
 assert(state(a).support_ms.chorling>0);assert(state(a).abilities.some(x=>x.id==="chorling"));
 tick(1200);send(a,p,"dungeon_action","chorling");assert.equal(out.at(-1).m.code,"chorling_cooldown");
 assert(!state(b).abilities.some(x=>x.id==="chorling"));
});
test("reconnect requires same identity and character; expires and rejects remote party",()=>{
 const {a,b,p,q,d,send,state,tick,peers,out}=fixture();
 q.x=40;send(a,p,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_party_not_ready");
 q.x=.6;send(a,p,"dungeon_open");send(b,q,"dungeon_accept");
 peers.delete(b);d.onDisconnect(q);
 const newSocket={},wrong={...q,characterId:"wrong"};peers.set(newSocket,wrong);
 d.onJoin(newSocket,wrong);assert.equal(state(newSocket),undefined);
 peers.set(newSocket,{...q});d.onJoin(newSocket,peers.get(newSocket));assert.equal(state(newSocket).phase,"runes");
 tick(300001);assert.equal(d.count(),0);
});
test("first clear and repeat rewards persist once per character/run",async()=>{
 const db=newDb();
 db.public.registerFunction({name:"hashtextextended",args:[DataType.text,DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.registerFunction({name:"pg_advisory_xact_lock",args:[DataType.integer],returns:DataType.integer,implementation:()=>1});
 db.public.none(fs.readFileSync(path.join(__dirname,"../schema/001_world_foundation.sql"),"utf8").replace(/BEGIN;/g,"").replace(/COMMIT;/g,"").replace(/CHECK\s*\(\w+ ~ '[^']+'\)/g,""));
 const {Pool}=db.adapters.createPg(),repository=createWorldRepository(new Pool());
 try{
  const account=await repository.ensureAccount("https://qa.test","owner");
  const char=await repository.createCharacter(account,"VaultFrog","hammer");
  const ws={},p={id:"p",joined:true,mode:"input_v1",classId:"hammer",accountId:account,characterId:char.character_id},peers=new Map([[ws,p]]);
  const progress=createWorldProgression({peers,repository,send:()=>{}});
  await progress.awardDungeon("run-a",[[ws,p]]);await progress.awardDungeon("run-a",[[ws,p]]);
  let s=await repository.progressionForAccount(account,char.character_id);
  assert.equal(s.coins,35);assert.equal(s.inventory.vault_shard,1);assert.equal(s.quests.underroot_clear,1);
  await progress.awardDungeon("run-b",[[ws,p]]);
  s=await repository.progressionForAccount(account,char.character_id);
  assert.equal(s.coins,50);assert.equal(s.inventory.vault_shard,2);assert.equal(s.quests.underroot_clear,2);
 }finally{await repository.close()}
});

test("resonance dodge is server-timed and protects only the dodging participant",()=>{
 const {a,b,p,q,send,state,tick}=fixture();
 send(a,p,"dungeon_open");send(b,q,"dungeon_accept");send(a,p,"dungeon_action","attune");send(b,q,"dungeon_action","attune");
 assert.equal(new Set(state(a).roster.map(x=>x.rune)).size,2);
 tick(4000);assert(state(a).pulse_ms>0);
 send(a,p,"dungeon_action","dodge");tick(2200);
 assert.equal(state(a).vitals.hp,100);assert.equal(state(b).vitals.hp,75);
});
test("real sockets: private party expedition, reconnect and outsider isolation",async()=>{
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,signingKey:"local-m31-qa-only-signing-key-not-production"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 async function join(name,session){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async pred=>{const end=Date.now()+4000;while(Date.now()<end){const m=events.find(pred);if(m)return m;await new Promise(r=>setTimeout(r,20))}throw Error("missing event: "+events.slice(-4).map(m=>m.type))};
  send({type:"join",name,class_id:"hammer",map:"chimecross",movement_protocol:"input_v1",dungeons:true,...(session?{session}:{})});
  return {w,events,send,wait,welcome:await wait(m=>m.type==="welcome")};
 }
 try{
  const a=await join("VaultA"),b=await join("VaultB"),c=await join("VaultC");
  assert(a.welcome.features.includes("dungeons_v1"));
  a.send({type:"party_invite",target_id:b.welcome.id});
  const invite=await b.wait(m=>m.type==="party_invite");b.send({type:"party_accept",invite_id:invite.invite_id});
  await a.wait(m=>m.type==="party_state"&&m.members.length===2);
  a.send({type:"dungeon_open"});const state=await b.wait(m=>m.type==="dungeon_state"&&m.phase==="invite");
  b.send({type:"dungeon_accept"});await a.wait(m=>m.type==="dungeon_state"&&m.phase==="runes");
  c.send({type:"dungeon_action",action:"attune"});await c.wait(m=>m.code==="dungeon_not_found");
  a.send({type:"encounter_strike",target_id:"grove_sentinel"});await a.wait(m=>m.code==="dungeon_active");
  await new Promise(r=>{b.w.once("close",r);b.w.close()});await new Promise(r=>setTimeout(r,100));
  const again=await join("VaultB",b.welcome.guest_session);
  await again.wait(m=>m.type==="dungeon_state"&&m.id===state.id&&m.phase==="runes");
  a.send({type:"dungeon_action",action:"attune"});again.send({type:"dungeon_action",action:"attune"});
  await a.wait(m=>m.type==="dungeon_state"&&m.phase==="combat");
  assert(!c.events.some(m=>m.type==="dungeon_state"));
  again.send({type:"dungeon_leave"});await a.wait(m=>m.type==="dungeon_closed");
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});

test("one early hit then AFK earns no vault payout; recent contributor does",()=>{
 const clears=[];const f=fixture((id,entries)=>clears.push({id,entries}));
 const {a,b,p,q,d,send,state,tick}=f;
 send(a,p,"dungeon_open");send(b,q,"dungeon_accept");
 send(a,p,"dungeon_action","attune");send(b,q,"dungeon_action","attune");
 send(a,p,"dungeon_action","strike"); // a's only contribution, wave 1
 tick(31000); // a goes stale (>30s payout recency) while b carries
 for(let i=0;i<20&&state(b).phase!=="complete";i++){
  if(state(b).phase==="checkpoint")send(b,q,"dungeon_action","rally");
  else send(b,q,"dungeon_action","strike");
  tick(1200);
 }
 assert.equal(state(b).phase,"complete");
 assert.equal(clears.length,1);
 assert.deepEqual(clears[0].entries.map(([_,e])=>e.id),["b"]);
});

test("invite decline rests opener and roster; accept dedupes without rebroadcast",()=>{
 const {a,b,p,q,d,send,state,tick,out}=fixture();
 send(a,p,"dungeon_open");assert.equal(state(b).phase,"invite");
 // Opener already accepted: repeat accept answers only the sender.
 const before=out.length;send(a,p,"dungeon_accept");
 assert.equal(out.length,before+1);assert.equal(out.at(-1).ws,a);
 // Decline (leave during invite) ends it and rests reopening.
 send(b,q,"dungeon_leave");assert.equal(d.count(),0);
 send(a,p,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_invite_cooldown");
 // Rotating the opener inside the same party cannot bypass the rest.
 send(b,q,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_invite_cooldown");
 assert.equal(d.count(),0);
 tick(30001);
 send(a,p,"dungeon_open");assert.equal(state(a).phase,"invite");
 send(b,q,"dungeon_accept");assert.equal(state(a).phase,"runes");
 // A started run carries no rest: leave mid-run, reopen at once.
 send(b,q,"dungeon_leave");assert.equal(d.count(),0);
 send(a,p,"dungeon_open");assert.equal(state(a).phase,"invite");
});
test("invite expiry carries no rest; opener self-leave still rests",()=>{
 const {a,b,p,q,d,send,state,tick,out}=fixture();
 send(a,p,"dungeon_open");tick(60001);assert.equal(d.count(),0);
 send(a,p,"dungeon_open");assert.equal(state(a).phase,"invite");
 send(a,p,"dungeon_leave");assert.equal(d.count(),0);
 send(a,p,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_invite_cooldown");
 send(b,q,"dungeon_open");assert.equal(out.at(-1).m.code,"dungeon_invite_cooldown");
 tick(30001);send(b,q,"dungeon_open");assert.equal(state(b).phase,"invite");
});
