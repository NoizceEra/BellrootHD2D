# Chimecross interiors kit, batch 3 (inn/store/smithy/brewery/mill/bellkeeper_cottage)

12 props, 2 per frog room, built and placed in the same slice.
Generator: `tools/build_chimecross_interiors_b3.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/chimecross_interiors_b3/` (+ `MANIFEST.json`).
Placement: `scripts/chimecross_b3_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/chimecross_b3_placement_smoke.gd`. Shot:
`tools/chimecross_b3_rooms_shot.gd`.

Frog rain/reed/lily/kettle/quilt/chorling identity, silhouettes
distinct from `chimecross_interiors` (hearth, window seat,
mailbox cubbies, long table, counter shelves, kettle stove,
herb rack, quilt bed, picture-book stand, Chorling nest, desk),
batch 2 (tea trolley, quilt rail, reedpipe stand, seed spinner,
jam shelf, weighing scale, ferment crocks, tap stand, filter
press, sieve rack, hopper chute, gear bench) and the thin-room
layer (parcel cubbies, boot display, rain seat, nest, flour
table, cape stands, herb rack, bell mould rack, polishing
bench) already in these rooms — no generic furniture set:

| Room | Props |
|---|---|
| inn (The Drowsy Lily) | inn_rain_gauge_stand, inn_lily_pad_coat_tree |
| store (Bramble's Storeroom) | store_reed_basket_weaving_frame, store_bramble_ribbon_spool_rack |
| smithy (Tansy's Smithy) | smithy_bell_clapper_display_rack, smithy_lily_ash_sifter |
| brewery (Puddle's Brewhouse) | brew_rain_barrel_dipper_stand, brew_cork_sorting_tray_table |
| mill (The Mill House) | mill_flour_dust_bellows_stand, mill_lily_seed_winnow_fan |
| bellkeeper_cottage | keeper_bell_rope_coil_stand, keeper_chorling_perch_ladder |

Story details: the inn reads the rain in glass gauges over a
quilt-green cabinet and hangs guest cloaks on lily-pad hooks;
Bramble weaves reed baskets on a warp frame and racks ribbon
spools; Tansy displays finished bells with clappers over blanks
and sifts forge ash beside a quench bucket; Puddle dips from a
rain barrel and sorts corks in trays; the mill bellows flour
dust clear and winnows lily seed with a reed fan; the keeper
coils bell ropes over spare bells and ladders Chorlings to
cushioned perches. Blank labels/pages only (no text/numerals);
weather fixed per region, no player weather bells. 2.5D: props
are set dressing inside the fixed authored camera frame,
silhouettes readable from the room camera.

Placement: slim props take north gaps (inn between beds/window
seat, brewery between vats/herb rack, mill between
millstone/gear bench, smithy NE clear of shelves/table); side
props take free wall bands clear of wardrobes, crates, barrels
and b2/thin-room layers; south props flank the entry. The
Bellkeeper Cottage north wall stays reserved for player
furnishing (east/west walls only, smoke-asserted). Entry
corridor (x -1.4..1.4) and entry/rest/inspect/chest/gather/
counter spots stay clear (smoke-checked against manifest
footprints and existing furniture). Colliders on all 12, sized
to footprint. Shared vertex-colour material, shadow off, no
new lights: +2 draw calls per dressed room, none outdoors
(C04.7/C04.8).

Weight: lean by design — avg 24.3 KB / 483 tris per prop (max
32.1 KB / 662 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
