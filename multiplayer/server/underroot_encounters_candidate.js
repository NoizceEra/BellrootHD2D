"use strict";
// Private server encounter simulation. Only trusted, committed position snapshots
// may be supplied by the caller. No client request, HP, payout or persistent ledger.
const {clearArrival}=require("./underroot_travel_candidate");
const {centers}=require("./content/underroot_routes_candidate.json");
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
  return {id,home,pos:clone(home),speed,damage,spec,next:0,tell:null};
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
 function snapshot(){return foes.map(f=>({id:f.id,x:f.pos.x,z:f.pos.z,windup:f.tell?{cast:f.tell.cast,origin:clone(f.tell.origin),axis:clone(f.tell.axis),remaining:Math.max(0,f.tell.until-elapsed)}:null}))}
 return Object.freeze({step,snapshot});
}
module.exports={ROSTER,contains,createEncounters};
