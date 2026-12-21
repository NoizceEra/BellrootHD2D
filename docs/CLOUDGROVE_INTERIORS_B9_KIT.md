# Cloudgrove interiors batch 9 kit

Generator: `tools/build_cloudgrove_interiors_b9.py`
Assets: `art/models/cloudgrove_interiors_b9/` (12 GLBs + MANIFEST.json)
Placement: `scripts/cloudgrove_b9_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/cloudgrove_b9_placement_smoke.gd`
Rooms shot: `tools/cloudgrove_b9_rooms_shot.gd`

Why these rooms: next thinnest tier after lebellia b7 —
`aether_windhouse` (Aetherfern Windhouse) and `starweft_lens`
(Starweft Lens Tower) each held 6 PLAN GLBs (hinterland b2 side
walls + cloudgrove b5 north pair), per the 2026-12-21 interior
audit. Six new keeper-trade props each, distinct from all existing
bespoke and code furniture.

Palette: windhouse kite-teal `3aa8a0` / deep teal `2a6a7a` with
sail-cream, amber and seal-red accents; lens tower night
`2a3558` / observatory slate `768ca8` with star-violet, lens-glass
and brass accents. Blank labels/charts/pages only (no
text/numerals), weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| aether_windhouse | bridle line tension rack, gust ribbon dye vat, spar steam box, tail feather sorting tray, anchor knot practice post, current-return chart easel |
| starweft_lens | lens polishing turntable, starweft thread spool cabinet, eclipse shutter crank stand, dew-point hygrometer post, constellation naming slate rack, counterweight chain hoist frame |

The windhouse reads as a working windwright atelier: bridle lines
tensioned row by row, gust ribbons dyed and hung to dry, spars
steamed supple, tail feathers sorted by tray, anchor knots
practiced on the post, the current that returns charted on the
easel. The lens tower reads as lens-keeper craft: lenses polished
on the turntable, starweft thread spooled by colour, the eclipse
shutter cranked, dew-point watched, constellations named slate by
slate, counterweights hoisted on chains.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): both
rooms north corners (+-4.9,-3.9, scale 0.65), north side-wall
segments (+-5.2,-2.3), south flanks (+-5.2,3.95, scale 0.55).
Clear of hinterland b2 side props, cloudgrove b5 north pair,
atelier tables/sail panels, observatory lens/barrels, entry
corridor and all entry/rest/inspect/chest/gather/counter/resident
(-3.55,2.65)/rootway-grate (3,2.15) spots (smoke-asserted).

Weight: avg 25.8 KB / 513 tris, max 35.4 KB / 758 tris (budget
40 KB / 1500 tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no new lights:
+6 draw calls per dressed room, none outdoors (C04.7/C04.8). 2.5D
set dressing inside the fixed authored camera frame.
