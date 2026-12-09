"use strict";
// Starts only a temporary loopback server and a single isolated Godot QA process.
const {spawn}=require("node:child_process"),http=require("node:http"),{WebSocket}=require("../multiplayer/server/node_modules/ws");
const {startWorldPresence}=require("../multiplayer/server/world_presence");
async function main(){
 if(!process.env.BELLROOT_QA_SAVE_ROOT)throw Error("QA save root required");
 const server=http.createServer(),world=startWorldPresence({server,enabled:true});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));const url="ws://127.0.0.1:"+server.address().port;
 const w=new WebSocket(url);let child;
 try{
  await new Promise((r,j)=>{w.once("open",r);w.once("error",j)});
  w.send(JSON.stringify({type:"join",name:"TideBuddy",class_id:"hammer",map:"willowmere_fen",willowmere:true,living_world:true,regional_combat:true,movement_protocol:"input_v1",companion_visual:true,companion:"mossbell",dungeons:true,spatial_dungeon:true}));
  await new Promise((r,j)=>{const t=setTimeout(()=>j(Error("Peer welcome timeout")),3000);w.on("message",raw=>{if(JSON.parse(String(raw)).type==="welcome"){clearTimeout(t);r()}})});
  child=spawn("godot_console",["--headless","--path",".","--script","tools/ren09_connected_native.gd"],{env:{...process.env,BELLROOT_WORLD_URL:url},stdio:"inherit",shell:false});
  const code=await new Promise((r,j)=>{const t=setTimeout(()=>{child.kill();j(Error("Native QA timeout"))},35000);child.once("error",e=>{clearTimeout(t);j(e)});child.once("exit",c=>{clearTimeout(t);r(c)})});
  if(code!==0)throw Error("Native QA exit "+code);
 }finally{w.terminate();await world.close();await new Promise(r=>server.close(r))}
}
main().catch(e=>{console.error(e);process.exitCode=1});
