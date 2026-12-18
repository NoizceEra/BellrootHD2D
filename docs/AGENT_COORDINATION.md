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
- Main through #133 + this PR (cloudgrove_interiors kit, assets
  lane). Story backlog next: after #42 lift-up (Ch IV ending image;
  Ch V Rowan next).
- Placement queue: wardrobe, vfx, plains_outerwatch, underroot_brass,
  rootside_refuge (#99), chimecross_market (#101),
  hollow_hand (#109), lumenwater_silt (#110), four_bells_homecoming (#116),
  eastern_waystation (#125, 12 props unplaced),
  open_sky_bridge (#129, 12 props unplaced),
  cloudgrove_interiors (this PR; interior kit batch 1, 12 props,
  target rooms perch/dewdrift/cloudbell/kitefen/zephyr/driftglass/
  moonweave_reading/silverwind_herbarium/throne — see
  docs/CLOUDGROVE_INTERIORS_KIT.md).
  Placed: icons (#96), lebellia_charter (#93), lebellia_post (#105),
  lebellia_archive (#114), northwatch (#117), chimecross_interiors
  (#121, inside rooms), bell_tower_drought (#127, tower yard ring),
  willowmere_interiors (#133, inside 6 rooms, 2 props each).
  Kit audit 2026-12-18: 23/35 kits, 257/401 props placed after
  willowmere_interiors placed + cloudgrove_interiors built unplaced.
- PR #44 checked 2026-12-18: distinct civic props, zero path overlap
  with lebellia_archive kit; still unplaced, bloom cart 456KB needs perf review.
- Story bible: PR #43. Perf long pole ~42%; texture compression is top win.
- QA: run_smokes exit-2 SKIP hole closed; web vfx essential set is explicit
  (tools/export_filter_audit.py, 25 effects/13.6MiB); 11 dead ambience OGGs
  excluded (2.36MiB). rootwild (151/0) + lebellia_arrival_film (16/16)
  repaired; scenery.mesh_of null-colour guard (was 33 SCRIPT ERRORs/run).
  sky_isles repaired (724/0): story-kit hook (#56) wrapper was unknown to
  the smoke (budget 7/14, story branch 6 lite/12 std rim props); Dec 17
  satellite failures were a separate real bug already fixed in 0725389d.
  Next QA: texture compression for essential payload.
- Every wave reports to owner with pictures + % board. Target 120%.

## Interior audit (2026-12-18, owner mandate: unique area-specific rooms)
- Inside: 65/83 uniquely dressed (78%) after willowmere_interiors placed
  2 props each in willow_reedmarket/archive/row_reed/row_heron/
  quay_hut/sedge_kiosk (reedmarket + archive newly counted; row/quay/
  sedge already bespoke, now enriched). Counted: room/region detail
  layer beyond generic kind furniture. Hospitality-themed only
  (perch) and generic rooms do not count.
- Done: Lebellia 11/11, lodges 6/6 (thin, enrich later), bark 9/9,
  Cloudgrove bespoke 18, hinterland 9 (thin), Chimecross 6/7,
  Willowmere 6/6.
- Queue: sunleaf_tailor -> Cloudgrove early sky rooms 12
  (throne/guild/perch, reeve/netmender, dewdrift/cloudbell/kitefen/
  zephyr/driftglass/moonweave_reading/silverwind_herbarium) -> lodge
  satellites (reedwatch_house, amber_seedbank) -> rootways 3
  (bramble/sky/fen). Next interior slice: sunleaf_tailor, then Cloudgrove early sky rooms.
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
  placed inside the six Willowmere rooms (#133);
  cloudgrove_interiors batch 1 built unplaced (this PR) for nine
  Cloudgrove early sky rooms (guild/reeve/netmender still need a
  batch 2). Inside audit: 65/83 (78%) — unchanged by this kit until
  placement lane places it. Next interior assets slice:
  sunleaf_tailor or cloudgrove batch 2 (guild/reeve/netmender);
  next placement: cloudgrove rooms.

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
