# Lebellia civic interiors kit, batch 5 (six capital civic rooms, north side walls)

12 props, 2 per room, built and placed in the same slice.
Generator: `tools/build_lebellia_civic_interiors_b5.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/lebellia_civic_interiors_b5/` (+ `MANIFEST.json`).
Placement: `scripts/lebellia_civic_b5_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/lebellia_civic_b5_placement_smoke.gd`. Shot:
`tools/lebellia_civic_b5_rooms_shot.gd`.

Each room distinct by keeper trade (rat/owl capital civic
identity), silhouettes distinct from batch 2 (south side walls:
petition lectern, seal press, balance scales, weight stand,
bell mould rack, polishing bench, seed tray tower, watering
stand, banner loom, phrase-tile desk, seal stamp table,
caravan tag board), batch 3 (south entry flanks: blank-line
board, waiting bench, honest-measure board, saffron sack rack,
three-material shelf, cooling rack, gardener tray shelf,
misting stand, customs screen, banner pole rack, maker basket
rack, lamp-glass crate stack), the thin-room north pair and
the civic code furniture already in these rooms — no generic
furniture set:

| Room | Keeper | Props |
|---|---|---|
| lebellia_court (Hall of the Crown) | Alderwick, council clerk | court_queue_token_rack, court_petition_sorting_table |
| lebellia_exchangehall (Saffron Exchange) | Cassia, factor | exchange_saffron_sample_vial_rack, exchange_safe_road_map_table |
| lebellia_foundry (Glassbell Foundry) | Opal, glasswright | foundry_bell_tuning_water_basin, foundry_glass_cane_bundle_rack |
| lebellia_conservatory (Petalglass Conservatory) | Primrose, seedkeeper | conservatory_unfamiliar_seed_cradle, conservatory_petalglass_cloche_stand |
| lebellia_embassyhall (House of Many Banners) | Hazel, interpreter | embassy_greeting_chime_rack, embassy_guest_gift_shelf |
| lebellia_freighthall (Golden Freight Hall) | Cinnabar, dispatcher | freight_route_rope_coil_rack, freight_maker_mark_stencil_cabinet |

Story details: Alderwick hangs blank queue tokens for waiting
citizens and sorts petitions under ward seal discs; Cassia
grades saffron sample vials and pins safe routes on a blank
road map; Opal rests bells in a tuning water basin and bundles
coloured glass canes; Primrose cradles unfamiliar seed pots
and shelters seedlings under petalglass cloches; Hazel hangs
greeting chimes in visiting-community colours and shelves
guest gifts kept by custom; Cinnabar coils route rope with
blank route tags and stencils maker marks. Blank
labels/maps/pages only (no text/numerals); weather fixed per
region, no player weather bells. 2.5D: props are set dressing
inside the fixed authored camera frame, silhouettes readable
from the room camera.

Placement: north side-wall segments (x +-5.15, z -3.3, yaw
+-PI/2, scale 0.75). The conservatory garden furniture
(+-4.6, z -2.8/-0.9) blocks that band, so its low pair sits
in the north corners (x +-4.95, z -3.95, yaw PI, scale 0.62),
clear of the garden furniture, the thin-room north pair
(+-2.9, -3.85) and under the north wall panels. Civic code
furniture (x +-3.6..4.6, z -2.8..0.1; foundry west furniture
-3.7,-2.8 cleared by the basin's slim footprint, cane rack
east), record stand (0,-2.15), host (-3.9,2.2), entry
corridor (x -1.4..1.4) and entry/rest/inspect/chest/gather/
counter spots stay clear (smoke-checked against manifest
footprints and existing furniture). Colliders on all 12,
sized to footprint. Shared vertex-colour material, shadow
off, no new lights: +2 draw calls per dressed room, none
outdoors (C04.7/C04.8).

Weight: lean by design — avg 22.6 KB / 432 tris per prop (max
29.4 KB / 544 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
