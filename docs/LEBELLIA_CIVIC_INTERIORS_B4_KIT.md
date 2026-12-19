# Lebellia civic interiors kit, batch 4 (capital hearth/guildhall/archive)

12 props, 4 per Lebellia capital room that had zero bespoke GLBs
before (code furniture only), built and placed in the same slice.
Generator: `tools/build_lebellia_civic_interiors_b4.py` (Blender
headless; packs to the `tools/pack_kit_glbs.py` format in-script:
quantized normals/COLOR_0, no UVs). Assets:
`art/models/lebellia_civic_interiors_b4/` (+ `MANIFEST.json`).
Placement: `scripts/lebellia_civic_b4_props.gd`, hooked from
`Interiors._room` so props stream with their room. Smoke:
`tools/lebellia_civic_b4_placement_smoke.gd`. Shot:
`tools/lebellia_civic_b4_rooms_shot.gd`.

Each set is tied to the room's inspect text in
`scripts/interiors.gd` and the room's accent palette — no generic
furniture set:

| Room | Props |
|---|---|
| lebellia_hearth | hearth_guestbook_stand, hearth_road_home_board, hearth_teacup_shelf, hearth_pack_rack |
| lebellia_guildhall | guild_empty_place_table, guild_invitation_board, guild_expedition_shelf, guild_dispatch_cabinet |
| lebellia_archive | archive_disputed_ledger_shelf, archive_reading_lamp_desk, archive_scroll_cradle, archive_quiet_bell_stand |

Story details: the Hearthroot guestbook lies open under blank
road-home wish cards; the Charter Hall keeps one empty place at
the table, chair pulled out, beside blank invitation cards with
open gold rings (an invitation, not an oath); the Rootsong
Reading Hall shelves disputed ledgers facing off in two claims
next to a muffled quiet bell. Blank labels/charts/cards only (no
text/numerals); lantern motif; weather fixed per region, no
player weather bells. 2.5D: props are set dressing inside the
fixed authored camera frame, silhouettes readable from the room
camera, authored facing north/-z (pack rack east wall).

Placement: south pair flanks the entry (x +-3.0, z 3.7, scale
0.85); north props hug the north wall clear of beds/fireplace
(hearth), charter tables/crates (guildhall) and shelves/globe
(archive); pack rack east wall between fern and lantern. Entry
corridor (x -1.4..1.4), host disc (-3.9,2.2), record stand
(0,-2.15), existing code furniture and entry/rest/inspect/
chest/gather/counter spots stay clear (smoke-checked against
manifest footprints). Colliders on all 12, sized to footprint.
Shared vertex-colour material, shadow off, no new lights: +4
draw calls per dressed room, none outdoors (C04.7/C04.8).

Weight: lean by design — avg 23.4 KB / 464 tris per prop (max
36.6 KB / 784 tris, kit budget 1500 tris), pulling kit average
bytes/tris down for the quality ratchet.
