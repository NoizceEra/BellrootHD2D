# Milestone 12 — Regional Witnesses and Living World Reactions

Status: HISTORICALLY SHIPPED on main (PR #5, release commit `5543fc2`), now under full M1–M25 certification. Targeted native evidence exists; fresh combined-main and physical device/owner acceptance are tracked separately in [goal #23](GOAL_M1_M25_CERTIFICATION.md).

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

## Third slice: recovered-trail stewardship

The GDD's stewardship loop now has two optional local activities, rather than expanding to a new kingdom before the existing regions are meaningful:

- **Fogwood — Wayfarer's Lantern Care:** return to the first clue site after completing Footsteps That Return, contribute 2 Gale Feathers, receive 30 XP and 3 Fogwood resonance.
- **Weeping Roots — Witness Reed Garden:** return to the first clue site after completing The Drowned Calendar, contribute 2 Bark, receive 30 XP and 3 Weeping Roots resonance.

Both are self-funded, repeatable, and tracked via `community_gatherings.field_<region>` in existing saves. Each of the first three contributions reveals another visible, nonblocking ribbon at the site. The site is completely hidden before completing the regional investigation. The regional Field Notes display care participation after unlocking. The two routines never alter established weather, quest gates, Cloudgrove's choice or multiplayer state.

Verification: `tools/fieldwork_smoke.gd` checks the region, trail gate, reach, repeated paid contributions, exhausted-material refusal and bad IDs. `tools/world_visual_smoke.gd` checks the two revealed sites and persistence-driven decoration stages. Automated tests do not substitute for a hands-on gameplay walkthrough.

## Following slices

- Regional daily ambient routines and community responses to three-stage restoration.
- Discoverable interactive environmental changes in Fogwood and Weeping Roots.
- More robust save/load and location tests; controlled multiplayer state separation remains a distinct future milestone.

No public multiplayer or production deployment is implied by this initial slice.
