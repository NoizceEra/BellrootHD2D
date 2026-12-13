 "use strict";
const {content}=require("./world_content");
// Fixed normalized tactics: no client loadout or PvE scaling.
const TACTICS=Object.freeze({bellstaff:{kind:"ward",cost:22,cooldown:10000},bow:{kind:"mark",cost:20,cooldown:10000},blades:{kind:"combo",cost:24,cooldown:9000},hammer:{kind:"delay",cost:26,cooldown:11000},windhook:{kind:"narrow",cost:22,cooldown:10000}});
const canonical=id=>id==="sage"?"bellstaff":Object.hasOwn(TACTICS,id)?id:"bellstaff";
function profile(id){
 const calling=canonical(id),kit=content.combat.callings[calling],ranged=["bellstaff","bow"].includes(calling);
 return Object.freeze({calling,signature:Object.freeze({name:kit.names[0],damage:ranged?26:30,range:ranged?4.5:3.2}),tactic:Object.freeze({...TACTICS[calling],name:kit.tactic.name})});
}
function init(slot){slot.tacticAt=0;slot.wardUntil=0;slot.markUntil=0;slot.comboUntil=0;slot.delayedUntil=0;slot.narrowUntil=0;slot.profile=profile(slot.p.classId)}
function tactic(a,b,now,dist){
 const t=a.profile.tactic;
 if(now<a.tacticAt)return "tactic_cooldown";
 if(a.energy<t.cost)return "duel_energy";
 if(["mark","delay","narrow"].includes(t.kind)&&dist>4.5)return "out_of_range";
 a.energy-=t.cost;a.tacticAt=now+t.cooldown;
 if(t.kind==="ward")a.wardUntil=now+2500;
 if(t.kind==="mark")a.markUntil=now+3000;
 if(t.kind==="combo")a.comboUntil=now+2500;
 if(t.kind==="delay")b.delayedUntil=Math.max(b.delayedUntil,now+1200);
 if(t.kind==="narrow")b.narrowUntil=now+2500;
 return null;
}
function range(a,base,now){return now<a.narrowUntil?base*.8:base}
function damage(a,b,base,now){
 let d=base;
 if(now<a.markUntil){d+=5;a.markUntil=0}
 if(now<a.comboUntil){d+=5;a.comboUntil=0}
 if(now<b.wardUntil){d=Math.ceil(d*.65);b.wardUntil=0}
 if(now<b.guardUntil)d=Math.ceil(d*.5);
 return d;
}
module.exports={profile,init,tactic,range,damage};
