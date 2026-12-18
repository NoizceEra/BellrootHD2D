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
- Main through #90. Story backlog next: #31 Rook offers the map.
- Placement queue: icons (in flight), lebellia_post, lebellia_charter,
  lebellia_archive, northwatch, chimecross_interiors, wardrobe, vfx.
- PR #44 may duplicate lebellia_archive kit — check before merging.
- Story bible: PR #43. Perf long pole ~42%; texture compression is top win.
- Every wave reports to owner with pictures + % board. Target 120%.
