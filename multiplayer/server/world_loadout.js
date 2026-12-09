"use strict";
// Shared-world equipment is earned from the server inventory ledger, never from
// the local checkpoint or cosmetic appearance. Unlocks are derived, not mutable.
const CALLINGS=Object.freeze({
 bellstaff:{weapon:"staff",armour:"light",name:"Bell Staff"},
 bow:{weapon:"bow",armour:"medium",name:"Resonance Bow"},
 blades:{weapon:"sword",armour:"medium",name:"Chime Blade"},
 hammer:{weapon:"hammer",armour:"heavy",name:"Chime Hammer"},
 windhook:{weapon:"hook",armour:"medium",name:"Windhook"},
 sage:{weapon:"staff",armour:"light",name:"Bell Staff"}
});
const WEAPON_LABEL={staff:"Staff",bow:"Bow",sword:"Blade",hammer:"Hammer",hook:"Hook"};
const ARMOUR_LABEL={light:["Cloth Robe","Mistweave Robe","Chorus Vestment"],
 medium:["Leather Jerkin","Rootbark Jerkin","Chorus Leathers"],
 heavy:["Plate Armour","Silverpeal Plate","Chorus Plate"]};
function loadoutFor(peer){
 const calling=Object.hasOwn(CALLINGS,peer.classId)?peer.classId:"bellstaff";
 const kit=CALLINGS[calling];
 // A verified character has no usable ledger until its own selection is loaded.
 const verified=Boolean(peer.accountId&&peer.characterId);
 const ready=!peer.accountId||(verified&&peer.progressionCharacterId===peer.characterId&&
   peer.progressionEpoch===(peer.selectionEpoch||0));
 const raw=ready?peer.trialProgress?.inventory?.sentinel_leaf:0;
 const leaves=Number.isSafeInteger(raw)&&raw>=0?raw:0;
 const weaponTier=leaves>=5?2:leaves>=1?1:0;
 const armourTier=leaves>=5?2:leaves>=3?1:0;
 return {scope:verified?"verified_character":"session_only",ready,calling,leaves,
  weapon:{id:"w_"+kit.weapon+weaponTier,tier:weaponTier,
   name:weaponTier===0?kit.name:(weaponTier===1?"Silverpeal ":"Chorus ")+WEAPON_LABEL[kit.weapon]},
  armour:{id:"a_"+kit.armour+armourTier,tier:armourTier,name:ARMOUR_LABEL[kit.armour][armourTier]},
  power_percent:weaponTier*10,pulse_ward_percent:armourTier*10,
  next_unlock:leaves<1?1:leaves<3?3:leaves<5?5:null};
}
function damageWithLoadout(peer,base){
 return Math.round(base*(100+loadoutFor(peer).power_percent)/100);
}
function pulseDrainWithLoadout(peer,cost){
 return Math.ceil(cost*(100-loadoutFor(peer).pulse_ward_percent)/100);
}
module.exports={loadoutFor,damageWithLoadout,pulseDrainWithLoadout};
