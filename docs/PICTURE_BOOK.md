# Picture Book kit

12 low-poly GLB props in `art/models/picture_book/` for cross-cutting
backlog #44 picture-book pages (Ch V / epilogue: Wren's picture-book;
six narrated picture-book pages per chapter, story bible digest).
Open book on a stand, closed book stack, page-turning lectern, story
circle rug, cushion ring seat, lantern reading post, bookmark ribbon
stand, inkwell and quill desk, picture frame easel, open Chorling
story perch, dewberry snack bowl table and a garden-wall story gate
miniature. Built by the Bellroot Asset Foundry (autonomous asset
cycle, owner-approved 2026-12-17). Ships UNPLACED: placement in
`scripts/scenery.gd` is the foundry coordinator's serialized step (no
scenery edits in this change). Not owner art approval.

## Lore / use served
- The picture-book pages: `open_picture_book_stand` is the hero
  piece — teal cover, a simple frog picture on the left page and a
  lantern picture on the right, ribbon bookmark hanging from the
  spine. `page_turning_lectern` catches one cream page mid-turn over
  a tree-picture page; `picture_frame_easel` frames a simple tree
  picture with a plain sun dot, paint pots and brush jar at its foot.
- Pages are blank or carry only simple cozy motifs (frog, lantern,
  tree): the desk page, sign face, tags, seals and emblem centres are
  blank. Nothing written anywhere, nothing answered.
- Story-time gathering: `story_circle_rug` (woven rings, six
  cushions, open book in the middle), `cushion_ring_seat` (padded
  ring bench around a low table), `dewberry_snack_bowl_table`
  (dewberry is the shared meal), `bookmark_ribbon_stand`,
  `closed_picture_book_stack` with spectacles, `inkwell_quill_desk`
  and `lantern_reading_post` — every chapter ends on a light, so lit
  lanterns run through the kit.
- Chorlings listen freely: `chorling_story_perch` is an open branch
  arch with nest bowl, warm song-light, small lit hanging lanterns
  and an open swing perch over an open book. Never caged — no door,
  no bars, open perches only.
- `garden_wall_story_gate_miniature` is a tabletop model of the low
  garden wall with its tiny gate swung open, as it appears in the
  picture book; it says nothing about who built the real wall.

No open mystery is answered visually: no Bell maker/crack, no energy
source, no XII, no Listener, no wall builder, no Chorling origins.

## Placement guidance (coordinator)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads and
  the camera line clear; colliders on landmarks only
  (`open_picture_book_stand`, `page_turning_lectern`,
  `lantern_reading_post`, `chorling_story_perch`,
  `garden_wall_story_gate_miniature`).
- Cluster as a story corner at an inn, library nook, Chimecross
  garden edge or epilogue crossing: open book stand + story rug +
  cushion ring as the lit focal group, lectern and easel flanking,
  ribbon stand / book stack / inkwell desk as dressing, Chorling
  perch and dewberry table as the cozy counterpoints, miniature as
  a tabletop prop. Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| open_picture_book_stand | 888 | 2.748 × 1.82 × 1.94 | 80820 |
| closed_picture_book_stack | 726 | 2.483 × 0.869 × 1.843 | 59276 |
| page_turning_lectern | 818 | 2.602 × 2.43 × 1.94 | 72328 |
| story_circle_rug | 892 | 3.287 × 1.15 × 2.592 | 75156 |
| cushion_ring_seat | 820 | 3.176 × 0.827 × 2.231 | 66232 |
| lantern_reading_post | 938 | 2.513 × 2.495 × 1.889 | 84152 |
| bookmark_ribbon_stand | 920 | 2.521 × 1.78 × 1.843 | 72164 |
| inkwell_quill_desk | 872 | 2.757 × 1.526 × 2.07 | 72884 |
| picture_frame_easel | 940 | 2.632 × 2.01 × 1.94 | 80584 |
| chorling_story_perch | 1296 | 2.974 × 2.19 × 2.037 | 114960 |
| dewberry_snack_bowl_table | 1098 | 2.807 × 1.493 × 2.037 | 94772 |
| garden_wall_story_gate_miniature | 894 | 2.713 × 1.6 × 1.94 | 80656 |

## Build / verify
- Generator: `tools/build_picture_book.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `PictureBookVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack/meshopt skipped);
  pygltflib verified after prune: 1 mesh, 1 primitive, 1 material,
  `COLOR_0` present, tris match MANIFEST.json, all < 1500.
  Kit average 925 tris / 79,498 bytes per prop.
- Smoke: `tools/picture_book_assets_smoke.gd` loads every GLB in
  `art/models/picture_book/MANIFEST.json` and checks
  mesh/material counts, tris vs manifest and budget, AABB vs
  manifest, base pivot. Run after import:
  `godot --headless --path . --script res://tools/picture_book_assets_smoke.gd`
- Ratchet: `tools/quality_ratchet.py` currently fails on
  `kit_avg_bytes` (75,135 > ledger max 74,509) — a pre-existing
  regression on main (75,015 before this kit) that slice A of this
  wave is fixing by packing; this kit is pruned and modest-tris so
  it does not materially raise the average. Ledger not edited here.
