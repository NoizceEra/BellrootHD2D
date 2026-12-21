# Cloudgrove interiors batch 8 kit

Generator: `tools/build_cloudgrove_interiors_b8.py`
Assets: `art/models/cloudgrove_interiors_b8/` (12 GLBs + MANIFEST.json)
Placement: `scripts/cloudgrove_b8_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/cloudgrove_b8_placement_smoke.gd`
Rooms shot: `tools/cloudgrove_b8_rooms_shot.gd`

Why these rooms: next thinnest tier after b7 placed guild/laboratory —
`cloudgrove_academy` (Grand Academy of Wisdom) and
`cloudgrove_scriptorium` (Windscript Scriptorium) each held 6 tier
GLBs, per the 2026-12-21 interior audit. Six new keeper-trade props
each, distinct from all existing bespoke, thin-room and code furniture.

Palette: academy slate-blue `5a6a9a` / pale periwinkle `d8dcf0` with
seal-red and star accents; scriptorium violet `7a5a8a` / pale lilac
`e2d4ec` with ink, gilding-gold and glassdeep accents. Blank
labels/charts/pages only (no text/numerals), weather fixed per region,
no player weather bells.

| Room | Props |
|---|---|
| cloudgrove_academy | dissertation seal press, first-flight honor board, constellation quiz stand, lecture bell stand, inkwell refill station, student satchel rack |
| cloudgrove_scriptorium | ink grinding mill, scroll endcap sorter, windscript practice frame, gilding leaf press, marginalia lamp stand, bound volume cradle rack |

The academy reads as a working owl school: dissertations sealed under
the press, first flights honored feather by feather, constellations
quizzed, lectures belled in, inkwells refilled, satchels racked. The
scriptorium reads as windscript craft: ink ground by gear, scroll
endcaps sorted, glyphs practiced in rows, gilding leaf pressed,
marginalia lit, bound volumes cradled.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): academy
north corners (+-4.9,-3.9, scale 0.65) + north centre (0,-3.95, scale
0.6), west wall z -1.6/2.05/3.3 (east wall blocked by dissertation
desk/spot + thin ink desk); scriptorium north corners (+-4.95,-3.9,
scale 0.65), side walls z -2.15/3.3. Clear of
lectern/benches/orrery/cabinet/dissertation desk/b4 south+north/thin
side pair, scrollracks/desks/b4/thin, entry corridor and all
entry/rest/inspect/chest/gather/dissertation spots (smoke-asserted).

Weight: avg 27.4 KB / 527 tris, max 38.8 KB / 688 tris (budget
45 KB / 1500 tris per prop, kit avg <= 30 KB). Streamed with the room,
shared vertex-colour material, shadow off, no new lights: +6 draw
calls per dressed room, none outdoors (C04.7/C04.8). 2.5D set dressing
inside the fixed authored camera frame.
