"use strict";
// Compatibility facade: the registry owns definitions, this owns economy rules.
const {content,active}=require("./world_content");
// Recipe discovery (owner mandate 2026-12-18: finding recipes by exploring).
// Tier 1 gear and cooking (mastery-gated) are known from the start. Tier>=2
// gear recipes are learned by holding the tier's signature material — found
// out in the world, not sold at the merchant — or by owning the finished
// piece (reverse-engineering). The repository persists learning; this is
// the pure rule, shared by gate, snapshot and client annotation.
const SIGNATURES={2:["driftglass"],3:["vault_shard"],4:["peal_petal","star_silk","fog_amber"]};
function createCatalog(compiled){
 const {items,recipes,callings}=compiled;
 function compatible(calling,id,slot){const i=items[id],c=Object.hasOwn(callings,calling)?callings[calling]:null;return !!(c&&i&&i.kind===slot&&i.style===c[slot])}
 function defaults(calling){const c=Object.hasOwn(callings,calling)?callings[calling]:callings.bellstaff;return {weapon:"w_"+c.weapon+"0",armour:"a_"+c.armour+"0"}}
 const signature=r=>(SIGNATURES[items[r.output]?.tier]||[]).find(m=>Object.hasOwn(r.materials||{},m))||null;
 const discoverable=r=>r.profession!=="cooking"&&(items[r.output]?.tier||0)>=2;
 const known=(r,learned,bag)=>!discoverable(r)||learned.has(r.id)||(bag[r.output]||0)>0||!!(signature(r)&&(bag[signature(r)]||0)>0);
 // Salvage sink (owner mandate 2026-12-18: crafting better gear needs a
 // material sink for spare drops). Per unit, floor(n/2) of each recipe
 // material, zeros dropped; never coins, never training XP. Componentwise
 // strictly below craft cost at every tier, so craft->salvage->recraft
 // always loses coins and materials (no farm). Only gear with a gear
 // recipe (tiers 1-4) salvages; materials, provisions and tier-0 starter
 // gear return {} and are rejected by the repository.
 const salvageYield=id=>{const r=Object.hasOwn(recipes,id)?recipes[id]:null;if(!r||r.profession==="cooking"||!active(items[id]))return {};const out={};for(const [mat,n]of Object.entries(r.materials||{})){const back=Math.floor(n/2);if(back>0)out[mat]=back}return out};
 return {items,recipes,compatible,defaults,active,signature,discoverable,known,salvageYield,CAP:60,STACK:999,MAX_COINS:1000000000};
}
module.exports={...createCatalog(content),createCatalog};
