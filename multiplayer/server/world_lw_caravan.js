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
 return {...c,local,boarding,next_visit_ms:next,travel_scope:"existing_route_only",reward_available:false};
}
module.exports={PERIOD,DWELL,STOPS,caravanAt,board};
