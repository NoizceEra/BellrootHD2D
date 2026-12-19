# Willowmere batch 3 kit

12 lean low-poly GLB props in `art/models/willowmere_batch3/` for
Willowmere/Reedmarsh (story bible digest, Ch II): the chain of
whispers passes through here — frogs sing, turtles sort
tide-letters, owls carry letters overhead — and the three cabals
leave their marks: small moss bells (Quiet Chorus), a chalk hand
(Hollow Hand), a ring of ears (Court of Listeners). Turtle
tide-letter sorting table, frog rain barrel choir, chalk hand
waystone board, ear ring listening post, moss bell chime stand,
Chorling dusk open ring, Three Reflections mirror stones, dusk
ferry lantern mast, owl letter perch stand, willow lily tea
trolley, marsh berry pie stand and turtle shell rain shelter.
Built by the Bellroot Asset Foundry (autonomous asset cycle,
owner-approved 2026-12-17). **Placed 2026-12-19** in Reedmarsh
via `scripts/scenery.gd` `WILLOWMERE_BATCH3_PLAN`; see Placement
below. Not owner art approval.

Lean by design (quality ratchet): avg 668 tris / 35.5 KB packed,
well under the kit averages (901 tris / 44.4 KB), so the new kit
improves both tracked averages instead of regressing them. The
assets smoke asserts the ≤850-tri avg lock.

## Lore / use served
- Chain of whispers: `turtle_tide_letter_sorting_table` (blank
  tide-letters in pigeonholes, tide bottles, turtle sorter),
  `frog_rain_barrel_choir` (frogs singing on rain barrels),
  `owl_letter_perch_stand` (owl messenger, blank letter, letter
  box — owls passing through).
- Cabal marks, tasteful hints only: `moss_bell_chime_stand` and
  the centre stone of `three_reflections_mirror_stones` carry
  small local Quiet Chorus moss bells (not the Great Bell);
  `chalk_hand_waystone_board` bears a cream chalk hand (Hollow
  Hand); `ear_ring_listening_post` is a brass ring of ears over
  a listening bench (Court of Listeners seal motif).
- Marsh life: `willow_lily_tea_trolley`, `marsh_berry_pie_stand`,
  `turtle_shell_rain_shelter` (open-front resting place),
  `three_reflections_mirror_stones` (three mirror pools), and
  `dusk_ferry_lantern_mast` — the set ends on a light, a big lit
  lantern over the turtle ferry.
- Chorlings prominent and never caged: `chorling_dusk_open_ring`
  is an open ring with light dots over a cushion nest — no door,
  no bars, berry and water dishes beside it.
- Willowmere decor rule honoured in design and placement: each
  prop is a self-contained replace/merge cluster on its own marsh
  clearing disc, placed in gaps, never stacked on existing decor.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Letters and the pie sign are blank.

## Placement (2026-12-19, foundry 04:00 wave slice B)
Gaps the story set (north strip z -39..-46) and batch 2 (pond
shores) left: frog rain barrels + owl letter perch on the west
south strip, chalk hand board + turtle shell shelter at the west
thresholds, moss bell chimes + tea trolley mid-marsh, sorting
table / mirror stones / Chorling open ring along the south
strip, berry pie stand + ear ring post on the east bank, dusk
ferry lantern mast on the west pond south shore. Roads, waystone,
Sunken Hollow door, all creature spawns, story/batch2 props,
pond water and camera line clear (2.5D); landmark colliders
only, Chorling ring feet only, 58 m cull, shadow off, no new
lights. Smoke: `tools/willowmere_batch3_placement_smoke.gd`.

## Placement guidance (coordinator, as built)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads
  and the camera line clear; colliders on landmarks only
  (sorting table, chalk board, ear ring post, moss bell stand,
  owl perch, tea trolley, pie stand, shell shelter; Chorling
  ring feet only).
- Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes (packed) |
|---|---|---|---|
| turtle_tide_letter_sorting_table | 604 | 3.247 × 1.912 × 2.23 | 31104 |
| frog_rain_barrel_choir | 756 | 3.113 × 2.41 × 2.134 | 39576 |
| chalk_hand_waystone_board | 528 | 3.258 × 2.219 × 2.037 | 26088 |
| ear_ring_listening_post | 658 | 3.191 × 2.732 × 2.134 | 36468 |
| moss_bell_chime_stand | 816 | 3.219 × 2.42 × 2.208 | 44976 |
| chorling_dusk_open_ring | 712 | 3.233 × 2.6 × 2.134 | 37512 |
| three_reflections_mirror_stones | 728 | 3.377 × 1.282 × 2.321 | 39648 |
| dusk_ferry_lantern_mast | 592 | 3.444 × 2.55 × 2.208 | 32112 |
| owl_letter_perch_stand | 536 | 3.148 × 3.117 × 2.134 | 28656 |
| willow_lily_tea_trolley | 760 | 3.251 × 2.081 × 2.134 | 39240 |
| marsh_berry_pie_stand | 772 | 3.269 × 2.258 × 2.134 | 40032 |
| turtle_shell_rain_shelter | 556 | 3.345 × 1.801 × 2.508 | 30228 |

Avg 668 tris, 35,470 bytes packed.

## Build / verify
- Generator: `tools/build_willowmere_batch3.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `WillowmereBatch3Vertex`, tri budget 1500
  asserted, lean avg ≤850 asserted, pivot base centre, metres,
  -Y faces camera).
- Packed with `tools/pack_kit_glbs.py` (gltfpack `-vpf` + KHR
  declaration strip, verified tris/bounds/COLOR_0 preserved):
  866,068 → 425,640 bytes (−50.9%).
- Smokes: `tools/willowmere_batch3_assets_smoke.gd` (mesh/material
  counts, tris vs manifest and budget, lean avg lock, AABB vs
  manifest, base pivot) and
  `tools/willowmere_batch3_placement_smoke.gd` (placement
  clearances). Run after import:
  `godot --headless --path . --script res://tools/willowmere_batch3_assets_smoke.gd`
