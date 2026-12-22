# Shellsong/tideglass interiors batch 19 kit

Generator: `tools/build_shellsong_tideglass_interiors_b19.py`
Assets: `art/models/shellsong_tideglass_interiors_b19/` (12 GLBs + MANIFEST.json)
Placement: `scripts/shellsong_tideglass_b19_interior_props.gd` (one hook line in
`scripts/interiors.gd`)
Smoke: `tools/shellsong_tideglass_b19_placement_smoke.gd`
Rooms shot: `tools/shellsong_tideglass_b19_rooms_shot.gd`

Why these rooms: `shellsong_vault` (Shellsong
Shellhouse, Tallow the shell archivist, 8 PLAN GLBs)
and `tideglass_lodge` (Tideglass Stilt Retreat, Mallow
the marsh host, 8 PLAN GLBs), last two of the
hinterland four queued by b18 #737 (each holds 2+2
bespoke + thin PLAN 2 + PLAN2 2 = 8). Six new
keeper-trade props each, distinct from all existing
bespoke and code furniture. The hinterland four is now
complete; willowmere six remains the Hermes lane per
AGENTS.md.

Palette: shellsong archivist `8a9a6a` / deep `54663e`
with shell, amber and ink accents; tideglass host
`5a9a9a` / deep `34666a` with tide, mist and
mooring-rope accents. Blank labels/tags/pages only (no
text/numerals), weather fixed per region, no player
weather bells.

| Room | Props |
|---|---|
| shellsong_vault | journey tablet sorter, same-crossing pair, amber listening stand, undated tablet cradle, thimblecrab ink desk, flood-line reed gauge |
| tideglass_lodge | both-sides guest ledger desk, passage drawing bench, mist tea trolley, stilt tide staff rack, guest slipper bench, mooring lantern stand |

The Shellhouse reads as Tallow's keeping: blank shell
tablets sorted in journey rows rather than years, the
same crossing told twice on one bench with neither
account corrected, listening shells held to lantern
amber, one undated tablet cradled beside an empty tag
hook, a thimblecrab resting by the ink desk, and a
reed gauge whose second waterline sits beneath the
oldest. The Stilt Retreat reads as Mallow's hosting: a
guest ledger open to both sides of the marsh with a
ribbon marker each, the guest's passage drawing kept
on a bench, a mist tea trolley with cups for whoever
arrives, stilt staffs banded by tide, slipper pairs
for tired feet, and a mooring lantern lit for
arrivals.

Placement (room 12x9, x -6..6, z -4.5 north .. 4.5 entry):
inner-flank segments only, leaving placement b27
wall/north/south gaps free in the same rooms —
shellsong inner columns x -2.7 (z -1.9/-0.1/1.7) and
x 2.7 (z -1.75/0.1) plus SE pocket (2.1,1.55);
tideglass inner flanks (-2.45,-1.9 / 2.7,-2.6 clear of
the table / -2.7,1.7 / -2.7,-0.1 / 3.3,-0.1) plus SE
pocket (2.1,1.55). Clear of archive shelves/globe,
cot/table, resident spot, rootway grate, inspect
pedestal, thin PLAN+PLAN2 rows, entry corridor and
all entry/rest/inspect/chest/gather/counter spots
(smoke-asserted).

Weight: avg 18.7 KB / 352 tris (budget 40 KB / 1500
tris per prop, kit avg <= 28 KB). Streamed with the
room, shared vertex-colour material, shadow off, no
new lights; the room-props join (#654) bakes holders
into the one room surface, so no net new draws per
dressed room, none outdoors (C04.7/C04.8). 2.5D set
dressing inside the fixed authored camera frame.
