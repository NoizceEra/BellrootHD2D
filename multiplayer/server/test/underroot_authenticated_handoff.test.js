"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const http=require("node:http"),{WebSocket,WebSocketServer}=require("ws");
const {randomBytes}=require("node:crypto");
const {issueTicket,verifyTicket}=require("../alpha_auth");
const {CandidateTravelStore}=require("../underroot_travel_store_candidate");
const {PROTOCOL,port}=require("../underroot_travel_candidate");
const {mkdtempSync,rmSync}=require("node:fs"),{tmpdir}=require("node:os"),{join}=require("node:path");

test("signed fixture tickets, durable two-client handoff, reconnect and stale receipts",async()=>{
 const dir=mkdtempSync(join(tmpdir(),"underroot-handoff-")),file=join(dir,"travel.sqlite");
 const secret=randomBytes(32).toString("hex"),room="underroot-qa";
 const accounts=new Map(),sockets=[];
 const peer=(id,instance)=>({authenticated:true,characterId:id,instanceId:instance,protocol:PROTOCOL,charter:true,memory:["boot","accord_ledger","memorial_register","annex_index"],revision:0,alive:true,inCombat:false,region:"underroot_archive",position:port("underroot_archive","east")});
 let store=new CandidateTravelStore(file);
 const A=peer("char-A","instance-A"),B=peer("char-B","instance-B");
 store.seed(A);store.seed(B);
 function ticket(session,now=Date.now()){
  const t=issueTicket({room,ttlSeconds:60,now},secret);
  const claim=verifyTicket(t,room,secret,now);
  accounts.set(claim.jti,session);
  return t;
 }
 const ta=ticket(A),tb=ticket(B),expired=ticket(A,Date.now()-120000);
 const unbound=issueTicket({room,ttlSeconds:60},secret);
 const server=http.createServer(),wss=new WebSocketServer({noServer:true,maxPayload:4096});
 function identity(req){
  const header=req.headers.authorization||"";
  if(!header.startsWith("Bearer "))return null;
  const claim=verifyTicket(header.slice(7),room,secret);
  return claim&&accounts.get(claim.jti)||null;
 }
 server.on("upgrade",(req,socket,head)=>{
  if(!identity(req)){socket.end("HTTP/1.1 401 Unauthorized\r\nConnection: close\r\n\r\n");return}
  wss.handleUpgrade(req,socket,head,ws=>{
   ws.on("message",raw=>{
    const session=identity(req);
    if(!session){ws.close(1008);return}
    let msg;try{msg=JSON.parse(String(raw))}catch{ws.send(JSON.stringify({ok:false,code:"invalid_json"}));return}
    ws.send(JSON.stringify(store.handle(session,msg)));
   });
  });
 });
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const url="ws://127.0.0.1:"+server.address().port;
 function connect(t){
  return new Promise((r,j)=>{
   const ws=new WebSocket(url,{headers:{authorization:"Bearer "+t}});
   sockets.push(ws);ws.once("open",()=>r(ws));ws.once("error",j);
  });
 }
 function send(ws,msg){
  return new Promise((r,j)=>{
   const timer=setTimeout(()=>j(Error("response timeout")),2000);
   ws.once("message",raw=>{clearTimeout(timer);r(JSON.parse(String(raw)))});
   ws.send(JSON.stringify(msg));
  });
 }
 const req=(requestId,target="underroot_annex",revision=0)=>({type:"underroot_travel",target,revision,requestId});
 try{
  for(const t of ["invalid",expired,unbound,ta.slice(0,-5)+"AAAAA"])await a.rejects(connect(t),/401/);
  const wa=await connect(ta),wb=await connect(tb);
  const [ra,rb]=await Promise.all([send(wa,req("a1")),send(wb,req("b1"))]);
  a.equal(ra.ok,true);a.equal(rb.ok,true);a.equal(ra.instanceId,A.instanceId);a.equal(rb.instanceId,B.instanceId);
  a.equal((await send(wa,{...req("spoof","underroot_archive",1),characterId:B.characterId})).code,"invalid_request");
  a.equal((await send(wa,req("a1"))).replayed,true);
  await new Promise(r=>{wa.once("close",r);wa.close()});
  store.close();store=new CandidateTravelStore(file);
  const again=await connect(ta);
  a.equal((await send(again,req("a1"))).replayed,true);
  const back=await send(again,req("a2","underroot_archive",1));
  a.equal(back.ok,true);a.equal(back.revision,2);
  a.equal((await send(again,req("a1"))).code,"stale_revision");
  a.equal((await send(again,req("a3","underroot_annex",0))).code,"stale_revision");
  a.equal(store.read(A.characterId).region,"underroot_archive");
  a.equal(store.read(B.characterId).region,"underroot_annex");
  a.equal(store.read(B.characterId).revision,1);
 }finally{
  for(const ws of sockets)ws.terminate();
  await new Promise(r=>wss.close(r));await new Promise(r=>server.close(r));
  store.close();rmSync(dir,{recursive:true,force:true});
 }
});
