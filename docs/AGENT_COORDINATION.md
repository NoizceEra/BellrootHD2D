# Agent coordination — read before claiming work

All agents (Ember lanes + studio agent) coordinate through GitHub: main is truth,
open PRs are claims. Before starting a slice: `git fetch`, `gh pr list`, check
recent main commits. Never touch files claimed by an open PR. Push branches
early; merge on green (selftest 0 failures); delete merged branches.

## Ember lanes (every 30 min, offset)
- Assets :15/:45 — ember/foundry-* — kits, population, decoration
- Placement/Perf :22/:52 — ember/placement-* — kit placement, baking, weight
- Story :00/:30 — ember/story-* — sequential backlog scenes
- QA/Systems :07/:37 — ember/qa-* — C04 perf, C02 web IV–V, selftest

## Shared state (2026-12-18)
- Main through #130. Story backlog next: after #42 lift-up (Ch IV ending image; Ch V Rowan next).
- Placement queue: wardrobe, vfx, plains_outerwatch, underroot_brass,
  rootside_refuge (#99), chimecross_market (#101),
  hollow_hand (#109), lumenwater_silt (#110), four_bells_homecoming (#116),
  willowmere_interiors (interior kit batch 1, 12 props, target rooms
  willow_reedmarket/archive/row_reed/row_heron/quay_hut/sedge_kiosk —
  see docs/WILLOWMERE_INTERIORS_KIT.md), eastern_waystation (#125).
  Placed: icons (#96), lebellia_charter (#93), lebellia_post (#105),
  lebellia_archive (#114), northwatch (#117), chimecross_interiors
  (#121, inside rooms), bell_tower_drought
  (ember/placement-bell-tower-drought-20261218, tower yard ring).
  Kit audit 2026-12-18: 22/33 kits, 245/377 props placed after
  bell_tower_drought.
- PR #44 checked 2026-12-18: distinct civic props, zero path overlap
  with lebellia_archive kit; still unplaced, bloom cart 456KB needs perf review.
- Story bible: PR #43. Perf long pole ~42%; texture compression is top win.
- QA: run_smokes exit-2 SKIP hole closed; web vfx essential set is explicit
  (tools/export_filter_audit.py, 25 effects/13.6MiB); 11 dead ambience OGGs
  excluded (2.36MiB). rootwild (151/0) + lebellia_arrival_film (16/16)
  repaired; scenery.mesh_of null-colour guard (was 33 SCRIPT ERRORs/run).
  Next QA: sky_isles_smoke status, texture compression.
- Every wave reports to owner with pictures + % board. Target 120%.

## Interior audit (2026-12-18, owner mandate: unique area-specific rooms)
- Inside: 63/83 uniquely dressed (76%) after chimecross_interiors placed
  inn/store/smithy/brewery/mill/bellkeeper_cottage. Counted: room/region
  detail layer beyond generic kind furniture. Hospitality-themed only
  (perch, willow_reedmarket) and generic rooms do not count.
- Done: Lebellia 11/11, lodges 6/6 (thin, enrich later), bark 9/9,
  Cloudgrove bespoke 18, hinterland 9 (thin), Chimecross 6/7.
- Queue: sunleaf_tailor -> Willowmere (willow_archive,
  willow_reedmarket top-up) -> Cloudgrove early sky rooms 12
  (throne/guild/perch, reeve/netmender, dewdrift/cloudbell/kitefen/
  zephyr/driftglass/moonweave_reading/silverwind_herbarium) -> lodge
  satellites (reedwatch_house, amber_seedbank) -> rootways 3
  (bramble/sky/fen). Next interior slice: sunleaf_tailor + Willowmere.
- Placement slices alternate interior/exterior until queue clears.
  Dress inside 12x9 footprint, stream with room, shared vertex-colour
  material, no new lights, keep entry/rest/counter/chest/inspect spots,
  NPC discs and camera line clear; room smoke + selftest 0 failures.

## Colour + optimization lane (studio agent, owner request 2026-12-18)
- `opt/*` branches: vertex-colour/material correctness, shared materials,
  visibility culling, meshopt/texture/audio weight, draw-call budgets.
  See docs/COLOR_AND_OPTIMIZATION.md. Foundry kits: colour is COLOR_0-only;
  scenery.mesh_of() assigns the shared vertex-colour material — new
  placement paths must do the same (or use lebellia_environment shader).

## Interior queue (owner mandate 2026-12-18)
- Area-specific interior kits/population at least every other assets
  slice until all 83 rooms uniquely dressed; no generic copy-paste.
- Done: chimecross_interiors placed (#121); willowmere_interiors
  batch 1 built unplaced (this PR) for placement into the six
  Willowmere rooms above. Inside audit: 63/83 (76%, see above).

## Vercel deploy throttle (owner-approved 2026-12-18)
- Hourly merges exhausted the free-tier Vercel build rate limit
  ("Deployment rate limited — retry in 24 hours", 2026-12-18), so
  Git deploys are now opt-in: `vercel.json` `ignoreCommand` skips
  the build (exit 0) unless the HEAD commit SUBJECT contains the
  literal marker `[deploy]`, in which case it builds (exit 1).
- Waves merge to main freely; merging no longer deploys. To ship a
  batch release, land a commit whose subject contains `[deploy]`
  (e.g. `Release: batch wave merges [deploy]`) — an empty commit is
  fine. Only the subject line counts, so mentioning the marker in a
  PR body/commit body does not trigger a build.
- Batch releases: prefer one `[deploy]` commit per play session/day
  over per-wave deploys to conserve the build quota.
