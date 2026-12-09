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
function sanitizeLook(look, classId) {
  if (typeof look !== "string" || look.length > 80) return DEFAULT_LOOK[classId];
  const parts = look.match(/^look:([a-z0-9_]+)\.([a-z0-9_]+)\.([a-z0-9_]+)$/);
  if (!parts || !OUTFITS.has(parts[1]) || !HATS.has(parts[2]) ||
      !WEAPONS.test(parts[3])) return DEFAULT_LOOK[classId];
  return look;
}
module.exports={sanitizeLook};
