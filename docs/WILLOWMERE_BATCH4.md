# Willowmere batch 4 kit

12 lean low-poly GLB props in `art/models/willowmere_batch4/` for
Willowmere/Reedmarsh (story bible digest, Ch II): ferry day in the
chain of whispers — frogs keep the croak beat, turtles sell ferry
tickets, owls lock letters for the night run — and the three
cabals leave their marks: small moss bells on rain chains (Quiet
Chorus), a chalk hand ferry sign (Hollow Hand), a ring of ears
over an echo bench (Court of Listeners). Frog croak metronome
post, turtle ferry ticket booth, owl night letter locker, moss
bell rain chain, chalk hand ferry sign, ear ring echo bench,
Chorling lantern ferry float, willow shade reading nook, reed
umbrella tea table, lily ferry flag rack, marsh moth lantern
garden and turtle sun dial garden. Built by the Bellroot Asset
Foundry (autonomous asset cycle, owner-approved 2026-12-17).
**Placed 2026-12-19** in Reedmarsh via `scripts/scenery.gd`
`WILLOWMERE_BATCH4_PLAN`; see Placement below. Not owner art
approval.

Lean by design (quality ratchet): avg 681 tris / 36.7 KB packed,
well under the kit averages (881 tris / 43.3 KB), so the new kit
improves both tracked averages instead of regressing them. The
assets smoke asserts the ≤750-tri avg lock.

## Lore / use served
- Chain of whispers: `frog_croak_metronome_post` (metronome
  keeping the frog choir's beat), `turtle_ferry_ticket_booth`
  (blank tickets, turtle seller), `owl_night_letter_locker`
  (owl messenger, blank letter, locker bank).
- Cabal marks, tasteful hints only: `moss_bell_rain_chain`
  carries three small local Quiet Chorus moss bells (not the
  Great Bell); `chalk_hand_ferry_sign` bears a cream chalk hand
  (Hollow Hand); `ear_ring_echo_bench` is a brass ring of ears
  over a listening bench (Court of Listeners seal motif).
- Marsh life: `willow_shade_reading_nook`,
  `reed_umbrella_tea_table`, `lily_ferry_flag_rack` (blank
  flags), `marsh_moth_lantern_garden` (moths round lantern
  light) and `turtle_sun_dial_garden`.
- Chorlings prominent and never caged:
  `chorling_lantern_ferry_float` is an open float deck with a
  cushion nest under an open lantern arch — no door, no bars,
  berry and water dishes beside it.
- Willowmere decor rule honoured in design and placement: each
  prop is a self-contained replace/merge cluster on its own marsh
  clearing disc, placed in gaps, never stacked on existing decor.

No open mystery is answered visually: no Bell maker/crack, no
energy source, no XII, no Listener, no wall builder, no Chorling
origins. Tickets, letters, flags, book and signs are blank.

## Placement (2026-12-19, foundry 07:00 wave slice B)
Gaps the story set (north strip), batch 2 (pond shores) and
batch 3 (dusk set) left: chalk hand ferry sign + moss bell rain
chain on the west bank, metronome + moth lantern garden on the
south strip, sun dial west-mid, ticket booth + flag rack
mid-east, reading nook + Chorling lantern float on the east
bank, owl letter locker + tea table + ear ring echo bench on
the north strip clear of the long road. Roads, waystone, Sunken
Hollow door, all creature spawns, story/batch2/batch3 props,
pond water and camera line clear (2.5D); landmark colliders
only, Chorling float feet only, 58 m cull, shadow off, no new
lights. Smoke: `tools/willowmere_batch4_placement_smoke.gd`.

## Placement guidance (coordinator, as built)
- Scale 1.1–1.3, pivot base centre, -Y faces camera; keep roads
  and the camera line clear; colliders on landmarks only
  (ticket booth, letter locker, ferry sign, echo bench, reading
  nook, tea table, flag rack; Chorling float feet only).
- Replace/merge decor, no stacking.

## Props
| id | tris | size m (x,y,z) | bytes (packed) |
|---|---|---|---|
| frog_croak_metronome_post | 520 | 3.188 × 1.794 × 2.134 | 29280 |
| turtle_ferry_ticket_booth | 464 | 3.269 × 2.188 × 2.25 | 25344 |
| owl_night_letter_locker | 668 | 3.238 × 2.464 × 2.134 | 37008 |
| moss_bell_rain_chain | 1000 | 3.109 × 2.376 × 2.163 | 53280 |
| chalk_hand_ferry_sign | 480 | 3.188 × 2.15 × 2.037 | 23636 |
| ear_ring_echo_bench | 704 | 3.342 × 2.485 × 2.134 | 36744 |
| chorling_lantern_ferry_float | 602 | 3.403 × 2.162 × 2.231 | 32532 |
| willow_shade_reading_nook | 472 | 3.269 × 2.87 × 2.134 | 23828 |
| reed_umbrella_tea_table | 660 | 3.265 × 2.81 × 2.334 | 32400 |
| lily_ferry_flag_rack | 716 | 3.177 × 2.15 × 2.213 | 37656 |
| marsh_moth_lantern_garden | 1092 | 3.377 × 1.99 × 2.134 | 63916 |
| turtle_sun_dial_garden | 796 | 3.265 × 1.687 × 2.23 | 44376 |

Avg 681 tris, 36,667 bytes packed.

## Build / verify
- Generator: `tools/build_willowmere_batch4.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `WillowmereBatch4Vertex`, tri budget 1500
  asserted, lean avg ≤750 asserted, pivot base centre, metres,
  -Y faces camera).
- Packed with `tools/pack_kit_glbs.py` (gltfpack `-vpf` + KHR
  declaration strip, verified tris/bounds/COLOR_0 preserved):
  895,992 → 440,000 bytes (−50.9%).
- Smokes: `tools/willowmere_batch4_assets_smoke.gd` (mesh/material
  counts, tris vs manifest and budget, lean avg lock, AABB vs
  manifest, base pivot) and
  `tools/willowmere_batch4_placement_smoke.gd` (placement
  clearances). Run after import:
  `godot --headless --path . --script res://tools/willowmere_batch4_assets_smoke.gd`
