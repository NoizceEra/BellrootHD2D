"use strict";
const {test}=require("node:test"),assert=require("node:assert/strict");
const http=require("node:http"),{WebSocket}=require("ws");
const {startWorldPresence}=require("../world_presence");
function open(url){return new Promise((res,rej)=>{const ws=new WebSocket(url);ws.events=[];
 ws.on("message",r=>{try{ws.events.push(JSON.parse(String(r)))}catch{}});ws.once("open",()=>res(ws));ws.once("error",rej)})}
async function until(ws,pred){const end=Date.now()+4000;while(Date.now()<end){const f=ws.events.find(pred);if(f)return f;await new Promise(r=>setTimeout(r,10))}throw Error("missing "+JSON.stringify(ws.events.slice(-4)))}
async function boot(opts){
 const server=http.createServer();
 const world=startWorldPresence({server,enabled:true,...opts});
 server.on("upgrade",(req,sock,head)=>world.wss.handleUpgrade(req,sock,head,ws=>world.wss.emit("connection",ws,req)));
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 return {world,server,url:"ws://127.0.0.1:"+server.address().port};
}
async function join(url,name,extra={}){const ws=await open(url);ws.send(JSON.stringify({type:"join",name,class_id:"bellstaff",...extra}));
 const w=await until(ws,m=>m.type==="welcome");return {ws,w}}

test("a full map overflows into a second instance and other maps are independent",async()=>{
 const {world,server,url}=await boot({instanceCap:3,maxTotal:50});
 const socks=[];
 try{
  const joined=[];
  for(let i=0;i<7;i++){const j=await join(url,"Hero"+i);socks.push(j.ws);joined.push(j.w)}
  const counts={};for(const w of joined)counts[w.instance]=(counts[w.instance]||0)+1;
  assert.deepEqual(counts,{"chimecross#1":3,"chimecross#2":3,"chimecross#3":1});
  assert(joined.every(w=>w.capacity===3&&w.map==="chimecross"));
  // players in different instances never see each other
  const first=joined[0],last=joined[6];
  assert(!last.players.some(p=>p.id===first.id));
  assert.equal(last.players.length,1);
  // another map has its own pool
  const cg=await join(url,"Cloud",{map:"cloudgrove"});socks.push(cg.ws);
  assert.equal(cg.w.instance,"cloudgrove#1");
  // unknown maps fall back to the default
  const odd=await join(url,"Odd",{map:"../etc"});socks.push(odd.ws);
  assert.equal(odd.w.map,"chimecross");
  // a friend can ask for a specific instance with room
  const friend=await join(url,"Friend",{instance:"chimecross#3"});socks.push(friend.ws);
  assert.equal(friend.w.instance,"chimecross#3");
  assert(friend.w.players.some(p=>p.id===last.id));
  const st=world.stats();assert.equal(st.players,10);assert.equal(st.instances["cloudgrove#1"],1);
 }finally{for(const s of socks)s.terminate();await world.close();server.close()}
});

test("emptied overflow instances are retired but the first instance of each map stays",async()=>{
 const {world,server,url}=await boot({instanceCap:2,maxTotal:50});
 const socks=[];
 try{
  for(let i=0;i<3;i++)socks.push((await join(url,"Pal"+i)).ws);
  assert(world.stats().instances["chimecross#2"]===1);
  for(const s of socks)s.close();
  const end=Date.now()+3000;while(Date.now()<end&&world.stats().connections>0)await new Promise(r=>setTimeout(r,20));
  const inst=world.stats().instances;
  assert.equal(inst["chimecross#2"],undefined);assert.equal(inst["chimecross#1"],0);
 }finally{for(const s of socks)s.terminate();await world.close();server.close()}
});

test("total capacity still rejects extra connections",async()=>{
 const {world,server,url}=await boot({instanceCap:2,maxTotal:2});
 const socks=[];
 try{
  socks.push((await join(url,"Amy")).ws);socks.push((await join(url,"Bob")).ws);
  await assert.rejects(()=>open(url));
 }finally{for(const s of socks)s.terminate();await world.close();server.close()}
});
