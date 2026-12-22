# Silverwind/kitefen interiors batch 15 kit

Generator: `tools/build_silverwind_kitefen_interiors_b15.py`
Assets: `art/models/silverwind_kitefen_interiors_b15/` (12 GLBs + MANIFEST.json)
Placement: `scripts/silverwind_kitefen_b15_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/silverwind_kitefen_b15_placement_smoke.gd`
Rooms shot: `tools/silverwind_kitefen_b15_rooms_shot.gd`

Why these rooms: `silverwind_herbarium` (Silverwind
Herbarium, 7 PLAN GLBs, last of the 7-tier — the b14
note wrongly said the tier was exhausted) and `kitefen`
(Kitefen Atelier, 8 PLAN GLBs, 8-tier), both Cloudgrove
owl rooms, per the 2026-12-22 interior audit. Six new
keeper-trade props each, distinct from all existing
bespoke and code furniture. Next slice: 8-tier remainder
(lebellia_hearth / lodge_marsh / hinterland six /
willowmere six).

Palette: silverwind herb `5ea87a` / deep `2e5a4a` with
silverleaf, seed-gold, dew and mist accents; kitefen
kite `3aa8a0` / deep `2a6a7a` with sail, petal, amber
and violet accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| silverwind_herbarium | suspended basket pulley rail, seed-drift sorting tray, wind-seed capture net, grafting wax bench, rain-mist mister stand, specimen tag drying rack |
| kitefen | spar bending jig, bridle tension board, tail ribbon sorting rail, sail patch mending frame, wind-current sketch easel, spool winder bench |

The herbarium reads as the earliest gardeners' suspended
baskets made workable: baskets raised and lowered on a
pulley rail at two heights, seed drift sorted into trays
beside the blank journal, a capture net still holding
caught seed, grafts waxed at the bench, rain-mist pumped
by hand, and specimen tags drying with one slot empty
where a specimen was filed. The atelier reads as the
windwright's trade: spars bent to curve on the jig,
bridle lines tensioned to the tow ring under a blank
kite diamond, tail ribbons sorted by colour, sail
patches sewn into the stretched sail, the sketch easel
carrying two wind currents in two colours — neither
crossed out — and kite_silk wound spool to spool.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
silverwind inner flanks (+-2.7,-1.9 / +-2.7,1.7) and
narrow side-gap frames between greenhouse beds
(-5.3,-1.15 / 5.3,1.3); kitefen inner flanks
(+-2.45,-1.9 clear of atelier tables / +-2.7,1.7) and
side-gap frames (+-5.3,-1.6 clear of kite workbench /
silk rack). Clear of cloudgrove bespoke, thin PLAN+PLAN2
rows, greenhouse beds, atelier tables/sail panels, entry
corridor and all entry/rest/inspect/chest/gather/counter
spots (smoke-asserted).

Weight: avg 23.1 KB / 439 tris, max 39.0 KB / 804 tris
(budget 40 KB / 1500 tris per prop, kit avg <= 28 KB).
Streamed with the room, shared vertex-colour material,
shadow off, no new lights; the room-props join (#654)
bakes holders into the one room surface, so no net new
draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
