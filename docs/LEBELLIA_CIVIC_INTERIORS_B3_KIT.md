# Lebellia civic interiors kit, batch 3 (capital civic rooms)

12 props, 2 more per Lebellia civic room, built and placed in the
same slice. Generator: `tools/build_lebellia_civic_interiors_b3.py`
(Blender headless; packs to the `tools/pack_kit_glbs.py` format
in-script: quantized normals/COLOR_0, no UVs). Assets:
`art/models/lebellia_civic_interiors_b3/` (+ `MANIFEST.json`).
Placement: `scripts/lebellia_civic_b3_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/lebellia_civic_b3_placement_smoke.gd`. Shot:
`tools/lebellia_civic_b3_rooms_shot.gd`.

Each pair is tied to the room's keeper/inspect text in
`scripts/interiors.gd` and the room's accent palette, distinct
from the batch-2 keeper-trade props — no generic furniture set:

| Room | Keeper | Props |
|---|---|---|
| lebellia_court | Alderwick | court_blank_line_board, court_waiting_bench |
| lebellia_exchangehall | Cassia | exchange_honest_measure_board, exchange_saffron_sack_rack |
| lebellia_foundry | Opal | foundry_three_material_shelf, foundry_cooling_rack |
| lebellia_conservatory | Primrose | conservatory_gardener_tray_shelf, conservatory_misting_stand |
| lebellia_embassyhall | Hazel | embassy_customs_screen, embassy_banner_pole_rack |
| lebellia_freighthall | Cinnabar | freight_maker_basket_rack, freight_lampglass_crate_stack |

Story details: the court ledger board rings the reserved blank
line in gold; the foundry shelf shows the same bell in glass,
brass and goldglass, final design unchosen; conservatory trays
carry blank gardener name tags; freight baskets carry blank
maker tags beside lamp-glass crates. Blank labels/charts/tiles
only (no text/numerals); lantern motif; weather fixed per region,
no player weather bells. 2.5D: props are set dressing inside the
fixed authored camera frame, silhouettes readable from the room
camera, authored facing north/-z.

Placement: each pair flanks the entry on the south wall
(x +-3.0, z 3.7, yaw 0, scale 0.85). Batch-2 props (south-west
x -5.1, z 3.15 / east x 5.1, z 1.7|3.15), entry corridor
(x -1.4..1.4), host disc (-3.9,2.2), record stand (0,-2.15),
side furniture and entry/rest/inspect/chest/gather/counter spots
stay clear (smoke-checked against manifest footprints).
Colliders on all 12, sized to footprint. Shared vertex-colour
material, shadow off, no new lights: +2 draw calls per dressed
room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 24.6 KB / 473 tris per prop (max
34.5 KB / 628 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
