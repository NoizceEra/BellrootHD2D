"use strict";
const {test}=require("node:test"),a=require("node:assert/strict");
const {ROSTER,contains,createEncounters}=require("../underroot_encounters_candidate");
const {clearArrival}=require("../underroot_travel_candidate");
const {centers}=require("../content/underroot_routes_candidate.json");
const fs=require("node:fs"),path=require("node:path");
const region="underroot_lumenwater",instance="fixture";
const actor=(x,z,extra={})=>({id:"a",alive:true,region,instance,x,z,...extra});
const steps=(e,n,actors)=>Array.from({length:n},()=>e.step(100,actors)).flat();
test("six authored spawns, immutable server parameters and native parity",()=>{
 const source=fs.readFileSync(path.join(__dirname,"../../../scripts/underroot/attack_patterns.gd"),"utf8");
 let count=0;
 for(const [r,rows] of Object.entries(ROSTER)){
  const e=createEncounters(r,instance);
  a.equal(e.snapshot().length,rows.length);
  for(const [id,x,z,speed,damage,spec] of rows){
   count++;
   const line=source.split("\n").find(s=>s.includes('"'+id+'":return'));
   a.ok(line,id);
   const native=JSON.parse(line.slice(line.indexOf("{")).trim().replace(/:(\.)/g,":0."));
   for(const [key,value] of Object.entries(spec))a.equal(native[key],value,id+" "+key);
   a.ok(clearArrival(r,{x:centers[r][0]+x,z:centers[r][1]+z}));
   a.ok(speed>0&&damage>0&&spec.delay<spec.cd&&Object.isFrozen(spec));
  }
 }
 a.equal(count,6);
});
test("ring begins at creature, commits frozen tell and hits only band at resolution",()=>{
 const e=createEncounters(region,instance),p=actor(754,408);
 const tell=e.step(100,[p]).find(x=>x.id==="lantern_moth");
 a.equal(tell.kind,"tell");a.deepEqual(tell.origin,{x:752,z:408});
 a.ok(!contains(tell.spec,tell.origin,tell.axis,tell.origin));
 a.ok(contains(tell.spec,tell.origin,tell.axis,p));
 const hits=steps(e,15,[p,actor(752,408,{id:"center"}),actor(756,408,{id:"outside"}),actor(754,408,{id:"wrong",instance:"other"})]).filter(x=>x.id==="lantern_moth"&&x.kind==="resolve");
 a.equal(hits.length,1);a.deepEqual(hits[0].targets,["a"]);a.ok(Math.abs(hits[0].damage-7.2)<1e-9);
 a.equal(steps(e,20,[p]).filter(x=>x.id==="lantern_moth"&&x.kind==="tell").length,0);
});
test("all shapes have counter and inclusive geometry boundaries",()=>{
 const o={x:0,z:0},axis={x:0,z:1};
 for(const row of Object.values(ROSTER).flat()){
  const s=row[5],inside=s.shape==="ring"?{x:(s.inner+s.radius)/2,z:0}:o;
  a.ok(contains(s,o,axis,inside),row[0]);
  a.ok(!contains(s,o,axis,{x:20,z:20}),row[0]);
 }
});
test("invalid, dead, duplicate and other region actors cannot influence encounter",()=>{
 const e=createEncounters(region,instance);
 const bad=[actor(754,408,{alive:false}),actor(754,408,{region:"underroot_archive"}),actor(754,408,{instance:"other"}),actor(NaN,408),actor(10000,408)];
 a.deepEqual(steps(e,25,bad),[]);
 const p=actor(754,408);e.step(100,[p,p]);
 const hit=steps(e,15,[p,p]).find(x=>x.id==="lantern_moth"&&x.kind==="resolve");a.deepEqual(hit.targets,["a"]);
});
test("bounded time, scope isolation and cancel on empty region",()=>{
 const e=createEncounters(region,instance),other=createEncounters(region,"other");
 const p=actor(754,408);e.step(100,[p]);
 a.equal(e.step(100000,[p]).filter(x=>x.kind==="resolve").length,0);
 a.deepEqual(steps(other,20,[p]),[]);
 a.deepEqual(e.step(100,[]).filter(x=>x.kind==="resolve"),[]);
 a.equal(e.snapshot().find(x=>x.id==="lantern_moth").windup,null);
 a.deepEqual(steps(e,30,[]).filter(x=>x.kind==="resolve"),[]);
});
test("bounded movement never crosses authored collision or leash",()=>{
 const e=createEncounters(region,instance);
 for(let i=0;i<600;i++){
  e.step(100,[actor(752+(i%30)/10,405)]);
  for(const f of e.snapshot()){
   const row=ROSTER[region].find(r=>r[0]===f.id);
   a.ok(clearArrival(region,f));
   a.ok(Math.hypot(f.x-750-row[1],f.z-400-row[2])<=13.00001);
  }
 }
});

test("opt-in controller uses committed positions, filters disconnected peers and isolates instances",async()=>{
 const {createUnderrootCandidateController}=require("../underroot_presence_candidate");
 const {PROTOCOL}=require("../underroot_travel_candidate");
 let time=0;
 const rows=new Map(), packets=new Map();
 const p=(id,world,x=754,z=408)=>{
  const peer={id,accountId:id,characterId:id,selectionEpoch:1,underrootExclusive:true,underrootCandidate:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}},connected:true};
  rows.set(id,{ok:true,characterId:id,instanceId:world,region,position:{x,z},revision:0});
  packets.set(id,[]);
  return peer;
 };
 const one=p("one","first"),two=p("two","first",752,408),three=p("three","second");
 const adapter={snapshot:async(account)=>rows.get(account),step:async(account,character,instance,rev,dx,dz)=>{
  const row=rows.get(account);
  if(row.revision!==rev)return {ok:false,code:"stale_revision"};
  const next={...row,revision:rev+1,position:{x:row.position.x+dx,z:row.position.z+dz}};
  rows.set(account,next);return next;
 }};
 const c=createUnderrootCandidateController(adapter,{clock:()=>time,now:()=>time,encounters:true});
 const defaultController=createUnderrootCandidateController(adapter,{clock:()=>time,now:()=>time});
 const sendFor=peer=>msg=>packets.get(peer.id).push(msg);
 const snapshot={type:"underroot_snapshot",protocol:PROTOCOL};
 for(const peer of [one,two,three])a.ok((await c.handle(peer,snapshot,()=>peer.connected,sendFor(peer))).ok);
 const tick=(n=1)=>{for(let i=0;i<n;i++){time+=100;c.tick()}};
 tick();
 const encounters=peer=>packets.get(peer.id).filter(p=>p.type==="underroot_encounters");
 a.ok(encounters(one)[0].events.some(e=>e.id==="lantern_moth"&&e.kind==="tell"));
 a.ok(encounters(three)[0].events.some(e=>e.id==="lantern_moth"&&e.kind==="tell"));
 const moved=await c.handle(one,{type:"underroot_input",revision:0,seq:1,dx:-1,dz:0},()=>true,sendFor(one));
 a.ok(moved.ok);
 tick(15);
 const first=encounters(one).flatMap(p=>p.events).find(e=>e.id==="lantern_moth"&&e.kind==="resolve");
 const second=encounters(three).flatMap(p=>p.events).find(e=>e.id==="lantern_moth"&&e.kind==="resolve");
 a.deepEqual(first.targets,[]);a.deepEqual(second.targets,["three"]);
 a.ok(encounters(two).every(p=>p.instance==="first"));
 const before=encounters(two).length;two.connected=false;tick(2);a.equal(encounters(two).length,before);
 const defaultPackets=[];
 await defaultController.handle(one,snapshot,()=>true,p=>defaultPackets.push(p));time+=100;defaultController.tick();
 a.ok(defaultPackets.every(p=>p.type!=="underroot_encounters"));
});

test("server vitals apply each committed hit once, isolate characters and deny downed mutations",async()=>{
 const {createUnderrootCandidateController}=require("../underroot_presence_candidate");
 const {PROTOCOL}=require("../underroot_travel_candidate");
 let time=0,mutations=0;
 const snapshot={type:"underroot_snapshot",protocol:PROTOCOL};
 const make=(id)=>({id,accountId:"acct_"+id,characterId:"char_"+id,selectionEpoch:1,underrootExclusive:true,underrootCandidate:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}},connected:true});
 const p=make("hit"),safe=make("safe"),other=make("other");
 const row=(peer)=>({ok:true,characterId:peer.characterId,instanceId:peer===other?"separate":"shared",region,position:{x:peer===p?754:752,z:408},revision:0});
 const peers=[p,safe,other],packets=new Map(peers.map(e=>[e.id,[]]));
 const c=createUnderrootCandidateController({snapshot:async account=>row(peers.find(e=>e.accountId===account)),step:async()=>{mutations++;return {ok:false,code:"fixture"}}},{clock:()=>time,now:()=>time,encounters:true});
 for(const peer of peers)await c.handle(peer,snapshot,()=>peer.connected,x=>packets.get(peer.id).push(x));
 const tick=()=>{time+=100;c.tick()};
 const health=peer=>packets.get(peer.id).filter(x=>x.type==="underroot_encounter_vitals").at(-1);
 for(let i=0;i<16;i++)tick();
 a.equal(health(p).hp,93);a.equal(health(safe).hp,100);a.equal(health(other).hp,100);
 for(let i=0;i<1000&&!health(p).downed;i++)tick();
 a.equal(health(p).hp,0);a.ok(health(p).downed);
 const denied=await c.handle(p,{type:"underroot_input",revision:0,seq:1,dx:1,dz:0},()=>p.connected);
 a.equal(denied.code,"encounter_downed");a.equal(mutations,0);
 a.ok((await c.handle(p,snapshot,()=>p.connected,x=>packets.get(p.id).push(x))).ok);
 for(let i=0;i<201;i++)tick();
 a.ok(health(p).hp>0);
 a.equal(health(safe).hp,100);
});

test("authenticated base attacks use committed coordinates, kit rules, replay and cooldown",async()=>{
 const {createUnderrootCandidateController}=require("../underroot_presence_candidate");
 const {PROTOCOL}=require("../underroot_travel_candidate");
 let time=0;
 const peer={id:"s",accountId:"account",characterId:"character",classId:"bellstaff",selectionEpoch:1,underrootExclusive:true,underrootCandidate:true,underrootAuthExpiry:1000,inst:{dungeons:{locked:()=>false}}};
 const row={ok:true,characterId:peer.characterId,instanceId:"test",region,position:{x:752,z:408},revision:0};
 const c=createUnderrootCandidateController({snapshot:async()=>row},{clock:()=>time,now:()=>time,encounters:true});
 const send=()=>{},current=()=>true;
 await c.handle(peer,{type:"underroot_snapshot",protocol:PROTOCOL},current,send);
 time+=100;c.tick();
 const attack=(seq,target="lantern_moth",extra={})=>c.handle(peer,{type:"underroot_attack",revision:0,seq,target,...extra},current,send);
 a.equal((await attack(1,"lantern_moth",{damage:999})).code,"invalid_request");
 a.equal((await attack(1,"lantern_moth",{revision:99})).code,"stale_revision");
 a.equal((await attack(1,"bonewatch")).code,"out_of_range");
 a.equal((await attack(2)).hp,26);
 a.equal((await attack(2)).code,"stale_input");
 a.equal((await attack(3)).code,"attack_cooldown");
 time+=700;c.tick();a.equal((await attack(4)).hp,14);
 time+=700;c.tick();a.equal((await attack(5)).hp,2);
 time+=700;c.tick();const final=await attack(6);a.equal(final.hp,0);a.equal(final.defeated,true);
 time+=700;c.tick();a.equal((await attack(7)).code,"invalid_target");
 const disabled=createUnderrootCandidateController({snapshot:async()=>row},{clock:()=>time,now:()=>time});
 a.equal((await disabled.handle(peer,{type:"underroot_attack",revision:0,seq:8,target:"lantern_moth"},current,send)).code,"unauthorized");
});

test("two participants receive only their own capped session damage; duplicate defeat cannot add contribution",()=>{
 const e=createEncounters(region,instance),at={x:752,z:408};
 a.equal(e.attack(at,"lantern_moth","bellstaff","p1").hp,26);
 a.equal(e.attack(at,"lantern_moth","hammer","p2").hp,7);
 a.equal(e.attack(at,"lantern_moth","hammer","p2").hp,0);
 a.deepEqual(e.contribution("lantern_moth","p1"),{damage:12,max_hp:38,defeated:true});
 a.deepEqual(e.contribution("lantern_moth","p2"),{damage:26,max_hp:38,defeated:true});
 a.equal(e.contribution("lantern_moth","outsider"),null);
 a.equal(e.attack(at,"lantern_moth","hammer","p2").ok,false);
 a.equal(e.contribution("lantern_moth","p2").damage,26);
 a.equal(createEncounters(region,"other").contribution("lantern_moth","p1"),null);
});
test("31st peer cannot attack or receive scoped combat state; duplicate identity replaces previous socket",()=>{
 const {createEncounterPresence}=require("../underroot_encounters_candidate");
 let time=0;const c=createEncounterPresence({clock:()=>time});
 const make=i=>({id:"s"+i,accountId:"a"+i,characterId:"c"+i,classId:"bellstaff",selectionEpoch:1,underrootExclusive:true});
 const row=p=>({ok:true,characterId:p.characterId,instanceId:"shared",region,position:{x:752,z:408},revision:0});
 const peers=Array.from({length:31},(_,i)=>make(i)),packets=peers.map(()=>[]);
 peers.forEach((p,i)=>c.commit(p,row(p),()=>true,m=>packets[i].push(m)));
 time+=100;c.tick();
 a.ok(packets[0].length);a.equal(packets[30].length,0);
 a.equal(c.attack(peers[30],row(peers[30]),"lantern_moth").ok,false);
 const replacement={...peers[0],id:"replacement"};
 const received=[];c.commit(replacement,row(replacement),()=>true,m=>received.push(m));
 a.equal(c.attack(peers[0],row(peers[0]),"lantern_moth").ok,false);
 a.equal(c.attack(replacement,row(replacement),"lantern_moth").ok,true);
 time+=100;c.tick();a.ok(received.length);
});
