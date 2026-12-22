"use strict";
// Exploration/mystery discovery (owner mandate 2026-12-18): leveling by
// exploring, not only quest/combat grinding. The server checks its own
// authoritative position for each input_v1 peer against authored landmarks
// and awards discovery XP exactly once per character (deterministic receipt
// in world_progression.awardExploration; guests session-only). No client
// message can claim a discovery — there is no client message at all.
// Landmarks sit away from spawns (no join-and-collect) at standable points
// verified against world_movement geometry; gather-site landmarks reuse the
// living-world authored site coordinates from content/world.json.
// 4u: nearest landmark (Chimecross root patch) is 4.8u from spawn, so
// joining never auto-collects; the player must actually walk there.
// Material hints (2026-12-19): gather-site landmarks carry the material that
// actually spawns there (content/world.json sites, same coordinates) and a
// server-authored hint tying exploration to crafting — signature materials
// (Driftglass T2, Fog Amber T4) teach their tier's recipes when held
// (world_economy_catalog SIGNATURES). Hint text is data, never client input;
// a test pins material ids to the catalog and signature hints to their tier.
const DISCOVERY_RADIUS=4;
const LANDMARKS=Object.freeze({
 chimecross:Object.freeze([
  {id:"chimecross_root_patch",name:"Root Fibre Patch",x:2.8,z:-2.5,xp:12,material:"root_fibre",hint:"Root Fibre grows here — gather it for your first crafted gear."},
  {id:"chimecross_iron_patch",name:"Iron Bloom Patch",x:7,z:5,xp:12,material:"iron_bloom",hint:"Iron Bloom blooms here — the metal heart of early weapons and armour."},
  {id:"chimecross_far_rise_ne",name:"Chimecross Far Rise",x:28,z:28,xp:24},
  {id:"chimecross_far_rise_nw",name:"Chimecross Far Rise",x:-28,z:28,xp:24},
  {id:"chimecross_far_hollow_se",name:"Chimecross Far Hollow",x:28,z:-28,xp:24},
  {id:"chimecross_far_hollow_sw",name:"Chimecross Far Hollow",x:-28,z:-28,xp:24},
 ]),
 cloudgrove:Object.freeze([
  {id:"cloudgrove_sky_glass",name:"Driftglass Perch",x:33,z:-175,xp:18,material:"driftglass",hint:"Driftglass gathers here — holding it teaches tier 2 recipes."},
  // Island-centre landmarks (scripts/cloudgrove.gd ISLES + CENTRE
  // 30,-170): cloudgrove is the largest server map but had one
  // landmark; these reward walking its authored isles like the
  // chimecross far rises. Centres nudged only where a blocker sits
  // on the exact centre (Cloudbell). The sky_fibre gather site
  // (27,-154) is 3.2u from spawn, inside the discovery radius, so
  // it deliberately gets no landmark — joining must never collect.
  {id:"cloudgrove_dewdrift",name:"Dewdrift Nursery",x:-20,z:-174,xp:18},
  {id:"cloudgrove_kitefen",name:"Kitefen Terraces",x:30,z:-138,xp:18},
  {id:"cloudgrove_cloudbell",name:"Cloudbell Overlook",x:78,z:-172,xp:18},
  {id:"cloudgrove_silverwind",name:"Silverwind Gardens",x:129,z:-173,xp:24},
  {id:"cloudgrove_galecrest",name:"Galecrest Verge",x:59,z:-232,xp:24},
 ]),
 reedmarsh:Object.freeze([
  {id:"reedmarsh_reed_iron",name:"Marsh Iron Bloom",x:145,z:-34,xp:12,material:"iron_bloom",hint:"Iron Bloom thrives in the marsh too — a second source for crafting metal."},
  {id:"reedmarsh_far_bank_east",name:"Reedmarsh Far Bank",x:165,z:-45,xp:24},
  {id:"reedmarsh_far_bank_west",name:"Reedmarsh Far Bank",x:115,z:-45,xp:24},
 ]),
 willowmere_fen:Object.freeze([
  {id:"fen_west_sluice",name:"Western Sluice",x:-111,z:-146.6,xp:18,material:"root_fibre",hint:"Root Fibre tangles the western sluice — gather while you are here."},
  {id:"fen_east_sluice",name:"Eastern Sluice",x:-89,z:-146.6,xp:18,material:"fog_amber",hint:"Fog Amber settles at the eastern sluice — holding it teaches tier 4 recipes."},
  {id:"fen_far_mire",name:"Lilyglass Far Mire",x:-120,z:-155,xp:24},
 ]),
 lebellia:Object.freeze([
  {id:"lebellia_quarter_ne",name:"Lebellia Far Quarter",x:480,z:55,xp:18},
  {id:"lebellia_quarter_nw",name:"Lebellia Far Quarter",x:360,z:55,xp:18},
  {id:"lebellia_quarter_se",name:"Lebellia Far Quarter",x:480,z:-55,xp:18},
  {id:"lebellia_quarter_sw",name:"Lebellia Far Quarter",x:360,z:-55,xp:18},
 ]),
});
// Pure check: landmarks of `map` within DISCOVERY_RADIUS of the server-side
// position. Fail closed on non-finite positions or unknown maps.
function discoveriesAt(map,x,z){
 const list=LANDMARKS[map];
 if(!list||!Number.isFinite(x)||!Number.isFinite(z))return [];
 return list.filter(l=>Math.hypot(x-l.x,z-l.z)<=DISCOVERY_RADIUS);
}
module.exports={LANDMARKS,DISCOVERY_RADIUS,discoveriesAt};
