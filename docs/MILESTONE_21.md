# Milestone 21: Professions — Field Journal pilots
Status: MERGED PILOT / NATIVE TARGETED PASS; broader profession features and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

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

## Verified native development checkpoint — December 6, 2026
- [x] m21_professions_smoke.gd and m21_journal_smoke.gd PASS; four region-locked resource actions and real clickable journal button.
- [x] Full Godot 4.7.2 -- --selftest: **449 PASS / 0 FAIL / exit 0** on this independent M21 branch.
- [ ] Physical mobile WebGL, player-handled UX/interaction and final merged integration checks remain open.
