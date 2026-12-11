"use strict";
// LW04 read-only contribution recognition. Never accepts client reputation.
const FACTIONS=Object.freeze([
 Object.freeze({id:"lantern_concord",name:"Lantern Concord"}),
 Object.freeze({id:"windwright_circle",name:"Windwright Circle"}),
 Object.freeze({id:"rootsong_archive",name:"Rootsong Archive"})
]);
function recognition(points){
 if(!Number.isSafeInteger(points)||points<0||points>60)throw Error("invalid_faction_points");
 return {faction_id:FACTIONS[0].id,name:FACTIONS[0].name,points,rank:points>=25?"Steward":points>=10?"Ally":"Visitor",next:points>=25?null:points>=10?25:10};
}
module.exports={FACTIONS,recognition};
