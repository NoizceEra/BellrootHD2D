# Lebellia civic interiors kit, batch 2 (capital civic rooms)

12 props, 2 per Lebellia civic room, built and placed in the same
slice. Generator: `tools/build_lebellia_civic_interiors_b2.py`
(Blender headless). Assets: `art/models/lebellia_civic_interiors_b2/`
(+ `MANIFEST.json`, packed with `tools/pack_kit_glbs.py`).
Placement: `scripts/lebellia_civic_b2_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/lebellia_civic_b2_placement_smoke.gd`. Shot:
`tools/lebellia_civic_b2_rooms_shot.gd`.

Each pair is tied to the room keeper's trade in
`scripts/lebellia_civic_interiors.gd` DETAILS and the room's accent
palette — no generic furniture set:

| Room | Keeper | Props |
|---|---|---|
| lebellia_court | Alderwick | court_petition_lectern, court_seal_press |
| lebellia_exchangehall | Cassia | exchange_saffron_scales, exchange_weight_stand |
| lebellia_foundry | Opal | foundry_bell_mould_rack, foundry_polishing_bench |
| lebellia_conservatory | Primrose | conservatory_seed_tray_tower, conservatory_watering_stand |
| lebellia_embassyhall | Hazel | embassy_banner_loom, embassy_phrase_tile_desk |
| lebellia_freighthall | Cinnabar | freight_seal_stamp_table, freight_caravan_tag_board |

Blank labels/charts/tiles only (no text/numerals); lantern motif;
weather fixed per region, no player weather bells. 2.5D: props are
set dressing inside the fixed authored camera frame, silhouettes
readable from the room camera.

Placement: south-west wall segment (x -5.1, z 3.15, clear of the
host disc) and east wall (x 5.1, z 1.7 or 3.15), scale 0.9.
Existing civic furnishings, entry corridor and
entry/rest/inspect/chest/gather/counter spots stay clear
(smoke-checked against manifest footprints). Colliders on all 12.
Shared vertex-colour material, shadow off, no new lights:
+2 draw calls per dressed room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 35.3 KB / 697 tris per prop (kit
budget 1500 tris), pulling kit average bytes/tris down for the
quality ratchet.

Next batch (b3): observatory + posthouse civic rooms.
