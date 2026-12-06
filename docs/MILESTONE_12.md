# Milestone 12 — Regional Witnesses and Living World Reactions

Status: initial playable slice, development branch (not production).

## First slice: histories that reach their neighbors

After finding a Fogwood clue, Wick comments on the local trail; after finding a Weeping Roots clue, Morel comments on the drowned records. Their dialogue changes after all three records in their respective region have been recovered. Before a clue is found, no new text appears. Neither NPC comments on the other's trail or reveals a future clue.

This builds on Milestone 11's saved discovery flags without adding save fields, quest gates, new weather behavior, or any supposedly definitive answer about the Great Bell. NPC testimony remains fallible. Existing Community Chorus dialogue is unchanged.

## Verification gates

- Run `tools/world_moments_smoke.gd` for undiscovered spoiler guards, progressively unlocked dialogue and gathering regression.
- Run the complete built-in `-- --selftest` regression suite.
- Inspect Wick and Morel dialogue in-game, including the Storybook presentation and small-window readability, before merging.

## Following slices

- Regional daily ambient routines and community responses to three-stage restoration.
- Discoverable interactive environmental changes in Fogwood and Weeping Roots.
- More robust save/load and location tests; controlled multiplayer state separation remains a distinct future milestone.

No public multiplayer or production deployment is implied by this initial slice.
