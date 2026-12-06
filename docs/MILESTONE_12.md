# Milestone 12 — Regional Witnesses and Living World Reactions

Status: initial playable slice, development branch (not production).

## First slice: histories that reach their neighbors

After finding a Fogwood clue, Wick comments on the local trail; after finding a Weeping Roots clue, Morel comments on the drowned records. Their dialogue changes after all three records in their respective region have been recovered. Before a clue is found, no new text appears. Neither NPC comments on the other's trail or reveals a future clue.

This builds on Milestone 11's saved discovery flags without adding save fields, quest gates, new weather behavior, or any supposedly definitive answer about the Great Bell. NPC testimony remains fallible. Existing Community Chorus dialogue is unchanged.

## Verification gates

- Run `tools/world_moments_smoke.gd` for undiscovered spoiler guards, progressively unlocked dialogue and gathering regression.
- Run the complete built-in `-- --selftest` regression suite.
- Inspect Wick and Morel dialogue in-game, including the Storybook presentation and small-window readability, before merging.

## Second slice: revisitable memories

After completing each three-clue trail, its final violet monument stays visible as a small `*` recollection marker. Pressing E near it rereads the final recovered testimony in a Storybook dialog, without rewards, flags, inventory use or save writes. The final clue does not remain interactable as a reward source and unfinished trails still advance normally. Region-local data in existing saved `chests` entries drives visibility; no migration is needed.

Dedicated smoke checks cover unfinished-trail secrecy, range limits, completed-only access, repeat-read save immutability, and unaffected village gathering resources. Scene-level smoke checks the final markers are visible and show the recollection symbol after all clues are found.

## Following slices

- Regional daily ambient routines and community responses to three-stage restoration.
- Discoverable interactive environmental changes in Fogwood and Weeping Roots.
- More robust save/load and location tests; controlled multiplayer state separation remains a distinct future milestone.

No public multiplayer or production deployment is implied by this initial slice.
