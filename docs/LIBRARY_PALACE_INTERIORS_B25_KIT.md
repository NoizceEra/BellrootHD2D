# Library/palace interiors batch 25 kit

Generator: `tools/build_library_palace_interiors_b25.py`
Assets: `art/models/library_palace_interiors_b25/` (12 GLBs + MANIFEST.json)
Placement: `scripts/library_palace_b25_interior_props.gd` (one hook line in
`scripts/interiors.gd`, after the b24 hook)
Smoke: `tools/library_palace_b25_placement_smoke.gd`
Rooms shot: `tools/library_palace_b25_rooms_shot.gd`

Why these rooms: `cloudgrove_forbidden_library` (Forbidden
Library, eternal_library) and `cloudgrove_eternal_palace`
(Palace of the Eternal Scholars, eternal_trial), the
documented next slice after b24 convocation/proving
(#778): thinnest tier is the Cloudgrove art-kit rooms at
4 PLAN GLBs each (thin PLAN south pair + PLAN2 side-wall
pair, no b11–b24 6-prop keeper kit). Six new keeper props
each, distinct from library furnish (archive stacks, lens)
and palace furnish (floor sigil, arch, beacons, reliquary,
lens) and the thin pairs (blank folio press, seal stamp
desk, windscript drying rack, feather quill cabinet /
blank folio press, prism lens shelf, first-flight honor
board, bound volume cradle rack). Willowmere six remains
the Hermes lane, untouched.

Palette: library violet-ink `4a3566` / deep `2e2044` with
pale and seal-red accents; palace ivory-gold `c8a84e` /
deep `6a5426` with pale, astral violet and star-gold
accents. Blank labels/tags/pages only (no text/numerals),
weather fixed per region, no player weather bells.

| Room | Props |
|---|---|
| cloudgrove_forbidden_library | chained blank folio cradle, seal chain stand, blank index card cabinet, reading perch, lens polishing bench, redacted scroll shelf |
| cloudgrove_eternal_palace | blank final accord lectern, scholar perch throne, guardian brazier stand, blank relic tablet shelf, star crown stand, accord seal press |

The Forbidden Library reads as custody of a suppressed
text: the blank folio chained in its cradle under a
suppression band, the seal ring hung with chain links and
a blank custody tag, blank index cards drawer on drawer,
a reading perch with blank books under its lantern, the
lens on its polishing bench, and redacted scrolls banded
and seal-tied on their shelf. The Palace of the Eternal
Scholars reads as the final accord awaiting its keeper:
the blank accord open on its lectern beside the accord
ring, the scholar perch throne under its halo ring, two
guardian braziers burning astral and star-gold, blank
relic tablets pinned with star pins, the star crown on
its cushion, and the accord seal press holding blank
leaves under a fresh seal.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5
entry): inner-flank columns x -2.6/+2.6 in both rooms;
library z -1.45/1.45/2.55 (rows nudged from b24 so
footprints clear the archive stacks at x +-3.7, z 0.1),
palace z -1.35/0.0/2.15 as b24 proving (clear of the
floor sigil and the guardian spawn at z -0.8), leaving
wall/north/south gaps free for the placement lane. Clear
of archive stacks, lens, sigil, arch, beacons, reliquary,
thin PLAN+PLAN2 rows, entry corridor and all
entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 19.5 KB / 362 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
