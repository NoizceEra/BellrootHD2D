# Milestone 22: Dungeons — Finite first-clear caches
Status: ACTIVE — first implementation slice, unmerged. December 6, 2026.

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
