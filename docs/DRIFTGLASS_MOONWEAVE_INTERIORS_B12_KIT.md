# Driftglass/moonweave interiors batch 12 kit

Generator: `tools/build_driftglass_moonweave_interiors_b12.py`
Assets: `art/models/driftglass_moonweave_interiors_b12/` (12 GLBs + MANIFEST.json)
Placement: `scripts/driftglass_moonweave_b12_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/driftglass_moonweave_b12_placement_smoke.gd`
Rooms shot: `tools/driftglass_moonweave_b12_rooms_shot.gd`

Why these rooms: `driftglass` (Driftglass Archive) and
`moonweave_reading` (Moonweave Reading Room) are the next pair in the
7-PLAN-GLB tier queued by amber/dewdrift b11 (#662), per the
2026-12-21 interior audit. Six new keeper-trade props each, distinct
from all existing bespoke and code furniture.

Palette: driftglass drift `5a9ab8` / deep `2e4a6a` with route-glass,
bronze and gift accents; moonweave `4a5a9a` / deep `2a3558` with
blue-ink, lapis and moon-cream accents. Blank labels/ledger pages
only (no text/numerals), weather fixed per region, no player weather
bells.

| Room | Props |
|---|---|
| driftglass | kinship balance, fragment refraction lightbox, gift parcel wrapping bench, disputed-year chronology wheel, journey-tag ribbon rack, dual-signature comparison frame |
| moonweave_reading | blue-ink brewing vat, story-bundle binding bench, chorling ink wash basin, lamp-trimming stand, unreturned-traveller peg rail, margin-bridge chart frame |

The archive reads as Eris and Mira's kinship ledger made furniture:
gifts to roots weighed against gifts kept aloft, route-shards lit on
the refraction box, parcels wrapped with root/sky tags, every
disputed year of the rising kept on the wheel, journeys tagged on the
ribbon rack, and the same delivery signed in two ages side by side.
The reading room reads as Quill and Tavian's blue-ink vigil: ink
brewed and ground, story bundles bound with blank margins, chorling
ink-feet washed in the basin, lamps trimmed so the next blank line
waits in good light, pegs left empty for travellers not yet returned,
and the margin bridge no chart shows drawn under its moon.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry): both
rooms inner flanks (+-2.7,-1.75 / +-2.7,1.7) and narrow side-gap
frames (+-5.25,0.2) between the archive book stacks. Clear of
cloudgrove b1+b3 rows, thin PLAN+PLAN2 rows, archive
stacks/globe/shelves, entry corridor and all
entry/rest/inspect/chest/gather/counter/resident spots
(smoke-asserted).

Weight: avg 19.5 KB / 371 tris, max 27.7 KB / 508 tris (budget
40 KB / 1500 tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no new lights; the
room-props join (#654) bakes holders into the one room surface, so
no net new draws per dressed room, none outdoors (C04.7/C04.8).
2.5D set dressing inside the fixed authored camera frame.
