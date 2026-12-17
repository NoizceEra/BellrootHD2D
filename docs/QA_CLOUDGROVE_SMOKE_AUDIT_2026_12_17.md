# Cloudgrove smoke audit, 2026-12-17

Base `ba81204`. Run with `tools/run_cloudgrove_smokes.ps1` (headless Godot 4.7.2, `BELLROOT_QA_SAVE_ROOT` set, `BELLROOT_WORLD_URL` unset, 150 s timeout each) after a fresh `--import`.
Scope: `cloudgrove_*_smoke`, `cloudfall_*_smoke`, `sky_isles_smoke`, `celestial_kingdom_smoke` (24 smokes). Full selftest afterwards: `selftest failures: 0`.

## Results

| Smoke | Exit | Result | Classification | Reason |
|---|---|---|---|---|
| 22 cloudgrove_*/cloudfall_* smokes | 0 | PASS | - | each reports 0 failures (see runner table) |
| celestial_kingdom_smoke | 0 | PASS | - | 131 checks, 0 failures |
| sky_isles_smoke (before fix) | 1 | FAIL (8) | STALE TEST (4) + REAL BUG (4) | see below |
| sky_isles_smoke (after fix) | 1 | FAIL (4) | REAL BUG | `larkglass_bloom` / `silverwind_veil` footprints overlap walkable Academy rects |

## sky_isles_smoke

The 8 original failures split in two.

**Stale (fixed in the test only):** `scripts/cloudgrove_sky_isles.gd` line 34 (added by `ee3d478`, decor wave 2) calls `cloudgrove_decor_wave2.dress()`, which adds one merged `CloudgroveDecorWave2` MeshInstance3D to the host. That broke "instance budget" (4/11 now 5/12) and "one mesh" (the node is itself the mesh, and it intentionally sits above y=0 on walkable rims). The smoke now counts that node (meta `cloudgrove_decor_wave2`), asserts one surface and no shadows, and skips the below-surface/satellite rules for it. No assertion was loosened for the satellites.

**Real, pre-existing, not caused by wave 2 or population:** the 4 remaining errors are 3x `satellite clear of` plus `scenic only`. `git diff b245313 HEAD` shows `cloudgrove.gd` (ISLES, WILDS, BRIDGES) unchanged and `cloudgrove_sky_isles.gd` changed only by the line above, so the satellite and island coordinates are identical at `b245313`. `scripts/cloudgrove_life_wave2.gd` is not referenced by the sky isles. I did not execute the smoke at `b245313` (reasoned from the diff only).

## REAL BUGS

1. **Larkglass and Silverwind satellites overlap walkable Academy land.** `scripts/cloudgrove_sky_isles.gd` lines 4-10 (`ISLANDS`): `larkglass_bloom` at local (131, -4.1, 17) lies inside the Grand Academy island `Rect2(120,14,16,12)` (`scripts/cloudgrove.gd` ISLES), so `Cloud.walkable()` is true at its position ("scenic only" fails). Footprints of `larkglass_bloom` and `silverwind_veil` (115, -4.0, 15) intersect world rects (132,-156) 12x12 (Lenswright lab), (144,-152) 6x4 (bridge) and (150,-156) 16x12 (Grand Academy). They sit 4 m below the islands, so they are probably hidden or clipping under the Academy undersides; visual impact not inspected.
   Reproduction: `BELLROOT_QA_SAVE_ROOT=<tmp> godot --headless --path . --script res://tools/sky_isles_smoke.gd` prints the four `SKY_ISLES_FAIL` lines.
   Suggested fix (game script, left to the owner): move these two satellites to open cloud outside every rect in `Cloud.rects()` (for example further south or north of the Academy rows) and keep `y < 0`.

## Runner

`tools/run_cloudgrove_smokes.ps1` prints the table and exits 1 on any FAIL; a timeout is reported as ENV and does not fail the run. Currently it exits 1 because of the sky isles bug above.
