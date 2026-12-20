# Cloudgrove Life, Wave 2 — Sky Creatures and Background Residents

Client-side, offline ambience for the sky kingdom. It adds no quests, dialogue, save fields, interaction prompts, lights, collision or combat changes, and does not touch region weather. Code: `scripts/cloudgrove_life_wave2.gd`; smoke: `tools/cloudgrove_life_wave2_smoke.gd`.

## What it adds

**Creatures** (one `MultiMesh` per cluster, unshaded, no shadows, no collision), 21 clusters, 79 instances at full detail:

| Kind | Where | Behaviour |
|---|---|---|
| Cloud-moths (6 clusters) | Wind Garden, Dewdrift Nursery, Hanging Gardens, Kitefen, Silverwind, Academy island | slow Lissajous drift low over the gardens, wing-beat scaling |
| Kite-finches (6) | Market, Cloudbell Overlook, Celestial Harbor, Larkglass, Royal Aerie, Silkwind Row | flock loops high over the civic islands, heading follows the path |
| Sky jellies (5) | off the rims of the Palace court, Landing, Hanging Gardens, Overlook | slow drift and bob, pulsing dome (translucent) |
| Skyrays (4) | far rim south of Kitefen, west of the Nursery, south of the Festival, north of Silverwind | wide gliding loops, banked |

Every pose is a closed-form function of time (`creature_offset`), bounded by the cluster's flight box (centre ± radius), so a creature can never leave its box. Boxes stay within `Cloudgrove.holds()`, never over an interior, and keep a minimum altitude above the deck.

**Residents** (14 at full detail, 6 in lite), strolling background figures on civic, harbor, residential, academy and garden islands: Celestial Harbor, Hanging Gardens, Aerie Commons, Windwright Exchange, Royal Aerie, Festival of the Winds, Silkwind Row (the residential island), Academy island, Larkglass Reach and Silverwind Gardens. Each follows a 2–4 waypoint loop with its own speed and rest cadence, returns to its post, and uses the baked 8-way pixel atlases with the same `Pixel.dir_from` facing and walk/idle column cycle as the Chimecross pedestrians and the five Cloudgrove quest-giver routes. They are non-interactive: no label, no prompt, no `E` target.

## Yielding

- While any panel (`hud.windows.visible`: talk, shop, bag, craft, journal) is open, all wave-2 residents hold still, like the existing routes.
- A resident within 2.2 units of the player stops and turns to face them.
- Reduced motion (`hud.access_motion`) freezes creatures at their first pose and residents in place.

## Performance and profiles

- Updates run at about 15 Hz (full) or 7 Hz (lite), driven by one `_process` accumulator; clusters are re-posed on alternating ticks (every third tick in lite). No per-frame node or mesh allocation; creature poses write into preallocated arrays and a `MultiMesh`.
- Clusters beyond 72 units and residents beyond 44 units of the player are hidden and skipped.
- Caps (`Lite.on()`): full 79 creatures / 14 residents; lite 21 creatures / 6 residents (module limits 80/32 and 14/6).
- No randomness: layouts and motion are deterministic, so tests are stable and two clients show identical routes.

## Hook

One line in `scripts/settlement_ecosystem.gd`, in the Cloudgrove region-stream build next to the existing roaming-resident and fauna setup:
`if id=="cloudgrove":preload("res://scripts/cloudgrove_life_wave2.gd").attach(w as Node3D,center,Lite.on(),viewer,options)`

## Verification

`godot --headless --path . --script res://tools/cloudgrove_life_wave2_smoke.gd` (needs `BELLROOT_QA_SAVE_ROOT`) checks:
waypoints and every sampled segment (including the closing leg) are `walkable()`, outside interiors, ≥1.6 from existing NPCs, authored walks, ecosystem, activity and celestial residents, and ≥2.6 from every Cloudgrove door; creature boxes and 15 minutes of sampled flight stay inside their boxes and the airspace; lite/full caps; no collision shapes, areas, lights or labels; two instances behave identically; residents hold for open panels and reduced motion; clusters are staggered and culled.

Optional stronger check: set `BELLROOT_LIFE_COLLIDERS` to a JSON list of `[minx,minz,maxx,maxz]` boxes exported from the live Cloudgrove physics bodies (as `tools/export_shared_static_collision.gd` does) and every route sample must clear them by 0.45.

## Not covered

Not seen through the game camera: placement, silhouette, scale of creatures against the buildings, and sprite readability still need a manual look (`-- --shot` in both full and Compatibility/web). Decor added by other lanes after this wave may need the collider check re-run.
