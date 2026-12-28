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
function createWorldProgression({send,peers,repository=null}){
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
 async function awardDefeat(contributors,revision,source="grove_sentinel",defeat){
  if(!["grove_sentinel","sky_warden"].includes(source))throw Error("invalid_reward_source");
  // Defeat context is required: without the server-side defeat point/time
  // proximity cannot be validated, and silently paying everyone is exactly
  // the leech this gate exists to prevent.
  if(!defeat||!Number.isFinite(defeat.x)||!Number.isFinite(defeat.z)||!Number.isFinite(defeat.at))
   throw Error("invalid_defeat_context");
  const reward=source==="sky_warden"?SKY_REWARD:REWARD;
  // Snapshot positions/party synchronously, before any DB await, so moving
  // during payout cannot change eligibility either way.
  const snapshot=new Map([...peers].map(([ws,peer])=>[ws,
   {x:peer.x,z:peer.z,partyId:peer.partyId||null,blocked:blockedFromOverworld(peer)}]));
  const nearDefeat=snap=>Number.isFinite(snap.x)&&Number.isFinite(snap.z)&&
   Math.hypot(snap.x-defeat.x,snap.z-defeat.z)<=PARTY_SHARE_RADIUS;
  const recentContributor=(peer)=>{
   const c=contributors.get(peer.id);
   if(!c||!((c.damage||0)>0||(c.support||0)>0))return false;
   if((c.accountId||null)!==(peer.accountId||null)||
      (c.characterId||null)!==(peer.characterId||null))return false;
   const last=Math.max(c.lastHit||0,c.lastSupport||0);
   return last>0&&defeat.at-last<=CONTRIBUTION_WINDOW_MS;
  };
  // Parties (max 4, enforced at invite/accept) anchored by a recent,
  // nearby contributor share the reward with their nearby members.
  const sharingParties=new Set();
  for(const [ws,peer] of peers){
   const snap=snapshot.get(ws);
   if(peer.joined&&peer.mode==="input_v1"&&snap.partyId&&!snap.blocked&&nearDefeat(snap)&&recentContributor(peer))
    sharingParties.add(snap.partyId);
  }
  const results=[];
  for(const [ws,peer] of peers){
   const snap=snapshot.get(ws);
   if(!peer.joined||peer.mode!=="input_v1"||snap.blocked||!nearDefeat(snap))continue;
   const shared=snap.partyId&&sharingParties.has(snap.partyId);
   if(!recentContributor(peer)&&!shared)continue;
   if(peer.accountId&&repository){
    if(!peer.characterId)continue;
    try{
     const selected=peer.characterId,epoch=peer.selectionEpoch||0;
     const mutationId=rewardId(source==="grove_sentinel"?instanceId:"sky-"+instanceId,revision,selected);
     const receipt=await repository.applyEarnedReward({accountId:peer.accountId,
      characterId:selected,mutationId,
      xp:reward.xp,coins:reward.coins,items:{[reward.item]:reward.quantity},quests:{[reward.quest]:1}});
     // Selecting a different character during the DB await cannot redirect the payout.
     if(!current(ws,peer,selected,epoch))continue;
     const snapshot=await repository.progressionForAccount(peer.accountId,selected);
     if(!current(ws,peer,selected,epoch))continue;
     if(!snapshot)throw Error("character_not_found");
     adopt(peer,snapshot,selected,epoch);
     send(ws,{type:"progression_reward",scope:"verified_character",source,
      earned:{xp:reward.xp,coins:reward.coins,[reward.item]:1},duplicate:!!receipt.duplicate,receipt_id:mutationId,revision});
     send(ws,stateOf(peer,true));
     results.push({id:peer.id,scope:"verified_character",shared:!!shared});
    }catch{
     send(ws,{type:"error",code:"progression_save_unavailable"});
    }
   }else if(!peer.accountId){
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
    results.push({id:peer.id,scope:"session_only",shared:!!shared});
   }
  }
  return results;
 }
 async function awardBellActivation(participants,revision,context){
  // Ringing requires standing at the bell, but completion can come up to
  // WINDOW_MS later: without a payout-time proximity check a ringer could
  // leave (or be carried across the map) and still collect. Require the
  // server-side completion point and pay only participants still within
  // PARTY_SHARE_RADIUS of it, positions snapshotted before any DB await.
  // Fail closed without context, same rule as awardDefeat.
  if(!context||!Number.isFinite(context.x)||!Number.isFinite(context.z)||!Number.isFinite(context.at))
   throw Error("invalid_bell_context");
  const positions=new Map([...peers].map(([ws,peer])=>[ws,{x:peer.x,z:peer.z,blocked:blockedFromOverworld(peer)}]));
  const results=[];
  for(const [ws,peer] of peers){
   const entry=participants.get(peer.id);
   if(!entry||!peer.joined||peers.get(ws)!==peer||peer.mode!=="input_v1")continue;
   const pos=positions.get(ws);
   if(pos.blocked||!nearDefeat(pos.x,pos.z,context))continue;
   if((entry.accountId||null)!==(peer.accountId||null)||
      (entry.characterId||null)!==(peer.characterId||null))continue;
   if(peer.accountId&&repository){
    if(!peer.characterId)continue;
    const selected=peer.characterId,epoch=peer.selectionEpoch||0;
    const mutationId=rewardId("bell-"+instanceId,revision,selected);
    try{
     const receipt=await repository.applyEarnedReward({accountId:peer.accountId,
      characterId:selected,mutationId,
      xp:BELL_REWARD.xp,coins:BELL_REWARD.coins,items:{},quests:{harmony_vigil:1}});
     if(!current(ws,peer,selected,epoch))continue;
     const snapshot=await repository.progressionForAccount(peer.accountId,selected);
     if(!current(ws,peer,selected,epoch))continue;
     if(!snapshot)throw Error("character_not_found");
     adopt(peer,snapshot,selected,epoch);
     send(ws,{type:"progression_reward",scope:"verified_character",source:"chimecross_harmony_bell",
      earned:{...BELL_REWARD},duplicate:!!receipt.duplicate,receipt_id:mutationId,revision});
     send(ws,stateOf(peer,true));
     results.push({id:peer.id,scope:"verified_character"});
    }catch{send(ws,{type:"error",code:"progression_save_unavailable"})}
   }else if(!peer.accountId){
    if(!guestOnce(peer,"bell",revision))continue;
    const current=peer.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
    const raised=advanceXp(current.level,current.xp,BELL_REWARD.xp);
    current.level=raised.level;current.xp=raised.xp;current.coins+=BELL_REWARD.coins;
    current.quests.harmony_vigil=Math.min(5,(current.quests.harmony_vigil||0)+1);
    peer.trialProgress=current;
    send(ws,{type:"progression_reward",scope:"session_only",source:"chimecross_harmony_bell",
     earned:{...BELL_REWARD},revision});
    send(ws,stateOf(peer));results.push({id:peer.id,scope:"session_only"});
   }
  }
  return results;
 }
 async function awardDungeon(runId,entries){
  // Capture identities before any await; never redirect a payout on character switch.
  const targets=entries.map(([ws,p])=>({ws,p,account:p.accountId,character:p.characterId,epoch:p.selectionEpoch||0}));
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
 }
 async function awardFenVault(runId,entries){
  const results=await Promise.allSettled(entries.map(([ws,p])=>awardLiving(ws,p,{source:"siltbound_vault",key:"dungeon:willowmere_fen:"+runId,xp:90,coins:18,item:"vault_shard",quest:"fen_vault_clear"})));
  if(results.some(r=>r.status==="rejected"))throw Error("dungeon_reward_unavailable");
 }
 async function awardLiving(ws,p,reward){
  const character=p.characterId,epoch=p.selectionEpoch||0,account=p.accountId;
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
 }
 async function awardExploration(ws,p,landmark,sharedBy=null){
  // Once per character, ever: the deterministic receipt id makes reconnects,
  // restarts and re-entries idempotent in the repository. A duplicate
  // receipt means a previous session already discovered it — mark seen and
  // stay silent instead of re-toasting. Guests are session-only.
  if(!p.joined||p.mode!=="input_v1"||blockedFromOverworld(p))return false;
  // Party exploration sharing (owner mandate 2026-12-18): a fresh discovery
  // shares with party members (max 4) the server places within
  // PARTY_SHARE_RADIUS of the landmark at the discovery moment — exploring
  // together levels together, but no AFK leeching across the map. Snapshot
  // candidates synchronously, before any DB await; shared awards never
  // re-share, and each recipient's own once-ever receipt still applies.
  const shareCandidates=[];
  if(!sharedBy&&p.partyId&&Number.isFinite(landmark.x)&&Number.isFinite(landmark.z)){
   for(const [otherWs,other] of peers){
    if(other===p||!other.joined||other.mode!=="input_v1"||blockedFromOverworld(other))continue;
    if(other.partyId!==p.partyId)continue;
    if(!Number.isFinite(other.x)||!Number.isFinite(other.z))continue;
    if(Math.hypot(other.x-landmark.x,other.z-landmark.z)<=PARTY_SHARE_RADIUS)
     shareCandidates.push([otherWs,other]);
    if(shareCandidates.length>=3)break;
   }
  }
  const shareWithParty=async()=>{
   for(const [otherWs,other] of shareCandidates){
    if(!other.joined||other.partyId!==p.partyId||peers.get(otherWs)!==other)continue;
    await awardExploration(otherWs,other,landmark,p.name||"A party member").catch(()=>false);
   }
  };
  const key=(p.characterId||"guest")+":"+landmark.id;
  const seen=p.explorationSeen||(p.explorationSeen=new Set());
  if(seen.has(key))return false;
  if(Date.now()<(p.explorationRetryAt||0))return false;
  seen.add(key);
  const earned={xp:landmark.xp,coins:0};
  const packet=scope=>({type:"progression_reward",scope,
   source:"exploration:"+landmark.id,name:landmark.name,earned,
   ...(sharedBy?{shared:true,discovered_by:sharedBy}:{}),
   ...(landmark.hint?{hint:landmark.hint,material:landmark.material}:{})});
  if(p.accountId&&repository){
   if(!p.characterId){seen.delete(key);return false}
   const selected=p.characterId,epoch=p.selectionEpoch||0;
   const mutationId=rewardId("explore:"+landmark.id,0,selected);
   try{
    const receipt=await repository.applyEarnedReward({accountId:p.accountId,
     characterId:selected,mutationId,xp:landmark.xp,coins:0,items:{},quests:{}});
    if(receipt.duplicate)return false;
    // Fresh discovery is committed; share even if the discoverer switched
    // character during the await (candidates were snapshotted up front).
    await shareWithParty();
    if(!current(ws,p,selected,epoch))return true;
    const snapshot=await repository.progressionForAccount(p.accountId,selected);
    if(!current(ws,p,selected,epoch))return true;
    if(!snapshot)throw Error("character_not_found");
    adopt(p,snapshot,selected,epoch);
    send(ws,{...packet("verified_character"),receipt_id:mutationId});
    send(ws,stateOf(p,true));
    return true;
   }catch{
    // Transient save failure: un-mark so a later tick retries; never fall
    // back to guest rewards for a verified character.
    seen.delete(key);
    p.explorationRetryAt=Date.now()+10000;
    send(ws,{type:"error",code:"progression_save_unavailable"});
    return false;
   }
  }
  if(p.accountId){seen.delete(key);return false}
  const state=p.trialProgress||{level:1,xp:0,coins:0,inventory:{},quests:{}};
  const raised=advanceXp(state.level,state.xp,landmark.xp);
  state.level=raised.level;state.xp=raised.xp;
  p.trialProgress=state;
  send(ws,packet("session_only"));
  send(ws,stateOf(p));
  await shareWithParty();
  return true;
 }
 return {onJoin,onCharacterSelected,awardDefeat,awardBellActivation,awardDungeon,awardFenVault,awardLiving,awardExploration,stateOf};
}
module.exports={createWorldProgression,rewardId,REWARD,BELL_REWARD,PARTY_SHARE_RADIUS,CONTRIBUTION_WINDOW_MS,defeatEligible,nearDefeat,blockedFromOverworld};
