# Aerie/windwright interiors batch 22 kit

Generator: `tools/build_aerie_windwright_interiors_b22.py`
Assets: `art/models/aerie_windwright_interiors_b22/` (12 GLBs + MANIFEST.json)
Placement: `scripts/aerie_windwright_b22_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b21 hook)
Smoke: `tools/aerie_windwright_b22_placement_smoke.gd`
Rooms shot: `tools/aerie_windwright_b22_rooms_shot.gd`

Why these rooms: `cloudgrove_aerie_commons` (Aerie
Commons, communal sky-owl gathering/perch commons)
and `cloudgrove_windwright_exchange` (Windwright
Exchange, the windwrights' trade), the Cloudgrove
civic pair. Documented next slice after b21
lapis/sage (#757): thinnest tier is the Cloudgrove
art-kit rooms at 4 PLAN GLBs each (thin PLAN south
pair + PLAN2 side-wall pair, no b11–b21 6-prop keeper
kit). Six new keeper-trade props each, distinct from
civic furnish (dispatch desk, benches/stalls) and the
thin pairs (feather post box, scholar perch, meeting
perch ring, correspondence cabinet / route board,
kite silk stock, pigeonhole cabinet, kite spar
sorting rack). Willowmere six remains the Hermes
lane, untouched; observatory/posthouse/lodges left
for the placement lane's PLAN3.

Palette: aerie commons plum `8a6aa8` / deep `4e3a66`
with pale, amber-lamp and kite accents; windwright
teal `3a7a7a` / deep `224e4e` with sailcloth, brass
and seal-red accents. Blank labels/tags/pages only
(no text/numerals), weather fixed per region, no
player weather bells.

| Room | Props |
|---|---|
| cloudgrove_aerie_commons | shared perch roster stand, communal kettle/tea stand, message kite drop basket, guest perch cushion shelf, commons notice easel, lost-feather return tray |
| cloudgrove_windwright_exchange | sailcloth bolt stand, wind-vane calibration bench, rigging knot sample board, bridge crew tool stand, blank charter scroll shelf, brass wind gauge cradle |

Aerie Commons reads as the commons keeping itself:
every household's perch peg on the roster with a
blank tag, the kettle always on with cups for
whoever lands, message kites dropped in the basket,
guest cushions shelved with the lamp lit for late
arrivals, blank notices pinned on the easel beside
the commons log, and lost feathers kept in the
return tray until their owners come back for them.
Windwright Exchange reads as the trade at work:
sailcloth bolts tagged blank, a vane on the
calibration bench beside blank mark cards, sample
knots tied and kept on the board, bridge-crew tools
hung ready with a spare tether coil, blank charter
scrolls ribboned on the shelf over the exchange
ledger, and the brass wind gauge resting in its
cradle, dial blank-ticked, needle at rest.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 at
z -1.5/0.0/2.05 in both rooms (rows nudged from
b21's -1.5/0.15/1.85 so footprints clear the civic
benches at z 0.8/1.3), leaving wall/north/south
gaps free for the placement lane. Clear of dispatch
desk, benches, stalls, thin PLAN+PLAN2 rows, entry
corridor and all entry/rest/inspect/chest/gather/
counter/supply spots (smoke-asserted).

Weight: avg 19.3 KB / 368 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
