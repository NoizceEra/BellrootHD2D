# Starfall Heights — The Falling Measure
Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; content and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).

## Story and implementation
A crooked sky track, mismatched shadows and a crater with no verified fragment preserve two readings—an object overhead versus imperfect viewing and time marks—without identifying its source.
- Three consecutive regional discoveries use `WorldMoments.TRAILS`, existing one-time `chests` save keys, ordinary materials and Field Notes. Recollection after the third clue has no new payout.
- Lyra and Fen appear as actual NPC actors only after collecting their relevant evidence; their responses change on final evidence without declaring one witness universally correct.
- One optional, finite `Preserve the Sky Survey` commission becomes available after all three clues. It consumes **5 Sparks** and grants **3 Blue Potions, 340 Chimes, 520 XP** once through existing quest flags and save infrastructure.
- No new playable races, no changed regional weather, no requirement to complete this story for the main quest, no new lore conclusion about the Great Bell.

## Required release gates
- [x] Dedicated native Godot region smoke: geography, ordered evidence, no duplicate rewards, JSON round-trip, Lyra/Fen reveal and finite commission; PASS exit 0
- [x] Existing `world_moments_smoke.gd` PASS on six trails; `world_visual_smoke.gd` PASS on integrated scenes
- [x] Full integrated native Godot selftest, including M18+M19 and existing game: **447 PASS, zero FAIL, exit 0**
- [ ] In-game camera/walkability/nearby NPC and dungeon entrances checked manually
- [ ] WebGL browser preview READY and actual physical iOS/Android QA with M15 save/touch/context stability
- [ ] Owner GDD narrative/art acceptance before production merge

## Dependency
Rebased onto M18's branch after isolated parallel development. Its dependency order is M15 -> M16 -> M17 -> M18 -> M19; integrated M18 and M19 smoke tests pass on the stacked branch. Full native regression and physical WebGL QA remain release gates. Keep dependency order and milestone ledger up to date.
