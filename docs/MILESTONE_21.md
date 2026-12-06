# Milestone 21: Professions — Field Journal pilots
Status: ACTIVE — first implementation slice, unmerged. December 6, 2026.

## Implemented
Four optional, region-locked Field Journal actions: Reedmarsh angling (two Gale Feathers to prepare a Shore Meal), Weeping Roots herbalism (two Rootbark and one Mist Drop for a Tonic), Amber Fields archiving (one Feather and one Bark for twenty Chimes), and Emberdeep artisan work (two Pith and one Feather for Ember Resin). Each pays only after consuming supplies; each records repeat counts in an optional professions save dictionary. No time gate, new playable race, or server state. This is a field-work pilot, not a complete fishing minigame or visual gathering system.

## Verification
m21_professions_smoke.gd verifies correct zone, insufficient inventory rejection, no free duplicate, exact costs/outputs and JSON round-trip. Field Journal native and touch QA, balance review, fishing visuals and profession mastery are still outstanding.
- [ ] Dedicated focused smoke PASS, exit 0
- [ ] Full Godot native 449+ regression PASS, exit 0
- [ ] Native/physical UI or route QA as applicable
- [ ] iOS/Android WebGL, stable preview, and M15 release gate
- [ ] Owner balance/art/narrative approval

## Dependencies
This branch begins at M20 and will be integrated sequentially after earlier PRs. It is not evidence of a production deployment or an approved multiplayer design. M24's first-game climax requires a separate owner decision.
