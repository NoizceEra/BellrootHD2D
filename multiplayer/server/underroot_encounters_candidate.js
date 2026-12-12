"use strict";
// Private server encounter simulation. Only trusted, committed position snapshots
// may be supplied by the caller. Session combat only; no persistent payout ledger.
const {clearArrival}=require("./underroot_travel_candidate");
const {centers}=require("./content/underroot_routes_candidate.json");
const {createVitals}=require("./world_combat_vitals");
const {createHash}=require("node:crypto");
const ROSTER=Object.freeze({
 underroot_lumenwater:Object.freeze([
  ["bonewatch",-9,4,1.8,6,{shape:"line",length:4.4,width:1.25,delay:.95,cd:4.8,mult:1.35}],
  ["root_husk",9,4,1.8,6,{shape:"disc",radius:1.8,delay:1.35,cd:5.8,mult:1.55}],
  ["sporeling",-14,-3,2.2,5,{shape:"disc",radius:1.25,delay:1.05,cd:4.2,mult:1.05}],
  ["root_crawler",14,-4,1.35,8,{shape:"line",length:5.4,width:.85,delay:1.15,cd:5.2,mult:1.3}],
  ["lantern_moth",2,8,2,6,{shape:"ring",inner:1.55,radius:3,delay:1.4,cd:5.8,mult:1.2}]]),
 underroot_archive:Object.freeze([
  ["brass_revenant",8,-3,1.8,10,{shape:"ring",inner:1,radius:3.2,delay:1.25,cd:5.4,mult:1.4}]])
});
for(const rows of Object.values(ROSTER))for(const r of rows){Object.freeze(r[5]);Object.freeze(r)}
const HP=Object.freeze({bonewatch:48,root_husk:48,sporeling:30,root_crawler:60,lantern_moth:38,brass_revenant:80});
const BASE=Object.freeze({bellstaff:Object.freeze([6,12,700]),bow:Object.freeze([7,10,650]),blades:Object.freeze([2.5,15,500]),hammer:Object.freeze([2.6,19,900]),windhook:Object.freeze([4,13,650])});
const dist=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
const point=(x,z)=>({x,z});
const finite=p=>p&&Number.isFinite(p.x)&&Number.isFinite(p.z);
const clone=p=>point(p.x,p.z);
const token=s=>typeof s==="string"&&s.length>0&&s.length<=128;
function contains(spec,o,axis,p){
 if(!finite(o)||!finite(axis)||!finite(p))return false;
 const x=p.x-o.x,z=p.z-o.z,d=Math.hypot(x,z);
 if(spec.shape==="ring")return d>=spec.inner&&d<=spec.radius;
 if(spec.shape==="disc")return d<=spec.radius;
 if(spec.shape!=="line")return false;
 const len=Math.hypot(axis.x,axis.z);
 const ax=len>0?axis.x/len:0,az=len>0?axis.z/len:1;
 return Math.abs(x*ax+z*az)<=spec.length/2&&Math.abs(x*-az+z*ax)<=spec.width/2;
}
function createEncounters(region,instance){
 if(!Object.hasOwn(ROSTER,region)||!token(instance))throw Error("unsupported encounter scope");
 const [cx,cz]=centers[region];
 const foes=ROSTER[region].map(([id,x,z,speed,damage,spec])=>{
  const home=point(cx+x,cz+z);
  if(!clearArrival(region,home))throw Error("invalid authored spawn "+id);
  return {id,home,pos:clone(home),hp:HP[id],speed,damage,spec,next:0,tell:null,contributions:new Map()};
 });
 let elapsed=0,seq=0;
 function step(ms,committed){
  if(!Number.isFinite(ms)||ms<=0||!Array.isArray(committed))return [];
  // Fixed cap prevents time skips and uncontrolled catch-up after a stall.
  const dt=Math.min(ms,100)/1000;elapsed+=dt;
  const seen=new Set();
  const actors=committed.filter(a=>a&&a.alive===true&&a.region===region&&a.instance===instance&&token(a.id)&&finite(a)&&clearArrival(region,a)&&!seen.has(a.id)&&seen.add(a.id)).slice(0,30);
  const events=[];
  for(const foe of foes){
   if(foe.hp===0)continue;
   if(foe.tell){
    if(!actors.length){foe.tell=null;continue}
    if(elapsed+1e-9<foe.tell.until)continue;
    const tell=foe.tell;foe.tell=null;
    if(dist(foe.pos,foe.home)>13||dist(foe.pos,tell.source)>4)continue;
    const targets=actors.filter(a=>contains(foe.spec,tell.origin,tell.axis,a)).map(a=>a.id);
    events.push({kind:"resolve",id:foe.id,cast: tell.cast,targets,damage:foe.damage*foe.spec.mult});
    continue;
   }
   const near=actors.filter(a=>dist(a,foe.pos)<=5&&dist(a,foe.home)<=13).sort((a,b)=>dist(a,foe.pos)-dist(b,foe.pos)||a.id.localeCompare(b.id))[0];
   if(near&&dist(near,foe.pos)<4&&elapsed>=foe.next){
    const source=clone(foe.pos),origin=foe.spec.shape==="ring"?clone(source):clone(near);
    const axis=point(near.x-source.x,near.z-source.z);
    foe.next=elapsed+foe.spec.cd;
    foe.tell={source,origin,axis,until:elapsed+foe.spec.delay,cast:++seq};
    events.push({kind:"tell",id:foe.id,cast:seq,origin:clone(origin),axis:clone(axis),spec:{...foe.spec}});
    continue;
   }
   const goal=near||foe.home,d=dist(goal,foe.pos);
   if(d>(near?.id?1:.05)){
    const n=Math.min(d,foe.speed*dt);
    const next=point(foe.pos.x+(goal.x-foe.pos.x)*n/d,foe.pos.z+(goal.z-foe.pos.z)*n/d);
    if(dist(next,foe.home)<=13&&clearArrival(region,next))foe.pos=next;
   }
  }
  return events;
 }
 function snapshot(){return foes.map(f=>({id:f.id,x:f.pos.x,z:f.pos.z,hp:f.hp,max_hp:HP[f.id],windup:f.tell?{cast:f.tell.cast,origin:clone(f.tell.origin),axis:clone(f.tell.axis),remaining:Math.max(0,f.tell.until-elapsed)}:null}))}
 function attack(actor,id,kit,contributor=null){
  const rule=BASE[kit],foe=foes.find(f=>f.id===id);
  if(!Object.hasOwn(BASE,kit)||!foe||!foe.hp||!finite(actor)||!clearArrival(region,actor))return {ok:false,code:"invalid_target"};
  const distance=dist(actor,foe.pos);
  if(distance>rule[0])return {ok:false,code:"out_of_range"};
  const n=Math.max(1,Math.ceil(distance/.25));
  for(let i=1;i<n;i++)if(!clearArrival(region,point(actor.x+(foe.pos.x-actor.x)*i/n,actor.z+(foe.pos.z-actor.z)*i/n)))return {ok:false,code:"blocked_target"};
  if(contributor!==null&&(!token(contributor)||(!foe.contributions.has(contributor)&&foe.contributions.size>=30)))return {ok:false,code:"encounter_capacity"};
  const dealt=Math.min(foe.hp,rule[1]);
  foe.hp-=dealt;
  if(contributor!==null)foe.contributions.set(contributor,(foe.contributions.get(contributor)||0)+dealt);
  if(foe.hp===0)foe.tell=null;
  return {ok:true,target:id,hp:foe.hp,max_hp:HP[id],defeated:foe.hp===0};
 }
 function contribution(id,identity){
  const f=foes.find(foe=>foe.id===id);
  return f&&f.contributions.has(identity)?{damage:f.contributions.get(identity),max_hp:HP[id],defeated:f.hp===0}:null;
 }
 return Object.freeze({step,snapshot,attack,contribution});
}
// Optional private transport integration: consume only snapshots accepted by
// the existing authenticated candidate controller. This emits authoritative
// encounter events and ephemeral server-owned vitals for QA; no persistent rewards.
function createEncounterPresence({clock=()=>0}={}){
 const peers=new Map(),worlds=new Map(),attacks=new Map(),vitals=createVitals(clock);let last=clock();
 const identity=(peer,instance)=>({id:createHash("sha256").update(JSON.stringify([peer.accountId,peer.characterId,instance])).digest("hex")});
 const readVitals=(peer,instance)=>vitals.snapshot(identity(peer,instance));
 function forget(peer){peers.delete(peer)}
 function commit(peer,snap,current,send){
  if(!peer.underrootExclusive||!current()||!snap?.ok||snap.characterId!==peer.characterId||!token(peer.id)||!token(snap.instanceId)||!Object.hasOwn(ROSTER,snap.region)||!clearArrival(snap.region,snap.position)||!Number.isSafeInteger(snap.revision)||snap.revision<0){forget(peer);return}
  const previous=peers.get(peer);
  if(previous&&previous.epoch===peer.selectionEpoch&&previous.revision>snap.revision)return;
  // One active socket per authenticated character/scope, and a hard group cap.
  for(const [other,row] of peers)if(other!==peer&&(!row.current()||(other.accountId===peer.accountId&&row.character===peer.characterId)))forget(other);
  const count=[...peers.values()].filter(row=>row.peer!==peer&&row.region===snap.region&&row.instance===snap.instanceId).length;
  if(count>=30||(!previous&&peers.size>=120)){forget(peer);return;}
  peers.set(peer,{peer,epoch:peer.selectionEpoch,character:peer.characterId,revision:snap.revision,region:snap.region,instance:snap.instanceId,x:snap.position.x,z:snap.position.z,current,send,healthKey:previous?.region===snap.region&&previous?.instance===snap.instanceId&&previous?.character===peer.characterId&&previous?.epoch===peer.selectionEpoch?previous.healthKey:undefined});
 }
 function attack(peer,snap,target){
  const e=peers.get(peer),kit=peer.classId;
  if(!e||!e.current()||e.epoch!==peer.selectionEpoch||e.character!==peer.characterId||e.region!==snap.region||e.instance!==snap.instanceId||e.revision!==snap.revision||!Object.hasOwn(BASE,kit)||readVitals(peer,snap.instanceId).downed)return {ok:false,code:"invalid_target"};
  const sim=worlds.get(JSON.stringify([e.region,e.instance]));
  if(!sim)return {ok:false,code:"encounter_not_ready"};
  const id=identity(peer,e.instance).id,now=clock(),rule=BASE[kit];
  if((attacks.get(id)||0)>now)return {ok:false,code:"attack_cooldown"};
  // Trust the committed DB snapshot, never client position/damage/kit.
  const out=sim.attack(snap.position,target,kit,id);
  if(out.ok){attacks.set(id,now+rule[2]);return {...out,contribution:sim.contribution(target,id)};}
  return out;
 }
 function tick(){
  const now=clock(),ms=now-last;if(!Number.isFinite(ms)||ms<50)return;last=now;
  const groups=new Map();
  for(const [peer,e] of peers){
   if(!e.current()||peer.selectionEpoch!==e.epoch||peer.characterId!==e.character||!peer.underrootExclusive){forget(peer);continue}
   const key=JSON.stringify([e.region,e.instance]);
   if(!groups.has(key))groups.set(key,[]);
   groups.get(key).push(e);
  }
  for(const key of worlds.keys())if(!groups.has(key))worlds.delete(key);
  for(const [key,group] of groups){
   if(!worlds.has(key))worlds.set(key,createEncounters(group[0].region,group[0].instance));
   const sim=worlds.get(key),active=group.slice(0,30),actors=active.map(e=>({id:e.peer.id,alive:!readVitals(e.peer,e.instance).downed,region:e.region,instance:e.instance,x:e.x,z:e.z}));
   const events=sim.step(ms,actors),foes=sim.snapshot();
   // Resolve damage on the server exactly once per emitted cast. Clients only
   // receive a read-only view. This is session-local, not a saved reward ledger.
   for(const event of events)if(event.kind==="resolve"){
    const victims=new Set(event.targets);
    for(const e of active)if(victims.delete(e.peer.id))vitals.damage(identity(e.peer,e.instance),Math.round(event.damage));
   }
   const packet={type:"underroot_encounters",region:group[0].region,instance:group[0].instance,foes,events};
   for(const e of group)try{
    e.send(packet);
    const health=readVitals(e.peer,e.instance), healthKey=JSON.stringify(health);
    if(e.healthKey!==healthKey){e.healthKey=healthKey;e.send({type:"underroot_encounter_vitals",region:e.region,instance:e.instance,...health})}
   }catch{forget(e.peer)}
  }
  vitals.prune(new Set([...peers.values()].map(e=>identity(e.peer,e.instance).id)));
  for(const [id,until] of attacks)if(until<=now)attacks.delete(id);
 }
 return Object.freeze({commit,forget,tick,readVitals,attack});
}
module.exports={ROSTER,contains,createEncounters,createEncounterPresence};
