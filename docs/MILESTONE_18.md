# Emberdeep — The Furnace Ledger
Status: ACTIVE DEVELOPMENT (December 6, 2026). This feature branch is **not merged to production**.

## Story and implementation
The kiln's charcoal, a double-stamped tool and a buried cooling plan support competing explanations of how craftwork survived drought, not claims of ancient resurrection.
- Three consecutive regional discoveries use `WorldMoments.TRAILS`, existing one-time `chests` save keys, ordinary materials and Field Notes. Recollection after the third clue has no new payout.
- Cinder and Ashen appear as actual NPC actors only after collecting their relevant evidence; their responses change on final evidence without declaring one witness universally correct.
- One optional, finite `Bank the Kiln` commission becomes available after all three clues. It consumes **5 Ember Pith** and grants **2 Tonics, 280 Chimes, 450 XP** once through existing quest flags and save infrastructure.
- No new playable races, no changed regional weather, no requirement to complete this story for the main quest, no new lore conclusion about the Great Bell.

## Required release gates
- [ ] Dedicated native Godot region smoke: geographical coordinates, ordered evidence, no duplicate rewards, JSON round-trip, NPC reveal and finite commission
- [ ] Existing `world_moments_smoke.gd` and `world_visual_smoke.gd` pass with additional regional markers
- [ ] Full 439+ native Godot regression suite with exit code zero
- [ ] In-game camera/walkability/nearby NPC and dungeon entrances checked manually
- [ ] WebGL browser preview READY and actual physical iOS/Android QA with M15 save/touch/context stability
- [ ] Owner GDD narrative/art acceptance before production merge

## Dependency
Stack on M17's Glasswater work for sequential merge after M15, M16, M17. Keep dependency order and milestone ledger up to date.
