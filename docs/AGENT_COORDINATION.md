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
- Main through #100. Story backlog next: after #33 lift (merged #100).
- Placement queue: lebellia_archive, northwatch, chimecross_interiors,
  wardrobe, vfx, plains_outerwatch, underroot_brass, bell_tower_drought (#98),
  rootside_refuge (#99). Placed: icons (#96),
  lebellia_charter (#93), lebellia_post (ember/placement-lebellia-post).
- PR #44 may duplicate lebellia_archive kit — check before merging.
- Story bible: PR #43. Perf long pole ~42%; texture compression is top win.
- Every wave reports to owner with pictures + % board. Target 120%.

## Colour + optimization lane (studio agent, owner request 2026-12-18)
- `opt/*` branches: vertex-colour/material correctness, shared materials,
  visibility culling, meshopt/texture/audio weight, draw-call budgets.
  See docs/COLOR_AND_OPTIMIZATION.md. Foundry kits: colour is COLOR_0-only;
  scenery.mesh_of() assigns the shared vertex-colour material — new
  placement paths must do the same (or use lebellia_environment shader).
