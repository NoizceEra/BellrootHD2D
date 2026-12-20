# Hinterland interiors kit, batch 3 (six resident rooms)

12 props, 2 per room, built and placed in the same slice for the
six batch-1 hinterland resident rooms, the thinnest interior set
at 2 bespoke GLBs each after lodge b2 (#280). Generator:
`tools/build_hinterland_interiors_b3.py` (Blender headless; packs
to the `tools/pack_kit_glbs.py` format in-script: quantized
normals/COLOR_0, no UVs). Assets:
`art/models/hinterland_interiors_b3/` (+ `MANIFEST.json`).
Placement: `scripts/hinterland_b3_interior_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/hinterland_b3_placement_smoke.gd`. Shot:
`tools/hinterland_b3_rooms_shot.gd`.

Each pair extends the resident trade (batch 1) and the room's
chorling — no generic furniture set:

| Room | Resident | Props |
|---|---|---|
| bramble_cabin | Alder, Woodland keeper | bramble_trail_marker_rack, bramble_wickbun_bark_perch |
| clover_pavilion | Pippa, Seed gardener | clover_missing_season_wreath, clover_seedling_mist_bench |
| oldroot_shrine | Sedge, Wayside keeper | oldroot_waystone_perch_shelf, oldroot_root_candle_stand |
| moonreed_hut | Nerin, Reedweaver | moonreed_highwater_mark_post, moonreed_woven_mat_rack |
| shellsong_vault | Tallow, Shell archivist | shellsong_undated_drawing_easel, shellsong_thimblecrab_shell_perch |
| tideglass_lodge | Mallow, Marsh host | tideglass_journey_ribbon_rack, tideglass_guest_hammock_frame |

Story details: the season wreath leaves one gap empty (the
missing season); the high-water post carries blank tide marks
matching Nerin's doorway; the easel holds the undated guest's
shell-nest drawing; journey ribbons record crossings, not years.
Blank labels/charts only (no text/numerals); Chorling perches
open, never caged; no frog ally props; weather fixed per region,
no player weather bells. 2.5D: props are set dressing inside the
fixed authored camera frame, silhouettes readable from the room
camera.

Placement: each pair flanks the entry on the south wall
(x +-3.25, z 3.55, scale 0.9). Batch-1 hinterland props
(west/east or north walls), entry corridor, resident spot
(-3.55,2.65), rootway floor grate (3,2.15) and
entry/rest/inspect/chest/gather spots stay clear (smoke-checked
against manifest footprints). Colliders on all 12. Shared
vertex-colour material, shadow off, no new lights: +2 draw calls
per room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 26.1 KB / 500 tris per prop (kit
budget 1500 tris, ratchet note #232 avg <=850), pulling kit
average bytes/tris down for the quality ratchet.

Next interior slice: lebellia civic b3 (observatory + posthouse)
or chimecross b2 audit.
