# Cloudgrove interiors batch 7 kit

Generator: `tools/build_cloudgrove_interiors_b7.py`
Assets: `art/models/cloudgrove_interiors_b7/` (12 GLBs + MANIFEST.json)
Placement: `scripts/cloudgrove_b7_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/cloudgrove_b7_placement_smoke.gd`
Rooms shot: `tools/cloudgrove_b7_rooms_shot.gd`

Why these rooms: thinnest tier after b6 placed perch/zephyr — `guild`
(Windwrights' Guild, Zephyra) and `cloudgrove_laboratory` (Lenswright
Laboratory) each held 6 tier GLBs (guild 0 furnish GLBs, laboratory 11
total including furnish), per the 2026-12-21 interior audit. Six new
keeper-trade props each, distinct from all existing bespoke, thin-room
and code furniture.

Palette: guild teal-slate `557f8b` / pale gold `e8d9a8` with kite teal
accents; laboratory lens blue `4a7a9a` / pale lens `d8ecf4` with glass,
frost and star-violet accents. Blank labels/charts/pages only (no
text/numerals), weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| guild | tether coil winch stand, skywrought shear press, kite spar sorting rack, rope splice bench, gust gauge test frame, apprentice harness stand |
| cloudgrove_laboratory | lens blank sorting cabinet, prism angle test bench, grinding slurry filter stand, wind current smoke tunnel, missing-year sample case, lens coating kettle stand |

Zephyra's guild reads as a working windwright shop: tethers wound and
spliced, spars sorted by length, skywrought cloth sheared under the
press, gusts measured before a kite is trusted, apprentice harnesses
hung ready. The laboratory reads as lenswright research: blanks sorted,
prisms angled against lamplight, grinding slurry filtered in stages,
smoke traced through a wind tunnel, missing-year samples cased under
glass, coatings kettle-warmed.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): guild north
flanks (+-3.55,-3.9, scale 0.7), west wall z -2.0/3.25, east wall
z -2.15/3.25; laboratory north corners (+-4.85,-3.9, scale 0.65), side
walls z -2.15/3.3. Clear of banner/charter table/perch ring/ledger
desk/thin south pair, Zephyra (0,-1), alchemy benches/astrolabe/
gardens/thin side pair/south b4 pair, entry corridor and all
entry/rest/inspect/chest/gather/counter spots (smoke-asserted).

Weight: avg 25.2 KB / 490 tris, max 32.3 KB / 618 tris (budget
45 KB / 1500 tris per prop, kit avg <= 30 KB). Streamed with the room,
shared vertex-colour material, shadow off, no new lights: +6 draw
calls per dressed room, none outdoors (C04.7/C04.8). 2.5D set dressing
inside the fixed authored camera frame.
