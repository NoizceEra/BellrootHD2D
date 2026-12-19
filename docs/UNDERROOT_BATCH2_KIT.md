# Underroot batch 2 kit (lean)

12 lean low-poly GLB props in `art/models/underroot_batch2/` for
the Chapter IV Underroot regions (warm lamps nobody lit, Rootside
Refuge, Hushbell, Lumenwater, Silt Accord, Brass Archive,
Lantern Vault), complementing `underroot_story` and
`underroot_brass` without duplicating those kinds. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17) and placed at build in
`scripts/underroot/story_kit_props.gd` (`UNDERROOT_PLANS`, the
authored Underroot placement host; placement smoke
`tools/underroot_batch2_placement_smoke.gd`). Not owner art
approval.

## Lore / use served
- Chain of whispers, all six links as roadside neighbours:
  `frog_lumen_pond_stones` (frog by a glowing Lumenwater pool),
  `turtle_silt_rest_stones` (turtle with a blank sealed
  tide-letter tube), `owl_root_letter_stand` (owl over a blank
  sealed letter, nothing written), `rat_post_root_nook` (rat at
  a root post nook with mail sacks),
  `salamander_warm_pipe_perch` (salamander basking on a warm
  brass-banded pipe; what it carries is never shown) and
  `fox_root_trail_marker` (fox beside a ribbon trail marker).
- Three cabals as hints only, where a player lingers:
  `moss_bell_root_chime` (Quiet Chorus moss bells),
  `chalk_hand_root_gate` (Hollow Hand chalk-white hand prints
  on an open root gate), `ear_ring_listening_bench` (Court of
  Listeners ring of small ears over a bench).
- Chorlings prominent and never caged:
  `chorling_root_arch_perch` is an open walk-under root arch
  with two warm song-lights on an open perch bar on top — no
  door, no bars, arch-feet colliders only.
- Every chapter ends on a light: `chapter_light_root_cairn`
  (big warm lantern on a stacked root-and-stone cairn, candles
  on root stubs) and lit lanterns through the kit. Cozy
  warm-against-dark: `glowcap_tea_cart`.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no
Chorling origins. No species-coded villains; cozy, never grim.

## Placement (at build)
- Scale 1.15–1.2, pivot base centre, -Y faces camera; spread
  at most 2 per region across landing, refuge, hushbell,
  accord, lumenwater, archive, annex and vault (40×26 local,
  landing 40×22), in the remaining gaps clear of the cross
  roads, ports, authored sites/spawns and every prior-kit prop
  (placement smoke asserts footprints inside the walls,
  road/keep-clear clearance, >=3.2 m from each other placed row
  in-region, scale/yaw and collider rules). Tall pieces mostly
  north of the road; south pieces are arches/bench/stand in
  already-dressed south rows.
- Colliders on landmarks only: `ear_ring_listening_bench`,
  `chapter_light_root_cairn`; `chalk_hand_root_gate` and
  `chorling_root_arch_perch` arch feet only so the walk-through
  stays open; the rest walk-through dressing. Shared
  vertex-colour material, shadow off, 58 m cull inside
  `story_kit_props._dress()`: at most 2 draw calls per streamed
  region, no new lights.

## Props
| id | tris | size m (x,y,z) | bytes before pack | bytes packed |
|---|---|---|---|---|
| frog_lumen_pond_stones | 714 | 2.255 × 0.744 × 1.8 | 73468 | 36088 |
| turtle_silt_rest_stones | 650 | 2.249 × 0.92 × 1.8 | 64992 | 31980 |
| owl_root_letter_stand | 618 | 2.274 × 1.955 × 1.8 | 62504 | 30588 |
| rat_post_root_nook | 804 | 2.299 × 1.148 × 1.8 | 82976 | 40704 |
| salamander_warm_pipe_perch | 738 | 2.249 × 1.08 × 1.8 | 73004 | 35868 |
| fox_root_trail_marker | 738 | 2.304 × 1.56 × 1.8 | 72464 | 35508 |
| moss_bell_root_chime | 762 | 2.249 × 1.882 × 1.8 | 70584 | 34932 |
| chalk_hand_root_gate | 774 | 2.292 × 1.69 × 1.8 | 73912 | 36444 |
| ear_ring_listening_bench | 936 | 2.292 × 1.694 × 1.8 | 99180 | 47496 |
| chorling_root_arch_perch | 724 | 2.249 × 1.965 × 1.8 | 70100 | 34584 |
| chapter_light_root_cairn | 594 | 2.217 × 2.28 × 1.8 | 59724 | 29364 |
| glowcap_tea_cart | 636 | 2.187 × 1.536 × 1.8 | 62444 | 30828 |

## Build / verify
- Generator: `tools/build_underroot_batch2.py` (Blender
  headless, procedural primitives only, per-vertex colour, one
  mesh + ONE vertex-colour material `UnderrootBatch2Vertex`,
  tri budget 1500 asserted per prop, pivot base centre, metres,
  -Y faces camera). Lean batch: kit average 724.0 tris (target
  <=750), so the tracked kit average does not rise.
- Packed at build with `tools/pack_kit_glbs.py` (gltfpack
  `-vpf`, quantization declaration stripped after core-type
  verification; tris/bounds/`COLOR_0` asserted preserved):
  865,352 -> 424,384 bytes total (-51.0%).
- Preview sheet viewed before delivery:
  `~/workspace/goals/bellroot-asset-foundry-autonomous-asset-generation/files/underroot-batch-2-preview-sheet.png`
- Smokes: `tools/underroot_batch2_assets_smoke.gd` and
  `tools/underroot_batch2_placement_smoke.gd`. Run after import
  with Godot 4.7.2 headless.
