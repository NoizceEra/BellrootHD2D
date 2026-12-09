"use strict";
// Compatibility facade: the registry owns definitions, this owns economy rules.
const {content,active}=require("./world_content");
function createCatalog(compiled){
 const {items,recipes,callings}=compiled;
 function compatible(calling,id,slot){const i=items[id],c=Object.hasOwn(callings,calling)?callings[calling]:null;return !!(c&&i&&i.kind===slot&&i.style===c[slot])}
 function defaults(calling){const c=Object.hasOwn(callings,calling)?callings[calling]:callings.bellstaff;return {weapon:"w_"+c.weapon+"0",armour:"a_"+c.armour+"0"}}
 return {items,recipes,compatible,defaults,active,CAP:60,STACK:999,MAX_COINS:1000000000};
}
module.exports={...createCatalog(content),createCatalog};
