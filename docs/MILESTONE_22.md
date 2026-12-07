# Milestone 22: Dungeons — Finite first-clear caches
Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; dungeon balance and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

## Implemented
Existing dungeon guardian and repeatable random tier-gear behavior remains intact. Six finite dungeon IDs now award a modest biome-appropriate material cache only on their first recorded completion (Bark, Pith, Mist, Spark, Feather or Shard). Uses existing flags.dungeons clear counts with no save migration. Hollow Belfry continues its unlimited floor loop without finite-caches.

## Verification
m22_dungeon_smoke.gd verifies six first-clear grants, all repeat clears withholding the first-clear bonus, persistent dungeon completion counts, and Belfry exclusion. Environmental/guardian tuning and exact gear economy require follow-up.
- [ ] Dedicated focused smoke PASS, exit 0
- [ ] Full Godot native 449+ regression PASS, exit 0
- [ ] Native/physical UI or route QA as applicable
- [ ] iOS/Android WebGL, stable preview, and M15 release gate
- [ ] Owner balance/art/narrative approval

## Dependencies
This branch begins at M20 and will be integrated sequentially after earlier PRs. It is not evidence of a production deployment or an approved multiplayer design. M24's first-game climax requires a separate owner decision.

## Verified native development checkpoint — December 6, 2026
- [x] m22_dungeon_smoke.gd PASS; six first-clear-only caches and safe repeat counts.
- [x] Full Godot 4.7.2 -- --selftest: **449 PASS / 0 FAIL / exit 0** on this independent M22 branch.
- [ ] Physical mobile WebGL, player-handled UX/interaction and final merged integration checks remain open.
