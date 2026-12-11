"use strict";
// LW08 read-only projection. Current holdings are not lifetime collection history.
// Caller must supply a selected character's authoritative snapshot; no client data.
const {items,active}=require("./world_economy_catalog");
const {loadoutFor}=require("./world_loadout");
const Ch=require("./world_chorlings");
const {renderHistory}=require("./world_lw_discovery_repository");
function collectionSnapshot(peer){
 const ready=!!(peer.accountId&&peer.characterId&&peer.mode==="input_v1"&&loadoutFor(peer).ready&&(!peer.pendingCharacter||peer.selectionCommitted===true));
 if(!ready)return {scope:"verified_character",ready:false,gear:[],companions:[]};
 const inventory=peer.trialProgress?.inventory;
 const gear=Object.entries(items).filter(([id,i])=>active(i)&&["weapon","armour"].includes(i.kind)&&inventory&&Object.hasOwn(inventory,id)&&Number.isSafeInteger(inventory[id])&&inventory[id]>0)
  .map(([id,i])=>({id,name:i.name,kind:i.kind})).sort((a,b)=>a.id.localeCompare(b.id));
 const companions=Object.keys(Ch.KITS).filter(id=>Ch.owned(peer,id)).map(id=>({id,name:id[0].toUpperCase()+id.slice(1),kind:"companion"}));
 return {scope:"verified_character",ready:true,gear,companions,...(Array.isArray(peer.trialProgress?.discoveredGear)?{history:renderHistory(peer.trialProgress.discoveredGear,inventory)}:{})};
}
module.exports={collectionSnapshot};
