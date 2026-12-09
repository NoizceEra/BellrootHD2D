"use strict";
// Encounter-only HP: never reads/writes offline RPG health or saves.
const MAX_HP=100, RECOVERY_MS=20000, SHIELD_MS=8000;
const SUPPORT=Object.freeze({
 bellstaff:{id:"mend",name:"Grove Mend",cost:24,cooldown:8500},
 sage:{id:"mend",name:"Grove Mend",cost:24,cooldown:8500},
 hammer:{id:"guard",name:"Rootguard",cost:20,cooldown:10000},
 blades:{id:"guard",name:"Rootguard",cost:20,cooldown:10000},
 bow:{id:"mend",name:"Field Mend",cost:24,cooldown:8500},
 windhook:{id:"mend",name:"Field Mend",cost:24,cooldown:8500}
});
const REVIVE=Object.freeze({id:"revive",name:"Rally Ally",cost:35,cooldown:15000});
function createVitals(clock=Date.now){
 const states=new Map();
 function get(peer){
  const now=clock();let s=states.get(peer.id);
  if(!s){s={hp:MAX_HP,shield:0,shieldUntil:0,downUntil:0,lastSeen:now};states.set(peer.id,s)}
  s.lastSeen=now;
  if(s.shieldUntil<=now)s.shield=0;
  if(s.downUntil&&now>=s.downUntil){s.hp=MAX_HP;s.downUntil=0;s.shield=0;}
  return s;
 }
 function snapshot(peer){const s=get(peer);return {hp:s.hp,max_hp:MAX_HP,shield:s.shield,
  downed:s.hp===0,recovery_ms:Math.max(0,s.downUntil-clock())};}
 function damage(peer,amount){
  const s=get(peer);if(!s.hp)return 0;
  const absorbed=Math.min(s.shield,amount);s.shield-=absorbed;
  const hit=Math.min(s.hp,amount-absorbed);s.hp-=hit;
  if(!s.hp){s.downUntil=clock()+RECOVERY_MS;s.shield=0;}
  return hit;
 }
 function mend(peer){const s=get(peer);if(!s.hp)return 0;const amount=Math.min(30,MAX_HP-s.hp);s.hp+=amount;return amount}
 function guard(peer){const s=get(peer);if(!s.hp||s.shield>=25)return 0;const amount=25-s.shield;s.shield=25;s.shieldUntil=clock()+SHIELD_MS;return amount}
 function revive(peer){const s=get(peer);if(s.hp!==0)return 0;s.hp=50;s.downUntil=0;s.shield=0;return 50}
 function reset(peer){const s=get(peer);s.hp=MAX_HP;s.shield=0;s.downUntil=0}
 function prune(active){const now=clock();for(const [id,s] of states)if(!active.has(id)&&now-s.lastSeen>60000)states.delete(id)}
 return {snapshot,damage,mend,guard,revive,reset,prune};
}
module.exports={createVitals,SUPPORT,REVIVE,MAX_HP};
