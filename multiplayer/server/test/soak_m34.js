"use strict";
// Local synthetic load only. Usage: node test/soak_m34.js [seconds=15] [perRegion=30].
const http=require("node:http"),{WebSocket}=require("ws"),{monitorEventLoopDelay}=require("node:perf_hooks"),assert=require("node:assert/strict");
const {startWorldPresence}=require("../world_presence");
const {REGIONS}=require("../world_living");
const seconds=Math.max(5,Math.min(60,Number(process.argv[2])||15)),per=Math.max(2,Math.min(60,Number(process.argv[3])||30));
(async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,instanceCap:30,maxTotal:200});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const clients=[],maps=Object.keys(REGIONS);let bytes=0,messages=0,joined=0,leaks=0;
 const url="ws://127.0.0.1:"+server.address().port;
 try{
  for(const map of maps)for(let i=0;i<per;i++){
   const ws=new WebSocket(url),c={ws,map,seq:0,angle:i*.7};clients.push(c);
   ws.on("open",()=>ws.send(JSON.stringify({type:"join",name:"M34_"+map.slice(0,2)+i,class_id:"hammer",map,movement_protocol:"input_v1",regional_combat:true,living_world:true})));
   ws.on("message",raw=>{
    bytes+=raw.length;messages++;
    const m=JSON.parse(String(raw));
    if(m.type==="welcome"){if(m.map!==map)leaks++;if(!c.joined){c.joined=true;joined++}}
    if(m.type==="living_state"){if(m.region!==map)leaks++;c.living=true}
    if(m.type==="living_encounter_state"&&!REGIONS[map].enemies.some(e=>e[0]===m.id))leaks++;
   });
   ws.on("error",()=>{});
  }
  const end=Date.now()+15000;while((joined<clients.length||clients.some(c=>!c.living))&&Date.now()<end)await new Promise(r=>setTimeout(r,50));
  assert.equal(joined,clients.length);assert(clients.every(c=>c.living));
  const lag=monitorEventLoopDelay({resolution:10});lag.enable();const cpu0=process.cpuUsage(),start=Date.now();bytes=0;messages=0;
  const mover=setInterval(()=>{for(const c of clients)if(c.ws.readyState===1){c.angle+=.07;c.ws.send(JSON.stringify({type:"input",seq:++c.seq,dx:Math.cos(c.angle),dz:Math.sin(c.angle)}))}},200);
  await new Promise(r=>setTimeout(r,seconds*1000));clearInterval(mover);lag.disable();
  const wall=(Date.now()-start)/1000,cpu=process.cpuUsage(cpu0),st=world.stats();
  assert.equal(st.players,clients.length);assert.equal(leaks,0);
  console.log("M34_SOAK_PASS",JSON.stringify({players:st.players,instances:st.instances,seconds:wall,p99_ms:+(lag.percentile(99)/1e6).toFixed(2),max_ms:+(lag.max/1e6).toFixed(2),cpu_pct:+((cpu.user+cpu.system)/1e4/wall).toFixed(1),kbps_per_player:+(bytes/1024/wall/st.players).toFixed(2),messages_per_second:Math.round(messages/wall),region_leaks:leaks}));
 }catch(e){console.error("M34_SOAK_FAIL",e.message);process.exitCode=1}
 finally{for(const c of clients)c.ws.terminate();await world.close();server.close()}
})();
