"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {WebSocket}=require("ws"),{createTransport,SOFT,HARD,MOVEMENT_BATCH_MAX}=require("../world_transport");
function fake(){return {readyState:WebSocket.OPEN,bufferedAmount:0,packets:[],bytes:0,
 send(s){this.packets.push(JSON.parse(s));this.bytes+=s.length},
 terminate(){this.readyState=WebSocket.CLOSED}}}
const batch={batchMovement:true};
const move=(id,x,z)=>({type:"player_move",id,x,z});

test("idle resync is free: identical coords deduped per recipient",()=>{
 const t=createTransport(),a=fake(),b=fake();
 // 10 visible peers, first delivery, then 4 idle 2.5s resyncs (10s idle).
 for(let round=0;round<5;round++){
  for(let i=0;i<10;i++)t.movement(a,batch,move("p"+i,i,i*2),"");
  t.flush();
 }
 assert.equal(a.packets.length,1);
 assert.equal(a.packets[0].players.length,10);
 assert.equal(t.stats().movement_deduped,40);
 // Dedupe is per recipient: a fresh client still gets the full set.
 for(let i=0;i<10;i++)t.movement(b,batch,move("p"+i,i,i*2),"");
 t.flush();assert.equal(b.packets.length,1);
 // Any real movement breaks dedupe for that actor only.
 t.movement(a,batch,move("p3",3.5,6),"");t.flush();
 assert.deepEqual(a.packets[1],{type:"player_moves",players:[["p3",3.5,6]]});
});

test("congestion-dropped update is not deduped away; resync recovers it",()=>{
 const t=createTransport(),a=fake();
 a.bufferedAmount=SOFT; // batched movement held until the wire can accept it
 t.movement(a,batch,move("frog",5,5),"");t.flush();
 assert.equal(a.packets.length,0);
 a.bufferedAmount=0; // no new movement or periodic resync needed
 t.flush();
 assert.deepEqual(a.packets,[{type:"player_moves",players:[["frog",5,5]]}]);
});

test("flush retains freshest batch under congestion instead of discarding",()=>{
 const t=createTransport(),a=fake();
 t.movement(a,batch,move("frog",1,1),"");
 a.bufferedAmount=SOFT;t.flush();
 assert.equal(a.packets.length,0);
 t.movement(a,batch,move("frog",2,2),""); // overwrite under congestion
 a.bufferedAmount=0;t.flush();
 assert.deepEqual(a.packets,[{type:"player_moves",players:[["frog",2,2]]}]);
 t.movement(a,batch,move("frog",2,2),"");t.flush();
 assert.equal(a.packets.length,1,"no redundant resync");
});

test("return to last delivered coordinates cancels an in-flight excursion",()=>{
 const t=createTransport(),a=fake();
 t.movement(a,batch,move("frog",1,1),"");t.flush();
 t.movement(a,batch,move("frog",2,2),"");
 a.bufferedAmount=SOFT;
 t.flush();t.movement(a,batch,move("frog",1,1),"");
 a.bufferedAmount=0;t.flush();
 assert.deepEqual(a.packets,[{type:"player_moves",players:[["frog",1,1]]}]);
});

test("leave and fresh join fence queued coordinates and stale delivery history",()=>{
 const t=createTransport(),a=fake();
 t.movement(a,batch,move("frog",1,1),"");t.flush();
 t.movement(a,batch,move("frog",2,2),"");
 t.movement(a,batch,move("owl",3,3),"");
 a.bufferedAmount=SOFT;t.flush();
 t.send(a,{type:"player_leave",id:"frog"});
 a.bufferedAmount=0;t.flush();
 assert.deepEqual(a.packets.slice(1),[
  {type:"player_leave",id:"frog"},{type:"player_moves",players:[["owl",3,3]]}
 ]);
 a.bufferedAmount=SOFT;t.movement(a,batch,move("frog",9,9),"");
 t.send(a,{type:"player_join",player:{id:"frog",x:4,z:4}});
 a.bufferedAmount=0;t.flush();
 assert.equal(a.packets.at(-1).type,"player_join");
 t.movement(a,batch,move("frog",1,1),"");t.flush();
 assert.deepEqual(a.packets.at(-1),{type:"player_moves",players:[["frog",1,1]]},
  "coordinate delivered in old lifetime must not suppress current actor update");
});

test("soft queue stays bounded while preserving latest positions of queued actors",()=>{
 const t=createTransport(),a=fake();a.bufferedAmount=SOFT;
 for(let i=0;i<MOVEMENT_BATCH_MAX+5;i++)t.movement(a,batch,move("p"+i,i,0),"");
 t.movement(a,batch,move("p0",999,0),"");
 assert.equal(a.packets.length,0);
 a.bufferedAmount=0;t.flush();
 assert.equal(a.packets.length,1);
 assert.equal(a.packets[0].players.length,MOVEMENT_BATCH_MAX);
 assert.deepEqual(a.packets[0].players[0],["p0",999,0]);
 assert.equal(t.stats().movement_dropped,5);
});

test("legacy clients dedupe too; byte counters track delivered payload",()=>{
 const t=createTransport(),a=fake(),m=move("frog",1.0004,2);
 t.movement(a,{},m,JSON.stringify(m));
 t.movement(a,{},move("frog",1.00049,2),JSON.stringify(move("frog",1.00049,2))); // same rounded
 assert.equal(a.packets.length,1);
 assert.equal(t.stats().movement_deduped,1);
 assert.equal(t.stats().movement_bytes,a.bytes);
 t.send(a,{type:"progression_reward",amount:3});
 assert.equal(t.stats().critical_packets,1);
 assert.ok(t.stats().critical_bytes>0);
});

test("hard congestion still disconnects and forgets recipient state",()=>{
 const t=createTransport(),a=fake();
 t.movement(a,batch,move("frog",1,1),"");t.flush();
 t.movement(a,batch,move("frog",2,2),"");
 a.bufferedAmount=HARD;t.flush();
 assert.equal(a.readyState,WebSocket.CLOSED);
 assert.equal(t.stats().slow_disconnects,1);
});

test("permessage-deflate negotiates when offered, absent when not, join intact either way",async()=>{
 const http=require("node:http"),{startWorldPresence}=require("../world_presence");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,signingKey:"transport-dedupe-local-test-key-000"});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port;
 async function join(opts,name){
  const w=new WebSocket(url,opts),events=[];
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  const extensions=w.extensions;
  w.send(JSON.stringify({type:"join",name,class_id:"hammer",map:"chimecross",movement_protocol:"input_v1",batch_movement:true}));
  const end=Date.now()+4000;
  while(Date.now()<end&&!events.some(e=>e.type==="welcome"))await new Promise(r=>setTimeout(r,10));
  w.terminate();
  return {extensions,welcome:events.find(e=>e.type==="welcome")};
 }
 try{
  const on=await join({perMessageDeflate:true},"DeflateOn");
  assert.match(on.extensions,/permessage-deflate/);
  assert.ok(on.welcome&&on.welcome.features.includes("movement_batch_v1"));
  const off=await join({perMessageDeflate:false},"DeflateOff");
  assert.doesNotMatch(off.extensions,/permessage-deflate/);
  assert.ok(off.welcome);
 }finally{await world.close();server.close()}
});

test("encounter event lines are ephemeral under congestion; state stays critical",()=>{
 const t=createTransport(),a=fake();
 a.bufferedAmount=SOFT;
 for(const type of ["encounter_hit","encounter_pulse","encounter_support_event","encounter_tactic",
  "living_encounter_hit","living_encounter_pulse","living_encounter_support_event","living_encounter_tactic"])
  t.send(a,{type,id:"grove_sentinel"});
 assert.equal(a.packets.length,0,"event lines shed at SOFT instead of queueing to HARD");
 assert.equal(t.stats().movement_dropped,8);
 t.send(a,{type:"encounter_state",id:"grove_sentinel",hp:10});
 assert.deepEqual(a.packets.map(p=>p.type),["encounter_state"],
  "encounter_state is critical and still delivered");
 assert.equal(a.readyState,WebSocket.OPEN,"slow client is not terminated by event spam");
});
