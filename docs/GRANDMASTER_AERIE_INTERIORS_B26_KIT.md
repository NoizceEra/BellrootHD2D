# Grandmaster/aerie interiors batch 26 kit

Generator: `tools/build_grandmaster_aerie_interiors_b26.py`
Assets: `art/models/grandmaster_aerie_interiors_b26/` (12 GLBs + MANIFEST.json)
Placement: `scripts/grandmaster_aerie_b26_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b25 hook)
Smoke: `tools/grandmaster_aerie_b26_placement_smoke.gd`
Rooms shot: `tools/grandmaster_aerie_b26_rooms_shot.gd`

Why these rooms: `cloudgrove_grandmaster` (Grandmaster
Sanctum, grandmaster_trial) and `cloudgrove_royal_aerie`
(Royal Aerie, cloudgrove_royal), the documented next
slice after b25 library/palace (#781): the next
Cloudgrove art-kit pair with no b11–b25 6-prop keeper
kit (remainder festival/skyroot/citadel). Six new
keeper props each, distinct from grandmaster furnish
(astral sigil, arch, beacons, reliquary, weapon row
north) and royal furnish (divans, lanterns, tapestries,
dispatch desk) and the thin PLAN/PLAN2/PLAN3 rows
(moonphase dial, wind chart rack, constellation quiz,
dissertation seal press, lecture bell, marginalia lamp /
guild banner, scholar perch, teacup shelf, guestbook,
meeting perch ring, chorling perch). Willowmere six
remains the Hermes lane, untouched.

Palette: grandmaster deep-astral `24425e` / dark
`14263a` with pale, astral violet and star-gold
accents; royal violet `7a4a8a` / dark `4a2a5a` with
pale and star-gold accents. Blank labels/tags/pages
only (no text/numerals), weather fixed per region, no
player weather bells.

| Room | Props |
|---|---|
| cloudgrove_grandmaster | blank trial rubric stand, examination perch, blank art-form rack, blank star chart table, wind-trial kite rack, candidate robe stand |
| cloudgrove_royal_aerie | ceremony perch, feather mantle stand, blank commends register desk, sky lantern stand, egg cradle nest, blank windscript banner rack |

The Grandmaster Sanctum reads as examination awaiting
its candidate: blank rubric tablets pinned astral and
star-gold, the examination perch over blank answer
slates under its lantern, blank art-form scrolls banded
on their rack, the blank star chart ringed and pinned
on its table, the wind-trial kite with its ribbon tail,
and candidate robes collared in star-gold with blank
tags. The Royal Aerie reads as a royal roost dressed
for ceremony: the ceremony perch under its ring flanked
by feathers, the feather mantle fanned on its stand,
the blank commends register open beside its seal, two
sky lanterns on their posts, roost eggs cradled in
their nest, and blank windscript banners hemmed in
star-gold.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 in both rooms,
z -0.85/0.2/1.9 grandmaster, -0.75/0.2/1.9 royal
(royal first row nudged clear of the PLAN3 perch ring
at z -1.9; gather spots z 0.8, south thin pair
at z 3.85), leaving wall/north/south gaps free for the
placement lane. Clear of sigil, arch, beacons,
reliquary, weapon row, divans, lanterns, tapestries,
dispatch desk, thin PLAN/PLAN2/PLAN3 rows, entry
corridor and all entry/rest/inspect/chest/gather/
counter spots (smoke-asserted).

Weight: avg 19.2 KB / 352 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
