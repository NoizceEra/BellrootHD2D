# Underroot batch 3 kit (lean)

12 lean low-poly GLB props in `art/models/underroot_batch3/` for
the Chapter IV Underroot regions, complementing
`underroot_story`, `underroot_brass` and `underroot_batch2`
without duplicating those kinds. Lumen/brass root-cellar depth:
lantern steps, pipe chimes, a moss bell niche, a ring-of-ears
arch, a chalk hand ladder, lumen bottle crates, preserve bins,
a brass cistern, a chapter-light lantern stand, a tool peg
rack, a salamander kettle and an open Chorling swing perch.
Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). Placed in
`scripts/underroot/story_kit_props.gd` (`UNDERROOT_PLANS`,
the Underroot authored-region placement path used by batch 2;
Underroot is not overworld `scenery.gd` territory). Not owner
art approval.

## Lore / use served
- Quiet Chorus hint, no reveal: `moss_bell_cellar_niche` keeps
  a moss-wrapped quiet bell in a stone cellar niche.
- Court of Listeners clue, no reveal:
  `ring_of_ears_cellar_arch` carries a brass ring of eight
  small ear shapes over stepping stones, walk-under open.
- Hollow Hand clue, no reveal: `chalk_hand_cellar_ladder`
  has one chalk hand print and a chalk bucket by a ladder.
- Whisper chain warm link: `salamander_warm_cellar_kettle`.
- Chorlings prominent and never caged:
  `chorling_cellar_swing_perch` is an open A-frame swing with
  cushion and warm song-light — no door, no bars.
- Every chapter ends on a light:
  `chapter_light_brass_lantern_stand` cradles one big lit
  lantern between two smaller ones, and lit lanterns run
  through the whole kit.
- Root-cellar depth: `lumen_cellar_lantern_steps`,
  `brass_pipe_chime_rack`, `lumen_bottle_cellar_crates`,
  `root_cellar_preserve_bins`, `brass_lumen_cistern`,
  `root_cellar_tool_peg_rack`.
- Cozy storybook, never grim, no species-coded villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source (lumen bottles, brass and ember stones are plain
decoration, no charge claim), no XII, no Listener, no wall
builder, no Chorling origins.

## Placement (scripts/underroot/story_kit_props.gd)
- Scale 1.15, pivot base centre, -Y faces camera; <=2 props
  per region across landing/refuge/hushbell/accord/
  lumenwater/archive/annex/vault; cross roads, ports,
  authored sites/spawns and prior-kit props kept clear
  (>=3.2 m in-region, placement smoke). Colliders on
  landmarks only (`lumen_cellar_lantern_steps`,
  `lumen_bottle_cellar_crates`, `root_cellar_preserve_bins`,
  `brass_lumen_cistern`, `chapter_light_brass_lantern_stand`,
  `root_cellar_tool_peg_rack` solid; `ring_of_ears_cellar_arch`
  and `chorling_cellar_swing_perch` feet only, walk-through
  open, perch never caged).
- Landing: steps (-15,7.5), pipe chimes (8,-8). Refuge:
  Chorling swing (11,7). Hushbell: moss bell niche (-8,8.5),
  ear-ring arch (-4.5,-8.5). Accord: chalk ladder (-11,-8.5),
  bottle crates (11,-8.5). Lumenwater: salamander kettle
  (17,4.5). Archive: tool rack (-4,8.5). Annex: cistern
  (-5,-8.5), preserve bins (16,-8.5). Vault: chapter-light
  stand (-8,-8.5). Shared vertex-colour material, shadow
  off, 58 m cull, no new lights: max 2 draw calls per
  streamed region.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| lumen_cellar_lantern_steps | 556 | 2.458 × 1.6 × 1.9 | 56244 | 27576 |
| brass_pipe_chime_rack | 660 | 2.584 × 1.82 × 1.9 | 65660 | 30960 |
| moss_bell_cellar_niche | 482 | 2.336 × 2.0 × 1.9 | 48232 | 23896 |
| ring_of_ears_cellar_arch | 604 | 2.934 × 2.0 × 1.9 | 61004 | 30136 |
| chalk_hand_cellar_ladder | 444 | 2.401 × 1.8 × 1.9 | 42652 | 21156 |
| lumen_bottle_cellar_crates | 604 | 2.624 × 1.48 × 1.9 | 56268 | 27984 |
| root_cellar_preserve_bins | 668 | 2.608 × 1.65 × 1.9 | 67124 | 33168 |
| brass_lumen_cistern | 536 | 2.604 × 1.64 × 1.9 | 51624 | 25296 |
| chapter_light_brass_lantern_stand | 704 | 2.316 × 2.601 × 1.9 | 69292 | 33744 |
| root_cellar_tool_peg_rack | 442 | 2.624 × 1.72 × 1.9 | 43324 | 21368 |
| salamander_warm_cellar_kettle | 668 | 2.677 × 1.244 × 1.9 | 71444 | 33408 |
| chorling_cellar_swing_perch | 460 | 2.516 × 2.1 × 1.9 | 45636 | 22680 |

## Build / verify
- Generator: `tools/build_underroot_batch3.py` (Blender
  headless, procedural primitives only, per-vertex colour,
  one mesh + ONE vertex-colour material
  `UnderrootBatch3Vertex`, tri budget 1500 asserted, pivot
  base centre, metres, -Y faces camera).
- Purified at build: glTF-Transform `prune` (drops unused
  TEXCOORD_0), then `tools/pack_kit_glbs.py` (gltfpack
  `-vpf` only, never `-cc`/quantization; quantization
  declaration stripped after core-type verification;
  tris/bounds/`COLOR_0` asserted preserved):
  563,096 -> 331,372 bytes total (-41.2%). Kit average
  569 tris / 27,614 packed bytes per prop
  (lean targets avg <=800 tris, <=40 KB packed — both pull
  the kit averages down; see quality ledger).
- Preview sheet viewed before delivery (all 12 read clearly
  after fixing the moss-bell arch cap, step stringers and
  cistern bucket: lantern steps, pipe chimes, moss bell
  niche, ear-ring arch, chalk ladder, bottle crates,
  preserve bins, cistern, chapter-light stand, tool rack,
  salamander kettle, open swing perch):
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/underroot-batch-3-preview-sheet.png`
- Smoke: `tools/underroot_batch3_assets_smoke.gd` loads
  every GLB in `art/models/underroot_batch3/MANIFEST.json`
  and checks mesh/material counts, tris vs manifest and
  budget, AABB vs manifest, base pivot. Placement smoke:
  `tools/underroot_batch3_placement_smoke.gd`. Run after
  import:
  `godot --headless --path . --script res://tools/underroot_batch3_assets_smoke.gd`
