"use strict";
const {mapConfig,standable}=require("./world_movement");
const SKY_WARDEN=Object.freeze({id:"sky_warden",name:"Sky Warden",art:"wisp",map:"cloudgrove",home:{x:30,z:-197},hp:240,leash:5.5,speed:1.5});
const distance=(a,b)=>Math.hypot(a.x-b.x,a.z-b.z);
function createEnemyAI(config){
 const home={...config.home},pos={...home},cfg=mapConfig(config.map);
 if(!standable(cfg,home.x,home.z,.4))throw Error("Invalid enemy spawn");
 let mode="patrol",target=null,last=0,patrol=0;
 const stops=[{x:home.x-2,z:home.z},{x:home.x+2,z:home.z},{x:home.x,z:home.z+2},{x:home.x,z:home.z-2}].filter(p=>standable(cfg,p.x,p.z,.4));
 if(!stops.length)stops.push(home);
 function reset(){Object.assign(pos,home);mode="patrol";target=null;last=0;patrol=0}
 function tick(now,peers,contributors,isAlive,windup){
  const dt=last?Math.min(.2,Math.max(0,(now-last)/1000)):0;last=now;
  const before=mode+":"+target;
  const eligible=[...peers.values()].filter(p=>p.joined&&p.mode==="input_v1"&&(!p.accountId||p.characterId)&&isAlive(p)&&Number.isFinite(p.x)&&Number.isFinite(p.z)&&distance(home,p)<=config.leash&&contributors.has(p.id))
   .sort((a,b)=>((contributors.get(b.id).damage||0)+(contributors.get(b.id).support||0)*.5)-((contributors.get(a.id).damage||0)+(contributors.get(a.id).support||0)*.5)||a.id.localeCompare(b.id));
  const prey=eligible[0];
  target=prey?.id||null;mode=prey?"chase":contributors.size?"return":"patrol";
  if(windup){mode="casting";return before!==mode+":"+target}
  let destination=prey|| (contributors.size?home:stops[patrol]);
  if(!prey&&!contributors.size&&distance(pos,destination)<.2){patrol=(patrol+1)%stops.length;destination=stops[patrol]}
  const d=distance(pos,destination),step=Math.min(config.speed*dt,Math.max(0,d-(prey?(config.pattern==="caster"?2.7:1.8):0)));
  let moved=false;
  if(step>0&&d>0){
   const x=pos.x+(destination.x-pos.x)*step/d,z=pos.z+(destination.z-pos.z)*step/d;
   for(const candidate of [{x,z},{x,z:pos.z},{x:pos.x,z}]){
    if(distance(pos,candidate)<.001)continue;
    if(distance(home,candidate)<=config.leash&&standable(cfg,candidate.x,candidate.z,.4)){Object.assign(pos,candidate);moved=true;break}
   }
   if(!moved&&!prey&&!contributors.size)patrol=(patrol+1)%stops.length;
  }
  return moved||before!==mode+":"+target;
 }
 return {pos,reset,tick,state:()=>({mode,target_id:target})};
}
module.exports={createEnemyAI,SKY_WARDEN};
