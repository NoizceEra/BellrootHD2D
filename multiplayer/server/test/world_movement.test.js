"use strict";
const { test }=require("node:test");
const assert=require("node:assert/strict");
const { WebSocket }=require("ws");
const { createApp }=require("../index");
const movement=require("../world_movement");
const TEST_KEY="test-server-domain-separated-signing-key-2026";
function open(url){return new Promise((resolve,reject)=>{
 const ws=new WebSocket(url);ws.once("open",()=>resolve(ws));ws.once("error",reject);
});}
function listen(ws){
 const events=[];ws.on("message",buffer=>{try{events.push(JSON.parse(String(buffer)))}catch{}});
 return async pred=>{
  const end=Date.now()+3500;
  while(Date.now()<end){const result=events.find(pred);if(result)return result;await new Promise(r=>setTimeout(r,15))}
  throw Error("No event: "+JSON.stringify(events.slice(-6)));
 };
}
test("input vector rejects spoofing, malformed seq and absurd magnitudes",()=>{
 assert.equal(movement.normalizeIntent({seq:0,dx:1,dz:0}).seq,0);
 for(const input of [{seq:-1,dx:0,dz:1},{seq:1,dx:2,dz:0},
  {seq:1,dx:Infinity,dz:0},{seq:1,dx:0.9,dz:0.9},
  {seq:1,dx:0,dz:"1"},{seq:1.5,dx:0,dz:1}]){
  assert.equal(movement.normalizeIntent(input),null);
 }
});
test("server-timed movement respects bounds, expired input and speed cap",()=>{
 const p={joined:true,mode:"input_v1",x:33.9,z:0,dx:1,dz:0,lastIntentAt:1000};
 assert.equal(movement.advance(p,100,1100),true);
 assert.equal(p.x,34);
 assert.equal(movement.advance(p,1000,1500),false);
 assert.equal(p.x,34);
 p.x=0;p.dx=0;p.dz=1;p.lastIntentAt=2000;
 movement.advance(p,1000,2050);
 assert(p.z<=movement.SPEED*0.2+0.001);
});
test("new input protocol owns coordinates; rejects position packets; AOI excludes distant peers",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app,a,b,c;
 try{
  app=createApp({port:0,host:"127.0.0.1",signingKey:TEST_KEY});
  const port=(await app.start()).port;
  const url="ws://127.0.0.1:"+port+"/world";
  a=await open(url);b=await open(url);c=await open(url);
  const wa=listen(a),wb=listen(b),wc=listen(c);
  a.send(JSON.stringify({type:"join",name:"InputA",class_id:"bow",movement_protocol:"input_v1"}));
  const aw=await wa(m=>m.type==="welcome");
  assert.equal(aw.movement_protocol,"input_v1");
  for(const cap of ["motion_sample_v2","native_static_collision_v1","silverwind_v1"])assert(aw.features.includes(cap));
  assert.deepEqual(aw.spawn,movement.SPAWN);
  b.send(JSON.stringify({type:"join",name:"InputB",class_id:"sage",movement_protocol:"input_v1"}));
  const bw=await wb(m=>m.type==="welcome");
  assert(bw.players.some(p=>p.id===aw.id));
  c.send(JSON.stringify({type:"join",name:"LegacyC",class_id:"hammer"}));
  const cw=await wc(m=>m.type==="welcome");
  assert(cw.players.some(p=>p.id===aw.id));
  a.send(JSON.stringify({type:"position",x:4000,z:4000}));
  const err=await wa(m=>m.type==="error"&&m.code==="input_required");
  assert.equal(err.code,"input_required");
  a.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  const ack=await wa(m=>m.type==="position_ack"&&m.seq===1&&m.x>movement.SPAWN.x);
  assert(ack.x<movement.SPAWN.x+2);
  assert(Number.isFinite(ack.input_age_ms)&&ack.input_age_ms>=0&&ack.input_age_ms<=500);
  const remote=await wb(m=>m.type==="player_move"&&m.id===aw.id&&m.x>movement.SPAWN.x);
  assert(remote.x<3);
  // Existing legacy path remains compatible within map ground, but an
  // off-map first packet no longer teleports the guest away.
  c.send(JSON.stringify({type:"position",x:1000,z:1000}));
  const oob=await wc(m=>m.type==="error"&&m.code==="movement_out_of_bounds");
  assert.equal(oob.code,"movement_out_of_bounds");
  await new Promise(r=>setTimeout(r,120)); // legacy 90ms packet throttle
  c.send(JSON.stringify({type:"position",x:28,z:28}));
  const far=await wb(m=>m.type==="player_leave"&&m.id===cw.id);
  assert.equal(far.id,cw.id);
 }finally{
  for(const ws of [a,b,c])if(ws)ws.terminate();
  if(app)await app.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
  else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});

test("spatially indexed native geometry matches brute force on each shared region",()=>{
 const native=require("../native_static_collision.json");
 for(const [name,cfg] of Object.entries(movement.MAPS)){
  if(name==="willowmere_fen")assert.equal(cfg.blockers.length,require("../willowmere_collision.json").blockers.length);else assert(native[name].length>40);
  const r=cfg.bounds||{minX:-35,maxX:141,minZ:-245,maxZ:-130};
  for(let x=r.minX;x<r.maxX;x+=1.77)for(let z=r.minZ;z<r.maxZ;z+=1.31){
   const brute=movement.standable({...cfg},x,z);
   assert.equal(movement.standable(cfg,x,z),brute,name+" "+x+","+z);
  }
 }
 assert(!movement.standable(movement.MAPS.chimecross,-2.6,-6.4),"native house");
 assert(!movement.standable(movement.MAPS.chimecross,7.5,5),"native river");
 assert(!movement.standable(movement.MAPS.cloudgrove,36.5,-170),"native fountain");
});
