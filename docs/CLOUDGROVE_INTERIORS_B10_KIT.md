# Cloudgrove interiors batch 10 kit

Generator: `tools/build_cloudgrove_interiors_b10.py`
Assets: `art/models/cloudgrove_interiors_b10/` (12 GLBs + MANIFEST.json)
Placement: `scripts/cloudgrove_b10_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/cloudgrove_b10_placement_smoke.gd`
Rooms shot: `tools/cloudgrove_b10_rooms_shot.gd`

Why these rooms: `nimbus_camp` (Nimbus Wayfarer's Camp) was the last
6-PLAN-GLB room, queued by b9; `cloudbell` (Cloudbell Bellhouse) is in
the next 7-PLAN-GLB tier, per the 2026-12-21 interior audit. Six new
keeper-trade props each, distinct from all existing bespoke and code
furniture.

Palette: camp sky `7ab8c8` / deep `3a6a8a` with sail-cream, amber and
seal-red accents; bellhouse cloudbell `8aa8c8` / pale `e8eef4` with
bronze, gold and rope accents. Blank labels/charts/pages only (no
text/numerals), weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| nimbus_camp | route thread spool rack, sky-current kite cradle, waypoint lantern shelf, map drying line frame, travelling kettle tripod, pack mending bench |
| cloudbell | clapper felt press, bell rope splice bench, handbell polishing rack, wind-arrival chime frame, tuning mallet cabinet, bell mould sand box |

The camp reads as Lark's working cartographer stop: route threads
spooled by colour, a sky-current kite cradled for repair, waypoint
lanterns shelved ready, fresh maps drying on the line, the travelling
kettle over its tripod, packs mended on the bench. The bellhouse reads
as bell-keeper craft: clapper felt pressed, bell ropes spliced,
handbells polished on the rack, wind-arrival chimes hung to catch the
first gust, tuning mallets cabineted by pitch, bell moulds resting in
the sand box.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): nimbus
north inner-west (-3.4,-3.95, east of the cot), NE corner (4.9,-3.9),
east north side-wall (5.2,-2.3), south wall flanks (+-2.9,3.9), SW
south flank (-5.2,3.95); cloudbell north inner flanks (+-2.7,-3.9),
north side-walls (+-5.2,-2.3), mid side-walls (-5.2,-0.55 /
5.2,-0.85). Clear of hinterland b2 side props, cloudgrove b5 north
pair, b1 bell frame, b3 pair, thin PLAN/PLAN2 rows, cot/table/bell
posts/tuning plinth, entry corridor and all
entry/rest/inspect/chest/gather/counter/resident (-3.55,2.65) spots
(smoke-asserted).

Weight: avg 25.9 KB / 495 tris, max 34.4 KB / 712 tris (budget
40 KB / 1500 tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no new lights:
+6 draw calls per dressed room, none outdoors (C04.7/C04.8). 2.5D
set dressing inside the fixed authored camera frame.
