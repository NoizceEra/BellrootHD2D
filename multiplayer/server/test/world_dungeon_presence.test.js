"use strict";
// Dungeon-locked peers leave overworld presence: no ghost avatar at the
// frozen gate coords, no overworld join/move traffic mid-run, and
// nearby chat/emote/inspect/duel cannot reach them by frozen distance.
// Party chat still reaches them (they are in the run together), and
// leaving the run re-syncs AOI both ways without anyone moving.
const {test}=require("node:test"),assert=require("node:assert/strict");
test("dungeon entry hides peers from overworld AOI; exit restores them",async()=>{
 const {startWorldPresence}=require("../world_presence"),http=require("node:http"),{WebSocket}=require("ws");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,signingKey:"local-dungeon-presence-qa-key-not-production"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port,all=[];
 async function join(name){
  const w=new WebSocket(url),events=[];all.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const send=m=>w.send(JSON.stringify(m));
  const wait=async(pred,from=0)=>{const end=Date.now()+4000;while(Date.now()<end){const m=events.slice(from).find(pred);if(m)return m;await new Promise(r=>setTimeout(r,15))}throw Error("missing event: "+events.slice(-5).map(m=>m.type+":"+(m.code||"")))};
  send({type:"join",name,class_id:"hammer",map:"chimecross",movement_protocol:"input_v1",dungeons:true});
  return {w,events,send,wait,welcome:await wait(m=>m.type==="welcome")};
 }
 const sleep=ms=>new Promise(r=>setTimeout(r,ms));
 try{
  const a=await join("GhostA"),b=await join("GhostB"),c=await join("GhostC");
  // All spawn at the gate: bystander sees both party members.
  await c.wait(m=>m.type==="player_join"&&m.player.id===a.welcome.id);
  await c.wait(m=>m.type==="player_join"&&m.player.id===b.welcome.id);
  a.send({type:"party_invite",target_id:b.welcome.id});
  const invite=await b.wait(m=>m.type==="party_invite");
  b.send({type:"party_accept",invite_id:invite.invite_id});
  await a.wait(m=>m.type==="party_state"&&m.members.length===2);
  a.send({type:"dungeon_open"});
  await b.wait(m=>m.type==="dungeon_state"&&m.phase==="invite");
  const cMark=c.events.length,aMark=a.events.length;
  b.send({type:"dungeon_accept"});
  await a.wait(m=>m.type==="dungeon_state"&&m.phase==="runes");
  // Bystander loses both ghosts; the locked peer loses the bystander.
  await c.wait(m=>m.type==="player_leave"&&m.id===a.welcome.id,cMark);
  await c.wait(m=>m.type==="player_leave"&&m.id===b.welcome.id,cMark);
  await a.wait(m=>m.type==="player_leave"&&m.id===c.welcome.id,aMark);
  // A fresh joiner's welcome roster excludes the locked pair.
  const d=await join("GhostD");
  const roster=d.welcome.players.map(p=>p.id);
  assert(!roster.includes(a.welcome.id)&&!roster.includes(b.welcome.id),"welcome excludes dungeon-locked peers");
  assert(roster.includes(c.welcome.id),"welcome still lists present bystanders");
  // Nearby chat at the gate does not reach inside the run...
  const aChat=a.events.length;
  c.send({type:"chat",channel:"nearby",text:"anyone at the gate?"});
  await d.wait(m=>m.type==="chat"&&m.channel==="nearby");
  await sleep(150);
  assert(!a.events.slice(aChat).some(m=>m.type==="chat"),"nearby chat must not reach dungeon-locked peer");
  // ...but party chat does (coordination inside the run).
  await sleep(1900); // chat cooldown
  a.send({type:"chat",channel:"party",text:"attune now"});
  await b.wait(m=>m.type==="chat"&&m.channel==="party");
  // Inspect and duel by frozen coords are refused generically.
  const cMark2=c.events.length;
  c.send({type:"inspect",target_id:a.welcome.id});
  await c.wait(m=>m.type==="error"&&m.code==="inspect_unavailable",cMark2);
  c.send({type:"duel",action:"challenge",target_id:a.welcome.id});
  await c.wait(m=>m.type==="error"&&m.code==="duel_unavailable",cMark2);
  assert(!a.events.some(m=>m.type==="duel_challenge"),"locked peer receives no duel challenge");
  // Leaving the run restores presence both ways with nobody moving.
  const cMark3=c.events.length,aMark3=a.events.length;
  b.send({type:"dungeon_leave"});
  await a.wait(m=>m.type==="dungeon_closed");
  await c.wait(m=>m.type==="player_join"&&m.player.id===a.welcome.id,cMark3);
  await c.wait(m=>m.type==="player_join"&&m.player.id===b.welcome.id,cMark3);
  await a.wait(m=>m.type==="player_join"&&m.player.id===c.welcome.id,aMark3);
 }finally{for(const w of all)w.terminate();await world.close();server.close()}
});
