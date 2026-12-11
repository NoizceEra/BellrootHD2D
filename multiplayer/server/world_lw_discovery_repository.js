"use strict";
// LB13 append-only ownership history: record an actual new server-side acquisition
// inside its economy transaction. Existing holdings are not backfilled.
const {items,active}=require("./world_economy_catalog");
const gearId=id=>typeof id==="string"&&items[id]&&active(items[id])&&["weapon","armour"].includes(items[id].kind);
async function recordAcquisitions(c,characterId,before,after){
 const newly=Object.keys(after||{}).filter(id=>gearId(id)&&Number.isSafeInteger(after[id])&&after[id]>0&&!((before||{})[id]>0));
 for(const id of newly)await c.query("INSERT INTO character_discoveries(character_id,item_id) VALUES($1,$2) ON CONFLICT(character_id,item_id) DO NOTHING",[characterId,id]);
 return newly.length;
}
function renderHistory(raw,inventory){
 if(!Array.isArray(raw))return [];
 return [...new Set(raw)].filter(id=>gearId(id)).sort().map(id=>({id,name:items[id].name,kind:items[id].kind,held:Number.isSafeInteger(inventory?.[id])&&inventory[id]>0}));
}
module.exports={recordAcquisitions,renderHistory};
