# Milestone 14 — Reedmarsh: Safe Passage Aftercare
Status: HISTORICALLY SHIPPED on main (PR #8) after Reedmarsh passage aftercare. M1–M25 certification still requires a fresh combined-main focused test and real device/owner acceptance; historical branch language below is superseded.
Date: December 6, 2026. Tracking row: [MILESTONE_LEDGER.md](MILESTONE_LEDGER.md).

## Player objective
After the optional Reedmarsh three-part investigation, Orra and Hesh agree to help travelers with a practical improvement without reconciling their conflicting calendar beliefs. At the crossing, players may contribute one Bark and one Mist Drop for each of three improvements. One more mint-colored nonblocking marker stays visible when the crossing has been checked. Three celebration ribbons become permanently visible, one per successful contribution.

Each paid stage gives 20 XP and +2 Reedmarsh resonance. Progress is finite (3/3), persists in community_gatherings.marsh_care, and never decays or requires a daily login. When complete, the interaction remains readable as a restored crossing with no further reward or material cost. Orra and Hesh give an updated response to completed care, but remain separate individuals with different approaches.

## Core non-goals
No new playable turtle race, turtle avatar equipment or racial abilities. No player-controlled regional weather, physical road closures, permanent quest gates or synchronized MMO world state. The objective never changes the Great Bell's unresolved cosmology.

## Verification checklist
- [x] Pure test: crossing-required reveal, accurate zone, near-distance gate, exactly three material payments, no free/extra reward, JSON save round-trip.
- [x] Existing turtle NPC smoke: first-contact gates and native sprite sheets unaffected.
- [x] Scene-level smoke: marker and 3 persistent ribbons, no NPC interception, staged visual visibility.
- [ ] Full headless Godot -- --selftest: zero failures after latest code edits.
- [ ] Native desktop HUD/playthrough and small-viewport QA for final M14 activity.
- [ ] Git PR, Vercel preview READY, merge/release gate and post-merge production READY.

## Follow-on checkpoint
M15 handles actual mobile browser WebGL reliability (the user's previously reported context loss), touch/readability, resource budgets and crash recovery before new heavy-region art is added.
