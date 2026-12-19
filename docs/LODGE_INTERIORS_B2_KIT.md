# Lodge interiors kit, batch 2 (six lodges)

12 props, 2 per room, built and placed in the same slice for the
six lodges, the thinnest interior set at 2 bespoke GLBs each
after willowmere b2 (#271). Generator:
`tools/build_lodge_interiors_b2.py` (Blender headless). Assets:
`art/models/lodge_interiors_b2/` (+ `MANIFEST.json`, packed to
the `tools/pack_kit_glbs.py` format: quantized normals/COLOR_0,
no UVs). Placement: `scripts/lodge_b2_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/lodge_b2_placement_smoke.gd`. Shot:
`tools/lodge_b2_rooms_shot.gd`.

Each pair extends the lodge keeper trade (batch 1) with
guest-facing props in that lodge's palette — no generic
furniture set:

| Room | Keeper trade | Props |
|---|---|---|
| lodge_marsh | Reedmarsh plank/stew | marsh_wader_drying_rack, marsh_lily_tea_cart |
| lodge_amber | Amber vane/chime | amber_resin_lamp_stand, amber_travel_cloak_stand |
| lodge_glass | Glasswater brewing/vial | glass_stillwater_filter_stand, glass_mist_vial_warmer |
| lodge_ember | Emberdeep kiln/tonic | ember_coal_scupper_stand, ember_ash_glaze_shelf |
| lodge_star | Starfall chart/orrery | star_meteor_shard_case, star_night_watch_perch |
| lodge_root | Last Lantern lantern/shard | root_guest_lantern_shelf, root_rootheart_quilt_rack |

Blank labels/charts only (no text/numerals); lantern motif;
Chorling perch open, never caged; no frog ally props; weather
fixed per region, no player weather bells. 2.5D: props are set
dressing inside the fixed authored camera frame, silhouettes
readable from the room camera.

Placement: each pair flanks the entry on the south wall
(x +-3.5, z 3.55, scale 0.9). Batch-1 lodge props (west/east
walls), bed NW, keeper counter centre-north, hospitality table
SE, entry corridor and entry/rest/inspect/chest/gather/counter
spots stay clear (smoke-checked against manifest footprints).
Colliders on all 12. Shared vertex-colour material, shadow off,
no new lights: +2 draw calls per lodge room, none outdoors
(C04.7/C04.8).

Weight: lean by design — avg 28.0 KB / 559 tris per prop (kit
budget 1500 tris, ratchet note #232 avg <=850), pulling kit
average bytes/tris down for the quality ratchet.

Next interior slice: lebellia civic b3 (observatory + posthouse)
or chimecross b2 audit.
