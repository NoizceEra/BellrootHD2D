# Rootside Refuge kit

12 low-poly GLB interior props in `art/models/rootside_refuge/` for
Chapter IV (Underroot): Marl's Rootside Refuge as a lived-in interior —
bunk beds, soup hearth, tool wall, long table, the Preserve/Share
choice table, warm lamp sconces, root cellar shelves, mended cloak
rack, lumen water barrel, salamander rest mat, blank notice pegboard
and an open Chorling warm perch. Built by the Bellroot Asset Foundry
(autonomous asset cycle, owner-approved 2026-12-17). Placed 2026-12-18 in the Rootside Refuge region
(`underroot_refuge`, streamed Chapter IV region — not one of the
83 enterable interiors rooms, Inside audit stays 83/83) via
`scripts/underroot/story_kit_props.gd` UNDERROOT_PLANS: bunk +
warm-lamp sconce row on the north backdrop, Marl's tool wall +
mended cloak rack down the west wall, root cellar shelves +
lumen water barrel down the east wall, and the south commons
row (long table, soup hearth, salamander rest mat,
Preserve/Share choice table, blank notice pegboard, open
Chorling warm perch). Roads, ports, service points, NPC spots
and existing story/brass/hollow props kept clear; colliders on
the south landmark pieces only; shared vertex-colour material,
shadow off, no new lights, 58 m visibility cull (12 draw calls
only while the Refuge streams, C04.7/C04.8). Placement smoke:
`tools/rootside_refuge_placement_smoke.gd` (570/0); QA shot:
`tools/rootside_refuge_shot.gd`. Not owner art approval.

Interior/lived-in variants, distinct from the existing
`underroot_story` and `underroot_brass` props (no duplicates of the
refuge warm lamp sets, lumenwater basins or Chorling perches there —
this kit is the furnished inside of the refuge itself).

## Lore / use served
- Marl the refuge-keeper: `marl_tool_wall` (hammer, wrench, saw,
  coiled rope, fixing jars, folded mending cloth, thread spools),
  `mended_cloak_rack` (four patched cloaks, scarves, boots in a row)
  and `root_cellar_shelves` (preserve jars with blank cloth lids,
  sacks, root vegetable crate) are his keeping made visible.
- Warm lamps nobody lit: `warm_lamp_sconce_row` (four sconces glowing
  on a root wall), plus a warm lamp in nearly every other prop. Every
  chapter ends on a light; the refuge is lit before anyone arrives.
- Preserve/Share choice ambience: `preserve_share_choice_table` —
  two blank plinths side by side with plain coloured bands, nothing
  placed on them, no labels or symbols, warm lamp between, facing
  bench. The choice is staged, never explained.
- Refuge life: `refuge_bunk_bed` (mended patch blankets, ladder),
  `refuge_soup_hearth` (soup pot over a cozy fire, bowls ready),
  `refuge_long_table` (communal table, bread, blank ledger),
  `salamander_rest_mat` (cushion rings, warm stones, dishes),
  `refuge_notice_pegboard_blank` (pinned blank notes, nothing
  written), `refuge_water_barrel_lumen` (soft teal lumen glow on the
  water, dipper, wash basin — glow only, no source shown).
- Chorlings prominent and never caged: `chorling_warm_perch_hearth`
  is an open branch + swing + nest bowl beside a small hearth.

No open mystery is answered visually: no energy-source explanation,
no XII explanation, blank boards/notes/ledgers only.

## Props
| id | tris | size m (x,y,z) |
|---|---|---|
| refuge_bunk_bed | 842 | 2.948 × 2.285 × 2.0 |
| refuge_soup_hearth | 1360 | 3.348 × 2.7 × 2.1 |
| marl_tool_wall | 1464 | 3.248 × 2.75 × 1.7 |
| refuge_long_table | 1360 | 3.138 × 1.798 × 2.24 |
| preserve_share_choice_table | 1040 | 3.348 × 2.7 × 2.02 |
| warm_lamp_sconce_row | 1302 | 3.448 × 2.8 × 1.6 |
| root_cellar_shelves | 1496 | 3.448 × 2.94 × 1.9 |
| mended_cloak_rack | 1416 | 3.048 × 2.7 × 1.7 |
| refuge_water_barrel_lumen | 1134 | 2.739 × 1.845 × 1.9 |
| salamander_rest_mat | 1066 | 2.779 × 1.256 × 2.0 |
| refuge_notice_pegboard_blank | 1050 | 3.148 × 2.7 × 1.6 |
| chorling_warm_perch_hearth | 1170 | 2.756 × 2.08 × 1.94 |

## Build / verify
- Generator: `tools/build_rootside_refuge.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `RootsideRefugeVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune`.
- Smoke: `tools/rootside_refuge_assets_smoke.gd` loads every GLB in
  `art/models/rootside_refuge/MANIFEST.json` and checks mesh/material
  counts, tris vs manifest and budget, AABB vs manifest, base pivot.
  Run after import:
  `godot --headless --path . --script res://tools/rootside_refuge_assets_smoke.gd`
