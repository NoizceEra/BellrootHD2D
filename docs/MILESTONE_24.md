# Milestone 24: First-game climax foundation
Status: ACTIVE FOUNDATION, not a finalized ending. December 6, 2026.

## Implemented foundation
The Story journal can now acknowledge the completed Chimecross chorus, summarize optional regional-account progress without naming undiscovered records, and reflect either existing Cloudgrove choice as a local decision. Once Cloudgrove has chosen, the same unresolved-note hook appears for both paths. The hook does not identify its source, age or meaning.

`scripts/climax.gd` derives every state from existing solo save fields (`chorus`, `sky` and one-time regional clue keys). It adds no ending flag, reward, boss, cosmology answer, weather control, online dependency or save migration. Early and legacy saves see no new late-game copy. Frog/toad Bellkeepers remain the only playable protagonists.

This foundation deliberately does **not** decide the cause of the Fracture, the maker or purpose of the Great Bell, whether repair is universally correct, the nature of the Unrung, or the definitive first-game ending. Final encounter staging, Elder Wren dialogue, credits and any irreversible outcome still require owner narrative approval.

## Verification
- [ ] `tools/m24_climax_smoke.gd`: early/legacy concealment, both Cloudgrove callbacks, shared open hook, optional record count, JSON round-trip and unknown-choice rejection; exit 0.
- [ ] Full Godot 4.7.2 `-- --selftest`: zero failures and exit 0.
- [ ] Native journal layout and physical mobile WebGL review.
- [ ] Owner approval of any later ending dialogue, encounter, credits or cosmology change.

## Dependencies and release boundary
M24 stacks on the integrated M21-M23 source state and preserves the M15 platform gate. It is a revisable narrative seam for a later authored climax, not production readiness, a merged release, or evidence of online play. No push, merge or deployment belongs to this milestone branch.
