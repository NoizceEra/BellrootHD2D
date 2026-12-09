"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict"),http=require("node:http");
const {WebSocket}=require("ws"),{createTransport,SOFT,HARD}=require("../world_transport");
const {startWorldPresence}=require("../world_presence");
const pause=ms=>new Promise(r=>setTimeout(r,ms));
function fake(){return {readyState:WebSocket.OPEN,bufferedAmount:0,packets:[],send(s){this.packets.push(JSON.parse(s))},terminate(){this.readyState=WebSocket.CLOSED}}}
test("batch coalesces latest position per actor; slow clients cannot grow an unbounded queue",()=>{
 const t=createTransport(),a=fake(),b=fake(),move={type:"player_move",id:"frog",x:1,z:2};
 t.movement(a,{batchMovement:true},move,JSON.stringify(move));
 t.movement(a,{batchMovement:true},{...move,x:2},JSON.stringify(move));
 t.movement(b,{},move,JSON.stringify(move));t.flush();
 assert.deepEqual(a.packets,[{type:"player_moves",players:[["frog",2,2]]}]);assert.deepEqual(b.packets,[move]);
 a.bufferedAmount=SOFT;t.movement(a,{batchMovement:true},move,JSON.stringify(move));t.flush();
 assert.equal(a.packets.length,1);
 t.send(a,{type:"progression_reward"});assert.equal(a.packets.length,2);
 a.bufferedAmount=HARD;t.send(a,{type:"progression_reward"});
 assert.equal(a.readyState,WebSocket.CLOSED);assert.equal(t.stats().slow_disconnects,1);
});
async function fixture(options,fn){
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,signingKey:"m35-local-test-only-key-not-production",...options});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));const clients=[];
 async function connect(){
  const w=new WebSocket("ws://127.0.0.1:"+server.address().port),events=[];clients.push(w);
  w.on("message",raw=>events.push(JSON.parse(String(raw))));
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  return {w,events,send:m=>w.send(JSON.stringify(m)),wait:async pred=>{const end=Date.now()+4000;while(Date.now()<end){const hit=events.find(pred);if(hit)return hit;await pause(10)}throw Error("missing "+events.slice(-6).map(e=>e.type))}};
 }
 try{await fn(connect,world)}finally{for(const w of clients)w.terminate();await world.close();server.close()}
}
const join={type:"join",class_id:"hammer",map:"chimecross",movement_protocol:"input_v1"};
test("simultaneous same-account joins cannot both pass asynchronous readiness",async()=>{
 let release;const gate=new Promise(r=>release=r);
 const repository={ensureAccount:async()=>"same-account",social:{ready:async()=>{await gate;return true},blockedAccounts:async()=>new Set()},listCharacters:async()=>[]};
 await fixture({repository,oidcVerifier:{verifyToken:async()=>({issuer:"https://local.test",subject:"same"})}},async connect=>{
  const a=await connect(),b=await connect();
  a.send({...join,name:"FrogA",oidc_token:"synthetic",social:true});
  b.send({...join,name:"FrogB",oidc_token:"synthetic",social:true});
  try{await Promise.race([a.wait(m=>m.code==="already_online"),b.wait(m=>m.code==="already_online")])}finally{release()}
  await pause(100);
  assert.equal([...a.events,...b.events].filter(m=>m.type==="welcome").length,1);
  const denied=[a,b].find(c=>c.events.some(m=>m.code==="already_online"));
  denied.send({...join,name:"GuestRetry"});
  const guest=await denied.wait(m=>m.type==="welcome");
  assert(!guest.id.startsWith("acct_"));
  await pause(50);assert(!denied.events.some(m=>m.type==="account_ready"));
 });
});
test("real sockets negotiate batch movement without changing old-client protocol or map isolation",async()=>{
 await fixture({},async(connect,world)=>{
  const a=await connect(),b=await connect(),c=await connect(),d=await connect();
  for(const [client,name,batch,map]of [[a,"Mover",true,"chimecross"],[b,"Batch",true,"chimecross"],[c,"Legacy",false,"chimecross"],[d,"Sky",true,"cloudgrove"]]){
   client.send({...join,name,batch_movement:batch,map});
   client.welcome=await client.wait(m=>m.type==="welcome");
  }
  assert(b.welcome.features.includes("movement_batch_v1"));assert(!c.welcome.features.includes("movement_batch_v1"));
  a.send({type:"input",seq:1,dx:1,dz:0});
  const moves=await b.wait(m=>m.type==="player_moves"&&m.players.some(p=>p[0]===a.welcome.id&&p[1]>.6));
  assert(moves.players.some(p=>p[0]===a.welcome.id&&p[1]>.6));
  await c.wait(m=>m.type==="player_move"&&m.id===a.welcome.id);
  assert(!d.events.some(m=>m.type==="player_moves"&&m.players.some(p=>p[0]===a.welcome.id)));
  assert(world.stats().transport.movement_batches>0);
 });
});
