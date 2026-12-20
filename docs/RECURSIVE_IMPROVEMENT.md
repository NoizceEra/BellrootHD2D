# Recursive improvement — every wave leaves the game better than it found it

Owner request 2026-12-18: incorporate a self-recursive approach so
things gradually improve over time, across all autonomous lanes
(studio foundry/story/colour-optimization and Ember's lanes).

The idea is a ratchet, not a wish: quality is measured, the weakest
dimension gets worked on, and the gain is locked in by a test so it
cannot silently slide back. Content waves already add; this loop
makes sure they also *compound*.

## The loop (every wave, every lane)

1. **Measure.** Run `python3 tools/quality_ratchet.py` and read
   `docs/quality-ledger.json` (automated + manual metrics) plus the
   progress dashboard. Note where the game stands before touching it.
2. **Pick the weakest dimension.** Choose the lowest-scoring tracked
   dimension relative to its budget/target, or any regression the
   ratchet flags. A regression always outranks new content.
3. **Improve one thing beyond new content.** In addition to the
   wave's slice, fix/polish/optimize/test one thing in that
   dimension: pack a kit, place an unplaced kit, cut draw calls,
   dress an interior, add dialogue depth, repair a stale smoke,
   shrink textures/audio, raise a dashboard row with evidence.
4. **Lock it in.** Add or extend a regression smoke/audit asserting
   the improvement (the pattern that already works:
   `vertex_color_material_smoke.gd`, `glb_color_audit.py`,
   `export_filter_audit.py`). An improvement without a guard is a
   loan, not a gain.
5. **Update the ledger.** Run `tools/quality_ratchet.py --update`
   (improving direction only) and append a `history` entry: date,
   wave, what improved, what the lowest dimension is now. Update
   manual metrics when your wave moved them.

**Merge rule:** never merge if a tracked metric regresses without an
explicit regression note in the PR body *and* the ledger history
explaining why the trade is worth it (e.g. a finale kit raising avg
bytes while placement coverage jumps). Silent regression = blocked.

## Tracked dimensions

Automated (ratchet-enforced, `tools/quality_ratchet.py`):
colour failures, kit GLB count, kit avg bytes, kit avg tris,
total GLB count, smoke file count. Averages are ratcheted instead of
totals so adding content is never punished — but each new prop must
be at least as lean as the average it joins, which forces packing/
polish to keep pace with generation. That tension is the recursion:
the more we build, the better each piece must be.

Manual (recorded by waves from audits/dashboard, improving-only):
dashboard overall/story/assets/systems %, dialogue %, scenes %,
placement coverage %, interior coverage %, Fogwood draw calls/prims
(per-region `--shot` captures as they land), PNG count.

Budgets (from docs/COLOR_AND_OPTIMIZATION.md): draw calls <400
desktop / <200 mobile Lite, visible tris <350k / <180k, kit prop
≤1500 tris, target 120% every dashboard row.

## Seeded state (2026-12-18, main cba07ca)

425 kit GLBs / 37 kits, 0 colour failures, 31.66 MB kits
(avg 74.5 KB, avg 1018 tris), 979 total GLBs, 364 smoke files,
placement 281/425 (66%), interiors 74/83 (89%), overall ~81%/120%,
story ~79%, assets ~91%, systems ~60%, dialogue ~82%, scenes ~79%,
Fogwood 1042 draw calls / ~194k prims, 2652 PNGs.

**Lowest dimensions at seed, in order:** draw calls (1042 vs 400
budget — instancing/culling is the biggest lever), systems
(~60%/120%), placement coverage (66% — 144 kit props built but not
in the world), interiors (89%), then texture weight.

## Recursion, concretely

Each wave's improvement raises the ledger; the next wave measures
against the raised bar and finds a new weakest dimension; guards
accumulate so yesterday's fix is today's floor. Over weeks the
average prop gets leaner, coverage climbs toward 100%, draw calls
fall toward budget, and the smoke suite grows teeth — improvement
that compounds instead of resetting every wave. When a dimension
hits its budget, replace it in the ledger with the next constraint
(per-region draws, load time, mobile Lite frame) so the loop never
runs out of weakest links.
