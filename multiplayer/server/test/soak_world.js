"use strict";
// Usage: node test/soak_world.js [seconds=20] [playersPerMap=30] [maps=chimecross,cloudgrove]
// Drives N legacy-mode players per map at 10 Hz against an in-process world server and reports
// server CPU, event-loop lag, outbound traffic and instance placement.
const http=require("node:http"),{WebSocket}=require("ws"),{monitorEventLoopDelay}=require("node:perf_hooks");
const {startWorldPresence}=require("../world_presence");
const seconds=Number(process.argv[2])||20,perMap=Number(process.argv[3])||30,maps=(process.argv[4]||"chimecross,cloudgrove").split(",");
(async()=>{
 const server=http.createServer();
 const world=startWorldPresence({server,enabled:true,instanceCap:30,maxTotal:1000});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port;
 let bytes=0,msgs=0,joined=0;const clients=[];
 for(const map of maps)for(let i=0;i<perMap;i++){
  const ws=new WebSocket(url);const c={ws,x:(Math.random()-.5)*20,z:(Math.random()-.5)*20,a:Math.random()*6.28};
  ws.on("message",d=>{bytes+=d.length;msgs++;if(!c.ok&&String(d).includes('"welcome"')){c.ok=true;joined++}});
  ws.on("open",()=>ws.send(JSON.stringify({type:"join",name:"Soak"+map.slice(0,2)+i,class_id:"bellstaff",map})));
  ws.on("error",()=>{});clients.push(c);
 }
 const end0=Date.now()+8000;while(joined<maps.length*perMap&&Date.now()<end0)await new Promise(r=>setTimeout(r,50));
 const lag=monitorEventLoopDelay({resolution:5});lag.enable();
 const cpu0=process.cpuUsage(),t0=Date.now();bytes=0;msgs=0;
 const mover=setInterval(()=>{for(const c of clients){if(!c.ok||c.ws.readyState!==1)continue;
  c.a+=(Math.random()-.5)*.6;c.x+=Math.cos(c.a)*.6;c.z+=Math.sin(c.a)*.6;c.ws.send(JSON.stringify({type:"position",x:c.x,z:c.z}))}},100);
 await new Promise(r=>setTimeout(r,seconds*1000));
 clearInterval(mover);lag.disable();
 const cpu=process.cpuUsage(cpu0),wall=(Date.now()-t0)/1000;
 const st=world.stats();
 console.log(JSON.stringify({players:st.players,instances:st.instances,seconds:wall,
  cpu_pct_incl_clients:+(((cpu.user+cpu.system)/1e6)/wall*100).toFixed(1),
  loop_lag_ms:{mean:+(lag.mean/1e6).toFixed(2),p99:+(lag.percentile(99)/1e6).toFixed(2),max:+(lag.max/1e6).toFixed(2)},
  out_kbps_total:+(bytes/1024/wall).toFixed(0),out_kbps_per_player:+(bytes/1024/wall/Math.max(1,st.players)).toFixed(2),msgs_per_s:Math.round(msgs/wall)},null,1));
 for(const c of clients)c.ws.terminate();await world.close();server.close();process.exit(0);
})();
