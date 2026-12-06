# Milestone 23: Party — Injury-preserving ally scaling and HP feedback
Status: ACTIVE — first implementation slice, unmerged. December 6, 2026.

## Implemented
When a player gains levels, recruited companions preserve their existing health fraction instead of receiving a free full heal; downed allies remain downed, and explicit refills still work. Companion overhead labels expose HP percentage or downed countdown. Five callings, eight Chorlings, party limit, class mix rules and combat abilities are unchanged.

## Verification
m23_ally_smoke.gd checks each calling at high and low levels, 50% injured state, downed state and explicit refill. Full native and UI feedback QA needed.
- [ ] Dedicated focused smoke PASS, exit 0
- [ ] Full Godot native 449+ regression PASS, exit 0
- [ ] Native/physical UI or route QA as applicable
- [ ] iOS/Android WebGL, stable preview, and M15 release gate
- [ ] Owner balance/art/narrative approval

## Dependencies
This branch begins at M20 and will be integrated sequentially after earlier PRs. It is not evidence of a production deployment or an approved multiplayer design. M24's first-game climax requires a separate owner decision.
