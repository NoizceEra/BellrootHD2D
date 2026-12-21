"use strict";
// Title/away nameplate events are AOI-gated: only viewers who can see
// the actor (presence visible set, enter 28u / exit 34u) get the live
// update. Far viewers are seeded by the player_join summary (which
// carries title+away) when they gain visibility, so nothing is lost
// and a toggle no longer fans out to the whole instance.
const {test}=require("node:test"),assert=require("node:assert/strict");
const {createWorldSocial,TITLE_COOLDOWN_MS,AWAY_COOLDOWN_MS}=require("../world_social");
function setup(){
 let now=100000;const seen=[];
 const mk=(id,name,extra={})=>({id,name,joined:true,x:0,z:0,classId:"bellstaff",
  inst:{map:"chimecross"},accountId:"acct-"+id,visible:new Set(),...extra});
 const alice=mk("a","Alice",{trialProgress:{level:12}});
 const bob=mk("b","Bob",{x:5});            // near, sees Alice
 const cara=mk("c","Cara",{x:200});        // far, cannot see Alice
 const dan=mk("d","Dan",{x:32});          // hysteresis band, still sees her
 const erin=mk("e","Erin",{x:5});         // near but AOI has not admitted her
 bob.visible.add("a");dan.visible.add("a");
 const all=[alice,bob,cara,dan,erin];
 const peers=new Map(all.map(p=>[{},p]));
 const wsOf=p=>[...peers.keys()][all.indexOf(p)];
 const near=(a,b,r)=>Math.hypot(a.x-b.x,a.z-b.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,
  everyone:peers,near,clock:()=>now,lfgBoard:new Map()});
 return {alice,bob,cara,dan,erin,social,seen,wsOf,advance:ms=>{now+=ms},
  events:(type)=>seen.filter(e=>e.msg.type===type),
  recipients:(type)=>seen.filter(e=>e.msg.type===type)
   .map(e=>all[[...peers.keys()].indexOf(e.ws)].id).sort()};
}
test("title_event reaches only AOI-visible viewers, not the whole instance",()=>{
 const s=setup();
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"title",action:"set",title:"bell_friend"});
 assert.deepEqual(s.recipients("title_event"),["b","d"],
  "near-visible and hysteresis-band viewers only; far Cara and unadmitted Erin skipped");
 assert.deepEqual(s.events("title_event")[0].msg,
  {type:"title_event",id:"a",name:"Alice",title:"Bell Friend"});
 s.advance(TITLE_COOLDOWN_MS);
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"title",action:"clear"});
 assert.deepEqual(s.recipients("title_event"),["b","b","d","d"],
  "clear is gated the same way");
 assert.equal(s.events("title_event").at(-1).msg.title,"");
});
test("away_event reaches only AOI-visible viewers; mute still wins",()=>{
 const s=setup();s.bob.muted=new Set(["a"]); // Bob muted Alice
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"away",action:"set",note:"tea"});
 assert.deepEqual(s.recipients("away_event"),["d"],
  "muted Bob, far Cara and unadmitted Erin all skipped");
 assert.deepEqual(s.events("away_event")[0].msg,
  {type:"away_event",id:"a",name:"Alice",away:true});
 s.advance(AWAY_COOLDOWN_MS);
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"away",action:"clear"});
 assert.deepEqual(s.recipients("away_event"),["d","d"]);
 assert.equal(s.events("away_event").at(-1).msg.away,false);
});
test("viewer gaining visibility later is seeded by summary state, not the event",()=>{
 const s=setup();
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"title",action:"set",title:"bell_friend"});
 s.social.handle(s.wsOf(s.alice),s.alice,{type:"away",action:"set",note:"tea"});
 assert(!s.recipients("title_event").includes("c"));
 // Cara walks into range: presence sends player_join with summary()
 // carrying titleLabel/awayState; the stored state must be current.
 assert.equal(s.alice.titleId,"bell_friend");
 assert.equal(s.alice.awayMessage,"tea");
 // /who (server-wide surface) still shows both at any distance.
 s.advance(3000);
 s.social.handle(s.wsOf(s.cara),s.cara,{type:"who"});
 const row=s.seen.filter(e=>e.msg.type==="who").at(-1).msg.players.find(p=>p.id==="a");
 assert.equal(row.title,"Bell Friend");assert.equal(row.away,true);
});
test("harness peers without visible sets fall back to AOI exit radius",()=>{
 let now=100000;const seen=[];
 const mk=(id,name,x)=>({id,name,joined:true,x,z:0,classId:"bellstaff",
  inst:{map:"chimecross"},accountId:"acct-"+id});
 const alice=mk("a","Alice",0),bob=mk("b","Bob",30),cara=mk("c","Cara",40);
 const all=[alice,bob,cara];const peers=new Map(all.map(p=>[{},p]));
 const near=(a,b,r)=>Math.hypot(a.x-b.x,a.z-b.z)<=r;
 const social=createWorldSocial({send:(ws,msg)=>seen.push({ws,msg}),peers,
  everyone:peers,near,clock:()=>now,lfgBoard:new Map()});
 social.handle([...peers.keys()][0],alice,{type:"away",action:"set",note:"tea"});
 const got=seen.filter(e=>e.msg.type==="away_event")
  .map(e=>all[[...peers.keys()].indexOf(e.ws)].id);
 assert.deepEqual(got,["b"],"30u inside exit radius hears it, 40u does not");
});

test("join summary seeds title/away for a viewer arriving after the change",async()=>{
 const {WebSocket}=require("ws");const {createApp}=require("../index");
 const was=process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
 const oldOrigins=process.env.BELLROOT_ALLOWED_ORIGINS;
 process.env.BELLROOT_PUBLIC_WORLD_ENABLED="true";
 process.env.BELLROOT_ALLOWED_ORIGINS="https://www.bellroot.fun";
 let app,a,b;
 const connect=url=>new Promise((resolve,reject)=>{
  const ws=new WebSocket(url,{origin:"https://www.bellroot.fun"});
  ws.once("open",()=>resolve(ws));ws.once("error",reject);});
 const inbox=ws=>{const messages=[];
  ws.on("message",data=>{try{messages.push(JSON.parse(String(data)))}catch{}});
  return async(pred,timeout=2500)=>{const start=Date.now();
   while(Date.now()-start<timeout){const item=messages.find(pred);
    if(item)return item;await new Promise(r=>setTimeout(r,15));}
   throw Error("Timed out waiting for "+JSON.stringify(messages.slice(-5)));};};
 try{
  app=createApp({host:"127.0.0.1",port:0});
  const addr=await app.start(),url="ws://127.0.0.1:"+addr.port+"/world";
  a=await connect(url);const wa=inbox(a);
  a.send(JSON.stringify({type:"join",name:"Moss_01",class_id:"bellstaff"}));
  const initial=await wa(m=>m.type==="welcome");
  a.send(JSON.stringify({type:"title",action:"set",title:"sprout"}));
  await wa(m=>m.type==="title"&&m.title==="Sprout");
  a.send(JSON.stringify({type:"away",action:"set",note:"tea"}));
  await wa(m=>m.type==="away"&&m.away===true);
  b=await connect(url);const wb=inbox(b);
  b.send(JSON.stringify({type:"join",name:"Fern_02",class_id:"bow"}));
  const joined=await wb(m=>m.type==="welcome");
  const row=joined.players.find(p=>p.id===initial.id);
  assert.equal(row.title,"Sprout","welcome summary carries current title");
  assert.equal(row.away,true,"welcome summary carries current away flag");
 }finally{
  if(a)a.terminate();if(b)b.terminate();
  if(app)await app.close();
  if(was===undefined)delete process.env.BELLROOT_PUBLIC_WORLD_ENABLED;
  else process.env.BELLROOT_PUBLIC_WORLD_ENABLED=was;
  if(oldOrigins===undefined)delete process.env.BELLROOT_ALLOWED_ORIGINS;
  else process.env.BELLROOT_ALLOWED_ORIGINS=oldOrigins;
 }
});
