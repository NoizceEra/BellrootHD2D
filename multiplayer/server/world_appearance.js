"use strict";
// Render-only outfit metadata; not inventory or ownership validation.
// Restrict layer IDs to assets that actually exist to avoid forcing invalid Godot loads.
const OUTFITS = new Set([
  "robe0", "robe1", "robe2", "leather0", "leather1", "leather2",
  "plate0", "plate1", "plate2", "boughwarden",
  "sky_robe", "sky_ranger", "sky_dancer", "sky_rider", "sky_plate"
]);
const HATS = new Set([
  "none", "hood", "wizard", "helm", "skyhalo", "skyfeather",
  "skymask", "skygoggles", "skybastion", "boughcap"
]);
const WEAPONS = /^(?:staff[0-4]|sword[0-3]|hook[0-3]|bow[0-3]|hammer[0-3]|lance0)$/;
const DEFAULT_LOOK = Object.freeze({
  bellstaff: "look:robe0.hood.staff0",
  bow: "look:leather0.none.bow0",
  blades: "look:leather0.none.sword0",
  hammer: "look:plate0.helm.hammer0",
  windhook: "look:leather0.none.hook0",
  sage: "look:robe0.hood.staff0"
});
// Seven positional FieldWardrobe slots mirror the Godot renderer. No paths,
 // arbitrary colors, scripts or stat data can enter this protocol.
const FIELD_SLOTS=Object.freeze([
 ["barkplate","reedmantle","mistward-mantle"],
 ["orchard-breeches","reed-trousers","dusk-trousers"],
 ["acorn-boots","mudstep-boots","lantern-treads"],
 ["acorn-circlet","mistcap","hollow-harvest","bellward-greathelm","hushwood-hood"],
 ["moss-carver-mask","brass-spectacles","porcelain-mask"],
 ["reed-whistle","grass-blade"],
 ["rootbound-staff","tidebell-staff","foxfire-staff"]
].map(a=>Object.freeze(a)));
function sanitizeLook(look, classId, field=false) {
 const fallback=Object.hasOwn(DEFAULT_LOOK,classId)?DEFAULT_LOOK[classId]:DEFAULT_LOOK.bellstaff;
 if(typeof look!=="string"||look.length>(field?220:80))return fallback;
 const sections=look.split("|");
 if(sections.length>2||(!field&&sections.length>1))return fallback;
 const parts=sections[0].match(/^look:([a-z0-9_]+)\.([a-z0-9_]+)\.([a-z0-9_]+)$/);
 if(!parts||!OUTFITS.has(parts[1])||!HATS.has(parts[2])||!WEAPONS.test(parts[3]))return fallback;
 if(sections.length===2){
  const slots=sections[1].split(",");
  if(slots.length!==7||!slots.some(Boolean)||slots.some((v,i)=>v!==""&&!FIELD_SLOTS[i].includes(v))||(!parts[3].startsWith("staff")&&slots[6]))return fallback;
 }
 return look;
}
function appearanceFor(look,field){return field?look:look.split("|")[0]}
module.exports={sanitizeLook,appearanceFor,FIELD_SLOTS};
