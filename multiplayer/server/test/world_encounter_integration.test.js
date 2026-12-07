"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const {WebSocket}=require("ws"),{createApp}=require("../index");
function open(url){return new Promise((resolve,reject)=>{const w=new WebSocket(url);w.once("open",()=>resolve(w));w.once("error",reject)})}
function listen(ws){
 const messages=[];ws.on("message",raw=>{try{messages.push(JSON.parse(String(raw)))}catch{}});
 return async(fn,timeout=5000)=>{const deadline=Date.now()+timeout;
  while(Date.now()<deadline){const msg=messages.find(fn);if(msg)return msg;await new Promise(r=>setTimeout(r,20))}
  throw Error("expected websocket packet not received "+JSON.stringify(messages.slice(-4)));};
}
test("public encounter is shared, range and movement-authority gated, has no loot",async()=>{
 const old=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let server,a,b;
 try{
  server=createApp({port:0,host:"127.0.0.1"});
  const url="ws://127.0.0.1:"+(await server.start()).port+"/world";
  a=await open(url);b=await open(url);
  const wa=listen(a),wb=listen(b);
  a.send(JSON.stringify({type:"join",name:"Frog_Sentinel",class_id:"hammer",movement_protocol:"input_v1"}));
  b.send(JSON.stringify({type:"join",name:"Frog_Witness",class_id:"bow"}));
  await wa(m=>m.type==="welcome");await wb(m=>m.type==="welcome");
  assert.equal((await wb(m=>m.type==="encounter_state")).hp,180);
  b.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  assert.equal((await wb(m=>m.type==="error"&&m.code==="encounter_requires_server_movement")).code,"encounter_requires_server_movement");
  a.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  assert.equal((await wa(m=>m.type==="error"&&m.code==="encounter_out_of_range")).code,"encounter_out_of_range");
  a.send(JSON.stringify({type:"input",seq:1,dx:1,dz:0}));
  await wa(m=>m.type==="position_ack"&&m.x>=1.3,4000);
  a.send(JSON.stringify({type:"encounter_strike",target_id:"grove_sentinel"}));
  const damage=await wb(m=>m.type==="encounter_state"&&m.hp===163);
  assert.equal(damage.hp,163);assert(!("xp" in damage));assert(!("loot" in damage));
 }finally{
  for(const ws of [a,b])if(ws)ws.terminate();
  if(server)await server.close();
  if(old===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
  else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=old;
 }
});
