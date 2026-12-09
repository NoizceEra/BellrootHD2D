"use strict";
// Local synthetic load only, never targets a remote URL. Run sequentially.
const http=require("node:http"),{WebSocket}=require("ws"),{monitorEventLoopDelay}=require("node:perf_hooks"),assert=require("node:assert/strict");
const {startWorldPresence}=require("../world_presence"),{REGIONS}=require("../world_living");
const fs=require("node:fs"),path=require("node:path");
const seconds=Math.max(5,Math.min(120,Number(process.argv[2])||20)),per=Math.max(2,Math.min(40,Number(process.argv[3])||30)),batched=process.argv[4]!=="legacy";
const inputMs=Math.max(125,Math.min(500,Number(process.argv[5])||200));
const pause=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 const server=http.createServer(),world=startWorldPresence({server,enabled:true,instanceCap:30,maxTotal:120});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const clients=[],maps=Object.keys(REGIONS),byId=new Map();let bytes=0,messages=0,joined=0,leaks=0,acks=0,batches=0,entries=0,chat=0;
 const url="ws://127.0.0.1:"+server.address().port;
 let mover;
 try{
  for(const map of maps)for(let i=0;i<per;i++){
   const ws=new WebSocket(url),c={ws,map,seq:0,angle:i*.7,index:i};clients.push(c);
   ws.on("open",()=>ws.send(JSON.stringify({type:"join",name:"M35_"+map.slice(0,2)+i,class_id:"hammer",map,movement_protocol:"input_v1",regional_combat:true,living_world:true,batch_movement:batched})));
   ws.on("message",raw=>{
    bytes+=raw.length;messages++;
    const m=JSON.parse(String(raw));
    if(m.type==="welcome"){if(m.map!==map)leaks++;if(!c.joined){c.joined=true;joined++;byId.set(m.id,map)}}
    if(m.type==="living_state"){if(m.region!==map)leaks++;c.living=true}
    if(m.type==="living_encounter_state"&&!REGIONS[map].enemies.some(e=>e[0]===m.id))leaks++;
    if(m.type==="position_ack")acks++;
    if(m.type==="chat")chat++;
    if(m.type==="player_moves"){batches++;entries+=m.players.length;for(const p of m.players)if(byId.has(p[0])&&byId.get(p[0])!==map)leaks++}
    if(m.type==="player_move"&&byId.has(m.id)&&byId.get(m.id)!==map)leaks++;
   });ws.on("error",()=>{});
  }
  const end=Date.now()+15000;while((joined<clients.length||clients.some(c=>!c.living))&&Date.now()<end)await pause(50);
  assert.equal(joined,clients.length);assert(clients.every(c=>c.living));
  await pause(1000);const lag=monitorEventLoopDelay({resolution:5});lag.enable();const cpu0=process.cpuUsage(),start=Date.now(),memory0=process.memoryUsage().rss;bytes=0;messages=0;acks=0;batches=0;entries=0;chat=0;
  let tick=0;
  mover=setInterval(()=>{tick++;for(const c of clients)if(c.ws.readyState===1){c.angle+=.07;c.ws.send(JSON.stringify({type:"input",seq:++c.seq,dx:Math.cos(c.angle),dz:Math.sin(c.angle)}));if((tick+c.index)%50===0)c.ws.send(JSON.stringify({type:"living_get"}));if((tick+c.index)%100===0)c.ws.send(JSON.stringify({type:"chat",channel:"nearby",text:"Local alpha QA"}));}},inputMs);
  await pause(seconds*1000);clearInterval(mover);lag.disable();
  const wall=(Date.now()-start)/1000,cpu=process.cpuUsage(cpu0),st=world.stats(),p99=+(lag.percentile(99)/1e6).toFixed(2);
  assert.equal(st.players,clients.length);assert.equal(leaks,0);assert(acks>0);if(batched)assert(batches>0);
  const out={players:st.players,instances:st.instances,seconds:wall,mode:batched?"batch":"legacy",input_interval_ms:inputMs,p99_ms:p99,max_ms:+(lag.max/1e6).toFixed(2),cpu_pct:+((cpu.user+cpu.system)/1e4/wall).toFixed(1),rss_delta_mb:+((process.memoryUsage().rss-memory0)/1048576).toFixed(2),kb_per_sec_per_player:+(bytes/1024/wall/st.players).toFixed(2),messages_per_second:Math.round(messages/wall),movement_batches:batches,movement_entries:entries,acks,chat,region_leaks:leaks,latency_gate:p99<50,transport:st.transport};
  const dir=path.join(__dirname,"../../../build/qa/m35");fs.mkdirSync(dir,{recursive:true});fs.writeFileSync(path.join(dir,"soak_"+st.players+"_"+out.mode+".json"),JSON.stringify(out,null,2)+"\n");
  console.log("M35_SOAK_PASS",JSON.stringify(out));
 }catch(e){console.error("M35_SOAK_FAIL",e.message);process.exitCode=1}
 finally{clearInterval(mover);for(const c of clients)c.ws.terminate();await world.close();server.close()}
})();
