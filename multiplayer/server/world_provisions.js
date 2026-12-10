"use strict";
// Server-owned, single-use field nourishment. Values are additional materials
// on the next successful ordinary gathering reward, never supplied by clients.
const KEY="_server_provision_gathering";
const BONUSES=Object.freeze({rootleaf_broth:1,pealpetal_tea:2,fen_lantern_stew:3});
const bonusFor=id=>typeof id==="string"&&Object.hasOwn(BONUSES,id)?BONUSES[id]:0;
const validBonus=n=>Number.isSafeInteger(n)&&n>=1&&n<=3?n:0;
module.exports={KEY,bonusFor,validBonus};
