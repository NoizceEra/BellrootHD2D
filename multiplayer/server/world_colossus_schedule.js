"use strict";
// LW03 deterministic encounter design kernel. No live combat/reward registration.
const {mapConfig,standable}=require("./world_movement");
const ID="mossbound_colossus",MAP="chimecross",HOME=Object.freeze({x:26,z:10});
const PERIOD=30*60000,DURATION=8*60000,HP=600;
if(!standable(mapConfig(MAP),HOME.x,HOME.z,3))throw Error("Invalid Colossus arena candidate");
function windowAt(now){
 if(!Number.isSafeInteger(now)||now<0||now>Number.MAX_SAFE_INTEGER-PERIOD)throw Error("invalid_clock");
 const epoch=Math.floor(now/PERIOD),start=epoch*PERIOD,end=start+DURATION;
 return {epoch,event_id:ID+":"+epoch,start_ms:start,end_ms:end,active:now<end,next_ms:start+PERIOD};
}
function phase(hp){
 if(!Number.isSafeInteger(hp)||hp<0||hp>HP)throw Error("invalid_hp");
 return hp===0?"defeated":hp<=HP/3?"resonance":hp<=HP*2/3?"armor_open":"rooted";
}
function telegraph(hp,sequence,now){
 const p=phase(hp);
 if(p==="defeated"||!Number.isSafeInteger(sequence)||sequence<0||!Number.isSafeInteger(now)||now<0||now>Number.MAX_SAFE_INTEGER-3300)throw Error("invalid_telegraph");
 const kind=p==="rooted"?"lane":p==="armor_open"?"ring":"pulse";
 return Object.freeze({kind,phase:p,sequence,center:HOME,axis:sequence%2?"z":"x",windup_ms:1800,impact_ms:now+1800,recovery_ms:now+3300});
}
function hits(t,x,z){
 if(!t||!t.center||![x,z,t.center.x,t.center.z].every(Number.isFinite)||!["x","z"].includes(t.axis))return false;
 const dx=x-t.center.x,dz=z-t.center.z,d=Math.hypot(dx,dz);
 if(d>3)return false;
 if(t.kind==="lane")return Math.abs(t.axis==="x"?dz:dx)<=.65;
 if(t.kind==="ring")return d>=1.2&&d<=2.65;
 if(t.kind==="pulse")return d<=1.75;
 return false;
}
module.exports={ID,MAP,HOME,PERIOD,DURATION,HP,windowAt,phase,telegraph,hits};
