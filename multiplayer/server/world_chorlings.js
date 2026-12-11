"use strict";
// Shared companionship is earned by existing authoritative quest receipts.
// No client save, inventory or cosmetic identifier grants combat entitlement.
const {loadoutFor}=require("./world_loadout");
const {preview}=require("./world_chorling_awakenings");
const KITS=Object.freeze({
 drizzlet:{name:"Rain Spit",quest:"grove_vigil",unlock:0,effect:"damage",power:12,cost:8,cooldown:6000},
 puffernote:{name:"Gust Guard",quest:"harmony_vigil",unlock:1,effect:"ward",power:18,cost:10,cooldown:10000},
 mossbell:{name:"Mossmend",quest:"reedmarsh_vigil",unlock:1,effect:"mend",power:22,cost:12,cooldown:10000},
 hushcap:{name:"Hushing Spores",quest:"research_pealbud",unlock:1,effect:"delay",power:1200,cost:12,cooldown:11000},
 cindersong:{name:"Ember Peck",quest:"research_starspool",unlock:1,effect:"damage",power:16,cost:12,cooldown:7000},
 knockroot:{name:"Rootknock",quest:"research_fogwarden",unlock:1,effect:"ward",power:24,cost:14,cooldown:12000},
 thundersnoot:{name:"Thunder Sneeze",quest:"sky_warden_vigil",unlock:1,effect:"damage",power:24,cost:20,cooldown:14000},
 glimmermoth:{name:"Glimmer Dust",quest:"cloudgrove_beacons",unlock:1,effect:"mark",power:20,cost:12,cooldown:12000},
 lilychime:{name:"Lilyglass Echo",quest:"fen_sluice_vigil",unlock:2,effect:"energy",power:18,cost:0,cooldown:14000}
});
function ready(p){return p.companionAuthority===true&&p.mode==="input_v1"&&loadoutFor(p).ready&&(!p.pendingCharacter||p.selectionCommitted===true)}
function progress(p,k){const v=p.trialProgress?.quests?.[k.quest];return Number.isSafeInteger(v)?Math.max(0,Math.min(5,v)):0}
function owned(p,id){return ready(p)&&typeof id==="string"&&Object.hasOwn(KITS,id)&&progress(p,KITS[id])>=KITS[id].unlock}
function ability(p){
 if(!owned(p,p.companion))return null;
 const k=KITS[p.companion],n=progress(p,k),rank=n>=5?2:n>=3?1:0;
 return {...k,id:"chorling",power:Math.round(k.power*(1+.1*rank)),rank};
}
function state(p){
 return {type:"companion_state",scope:p.accountId?"verified_character":"session_only",ready:ready(p),active:owned(p,p.companion)?p.companion:"",
  roster:Object.entries(KITS).map(([id,k])=>{
   const mastery=ready(p)&&progress(p,k)>=5?2:ready(p)&&progress(p,k)>=3?1:0;
   const form=preview(id,{verified:!!(p.accountId&&p.characterId&&ready(p)),owned:owned(p,id),mastery});
   if(form&&p.chorlingForms===true&&form.status==="eligible_preview"){form.available=true;form.selected=Array.isArray(p.trialProgress?.companionForms)&&p.trialProgress.companionForms.includes(id)}
   return {id,name:k.name,quest:k.quest,required:k.unlock,progress:ready(p)?progress(p,k):0,owned:owned(p,id),effect:k.effect,cost:k.cost,cooldown_ms:k.cooldown,mastery,...(form?{awakening_preview:form}:{})};
  })};
}
module.exports={KITS,ready,owned,ability,state};
