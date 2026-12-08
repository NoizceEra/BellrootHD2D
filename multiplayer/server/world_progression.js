"use strict";
// Server-issued Grove Sentinel trial rewards. Guest rewards are session-only.
// Durable rewards require a verified account, selected character and backed-up DB.
const {createHash,randomUUID}=require("node:crypto");
const {advanceXp,REWARD_ITEM,REWARD_QUEST}=require("./world_repository");
const REWARD=Object.freeze({xp:30,coins:6,item:REWARD_ITEM,quantity:1,quest:REWARD_QUEST});
const BELL_REWARD=Object.freeze({xp:12,coins:3});
function rewardId(instanceId,revision,characterId){
 const hex=createHash("sha256").update("bellroot-world-reward-v1:").update(instanceId)
  .update(":").update(String(revision)).update(":").update(characterId).digest("hex");
 // Deterministic UUID, safe for the repository's receipt primary key.
 return hex.slice(0,8)+"-"+hex.slice(8,12)+"-4"+hex.slice(13,16)+"-8"+hex.slice(17,20)+"-"+hex.slice(20,32);
}
function createWorldProgression({send,peers,repository=null}){
 const instanceId=randomUUID();
 const stateOf=(peer,stored=false)=>{
  const trial=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
  return {type:"progression_state",scope:stored?"verified_character":"session_only",
   level:trial.level,xp:trial.xp,coins:trial.coins,inventory:{...trial.inventory},quests:{...trial.quests},
   next_level_xp:trial.level>=50?0:60+trial.level*60,
   note:stored?"Character reward stored by server":"Trial rewards reset when the connection ends"};
 };
 function onJoin(ws,peer){
  if(peer.mode==="input_v1"&&!peer.accountId)send(ws,stateOf(peer));
 }
 async function onCharacterSelected(ws,peer){
  if(!repository||!peer.accountId||!peer.characterId)return;
  const snapshot=await repository.progressionForAccount(peer.accountId,peer.characterId);
  if(!snapshot)throw Error("character_not_found");
  peer.trialProgress=snapshot;
  send(ws,stateOf(peer,true));
 }
 async function awardDefeat(contributors,revision){
  const results=[];
  for(const [ws,peer] of peers){
   const contribution=contributors.get(peer.id);
   if(!peer.joined||peer.mode!=="input_v1"||!contribution||contribution.damage<=0)continue;
   if((contribution.accountId||null)!==(peer.accountId||null)||
      (contribution.characterId||null)!==(peer.characterId||null))continue;
   if(peer.accountId&&repository){
    if(!peer.characterId)continue;
    try{
     const selected=peer.characterId;
     const receipt=await repository.applyEarnedReward({accountId:peer.accountId,
      characterId:selected,mutationId:rewardId(instanceId,revision,selected),
      xp:REWARD.xp,coins:REWARD.coins,items:{[REWARD.item]:REWARD.quantity},quests:{[REWARD.quest]:1}});
     // Selecting a different character during the DB await cannot redirect the payout.
     if(!peers.has(ws)||selected!==peer.characterId)continue;
     const snapshot=await repository.progressionForAccount(peer.accountId,selected);
     if(!snapshot)throw Error("character_not_found");
     peer.trialProgress=snapshot;
     send(ws,{type:"progression_reward",scope:"verified_character",source:"grove_sentinel",
      earned:{xp:REWARD.xp,coins:REWARD.coins,[REWARD.item]:1},duplicate:!!receipt.duplicate,revision});
     send(ws,stateOf(peer,true));
     results.push({id:peer.id,scope:"verified_character"});
    }catch{
     send(ws,{type:"error",code:"progression_save_unavailable"});
    }
   }else if(!peer.accountId){
    const current=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const raised=advanceXp(current.level,current.xp,REWARD.xp);
    current.level=raised.level;current.xp=raised.xp;
    current.coins+=REWARD.coins;
    current.inventory[REWARD.item]=(current.inventory[REWARD.item]||0)+1;
    current.quests[REWARD.quest]=Math.min(5,(current.quests[REWARD.quest]||0)+1);
    peer.trialProgress=current;
    send(ws,{type:"progression_reward",scope:"session_only",source:"grove_sentinel",
     earned:{xp:REWARD.xp,coins:REWARD.coins,[REWARD.item]:1},revision});
    send(ws,stateOf(peer));
    results.push({id:peer.id,scope:"session_only"});
   }
  }
  return results;
 }
 async function awardBellActivation(participants,revision){
  const results=[];
  for(const [ws,peer] of peers){
   const entry=participants.get(peer.id);
   if(!entry||!peer.joined||peers.get(ws)!==peer||peer.mode!=="input_v1")continue;
   if((entry.accountId||null)!==(peer.accountId||null)||
      (entry.characterId||null)!==(peer.characterId||null))continue;
   if(peer.accountId&&repository){
    if(!peer.characterId)continue;
    const selected=peer.characterId;
    try{
     const receipt=await repository.applyEarnedReward({accountId:peer.accountId,
      characterId:selected,mutationId:rewardId("bell-"+instanceId,revision,selected),
      xp:BELL_REWARD.xp,coins:BELL_REWARD.coins,items:{},quests:{}});
     if(peers.get(ws)!==peer||selected!==peer.characterId||!peer.joined)continue;
     const snapshot=await repository.progressionForAccount(peer.accountId,selected);
     if(!snapshot)throw Error("character_not_found");
     peer.trialProgress=snapshot;
     send(ws,{type:"progression_reward",scope:"verified_character",source:"chimecross_harmony_bell",
      earned:{...BELL_REWARD},duplicate:!!receipt.duplicate,revision});
     send(ws,stateOf(peer,true));
     results.push({id:peer.id,scope:"verified_character"});
    }catch{send(ws,{type:"error",code:"progression_save_unavailable"})}
   }else if(!peer.accountId){
    const current=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const raised=advanceXp(current.level,current.xp,BELL_REWARD.xp);
    current.level=raised.level;current.xp=raised.xp;current.coins+=BELL_REWARD.coins;
    peer.trialProgress=current;
    send(ws,{type:"progression_reward",scope:"session_only",source:"chimecross_harmony_bell",
     earned:{...BELL_REWARD},revision});
    send(ws,stateOf(peer));results.push({id:peer.id,scope:"session_only"});
   }
  }
  return results;
 }
 return {onJoin,onCharacterSelected,awardDefeat,awardBellActivation,stateOf};
}
module.exports={createWorldProgression,rewardId,REWARD,BELL_REWARD};
