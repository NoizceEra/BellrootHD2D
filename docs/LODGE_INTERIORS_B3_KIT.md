# Lodge interiors kit, batch 3 (six lodges, north-wall flanks)

12 props, 2 per lodge, built and placed in the same slice.
Generator: `tools/build_lodge_interiors_b3.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/lodge_interiors_b3/` (+ `MANIFEST.json`).
Placement: `scripts/lodge_b3_interior_props.gd`, hooked
from `Interiors._room` so props stream with their room. Smoke:
`tools/lodge_b3_placement_smoke.gd`. Shot:
`tools/lodge_b3_rooms_shot.gd`.

Each lodge distinct by keeper trade, silhouettes distinct from
`lodge_interiors` (side walls: plank rack, stew hearth, vane
workbench, chime rack, brewing stand, vial cabinet, kiln
toolrack, tonic crates, chart desk, wind orrery, lantern wall,
shard lamp bench), batch 2 (south wall: wader rack, tea cart,
resin lamp, cloak stand, filter stand, vial warmer, coal
scupper, ash-glaze shelf, shard case, night-watch perch, guest
lantern shelf, quilt rack) and the thin-room batch5 second
instances (side walls z 2.85) already in these rooms — no
generic furniture set:

| Room | Keeper | Props |
|---|---|---|
| lodge_marsh (Reedmarsh) | Sedgewick, reedkeeper | marsh_reed_seed_sorting_stand, marsh_lily_root_press |
| lodge_amber (Amber) | Aster, vane tender | amber_chime_tuning_fork_stand, amber_gust_chart_rack |
| lodge_glass (Glasswater) | Nacre, glass brewer | glass_bubble_annealing_stand, glass_shore_sand_sifter_table |
| lodge_ember (Emberdeep) | Cinderwick, kiln keeper | ember_firing_cone_shelf, ember_ember_bank_trough |
| lodge_star (Starfall) | Vesper, star cartographer | star_astrolabe_calibration_stand, star_night_chart_rolling_rack |
| lodge_root (Last Lantern) | Morrow, last lamplighter | root_lamp_oil_filling_stand, root_wick_trimming_bench |

Story details: Sedgewick sorts reed seed under graded cattail
stems and screw-presses lily roots; Aster tunes chimes with
brass forks and pins wind ribbons to a blank gust chart; Nacre
anneals glass bubbles in warming cups and sifts shore sand into
graded jars; Cinderwick shelves kiln firing cones and banks
glowing embers in a stone trough; Vesper calibrates a brass
astrolabe and rolls blank night charts under painted stars;
Morrow fills lanterns from the lamp-oil barrel and trims wicks
beside spare coils. Blank labels/charts/pages only (no
text/numerals); weather fixed per region, no player weather
bells. 2.5D: props are set dressing inside the fixed authored
camera frame, silhouettes readable from the room camera.

Placement: north-wall flanks (x +-3.6, z -3.8, yaw 0, scale
0.75), footprints inside x +-2.9..+-4.3, z -4.3..-3.3; the
amber gust rack sits at z -3.72 so its back clears Aster's
wall vane (z -4.15). Bed NW, keeper counter centre-north,
keeper sprite, lodge_life north details, b1/b2/thin-room
layers, entry corridor (x -1.4..1.4) and entry/rest/inspect/
chest/gather/counter spots stay clear (smoke-checked against
manifest footprints and existing furniture). Colliders on all
12, sized to footprint. Shared vertex-colour material, shadow
off, no new lights: +2 draw calls per lodge room, none
outdoors (C04.7/C04.8).

Weight: lean by design — avg 22.3 KB / 419 tris per prop (max
29.7 KB / 552 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
