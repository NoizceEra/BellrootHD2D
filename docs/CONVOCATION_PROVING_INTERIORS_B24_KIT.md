# Convocation/proving interiors batch 24 kit

Generator: `tools/build_convocation_proving_interiors_b24.py`
Assets: `art/models/convocation_proving_interiors_b24/` (12 GLBs + MANIFEST.json)
Placement: `scripts/convocation_proving_b24_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b23 hook)
Smoke: `tools/convocation_proving_b24_placement_smoke.gd`
Rooms shot: `tools/convocation_proving_b24_rooms_shot.gd`

Why these rooms: `cloudgrove_convocation` (Hall of the
Five Orders, academy_orders) and `cloudgrove_proving`
(Astral Proving Grounds, astral_proving), the documented
next slice after b23 celestial/gardens (#772): thinnest
tier is the Cloudgrove art-kit rooms at 4 PLAN GLBs each
(thin PLAN south pair + PLAN2 side-wall pair, no b11–b23
6-prop keeper kit). Six new keeper props each, distinct
from convocation furnish (scrollracks + scriptorium
north, order banners mid-room) and proving furnish
(floor sigil, arch, beacons, reliquary) and the thin
pairs (festival sash stand, guild banner stand, council
perch arc, tie-free banner post / moonphase dial,
orrery, spectroscope, lens shelf). Willowmere six
remains the Hermes lane, untouched.

Palette: convocation indigo `4a3a6e` / deep `2c2145`
with pale and the five order colours (Arcanist violet,
Ranger leaf, Windblade sky, Knight red, Skywarden
amber); proving astral teal-night `1e3a4e` / deep
`12222e` with pale, astral violet and star-gold accents.
Blank labels/tags/pages only (no text/numerals), weather
fixed per region, no player weather bells (the proving
start bell is a trial signal, not weather).

| Room | Props |
|---|---|
| cloudgrove_convocation | blank order roster lectern, five-seat order perch, blank motion tablet shelf, order sash press, speaking perch, blank charter scroll cabinet |
| cloudgrove_proving | blank trial slate stand, sigil ring stand, star-lane marker posts, blank score tablet shelf, trial start bell stand, candidate perch rail |

The Hall of the Five Orders reads as the orders in
session: the blank roster open on its lectern with the
five order ribbons marking the page, five seat cushions
in order colours over blank seat tags, blank motion
tablets shelved under order bands, the sash press
holding a folded stack of order sashes, the speaking
perch lit for whoever holds the floor, and blank
charter scrolls sealed in red and gold. The Astral
Proving Grounds read as a trial about to run: blank
trial slates pinned with star pins, the sigil ring on
its stand, star-lane markers roped and tagged, blank
score discs rimmed in gold and astral violet, the start
bell hung with its pull cord ready, and the candidate
perch rail waiting under its lantern.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 in both rooms;
convocation z -1.5/-0.6/2.15 (rows nudged from b23's
-1.35/0.0/2.15 so footprints clear the order banners at
x +-3.2, z 0.2), proving z -1.35/0.0/2.15 as b23,
leaving wall/north/south gaps free for the placement
lane. Clear of scrollracks, scriptorium, banners, floor
sigil, arch, beacons, reliquary, thin PLAN+PLAN2 rows,
entry corridor and all entry/rest/inspect/chest/gather/
counter spots (smoke-asserted).

Weight: avg 19.8 KB / 370 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
