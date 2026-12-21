# Chimecross interiors kit, batch 2 (inn/store/brewery/mill)

12 props, 3 per frog room, built and placed in the same slice.
Generator: `tools/build_chimecross_interiors_b2.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/chimecross_interiors_b2/` (+ `MANIFEST.json`).
Placement: `scripts/chimecross_interiors_b2_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/chimecross_interiors_b2_placement_smoke.gd`. Shot:
`tools/chimecross_interiors_b2_rooms_shot.gd`.

Frog rain/reed/lily/kettle/quilt identity, silhouettes distinct
from the `chimecross_interiors` kit (hearth, window seat, mailbox
cubbies, long table, counter shelves, herb rack, quilt bed) and
the `wardrobe` layer (rain-cape stand, boot display, hat stand,
scarf carousel, apron rail, mitten basket, belt-coil table,
shawl frame) already in these rooms — no generic furniture set:

| Room | Props |
|---|---|
| inn (The Drowsy Lily) | inn_lily_tea_trolley, inn_quilt_drying_rail, inn_reedpipe_music_stand |
| store (Bramble's Storeroom) | store_seed_packet_spinner, store_lily_jam_preserve_shelf, store_bramble_weighing_scale |
| brewery (Puddle's Brewhouse) | brew_lily_ferment_crocks, brew_kettle_tap_stand, brew_reed_filter_press |
| mill (The Mill House) | mill_grain_sieve_rack, mill_oat_hopper_chute, mill_waterwheel_gear_bench |

Story details: the inn serves tea from a copper kettle on a
lily-pad tray, dries patchwork quilts on a reed rail, and keeps
graduated reed pipes with a blank song sheet; Bramble spins blank
seed packets, shelves lily-jam preserves and weighs goods in
hanging reed baskets; Puddle ferments in cloth-lidded crocks,
pours from brass taps and presses reed filter mats; the mill
racks round grain sieves, funnels oats through a hopper chute and
benches spare waterwheel gears and paddles. Blank
packets/sheets/pages only (no text/numerals); weather fixed per
region, no player weather bells. 2.5D: props are set dressing
inside the fixed authored camera frame, silhouettes readable
from the room camera.

Placement: south props flank the entry (z 3.7, scale 0.85) where
free — the brewery pair and mill sieve rack take mid-room gaps
because thin-room batch 3 claimed those south walls (rain window
seat/chorling nest in the brewhouse, long table in the mill);
north props hug the north wall (z -3.15..-3.35) in gaps between
beds/hearth/window seat, counter shelves/crates, vats/herb
rack/barrels and millstone/sacks, clear of the generic north-wall
shelves (x +-1.8, z -4.2); the inn quilt rail takes the free east
wall between hearth and mailbox cubbies. Entry corridor
(x -1.4..1.4) and entry/rest/inspect/chest/gather/counter spots
stay clear (smoke-checked against manifest footprints and
existing furniture). Colliders on all 12, sized to footprint.
Shared vertex-colour material, shadow off, no new lights:
+3 draw calls per dressed room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 26.6 KB / 536 tris per prop (max
32.8 KB / 666 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet (42324->42131 B,
841->838 tris).
