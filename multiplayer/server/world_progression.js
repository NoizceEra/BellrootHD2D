"use strict";
// Server-issued Grove Sentinel trial rewards. Guest rewards are session-only.
// Durable rewards require a verified account, selected character and backed-up DB.
const {createHash,randomUUID}=require("node:crypto");
const {advanceXp,nextLevelXp,REWARD_ITEM,REWARD_QUEST}=require("./world_repository");
const {loadoutFor}=require("./world_loadout");
const {questJournal,earnedTitles}=require("./world_quests");
const Chorlings=require("./world_chorlings");
const {collectionSnapshot}=require("./world_lw_collections");
const {wardrobeState}=require("./world_appearance");
const REWARD=Object.freeze({xp:30,coins:6,item:REWARD_ITEM,quantity:1,quest:REWARD_QUEST});
const SKY_REWARD=Object.freeze({xp:48,coins:10,item:"driftglass",quantity:1,quest:"sky_warden_vigil"});
const BELL_REWARD=Object.freeze({xp:12,coins:3});
// Party EXP/loot sharing (owner mandate 2026-12-18): parties max 4
// (world_parties MAX_MEMBERS); shared rewards only for members the server
// places within PARTY_SHARE_RADIUS of the defeat point at the reward
// moment (aligned with Nearby chat's 22 units), anchored by a contributor
// who actually fought within CONTRIBUTION_WINDOW_MS — no AFK leeching
// across the map, no one-hit-and-leave payouts.
const PARTY_SHARE_RADIUS=22,CONTRIBUTION_WINDOW_MS=30000;
// Shared defeat-payout gate for living-mob and Colossus rewards (same rule
// as awardDefeat): contributor must be within PARTY_SHARE_RADIUS of the
// server-side defeat point and have fought within CONTRIBUTION_WINDOW_MS.
// Fail closed when defeat context is missing — never pay on trust.
function defeatEligible(c,x,z,defeat){
 if(!c||!defeat||!Number.isFinite(defeat.x)||!Number.isFinite(defeat.z)||!Number.isFinite(defeat.at))return false;
 if(!((c.damage||0)>0||(c.support||0)>0))return false;
 const last=Math.max(c.lastHit||0,c.lastSupport||0);
 if(!(last>0&&defeat.at-last<=CONTRIBUTION_WINDOW_MS))return false;
 return Number.isFinite(x)&&Number.isFinite(z)&&Math.hypot(x-defeat.x,z-defeat.z)<=PARTY_SHARE_RADIUS;
}
function nearDefeat(x,z,defeat){
 return !!defeat&&Number.isFinite(x)&&Number.isFinite(z)&&Number.isFinite(defeat.x)&&Number.isFinite(defeat.z)&&
  Math.hypot(x-defeat.x,z-defeat.z)<=PARTY_SHARE_RADIUS;
}
// A peer inside a dungeon run or a home/guild hall is not standing in the
// overworld, even though their frozen x/z sits at the gate/entry coords.
// Such peers neither anchor nor receive overworld proximity payouts —
// otherwise a party member could AFK inside an instance at the gate and
// collect shared EXP/loot for fights they never joined.
function blockedFromOverworld(peer){
 return !!peer.homePhase||!!peer.inst?.dungeons?.locked?.(peer);
}
function rewardId(instanceId,revision,characterId){
 const hex=createHash("sha256").update("bellroot-world-reward-v1:").update(instanceId)
  .update(":").update(String(revision)).update(":").update(characterId).digest("hex");
 // Deterministic UUID, safe for the repository's receipt primary key.
 return hex.slice(0,8)+"-"+hex.slice(8,12)+"-4"+hex.slice(13,16)+"-8"+hex.slice(17,20)+"-"+hex.slice(20,32);
}
// Register completion-time earned writes for all recipients before starting the
// first transaction. A new socket may otherwise select a later recipient while
// the first recipient is blocked, then display stale progression indefinitely.
// Fences are per character across instances; they track only in-flight awards,
// never change the original recipient, and settle on both success and failure.
function createRewardFence(){
 const pending=new Map();
 function entry(key){let state=pending.get(key);if(!state)pending.set(key,state={tasks:new Set(),revision:0,readers:0});return state}
 function cleanup(key,state){if(!state.tasks.size&&!state.readers&&pending.get(key)===state)pending.delete(key)}
 function track(targets,work){
  const keys=new Set(targets.filter(t=>t.account&&t.character).map(t=>t.character));
  let resolve,reject;const task=new Promise((ok,fail)=>{resolve=ok;reject=fail});
  for(const key of keys){const state=entry(key);state.tasks.add(task);state.revision++}
  const done=()=>{for(const key of keys){const state=pending.get(key);if(state){state.tasks.delete(task);cleanup(key,state)}}};
  task.then(done,done);
  try{resolve(work())}catch(error){reject(error)}
  return task;
 }
 async function wait(character){
  while(pending.get(character)?.tasks.size)await Promise.allSettled([...pending.get(character).tasks]);
 }
 // A reward may also start while the database snapshot itself is awaiting.
 // Retain a version only for live readers/writers and retry that read if so.
 async function snapshot(character,read){
  const state=entry(character);state.readers++;
  try{
   for(;;){
    await wait(character);
    const revision=state.revision;
    const value=await read();
    if(revision===state.revision&&!state.tasks.size)return value;
   }
  }finally{state.readers--;cleanup(character,state)}
 }
 return {track,wait,snapshot};
}
function createWorldProgression({send,peers,repository=null,rewardFence=createRewardFence()}){
 const instanceId=randomUUID();
 const current=(ws,peer,selected,epoch)=>peers.get(ws)===peer&&peer.joined&&peer.characterId===selected&&(peer.selectionEpoch||0)===epoch;
 const adopt=(peer,snapshot,selected,epoch)=>{
  if(!snapshot)throw Error("character_not_found");
  if(peer.progressionCharacterId===selected&&peer.progressionEpoch===epoch&&snapshot.revision!==undefined&&peer.trialProgress?.revision!==undefined&&BigInt(snapshot.revision)<BigInt(peer.trialProgress.revision))return;
  peer.trialProgress=snapshot;peer.progressionCharacterId=selected;peer.progressionEpoch=epoch;
 };
 const guestOnce=(peer,source,revision)=>{
  const seen=peer.guestRewardRevision||(peer.guestRewardRevision=Object.create(null));
  if(!Number.isSafeInteger(revision)||revision<=(seen[source]??-1))return false;
  seen[source]=revision;return true;
 };
 const stateOf=(peer,stored=false)=>{
  const trial=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
  return {type:"progression_state",scope:stored?"verified_character":"session_only",
   level:trial.level,xp:trial.xp,coins:trial.coins,inventory:{...trial.inventory},quests:{...trial.quests},
   next_level_xp:nextLevelXp(trial.level),...(peer.accountId&&peer.fieldWardrobe?{wardrobe:wardrobeState(loadoutFor(peer).ready?trial:null)}:{}),...(peer.companionAuthority?{chorlings:Chorlings.state(peer)}:{}),loadout:loadoutFor(peer),journal:questJournal(trial),titles:earnedTitles(trial),...(stored&&peer.companionAuthority?{collection:collectionSnapshot(peer)}:{}),
   note:stored?"Character reward stored by server":"Trial rewards reset when the connection ends"};
 };
 function onJoin(ws,peer){
  if(peer.mode==="input_v1"&&!peer.accountId)send(ws,stateOf(peer));
 }
 async function onCharacterSelected(ws,peer,preloaded=null){
  if(!repository||!peer.accountId||!peer.characterId)return;
  const selected=peer.characterId,epoch=peer.selectionEpoch||0;
  const snapshot=preloaded||await repository.progressionForAccount(peer.accountId,selected);
  if(!current(ws,peer,selected,epoch))return;
  if(!snapshot)throw Error("character_not_found");
  adopt(peer,snapshot,selected,epoch);
  if(peer.companionAuthority)peer.companion=Chorlings.owned(peer,snapshot.companionSelection)?snapshot.companionSelection:"";
  send(ws,stateOf(peer,true));
 }
 // Immutable completion-time identity and proximity. Peers is a live Map:
 // awaiting the first durable transaction may permit character selection,
 // travel, disconnect, or a new socket to join. Never iterate that live Map
 // after an await, and never re-read another recipient's identity for the
 // transaction. A committed earned award belongs to the original character;
 // only the same still-selected socket may receive its refreshed UI state.
 function captureRecipient(ws,peer){
  return {ws,peer,id:peer.id,account:peer.accountId||null,
   character:peer.characterId||null,epoch:peer.selectionEpoch||0,
   active:peer.joined&&peer.mode==="input_v1",x:peer.x,z:peer.z,
   partyId:peer.partyId||null,blocked:blockedFromOverworld(peer)};
 }
 function completionRoster(){return [...peers].map(([ws,peer])=>captureRecipient(ws,peer))}
 function sameRecipient(t){
  const p=t.peer;
  return peers.get(t.ws)===p&&p.joined&&p.id===t.id&&p.mode==="input_v1"&&
   (p.accountId||null)===t.account&&(p.characterId||null)===t.character&&(p.selectionEpoch||0)===t.epoch;
 }
 async function awardDefeat(contributors,revision,source="grove_sentinel",defeat){
  if(!["grove_sentinel","sky_warden"].includes(source))throw Error("invalid_reward_source");
  // Defeat context is required: without the server-side defeat point/time
  // proximity cannot be validated, and silently paying everyone is exactly
  // the leech this gate exists to prevent.
  if(!defeat||!Number.isFinite(defeat.x)||!Number.isFinite(defeat.z)||!Number.isFinite(defeat.at))
   throw Error("invalid_defeat_context");
  const reward=source==="sky_warden"?SKY_REWARD:REWARD;
  const roster=completionRoster();
  const recentContributor=t=>{
   const c=contributors.get(t.id);
   return (c?.accountId||null)===t.account&&(c?.characterId||null)===t.character&&
    defeatEligible(c,t.x,t.z,defeat);
  };
  // Evaluate the whole event's eligibility synchronously, including the
  // party anchors and their members, before the first database await.
  const sharingParties=new Set(roster.filter(t=>t.active&&t.partyId&&!t.blocked&&recentContributor(t)).map(t=>t.partyId));
  const targets=roster.filter(t=>t.active&&!t.blocked&&nearDefeat(t.x,t.z,defeat)&&
   (recentContributor(t)||sharingParties.has(t.partyId)));
  return rewardFence.track(targets,async()=>{
  const results=[];
  for(const t of targets){
   const {ws,peer,account,character,epoch,id}=t;
   const shared=Boolean(t.partyId&&sharingParties.has(t.partyId));
   if(account&&repository){
    if(!character)continue;
    try{
     const mutationId=rewardId(source==="grove_sentinel"?instanceId:"sky-"+instanceId,revision,character);
     const receipt=await repository.applyEarnedReward({accountId:account,
      characterId:character,mutationId,xp:reward.xp,coins:reward.coins,items:{[reward.item]:reward.quantity},quests:{[reward.quest]:1}});
     if(!sameRecipient(t))continue;
     const snapshot=await repository.progressionForAccount(account,character);
     if(!sameRecipient(t))continue;
     if(!snapshot)throw Error("character_not_found");
     adopt(peer,snapshot,character,epoch);
     send(ws,{type:"progression_reward",scope:"verified_character",source,
      earned:{xp:reward.xp,coins:reward.coins,[reward.item]:1},duplicate:!!receipt.duplicate,receipt_id:mutationId,revision});
     send(ws,stateOf(peer,true));
     results.push({id,scope:"verified_character",shared});
    }catch{
     if(sameRecipient(t))send(ws,{type:"error",code:"progression_save_unavailable"});
    }
   }else if(!account&&sameRecipient(t)){
    if(!guestOnce(peer,source,revision))continue;
    const current=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const raised=advanceXp(current.level,current.xp,reward.xp);
    current.level=raised.level;current.xp=raised.xp;
    current.coins+=reward.coins;
    current.inventory[reward.item]=(current.inventory[reward.item]||0)+1;
    current.quests[reward.quest]=Math.min(5,(current.quests[reward.quest]||0)+1);
    peer.trialProgress=current;
    send(ws,{type:"progression_reward",scope:"session_only",source,
     earned:{xp:reward.xp,coins:reward.coins,[reward.item]:1},revision});
    send(ws,stateOf(peer));
    results.push({id,scope:"session_only",shared});
   }
  }
  return results;
  });
 }
 async function awardBellActivation(participants,revision,context){
  // Only ringers still near the server-side completion point qualify.
  if(!context||!Number.isFinite(context.x)||!Number.isFinite(context.z)||!Number.isFinite(context.at))
   throw Error("invalid_bell_context");
  const targets=completionRoster().filter(t=>{
   const entry=participants.get(t.id);
   return entry&&t.active&&!t.blocked&&nearDefeat(t.x,t.z,context)&&
    (entry.accountId||null)===t.account&&(entry.characterId||null)===t.character;
  });
  return rewardFence.track(targets,async()=>{
  const results=[];
  for(const t of targets){
   const {ws,peer,account,character,epoch,id}=t;
   if(account&&repository){
    if(!character)continue;
    const mutationId=rewardId("bell-"+instanceId,revision,character);
    try{
     const receipt=await repository.applyEarnedReward({accountId:account,
      characterId:character,mutationId,xp:BELL_REWARD.xp,coins:BELL_REWARD.coins,items:{},quests:{harmony_vigil:1}});
     if(!sameRecipient(t))continue;
     const snapshot=await repository.progressionForAccount(account,character);
     if(!sameRecipient(t))continue;
     if(!snapshot)throw Error("character_not_found");
     adopt(peer,snapshot,character,epoch);
     send(ws,{type:"progression_reward",scope:"verified_character",source:"chimecross_harmony_bell",
      earned:{...BELL_REWARD},duplicate:!!receipt.duplicate,receipt_id:mutationId,revision});
     send(ws,stateOf(peer,true));
     results.push({id,scope:"verified_character"});
    }catch{if(sameRecipient(t))send(ws,{type:"error",code:"progression_save_unavailable"})}
   }else if(!account&&sameRecipient(t)){
    if(!guestOnce(peer,"bell",revision))continue;
    const current=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const raised=advanceXp(current.level,current.xp,BELL_REWARD.xp);
    current.level=raised.level;current.xp=raised.xp;current.coins+=BELL_REWARD.coins;
    current.quests.harmony_vigil=Math.min(5,(current.quests.harmony_vigil||0)+1);
    peer.trialProgress=current;
    send(ws,{type:"progression_reward",scope:"session_only",source:"chimecross_harmony_bell",
     earned:{...BELL_REWARD},revision});
    send(ws,stateOf(peer));results.push({id,scope:"session_only"});
   }
  }
  return results;
  });
 }
 async function awardDungeon(runId,entries){
  // Capture identities before any await; never redirect a payout on character switch.
  const targets=entries.map(([ws,p])=>({ws,p,account:p.accountId,character:p.characterId,epoch:p.selectionEpoch||0}));
  return rewardFence.track(targets,async()=>{
  const results=await Promise.allSettled(targets.map(async({ws,p,account,character,epoch})=>{
   if(account&&repository&&character){
    // Per-run receipt and first-clear bonus commit together in the repository.
    const repeatId=rewardId("underroot-"+runId,0,character);
    const receipt=await repository.applyEarnedReward({accountId:account,characterId:character,mutationId:repeatId,xp:80,coins:15,items:{vault_shard:1},quests:{underroot_clear:1}});
    const snapshot=await repository.progressionForAccount(account,character);
    if(!current(ws,p,character,epoch))return;
    adopt(p,snapshot,character,epoch);
    send(ws,{type:"progression_reward",source:"underroot_vault",scope:"verified_character",earned:receipt.earned||{xp:80,coins:15,vault_shard:1},receipt_id:repeatId,duplicate:!!receipt.duplicate});
    send(ws,stateOf(p,true));
   }else if(!account){
    const seen=p.dungeonReceipts||(p.dungeonReceipts=new Set());
    if(seen.has(runId))return;
    const state=p.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const first=!state.quests.underroot_clear,raised=advanceXp(state.level,state.xp,80+(first?60:0));
    state.level=raised.level;state.xp=raised.xp;state.coins+=15+(first?20:0);
    state.inventory.vault_shard=(state.inventory.vault_shard||0)+1;state.quests.underroot_clear=Math.min(5,(state.quests.underroot_clear||0)+1);
    seen.add(runId);p.trialProgress=state;
    send(ws,{type:"progression_reward",source:"underroot_vault",scope:"session_only",earned:{xp:80+(first?60:0),coins:15+(first?20:0),vault_shard:1},receipt_id:runId});
    send(ws,stateOf(p));
   }
  }));
  if(results.some(r=>r.status==="rejected"))throw Error("dungeon_reward_unavailable");
  });
 }
 async function awardFenVault(runId,entries){
  const results=await Promise.allSettled(entries.map(([ws,p])=>awardLiving(ws,p,{source:"siltbound_vault",key:"dungeon:willowmere_fen:"+runId,xp:90,coins:18,item:"vault_shard",quest:"fen_vault_clear"})));
  if(results.some(r=>r.status==="rejected"))throw Error("dungeon_reward_unavailable");
 }
 async function awardLiving(ws,p,reward){
  const character=p.characterId,epoch=p.selectionEpoch||0,account=p.accountId;
  return rewardFence.track([{account,character}],async()=>{
  const earned={xp:reward.xp,coins:reward.coins,[reward.item]:1};
  if(account&&repository&&character){
   const mutationId=rewardId("living:"+reward.key,0,character);
   const receipt=await repository.applyEarnedReward({accountId:account,characterId:character,mutationId,xp:reward.xp,coins:reward.coins,items:{[reward.item]:1},quests:reward.quest?{[reward.quest]:1}:{},profession:reward.profession??null});
   const snapshot=await repository.progressionForAccount(account,character);
   if(!current(ws,p,character,epoch))return;
   adopt(p,snapshot,character,epoch);
   send(ws,{type:"progression_reward",scope:"verified_character",source:reward.source,earned,duplicate:!!receipt.duplicate,receipt_id:mutationId});
   send(ws,stateOf(p,true));
  }else if(!account){
   const seen=p.livingReceipts||(p.livingReceipts=new Map());
   if(seen.has(reward.key))return;
   if(seen.size>=128)seen.delete(seen.keys().next().value);
   seen.set(reward.key,true);
   const state=p.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
   const raised=advanceXp(state.level,state.xp,reward.xp);
   state.level=raised.level;state.xp=raised.xp;state.coins+=reward.coins;
   state.inventory[reward.item]=(state.inventory[reward.item]||0)+1;
   if(reward.quest)state.quests[reward.quest]=Math.min(5,(state.quests[reward.quest]||0)+1);
   p.trialProgress=state;
   send(ws,{type:"progression_reward",scope:"session_only",source:reward.source,earned,receipt_id:reward.key});
   send(ws,stateOf(p));
  }
  });
 }
 async function awardExploration(ws,p,landmark){
  // The actor and all eligible party recipients are captured synchronously
  // at the discovery moment. A committed discovery belongs to the selected
  // character then, not a character selected while storage is awaiting.
  if(peers.get(ws)!==p||!p.joined||p.mode!=="input_v1"||blockedFromOverworld(p))return false;
  if(p.accountId&&!p.characterId)return false;
  if(p.explorationSeen?.has((p.characterId||"guest")+":"+landmark.id)||Date.now()<(p.explorationRetryAt||0))return false;
  const source=captureRecipient(ws,p);
  const name=p.name||"A party member";
  const candidates=source.partyId&&Number.isFinite(landmark.x)&&Number.isFinite(landmark.z)?
   completionRoster().filter(t=>t.peer!==p&&t.active&&!t.blocked&&t.partyId===source.partyId&&
    (!t.account||t.character)&&nearDefeat(t.x,t.z,landmark)).slice(0,3):[];
  const share=async()=>{
   // Never re-read live party IDs (two departed parties would both be
   // null), current character, or sender name after the first await.
   // As with encounter payouts, original earned verified recipients can
   // receive a durable receipt after switching or disconnecting; UI
   // updates and guest session rewards require the same live selection.
   for(const target of candidates)await earnExploration(target,landmark,name).catch(()=>false);
  };
  return rewardFence.track([source,...candidates],()=>earnExploration(source,landmark,null,share));
 }
 async function earnExploration(t,landmark,sharedBy,share=null){
  const {ws,peer:p,account,character,epoch}=t;
  const key=(character||"guest")+":"+landmark.id;
  const seen=p.explorationSeen||(p.explorationSeen=new Set());
  if(seen.has(key))return false;
  if(sameRecipient(t)&&Date.now()<(p.explorationRetryAt||0))return false;
  if(account&&(!repository||!character)||!account&&!sameRecipient(t))return false;
  seen.add(key);
  const earned={xp:landmark.xp,coins:0};
  const packet=scope=>({type:"progression_reward",scope,
   source:"exploration:"+landmark.id,name:landmark.name,earned,
   ...(sharedBy?{shared:true,discovered_by:sharedBy}:{}),
   ...(landmark.hint?{hint:landmark.hint,material:landmark.material}:{})});
  if(account){
   const mutationId=rewardId("explore:"+landmark.id,0,character);
   try{
    const receipt=await repository.applyEarnedReward({accountId:account,
     characterId:character,mutationId,xp:landmark.xp,coins:0,items:{},quests:{}});
    if(receipt.duplicate)return false;
    if(share)await share();
    if(!sameRecipient(t))return true;
    const snapshot=await repository.progressionForAccount(account,character);
    if(!sameRecipient(t))return true;
    if(!snapshot)throw Error("character_not_found");
    adopt(p,snapshot,character,epoch);
    send(ws,{...packet("verified_character"),receipt_id:mutationId});
    send(ws,stateOf(p,true));
    return true;
   }catch{
    // Never send an error or apply a retry backoff to a newly selected
    // character because an old selection's reward failed.
    seen.delete(key);
    if(sameRecipient(t)){
     p.explorationRetryAt=Date.now()+10000;
     send(ws,{type:"error",code:"progression_save_unavailable"});
    }
    return false;
   }
  }
  const state=p.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
  const raised=advanceXp(state.level,state.xp,landmark.xp);
  state.level=raised.level;state.xp=raised.xp;
  p.trialProgress=state;
  send(ws,packet("session_only"));
  send(ws,stateOf(p));
  if(share)await share();
  return true;
 }

 return {onJoin,onCharacterSelected,awardDefeat,awardBellActivation,awardDungeon,awardFenVault,awardLiving,awardExploration,stateOf};
}
module.exports={createWorldProgression,createRewardFence,rewardId,REWARD,BELL_REWARD,PARTY_SHARE_RADIUS,CONTRIBUTION_WINDOW_MS,defeatEligible,nearDefeat,blockedFromOverworld};
