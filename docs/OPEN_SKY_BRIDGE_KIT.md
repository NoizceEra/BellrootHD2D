# Open Sky Bridge kit

12 low-poly GLB props in `art/models/open_sky_bridge/` for the Chapter V
finale: the long ancient-tech bridge defence in waves, other trees and
floating realms visible, the three cabals joining as allies, Chorlings
as small lights, and the chapter ending on a light. Built by the
Bellroot Asset Foundry (autonomous asset cycle, owner-approved
2026-12-17). Ships UNPLACED: placement in `scripts/scenery.gd` is the
foundry coordinator's serialized step (no scenery edits in this
change). Not owner art approval.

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

## Placement guidance (unplaced)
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
