# Perch/zephyr interiors batch 20 kit

Generator: `tools/build_perch_zephyr_interiors_b20.py`
Assets: `art/models/perch_zephyr_interiors_b20/` (12 GLBs + MANIFEST.json)
Placement: `scripts/perch_zephyr_b20_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b19 hook)
Smoke: `tools/perch_zephyr_b20_placement_smoke.gd`
Rooms shot: `tools/perch_zephyr_b20_rooms_shot.gd`

Why these rooms: `perch` (The Perch Inn, Cirro the
innkeeper) and `zephyr` (Zephyr Observatory, Aster the
sky cartographer), Cloudgrove owl rooms with no
b10–b19 6-prop kit yet (each holds b1 pair + b5 north
pair + b6 six + thin PLAN 2 + PLAN2 2). Six new
keeper-trade props each, distinct from all existing
bespoke and code furniture. Willowmere six remains
the Hermes lane per AGENTS.md, untouched.

Palette: perch innkeeper `c88a4a` / deep `7a4e26`
with cream, sky and amber-lamp accents; zephyr
cartographer `6a7ab8` / deep `3a4470` with lens,
frost and star-gold accents. Blank labels/tags/pages
only (no text/numerals), weather fixed per region,
no player weather bells.

| Room | Props |
|---|---|
| perch | floorboard bed roll stand, chorling eaves lamp shelf, guest feather register stand, wind-dried pantry shelf, wayfinder map tube stand, wing-drying towel rail |
| zephyr | blank-year lamp stand, drift route pin board, unrecorded-wind jar shelf, star sighting log stand, lens cloth drying rack, drift compass calibration bench |

The Perch Inn reads as Cirro's keeping: bed rolls
with a pillow each for guests who prefer the
floorboards to the sway (never teased at breakfast),
lamps left on under the eaves for Chorlings whose
blank bill tags are never collected, a register
signed with guest feathers, wind-dried pantry jars,
blank map tubes for wayfinders, and towels drying
for rain-wet wings. The Observatory reads as Aster's
honesty: the missing year left blank on the chart
with a small lamp beside it so visitors read the
blank in good light, the first recorded drift pinned
as a route, empty jars with blank tags for winds not
yet recorded (silence is not an absence), a star
sighting log, lens cloths drying lint-free, and a
drift compass under calibration.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
inner-flank segments only, leaving wall/north/south
gaps free for the placement lane — perch inner
columns x -2.7 (z -1.6/0.1/1.9) and x 2.7
(z -1.75/0.25, clear of Cirro and the hospitality
table) plus SE pocket (3.7,2.3); zephyr inner column
x -2.7 (z -1.6/0.1) and (-2.4,1.35 clear of the chart
table), east inner (2.7,0.1 clear of the code lens),
north pocket (1.9,-2.0) and SE pocket (2.1,1.55).
Clear of beds, hospitality table/patrons, counter,
roost bunk, code lens/barrels/chart panel, keeper
spots, thin PLAN+PLAN2 rows, entry corridor and
all entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 18.3 KB / 346 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
