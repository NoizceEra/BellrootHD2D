"use strict";
// LW11: read-only travel board. Reuses verified travel routes; no moving actor,
// transport teleport, currency, stock or reward authority.
const {content}=require("./world_content");
const {mapConfig,standable}=require("./world_movement");
const PERIOD=20*60000,DWELL=4*60000;
const STOPS=Object.freeze(["chimecross","reedmarsh"]);
for(const [i,map] of STOPS.entries()){
 const dest=STOPS[1-i],cfg=mapConfig(map);
 if(content.regions[map]?.route!==dest||!standable(cfg,cfg.spawn.x,cfg.spawn.z,.5))throw Error("caravan_route_invalid");
}
// Deterministic collision-checked scenic on-map procession. No travel authority.

const DIRECTIONS=[[1,0],[-1,0],[0,1],[0,-1]];
function trackFor(map){
 const cfg=mapConfig(map),start=cfg.spawn;let best={distance:0,end:{...start}};
 for(const [dx,dz] of DIRECTIONS){
  let length=0;
  for(let n=1;n<=12;n++){const x=start.x+dx*n*.5,z=start.z+dz*n*.5;
   if(!standable(cfg,x,z,.5))break;length=n*.5}
  if(length>best.distance)best={distance:length,end:{x:start.x+dx*length,z:start.z+dz*length}};
 }
 return Object.freeze({start:Object.freeze({...start}),end:Object.freeze(best.end),distance:best.distance});
}
const TRACKS=Object.freeze(Object.fromEntries(STOPS.map(map=>[map,trackFor(map)])));
function visualAt(map,now){
 if(!STOPS.includes(map))return null;
 const c=caravanAt(now);
 if(c.from!==map)return null;
 const track=TRACKS[map],fraction=c.phase==="boarding"?0:Math.min(1,Math.max(0,(now-c.departure_ms)/(c.arrival_ms-c.departure_ms)));
 return Object.freeze({map,phase:c.phase,x:track.start.x+(track.end.x-track.start.x)*fraction,z:track.start.z+(track.end.z-track.start.z)*fraction,
  start:track.start,end:track.end,progress:fraction,start_ms:c.departure_ms,end_ms:c.arrival_ms,
  scenic_only:true,boardable:false});
}
function caravanAt(now){
 if(!Number.isSafeInteger(now)||now<0||now>Number.MAX_SAFE_INTEGER-PERIOD)throw Error("caravan_clock_invalid");
 const epoch=Math.floor(now/PERIOD),start=epoch*PERIOD,offset=now-start,half=PERIOD/2,index=offset<half?0:1;
 const legStart=start+index*half,departure=legStart+DWELL,arrival=legStart+half;
 return Object.freeze({id:"lantern_caravan",cycle:epoch,from:STOPS[index],to:STOPS[1-index],phase:now<departure?"boarding":"travelling",departure_ms:departure,arrival_ms:arrival,anchor:Object.freeze({...mapConfig(STOPS[index]).spawn})});
}
function board(map,now){
 if(!STOPS.includes(map))return null;
 const c=caravanAt(now),local=c.from===map,boarding=local&&c.phase==="boarding";
 const next=local?(boarding?now:c.arrival_ms+PERIOD/2):c.arrival_ms;
 return {...c,local,boarding,next_visit_ms:next,travel_scope:"existing_route_only",reward_available:false,visual:visualAt(map,now)};
}
module.exports={PERIOD,DWELL,STOPS,TRACKS,caravanAt,visualAt,board};
