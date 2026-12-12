"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const fs=require("node:fs"),path=require("node:path");
const {PROTOCOL,decide,port}=require("../underroot_travel_candidate");
const graph=require("../content/underroot_routes_candidate.json");
const req=(target,revision=3)=>({type:"underroot_travel",target,revision});
const peer=(region,side,more={})=>({authenticated:true,characterId:"char-A",instanceId:"instance-A",protocol:PROTOCOL,charter:true,memory:["boot","accord_ledger","memorial_register","annex_index"],revision:3,alive:true,inCombat:false,region,position:port(region,side),...more});
test("candidate graph agrees with native route constants",()=>{
 const src=fs.readFileSync(path.join(__dirname,"../../../scripts/underroot/routes.gd"),"utf8");
 const read=k=>src.match(new RegExp("const "+k+":=(.*)"))[1];
 a.deepEqual(JSON.parse(read("IDS")),Object.keys(graph.centers));
 a.deepEqual(JSON.parse(read("LINKS")),graph.links);
 for(const [id,coords] of Object.entries(graph.centers)){a.ok(read("CENTERS").includes('"'+id+'":Vector3('+coords[0]+',0,'+coords[1]+')'))}
 for(const [id,coords] of Object.entries(graph.ports)){a.ok(read("PORTS").includes('"'+id+'":Vector3('+coords[0]+',0,'+coords[1]+')'))}
});
test("every internal edge and return uses server-owned spawn and revision",()=>{
 for(const [source,links] of Object.entries(graph.links))for(const [side,target] of Object.entries(links)){
  if(!graph.centers[target])continue;
  const original=peer(source,side),before=structuredClone(original);
  const result=decide(original,req(target));a.equal(result.ok,true,source+" "+target);
  a.equal(result.region,target);a.equal(result.revision,4);a.deepEqual(original,before);
  const back=decide({...original,region:target,position:result.position,revision:result.revision},req(source,4));
  a.equal(back.ok,true);a.deepEqual(back.position,original.position);a.equal(back.revision,5);
 }
});
test("locked, spoofed, stale, combat, malformed and external requests fail closed",()=>{
 const src="underroot_archive",dst="underroot_annex",s=peer(src,"east");
 for(const [over,request,code] of [
  [{authenticated:false},req(dst),"unauthorized"],[{protocol:"old"},req(dst),"unauthorized"],
  [{charter:false},req(dst),"locked_destination"],[{memory:[]},req(dst),"locked_destination"],
  [{memory:["boot","boot"]},req(dst),"locked_destination"],[{memory:["boot","unknown"]},req(dst),"locked_destination"],
  [{alive:false},req(dst),"unavailable"],[{inCombat:true},req(dst),"unavailable"],
  [{position:{x:Infinity,z:0}},req(dst),"unavailable"],[{position:{x:0,z:0}},req(dst),"out_of_range"],
  [{},req(dst,2),"stale_revision"],[{},req(dst,4),"stale_revision"],
  [{},{...req(dst),x:1050,z:400},"invalid_request"],[{},{...req(dst),instanceId:"other"},"invalid_request"],
  [{},{...req(dst),memory:["boot"]},"invalid_request"],[{},req("__proto__"),"locked_destination"],
  [{},req("underroot_landing"),"not_adjacent"],[{},req("lebellia_trade"),"locked_destination"],
  [{},{...req(dst),revision:NaN},"invalid_request"],[{},null,"invalid_request"]
 ])a.deepEqual(decide({...s,...over},request),{ok:false,code});
 const v=peer("underroot_annex","east",{memory:["boot"]});a.equal(decide(v,req("underroot_vault")).code,"locked_destination");
});
test("two independent synthetic peers, replay and instance identity",()=>{
 const A=peer("underroot_archive","east"),B=peer("underroot_archive","east",{characterId:"char-B",instanceId:"instance-B",memory:[]});
 const moved=decide(A,req("underroot_annex"));a.equal(moved.ok,true);a.equal(moved.instanceId,A.instanceId);a.equal(moved.characterId,A.characterId);
 a.equal(decide(B,req("underroot_annex")).ok,false);
 const next={...A,region:moved.region,position:moved.position,revision:moved.revision};
 a.equal(decide(next,req("underroot_archive")).code,"stale_revision");
 a.equal(decide(next,req("underroot_archive",4)).ok,true);
 a.equal(B.revision,3);a.equal(B.region,"underroot_archive");
});

test("loopback sockets: separate authoritative sessions, stale replay and reconnect",async()=>{
 const http=require("node:http"),{WebSocket,WebSocketServer}=require("ws");
 const states=new Map([
  ["A",peer("underroot_archive","east")],
  ["B",peer("underroot_archive","east",{characterId:"char-B",instanceId:"instance-B",memory:[]})]
 ]);
 // Synthetic test identities assigned by this isolated harness, not authentication.
 const server=http.createServer(),wss=new WebSocketServer({server,maxPayload:4096});
 wss.on("connection",(socket,request)=>{
  const ticket=request.url.slice(1);
  if(!states.has(ticket)){socket.close(1008);return}
  socket.on("message",raw=>{
   let msg;try{msg=JSON.parse(String(raw))}catch{socket.send(JSON.stringify({ok:false,code:"invalid_json"}));return}
   const state=states.get(ticket),result=decide(state,msg);
   // This is synchronous in-memory application, not durable production persistence.
   if(result.ok)states.set(ticket,{...state,...result});
   socket.send(JSON.stringify(result));
  });
 });
 await new Promise(r=>server.listen(0,"127.0.0.1",r));
 const sockets=[];
 async function connect(ticket){
  const ws=new WebSocket("ws://127.0.0.1:"+server.address().port+"/"+ticket);sockets.push(ws);
  await new Promise((r,j)=>{ws.once("open",r);ws.once("error",j)});return ws;
 }
 function send(ws,msg){return new Promise((resolve,reject)=>{
  const timer=setTimeout(()=>reject(Error("response timeout")),2000);
  ws.once("message",data=>{clearTimeout(timer);resolve(JSON.parse(String(data)))});
  ws.send(JSON.stringify(msg));
 })}
 try{
  const A=await connect("A"),B=await connect("B");
  const [moved,denied]=await Promise.all([send(A,req("underroot_annex")),send(B,req("underroot_annex"))]);
  a.equal(moved.ok,true);a.equal(denied.code,"locked_destination");
  a.equal(moved.instanceId,"instance-A");a.equal(states.get("B").revision,3);
  a.equal((await send(A,{...req("underroot_archive",4),characterId:"char-B"})).code,"invalid_request");
  a.equal((await send(A,req("underroot_archive",3))).code,"stale_revision");
  await new Promise(r=>{A.once("close",r);A.close()});
  const again=await connect("A");
  const returned=await send(again,req("underroot_archive",4));
  a.equal(returned.ok,true);a.equal(returned.revision,5);a.deepEqual(returned.position,port("underroot_archive","east"));
  a.equal(states.get("B").region,"underroot_archive");a.equal(states.get("B").instanceId,"instance-B");
 }finally{
  for(const ws of sockets)ws.terminate();
  await new Promise(r=>wss.close(r));await new Promise(r=>server.close(r));
 }
});

test("authored collision export agrees with every portal and rejects unsupported or blocked positions",()=>{
 const {clearArrival}=require("../underroot_travel_candidate");
 const c=require("../content/underroot_collision_candidate.json");
 a.equal(clearArrival("__proto__",{x:0,z:0}),false);a.equal(c.schema,1);a.deepEqual(Object.keys(c.regions).sort(),Object.keys(graph.centers).sort());
 let boxes=0;
 for(const [id,r] of Object.entries(c.regions)){
  boxes+=r.boxes.length;
  a.deepEqual(r.center,[graph.centers[id][0],0,graph.centers[id][1]]);
  a.deepEqual(Object.keys(r.ports).sort(),Object.keys(graph.links[id]).sort());
  for(const [side,p] of Object.entries(r.ports)){
   const at=port(id,side);
   a.deepEqual(p.position,[at.x,0,at.z]);a.equal(p.target,graph.links[id][side]);a.equal(p.capsule_clear,true);
   a.equal(clearArrival(id,at),true,id+" "+side);
  }
  a.equal(clearArrival(id,{x:0,z:0}),false);
  a.equal(clearArrival(id,{x:NaN,z:0}),false);
  for(const b of r.boxes.filter(b=>b.max[1]>.1&&b.min[1]<1.1)){
   a.equal(clearArrival(id,{x:(b.min[0]+b.max[0])/2,z:(b.min[2]+b.max[2])/2}),false);
  }
 }
 a.equal(boxes,75);
});
