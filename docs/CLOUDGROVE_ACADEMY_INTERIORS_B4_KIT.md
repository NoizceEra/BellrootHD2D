# Cloudgrove academy interiors kit, batch 4 (academy/laboratory/scriptorium)

12 props, 4 per Cloudgrove owl academy room, built and placed in
the same slice. Generator:
`tools/build_cloudgrove_academy_interiors_b4.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/cloudgrove_academy_interiors_b4/` (+ `MANIFEST.json`).
Placement: `scripts/cloudgrove_academy_b4_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/cloudgrove_academy_b4_placement_smoke.gd`. Shot:
`tools/cloudgrove_academy_b4_rooms_shot.gd`.

Each set is tied to the room's inspect/lore text in
`scripts/interiors.gd` and its existing furnish code
(`scripts/cloudgrove_academy.gd`,
`scripts/cloudgrove_academy_depth.gd`) — owl sky/academy identity
(kite, lens, windscript, perch), no generic furniture set:

| Room | Props |
|---|---|
| cloudgrove_academy | academy_first_flight_slate, academy_scholar_perch_stand, academy_wind_chart_rack, academy_correspondence_cabinet |
| cloudgrove_laboratory | lab_lens_grinding_bench, lab_prism_lens_shelf, lab_kite_calibration_frame, lab_star_lens_cradle |
| cloudgrove_scriptorium | script_windscript_drying_rack, script_feather_quill_cabinet, script_blank_folio_press, script_perch_copyist_desk |

Story details: the Grand Academy lecture slate keeps three blank
first-flight accounts over a gold-rimmed blank panel for the next
generation, beside tiered scholar perches and the faculty
correspondence pigeonholes (dissertation desk untouched); the
Lenswright Laboratory grinds and cradles unmarked lenses and
calibrates a blank test kite; the Windscript Scriptorium dries
blank windscript sheets, presses blank folios and seats its
copyist on an owl perch rail. Blank charts/cards/pages only (no
text/numerals); weather fixed per region, no player weather
bells. 2.5D: props are set dressing inside the fixed authored
camera frame, silhouettes readable from the room camera, authored
facing north/-z.

Placement: south pair flanks the entry (x +-3.0, z 3.7, scale
0.85); north props hug the north wall (z -3.2) in the gaps
between existing furnishings — academy lectern/benches/orrery/
cabinet and dissertation desk (4.7,-0.6) / spot (4.65,0.6),
laboratory alchemy/astrolabe/gardens, scriptorium
scrollracks/desks — clear of the generic north-wall shelves
(x +-1.8, z -4.2). Entry corridor (x -1.4..1.4) and
entry/rest/inspect/chest/gather/counter spots stay clear
(smoke-checked against manifest footprints). Colliders on all
12, sized to footprint. Shared vertex-colour material, shadow
off, no new lights: +4 draw calls per dressed room, none
outdoors (C04.7/C04.8).

Weight: lean by design — avg 22.6 KB / 433 tris per prop (max
33.0 KB / 560 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
