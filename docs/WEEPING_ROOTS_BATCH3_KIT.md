# Weeping Roots batch 3 kit

12 lean low-poly GLB props in `art/models/weeping_roots_batch3/` for
the Weeping Roots region, complementing the `weeping_roots_story`
and `weeping_roots_batch2` kits without duplicating their kinds.
Root-hollow set dressing: a root arch tea nook, salamander basking
stones, an open rat post burrow mouth, a hollow-root lantern row, a
small moss bell root shrine, a dew pool basin, a root cushion
bench, an open Chorling root perch swing, a whisper reed hollow, a
blank bark signpost, a glowcap root cluster and a root bridge plank
gate swung open. Built by the Bellroot Asset Foundry (autonomous
asset cycle, owner-approved 2026-12-17). **Placed at build** in
Weeping Roots via `WEEPING_ROOTS_BATCH3_PLAN` in
`scripts/scenery.gd` (see Placement), holding placement coverage at
100% for the new kit. Not owner art approval.

## Lore / use served
- Chain of whispers (rats → salamanders in Weeping Roots):
  `rat_post_burrow_mouth` (open burrow mouth, post sacks with blank
  labels, rat courier with satchel, blank letter) and
  `salamander_basking_stones` / `dew_pool_basin` /
  `whisper_reed_hollow` (salamanders basking and listening with a
  rat among whisper reeds).
- Quiet Chorus: `moss_bell_root_shrine` carries three small local
  moss bells on a root frame; single small moss bells also mark
  the basking stones and glowcap cluster. Local bells only, not
  the Great Bell.
- Chorlings prominent and never caged:
  `chorling_root_perch_swing` is an open root arch with a perch
  bar and wide cushion swing — no door, no bars — with berry and
  water dishes beside it.
- Cozy storybook, ends on a light: lit lanterns run through the
  kit (hollow-root lantern row, tea nook, signpost, gate), plus
  glowcap mushrooms and spore light dots. No species-coded
  villains.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Letters, labels and the signpost boards are blank.

## Placement (at build, 2026-12-18 foundry wave)
Clearings the story/batch 2 kits left: tea nook (42,32.5), rat
post burrow (30,32.5) and blank signpost (61,32.5) north of the
z~36–38 road, moss bell shrine (48,27) on the north row;
salamander basking stones (58,41), dew pool basin (−9,42.5) and
whisper reed hollow (−20.5,40.5) low in the south clearings;
hollow-root lantern row (0,47.5), root cushion bench (18,47.5),
glowcap cluster (8.5,47.5), plank gate (47,47.5) and Chorling
perch swing (56,47.5) on the far south row, far enough south to
never hide the road from the authored camera. Cross road (x~22),
ponds, waystone, gateways, rainwick NPCs, Chorling spots, murmurs,
sluice/cache/tablet and story/batch 2 props kept clear; colliders
on landmarks only (tea nook, shrine, bench, Chorling swing solid;
plank gate feet only, walk-through open); shared vertex-colour
material, shadow off, 58 m cull, no new lights (C04.7/C04.8).
Smoke: `tools/weeping_roots_batch3_placement_smoke.gd`.

## Props

| id | tris | bytes before pack | bytes packed | size m (x×y×z) |
|---|---|---|---|---|
| `root_arch_tea_nook` | 736 | 74208 | 35980 | 3.434×2.424×2.2 |
| `salamander_basking_stones` | 784 | 82596 | 39740 | 3.506×1.25×2.31 |
| `rat_post_burrow_mouth` | 696 | 74328 | 36220 | 3.421×1.45×2.2 |
| `hollow_root_lantern_row` | 892 | 93444 | 45424 | 3.715×1.97×2.1 |
| `moss_bell_root_shrine` | 808 | 84768 | 40732 | 3.366×2.4×2.1 |
| `dew_pool_basin` | 732 | 74884 | 36792 | 3.17×1.065×2.2 |
| `root_cushion_bench` | 556 | 58872 | 28300 | 3.309×2.41×2.2 |
| `chorling_root_perch_swing` | 828 | 88152 | 43372 | 3.155×2.74×2.2 |
| `whisper_reed_hollow` | 738 | 85136 | 41392 | 3.217×1.71×2.2 |
| `bark_signpost_blank` | 604 | 59848 | 29416 | 3.089×2.58×2.26 |
| `glowcap_root_cluster` | 872 | 91928 | 44356 | 3.384×1.3×2.1 |
| `root_bridge_plank_gate` | 744 | 70660 | 34948 | 3.638×2.41×2.1 |

Kit average 749 tris and 38056 packed bytes per prop — lean by
design (avg ≤850 tris), below the current kit average (~966 tris),
so the quality ratchet holds. Total 938824 → 456672 bytes
(−51.4%) after prune + pack.

## Build / standards
- Generator: `tools/build_weeping_roots_batch3.py` (Blender
  headless, procedural primitives only, no textures, per-vertex
  colour, one mesh + ONE vertex-colour material
  `WeepingRootsBatch3Vertex` per prop, tri budget 1500 asserted,
  kit avg ≤850 tris asserted, pivot base centre, metres, -Y faces
  camera).
- Purify: `gltf-transform prune` (drops the unused TEXCOORD_0
  accessor; output must keep a `.glb` extension), then packed at
  build with `tools/pack_kit_glbs.py` (gltfpack `-vpf` only, never
  `-cc`/quantization — Godot 4.7.2 rejects it); tris/bounds/
  COLOR_0 verified preserved by the pack script's asserts, and
  `tools/glb_color_audit.py` lists the kit clean (12 GLB, 8990
  tris).
- Smokes: `tools/weeping_roots_batch3_assets_smoke.gd` loads every
  GLB from the manifest and checks mesh/material counts, tris,
  AABB and base pivot;
  `tools/weeping_roots_batch3_placement_smoke.gd` checks the
  placement plan against roads, keep-clear points and colliders.

## Placement guidance (followed at build)
- Scale 1.1–1.3, roads and camera line clear, colliders on
  landmarks only (`root_arch_tea_nook`, `moss_bell_root_shrine`,
  `root_cushion_bench`, `chorling_root_perch_swing` solid;
  `root_bridge_plank_gate` feet only).
- Tall pieces north of the road or on the far south row; low
  pieces in the south clearings. Do not stack on story/batch 2
  decor.
