"use strict";
// Automatically unlocked, server-observed objectives. No client progress writes.
const {content}=require("./world_content");
const CHAINS=content.quests;
function questJournal(progress){
 const ledger=progress?.quests||{};
 return CHAINS.map(q=>{
  const steps=q.steps.map(s=>({...s,progress:Math.max(0,Math.min(s.goal,Number.isSafeInteger(ledger[s.id])?ledger[s.id]:0))}));
  return {id:q.id,name:q.name,region:q.region,steps,complete:steps.every(s=>s.progress===s.goal)};
 });
}
function earnedTitles(progress){
 const q=progress?.quests||{};
 const done=ids=>ids.every(id=>Number.isSafeInteger(q[id])&&q[id]>=3);
 return [...(done(["research_pealbud","research_starspool","research_fogwarden"])?["Far Reaches Researcher"]:[]),
  ...(done(["chimecross_beacons","cloudgrove_beacons","reedmarsh_vigil"])?["Keeper of the Waystones"]:[])];
}
module.exports={questJournal,earnedTitles,CHAINS};
