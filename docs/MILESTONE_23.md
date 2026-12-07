# Milestone 23: Party — Injury-preserving ally scaling and HP feedback
Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; party HUD/device review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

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

## Verified native development checkpoint — December 6, 2026
- [x] m23_ally_smoke.gd PASS across all five callings; 50% injured state and downed state preserved.
- [x] Full Godot 4.7.2 -- --selftest: **449 PASS / 0 FAIL / exit 0** on this independent M23 branch.
- [ ] Physical mobile WebGL, player-handled UX/interaction and final merged integration checks remain open.

## Final stacked integration checkpoint (M21 -> M22 -> M23)
- [x] Integrated M21 Field Journal UI smoke: PASS, exit 0.
- [x] Integrated M22 six-dungeon first/repeat smoke: PASS, exit 0 (nonfatal ObjectDB cleanup warning).
- [x] Integrated M23 all-five-callings injury/refill smoke: PASS, exit 0 (nonfatal rendering cleanup warning).
- [x] Full integrated Godot 4.7.2 regression: **449 PASS / 0 FAIL / exit 0**.
- [ ] Physical iOS/Android WebGL game sessions, accessible overhead HP label review, full profession gathering animations and M15 release gate.
- This is source-level integration only. The live game remains unchanged, and the three PRs are draft.
