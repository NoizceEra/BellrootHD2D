"use strict";
const {test}=require("node:test");
const assert=require("node:assert/strict");
const {WebSocket}=require("ws");
const {createApp}=require("../index");

function client(url){
 return new Promise((resolve,reject)=>{
  const ws=new WebSocket(url),seen=[];
  ws.on("message",raw=>seen.push(JSON.parse(String(raw))));
  ws.once("error",reject);
  const wait=async match=>{const till=Date.now()+4000;while(Date.now()<till){const at=seen.findIndex(match);if(at>=0)return seen.splice(at,1)[0];await new Promise(done=>setTimeout(done,15))}throw Error("missing event")};
  ws.once("open",()=>resolve({ws,seen,wait,send:m=>ws.send(JSON.stringify(m))}));
 });
}
const pause=ms=>new Promise(done=>setTimeout(done,ms));

// Shared story maps are presence only: see each other, nothing server-run.
const STORY={willowmere:{x:-100,z:-75,far:{x:-100,z:-150}},underroot:{x:750,z:300,far:{x:950,z:400}},great_plains:{x:1300,z:400,far:{x:1450,z:400}}};

for(const [map,at] of Object.entries(STORY))test("shared story map "+map+": friends see each other and doors may move them",async()=>{
 const before=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 let app;const open=[];
 try{
  app=createApp({host:"127.0.0.1",port:0,signingKey:"test-server-long-signer-for-story-maps"});
  const base="ws://127.0.0.1:"+(await app.start()).port+"/world";
  const join=async name=>{
   const c=await client(base);open.push(c);
   c.send({type:"join",name,class_id:"bow",map,movement_protocol:"input_v1",regional_combat:true,living_world:true,dungeons:true});
   c.welcome=await c.wait(m=>m.type==="welcome");return c;
  };
  const ada=await join("Ada"),bo=await join("Bo");
  assert.equal(bo.welcome.map,map);
  assert.equal(bo.welcome.movement_protocol,"legacy");
  for(const f of ["shared_encounter_v1","regional_combat_v1","living_world_v1","dungeons_v1","world_interactables_v1"])
   assert.equal(bo.welcome.features.includes(f),false,f);
  assert(bo.welcome.players.some(p=>p.id===ada.welcome.id));
  ada.send({type:"position",x:at.x,z:at.z});
  await bo.wait(m=>(m.type==="player_move"&&m.id===ada.welcome.id&&m.x===at.x)||(m.type==="movement_batch")||(m.type==="player_leave"&&m.id===ada.welcome.id));
  await pause(120);
  bo.send({type:"position",x:at.x+2,z:at.z});
  await ada.wait(m=>m.type==="player_join"&&m.player.id===bo.welcome.id||m.type==="player_move"&&m.id===bo.welcome.id&&m.x===at.x+2);
  await pause(120);
  // A door or lift: a long jump is accepted, unlike on a walked map.
  ada.send({type:"position",x:at.far.x,z:at.far.z});
  await pause(200);
  assert.equal(ada.seen.some(m=>m.type==="error"),false);
  ada.send({type:"position",x:at.x+600,z:at.z});
  assert.equal((await ada.wait(m=>m.type==="error")).code,"movement_out_of_bounds");
  ada.send({type:"encounter_strike"});
  assert.equal((await ada.wait(m=>m.type==="error")).code,"event_not_in_region");
 }finally{
  for(const c of open)c.ws.terminate();
  if(app)await app.close();
  if(before===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=before;
 }
});
