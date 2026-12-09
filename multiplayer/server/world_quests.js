"use strict";
// Automatically unlocked, server-observed objectives. No client progress writes.
const CHAINS=Object.freeze([
 {id:"chimecross_vigil",name:"Echoes of Chimecross",region:"chimecross",steps:[{id:"grove_vigil",name:"Defeat the Grove Sentinel",goal:3},{id:"harmony_vigil",name:"Ring the Harmony Bell together",goal:1}]},
 {id:"cloudgrove_vigil",name:"Above the Canopy",region:"cloudgrove",steps:[{id:"sky_warden_vigil",name:"Defeat the Sky Warden",goal:3}]},
 {id:"underroot_expedition",name:"The Underroot Vault",region:"chimecross",steps:[{id:"underroot_clear",name:"Clear the cooperative vault",goal:1}]}
,
 {id:"marsh_lanterns",name:"Lanterns of the Marsh",region:"reedmarsh",steps:[{id:"reedmarsh_vigil",name:"Restore the marsh lanterns with another adventurer",goal:3}]}
]);
function questJournal(progress){
 const ledger=progress?.quests||{};
 return CHAINS.map(q=>{
  const steps=q.steps.map(s=>({...s,progress:Math.max(0,Math.min(s.goal,Number.isSafeInteger(ledger[s.id])?ledger[s.id]:0))}));
  return {id:q.id,name:q.name,region:q.region,steps,complete:steps.every(s=>s.progress===s.goal)};
 });
}
module.exports={questJournal,CHAINS};
