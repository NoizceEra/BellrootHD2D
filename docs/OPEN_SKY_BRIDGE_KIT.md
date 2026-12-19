# Open Sky Bridge kit

12 low-poly GLB props in `art/models/open_sky_bridge/` for the Chapter V
finale: the long ancient-tech bridge defence in waves, other trees and
floating realms visible, the three cabals joining as allies, Chorlings
as small lights, and the chapter ending on a light. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Placed 2026-12-18 at the Great Plains east
bridgehead (see Placement below). Not owner art approval.

## Lore / use served
- The bridge: `ancient_bridge_deck_wide` (wide finale deck segment —
  distinct from `plains_outerwatch`'s narrower ancient bridge segment —
  with blank brass inlay rails/discs and a tapered underside keel),
  `bridge_pylon_answering_lantern` (tapered pylon, hanging answering
  lantern, small bell, dawn banner) and `bridge_rail_lantern_post`
  (rail runs both ways for tiling along the span).
- Cabals as allies, friendly standards: `ally_standard_quiet_chorus`
  (moss-wrapped brass bell banner), `ally_standard_hollow_hand`
  (friendly chalk hand raised in greeting on slate, chalk dust) and
  `ally_standard_court_listeners` (brass ring of eight small ears
  around a blank centre). Rivals standing together, cozy not grim; no
  species-coded villains anywhere in the kit.
- Cozy defence in waves: `planter_barricade` (flower planter with
  lanterns and ally pennants — blocks a lane with blooms, no spikes)
  and `bell_defence_chime_frame` (five-bell chime frame with ribbons
  and a ringer's bench — defence by answering sound, no weapons look).
- Other realms visible: `horizon_other_tree_cluster` (three distant
  silhouette trees with tiny answering lights on dawn cloud) and
  `floating_realm_islet` (grass-capped floating islet, tiny tree,
  lantern house) as background dressing beyond the bridge.
- Ends on a light: `dawn_light_beacon` (stepped stone beacon, brass
  halo ring, dawn orb with soft rays, ally pennants below).
- Chorlings prominent and never caged: `chorling_open_perch_lights`
  is an open branch arch + swing + nest bowl with Chorling light motes
  drifting around it.

No open mystery is answered visually: the ancient tech is shown
unexplained with blank inlay only — no maker marks, no text, nothing
about the Bell's maker/crack, the energy source, XII, the Listener,
the wall builder, or Chorling origins.

## Placement guidance
- Suggested span: `ancient_bridge_deck_wide` segments tiled along
  local X as the finale deck, `bridge_rail_lantern_post` along both
  edges, `bridge_pylon_answering_lantern` at wave gates, the three
  ally standards grouped where the cabals join, `planter_barricade`
  and `bell_defence_chime_frame` as the defence line,
  `dawn_light_beacon` at the far end, perch beside the standards.
  `horizon_other_tree_cluster` and `floating_realm_islet` sit beyond /
  below the span as horizon dressing (scale up freely, no colliders).
- Scale 1.1–1.3 per foundry convention; keep the deck centre, roads
  and the camera line clear; colliders on landmarks only (pylon,
  standards, planter, chime frame, beacon, deck edges).
- Fronts face -Y (game camera): banner emblems (bell, chalk hand,
  ring of ears), lanterns, planter blooms and the beacon pennants read
  from the camera side.

## Placement (2026-12-18, Ember assets lane)
Placed in Great Plains (`scripts/underroot/story_kit_props.gd`
PLAINS_PLANS["great_plains"], local coords) at the east
bridgehead the Chapter V bridge defence already narrates
(prompt at 38,-16, kept clear): wide deck segment (38,-22.5)
along the north skyline with answering-lantern pylon
(30.5,-20.5) at its west gate, rail lantern post (31.5,-17)
on its south-west edge and dawn beacon (42,-19) at the far
east end; horizon other-trees (14,-24.5) and floating islet
(25,-25) as north-edge background dressing; the three ally
standards grouped on the south-east muster green
(25/29/33, ~10.5) with the open Chorling perch (30,18.5)
behind them, planter barricade (23.5,16) west and
bell-defence chime frame (40,14.5) east as the defence line.
Road, east gate, milestone, Sable, lantern keeper, market
stalls, hills and the outerwatch bridgehead props kept clear.
Deck walk-over (no centre collider); colliders on landmarks
only (pylon, standards, planter, chime frame, beacon);
shared vertex-colour shader material, shadow off, 58 m cull,
no new lights — 12 draw calls only while Great Plains is
streamed (C04.7/C04.8). Smoke:
`tools/open_sky_bridge_placement_smoke.gd` (467/0); shot:
`tools/open_sky_bridge_shot.gd`. Kit audit 509/545 ->
521/545 (96%); remaining unplaced vfx, fogwood_batch3.
Inside stays 83/83.

## Props
| id | tris | size m (x,y,z) | bytes |
|---|---|---|---|
| ancient_bridge_deck_wide | 1144 | 4.38 × 1.316 × 3.076 | 94828 |
| bridge_pylon_answering_lantern | 874 | 2.283 × 2.982 × 1.9 | 71624 |
| bridge_rail_lantern_post | 1102 | 2.898 × 2.209 × 1.7 | 99764 |
| ally_standard_quiet_chorus | 1294 | 2.15 × 3.28 × 1.6 | 112944 |
| ally_standard_hollow_hand | 1256 | 2.15 × 3.28 × 1.6 | 110340 |
| ally_standard_court_listeners | 1380 | 2.15 × 3.28 × 1.6 | 124556 |
| planter_barricade | 1492 | 3.234 × 1.62 × 1.9 | 146012 |
| bell_defence_chime_frame | 1468 | 3.27 × 2.455 × 1.8 | 122916 |
| horizon_other_tree_cluster | 644 | 4.084 × 3.525 × 1.869 | 70668 |
| floating_realm_islet | 700 | 2.656 × 3.405 × 2.64 | 65464 |
| dawn_light_beacon | 1214 | 2.853 × 3.295 × 2.2 | 102148 |
| chorling_open_perch_lights | 1314 | 2.853 × 2.7 × 2.1 | 122284 |

## Build / verify
- Generator: `tools/build_open_sky_bridge.py` (Blender headless,
  procedural primitives only, per-vertex colour, one mesh + ONE
  vertex-colour material `OpenSkyBridgeVertex`, tri budget 1500
  asserted, pivot base centre, metres, -Y faces camera).
- Purified with `gltf-transform prune` (gltfpack skipped per slice
  instructions); trimesh-verified after prune: tris match manifest,
  all < 1500, 1 mesh per GLB, base pivot (min y ≈ 0).
- Smoke: `tools/open_sky_bridge_assets_smoke.gd` loads every GLB in
  `art/models/open_sky_bridge/MANIFEST.json` and checks mesh/material
  counts, tris vs manifest and budget, AABB vs manifest, base pivot.
  Run after import:
  `godot --headless --path . --script res://tools/open_sky_bridge_assets_smoke.gd`
  (Godot verification pending coordinator — serialized to avoid
  import contention.)
