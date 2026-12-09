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
 ["barkplate","reedmantle","mistward-mantle","amberplate","moonweave-coat","rosewood-cloak", "willow-silk-coat","wayfarer-coat","hearth-apron","archive-robe","blossom-festival","marsh-scout","rootwarden-mail","shell-knight","royal-guardian","reedmerchant-vest","fishermans-oilcoat","snowbough-parka","lantern-guard","ember-sentinel","cloudpilgrim-mantle"],
 ["orchard-breeches","reed-trousers","dusk-trousers","amber-breeches","moon-trousers", "lotusweave-trousers","guard-greaves","fisher-waders"],
 ["acorn-boots","mudstep-boots","lantern-treads","brassstep-boots","frost-treads", "reedlace-boots","shellguard-boots","snowbough-boots"],
 ["acorn-circlet","mistcap","hollow-harvest","bellward-greathelm","hushwood-hood","sunleaf-circlet","twilight-cap","amber-greathelm","willowleaf-cap", "shellkeeper-circlet","wayfarer-hat","blossom-crown","rootwarden-crest","royal-laurel","reedbrim-hat","snowbough-bonnet","sunbell-diadem"],
 ["moss-carver-mask","brass-spectacles","porcelain-mask","moonstone-mask","silver-spectacles","reedglass-mask", "pearlveil-mask"],
 ["reed-whistle","grass-blade","amber-whistle", "riversong-whistle"],
 ["rootbound-staff","tidebell-staff","foxfire-staff","moonfire-staff","sunleaf-blade","moonweave-bow","amber-maul","silver-reedhook","lotus-oracle-staff","briar-rapier","galevine-hook","shellforge-hammer","thornsong-bow","starbloom-scepter","amberglass-sword","reedharvest-hook","bellfoundry-maul","silverwing-bow"]
].map(a=>Object.freeze(a)));
const SKIN_FAMILY=Object.freeze({"rootbound-staff":"staff","tidebell-staff":"staff","foxfire-staff":"staff","moonfire-staff":"staff","sunleaf-blade":"sword","moonweave-bow":"bow","amber-maul":"hammer","silver-reedhook":"hook","lotus-oracle-staff":"staff","briar-rapier":"sword","galevine-hook":"hook","shellforge-hammer":"hammer","thornsong-bow":"bow","starbloom-scepter":"staff","amberglass-sword":"sword","reedharvest-hook":"hook","bellfoundry-maul":"hammer","silverwing-bow":"bow"});
function sanitizeLook(look, classId, field=false) {
 const fallback=Object.hasOwn(DEFAULT_LOOK,classId)?DEFAULT_LOOK[classId]:DEFAULT_LOOK.bellstaff;
 if(typeof look!=="string"||look.length>(field?220:80))return fallback;
 const sections=look.split("|");
 if(sections.length>2||(!field&&sections.length>1))return fallback;
 const parts=sections[0].match(/^look:([a-z0-9_]+)\.([a-z0-9_]+)\.([a-z0-9_]+)$/);
 if(!parts||!OUTFITS.has(parts[1])||!HATS.has(parts[2])||!WEAPONS.test(parts[3]))return fallback;
 if(sections.length===2){
  const slots=sections[1].split(",");
  if(slots.length!==7||!slots.some(Boolean)||slots.some((v,i)=>v!==""&&!FIELD_SLOTS[i].includes(v))||(slots[6]&&SKIN_FAMILY[slots[6]]!==parts[3].slice(0,-1)))return fallback;
 }
 return look;
}
function appearanceFor(look,field){return field?look:look.split("|")[0]}
module.exports={sanitizeLook,appearanceFor,FIELD_SLOTS};
