"use strict";
const items=Object.create(null),recipes=Object.create(null);
function item(id,name,kind,extra={}){items[id]=Object.freeze({id,name,kind,...extra})}
item("sentinel_leaf","Sentinel Leaf","material",{sell:3});
item("driftglass","Driftglass","material",{sell:5});
item("vault_shard","Vault Shard","material",{sell:8});
item("root_fibre","Root Fibre","material",{buy:4,sell:1,stock:100});
item("iron_bloom","Iron Bloom","material",{buy:9,sell:3,stock:60});
const weaponNames={staff:"Staff",bow:"Bow",sword:"Blade",hammer:"Hammer",hook:"Hook"};
const armourNames={light:"Robes",medium:"Leathers",heavy:"Plate"};
const callings={bellstaff:["staff","light"],sage:["staff","light"],bow:["bow","medium"],blades:["sword","medium"],hammer:["hammer","heavy"],windhook:["hook","medium"]};
for(const [kind,names,prefix] of [["weapon",weaponNames,"w"],["armour",armourNames,"a"]]){
 for(const [style,name]of Object.entries(names)){
  for(let tier=0;tier<=3;tier++){
   const id=prefix+"_"+style+tier;
   item(id,["Apprentice","Silverpeal","Chorus","Underroot"][tier]+" "+name,kind,{style,tier,sell:tier===0?0:12*tier,...(tier===1?{buy:30,stock:10}:{})});
   if(tier>0)recipes[id]=Object.freeze({id,name:items[id].name,output:id,coins:tier*6,materials:tier===1?{sentinel_leaf:1,root_fibre:2}:tier===2?{sentinel_leaf:2,driftglass:1,iron_bloom:1}:{driftglass:2,vault_shard:1,iron_bloom:2}});
  }
 }
}
function compatible(calling,id,slot){const i=items[id],c=callings[calling];return !!(c&&i&&i.kind===slot&&i.style===c[slot==="weapon"?0:1])}
function defaults(calling){const c=callings[calling]||callings.bellstaff;return {weapon:"w_"+c[0]+"0",armour:"a_"+c[1]+"0"}}
const CAP=60,STACK=999,MAX_COINS=1000000000;
module.exports={items:Object.freeze(items),recipes:Object.freeze(recipes),compatible,defaults,CAP,STACK,MAX_COINS};
