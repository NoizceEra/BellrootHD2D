# Willowmere interiors kit, batch 2 (six Willowmere rooms)

12 props, 2 per room, built and placed in the same slice for the
six Willowmere rooms, the next thinnest interior set at 2 bespoke
GLBs each after cloudgrove b3 (#257) and smithy/rootways (#259).
Generator: `tools/build_willowmere_interiors_b2.py` (Blender
headless). Assets: `art/models/willowmere_interiors_b2/`
(+ `MANIFEST.json`, packed to the `tools/pack_kit_glbs.py` format:
quantized normals/COLOR_0, no UVs). Placement:
`scripts/willowmere_b2_interior_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/willowmere_b2_placement_smoke.gd`. Shot:
`tools/willowmere_b2_rooms_shot.gd`.

Each pair is tied to the room's trade/lore in `scripts/interiors.gd`
and the Willowmere turtle reed/shell/marsh palette — no generic
furniture set:

| Room | Trade | Props |
|---|---|---|
| willow_reedmarket | provisions + rest | reedmarket_peat_tea_urn_stand, reedmarket_open_chorling_perch |
| willow_archive | flood accounts | archive_flood_mark_pole, archive_shell_tablet_press |
| willow_row_reed | Reedsmith lantern braids | reedsmith_lantern_braid_rack, reedsmith_reed_bundle_sorter |
| willow_row_heron | Heron hearth | heron_egg_warming_basket_stand, heron_marsh_herb_drying_rack |
| willow_quay_hut | Quay lantern ledger | quay_mooring_rope_coil_stand, quay_tide_bell_frame |
| willow_sedge_kiosk | Sedgewater seed ledger | sedge_seed_winnowing_tray_stand, sedge_sprout_nursery_rack |

Blank labels/ledgers/flood bands only (no text/numerals); lantern
motif; Chorling perch open, never caged; weather fixed per region,
no player weather bells. 2.5D: props are set dressing inside the
fixed authored camera frame, silhouettes readable from the room
camera.

Placement: reedmarket pair hugs the SW/SE walls (x +-5.1, z 3.15,
scale 0.9); archive/heron pairs flank the entry on the south wall
(x +-3.3/+-3.6, z 3.55); row_reed/quay pairs hug the side walls
(x +-5.15, z 0.6/0.7); sedge pair takes the west wall (z 1.6) +
south-west wall (x -3.4, z 3.55). Existing bespoke GLBs, kind
furnishings, entry corridor and entry/rest/inspect/chest/gather/
counter spots (incl. reedmarket (2.8,-1.2), sedge (-3.4,-1.7))
stay clear (smoke-checked against manifest footprints). Colliders
on all 12. Shared vertex-colour material, shadow off, no new
lights: +2 draw calls per dressed room, none outdoors
(C04.7/C04.8).

Weight: lean by design — avg 29.5 KB / 593 tris per prop (kit
budget 1500 tris, ratchet note #232 avg <=850), pulling kit
average bytes/tris down for the quality ratchet.

Next interior slice: lodge interiors b2 (six lodges at 2 bespoke
each) or lebellia civic b3 (observatory + posthouse).
