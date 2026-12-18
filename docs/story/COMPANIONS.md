# Companions

**Version 0.1 · 16 December 2026 · For owner review.** Part of the [story bible](../STORY_BIBLE.md).
**CANON (owner):** the hero brings one companion from another species; each has its own class; they join the party after their story is complete; they must be balanced so they cannot be abused. The party is limited to two. Everything else is **PROPOSED**.

## How the party works
- The party is **the hero plus one companion**. The Chorling travels alongside and is not counted.
- **The companion is the story's partner first.** During their chapter they walk with the hero as a guest, then, when the quest ends, they may join.
- **Frog companions.** Today the hero can recruit up to three frog callings (`PARTY_SIZE` in `scripts/data.gd`, not counting the hero). With the new limit, frog and other-species companions all compete for the one place. **OPEN:** what happens to the existing frog companions in the story? Recommended: they stay in Chimecross as the hero's friends and can still be chosen as the partner, so no existing save loses anything.
- Swapping partners is free in a safe place (a town or the treehouse), never mid-fight.

## The five (all existing characters except the owl)
| Species | Who | Own class | Joins after | Their story arc |
|---|---|---|---|---|
| Turtle | **Orra** | Reedwarden | Chapter II, Willowmere | Learns to trust measurements as much as memory |
| Owl | **An owl from Cloudgrove** (to be named from the existing roster) | Starwright | Chapter II, Cloudgrove | Admits why the frogs were never told |
| Rat | **Rook** | Tunneller | Chapter III (Lebellia) or IV (Underroot) | Shares a record instead of keeping it |
| Salamander | **Marl** | Springkeeper | Chapter IV | Gets to say "I don't know" in front of someone |
| Fox | **Rowan** | Pathfinder | Chapter V | Stays somewhere long enough to say goodbye |

## Kits (first-draft placeholders: tune by test)
Every companion has **three active skills and one passive.**

| Class | Role | Skill 1 | Skill 2 | Skill 3 | Passive |
|---|---|---|---|---|---|
| **Reedwarden** | Shield and slow | *Reed Screen*: a shield on the hero | *Tangle*: slows foes in a small area | *Waterline*: a short wall that blocks projectiles | A reed wall once per fight when the hero is nearly beaten |
| **Starwright** | Mark and reveal | *Mark*: marked foe takes more damage | *Starlight*: reveals hidden chests and Murmurs nearby | *Wayfind*: shows the way to the next objective | Sees in the dark |
| **Tunneller** | Trap and move | *Snare*: roots a foe briefly | *Burrow-step*: the hero hops a short way | *Deep Pocket*: carries a few extra items | Notices shortcuts |
| **Springkeeper** | Gentle healing | *Warm Spring*: healing over time | *Still Water*: clears a harmful effect | *Hush the Hearth*: a short calm that lowers damage | Slowly mends the hero out of combat |
| **Pathfinder** | Speed and set-up | *Trailblaze*: the hero moves faster | *Opening*: marks a foe so the hero's next skill hits harder | *Long Look*: shows a wider map | Warns of danger just before it arrives |

## Balance guardrails (the "no abuse" rules)
1. **One partner at a time.** No stacking two other-species companions.
2. **A companion's power is a fraction of the player's calling.** Target: no more than about 60% of the damage or healing a player of that level gets, and never stronger than the hero in any measure.
3. **No gear.** A companion scales with the hero's level but never has its own equipment.
4. **No effect stacks beyond a cap.** Shields, heals, slows and damage bonuses each have a ceiling and a cooldown floor.
5. **Never required.** Every chapter is solo-completable. A companion makes things easier or cosier, never possible.
6. **Never needed to open anything.** The Starwright reveals secrets; it never holds the only key.
7. **Not in the shared world.** Companions are a single-player feature; the Outer Realms use their own rules.
8. **Tested before shipped.** A test fight harness runs each partner against each boss and checks the hero's time to win stays within a band of the solo time.

## Joining the party: how it feels
When a chapter ends, the companion does not "unlock", they *ask*. A short scene, quiet and warm:

> **Orra:** "I have kept the reeds for as long as I remember. I think I would like to see what they grow into elsewhere. May I walk with you?"

The hero can say yes or "not yet". Saying "not yet" is fine; they stay and ask again later.

## Chorlings are not companions
A Chorling is a small voice, a friend who hums, and is always with you. It is not a party member, does not take the party's place, and can never be left behind. Its role is the story's heart (see [CHORLINGS.md](CHORLINGS.md)).

**Orra, owner-confirmed 16 Dec 2026:** the Reedwarden is a defensive support: plants reed barriers, slows enemies, heals gently. Calm and protective, never flashy. Skill numbers still go through the C03.7 balance harness.

## Party rules, owner-confirmed 16 Dec 2026
- **The cap is one companion.** The hero walks with one companion and one Chorling (the Chorling does not count against the companion slot; today's Q-key Chorling stays as built). These are the "two" in "party of two".
- **Frogs are being replaced by species companions** (Orra, the Cloudgrove owl, Rook, Marl, Rowan) as they are built. Until Orra exists the single slot can still hold one of the old frog allies.
- **Built now:** `Data.PARTY_SIZE` is 1. A saved game with a bigger party loads with one companion and the others waiting in the square. Selftest: 0 failures.
- **Not yet built:** retiring the frog allies, and the species companions themselves.

## Orra, the Reedwarden: kit and numbers (DESIGN v0.1, 16 Dec 2026, PROPOSED numbers)
Numbers use the same fields as `Data.CLASSES` abilities so the existing combat code can run them. Each damage and heal value is about 60 per cent of a player calling's comparable skill (guardrail 1). Final values are set by the balance harness (C03.7), not by this table.

| Slot | Skill | Kind (existing unless marked) | Numbers | What it feels like |
|---|---|---|---|---|
| 1 (basic) | **Reed Tap** | `bolt` | dmg 9, cost 4, cd 1.0, range 8 | A flick of a reed. Never flashy. |
| 2 | **Reed Wall** | `ward` (**NEW kind**: shield on the most wounded friend, not self) | amount 40, cost 20, cd 14 | A low wall of reeds rises and takes a hit for someone. |
| 3 | **Tangle** | `nova` with slow | dmg 10, radius 3.0, status slow, dur 2.5, cost 18, cd 9 | Reeds catch at the enemy's feet. |
| 4 (special) | **Tide Mend** | `heal` | amount 20, cost 22, cd 8 | Calm water; a gentle heal on the most wounded friend. |
| Passive | **Patience** | stat | -10% damage taken while standing still for 1 s | Rewards letting her hold the line. |

**Base stats:** HP 140 (between Bellstaff 110 and Bram 170), element `water`, resource `Calm`, power curve as `Ally.power()`.
**AI (as `ally.gd`):** hangs back at range 8 (not melee), special every 10 s uses Tide Mend if anyone is under 65% HP, otherwise Reed Wall, otherwise Tangle.

### How to build her (for the agent who takes C03.9)
Allies today are built from `Data.CLASSES`, which also drives the player's calling choice, so a new entry there would make Orra a playable calling. Do not do that. Plan:
1. Add `Data.COMPANIONS` (separate dictionary, same ability fields as above) and let `Ally.init()` read either table.
2. Add a `ward` case in `combat.gd` (shield the target the heal logic would pick).
3. Spawn her only after the Willowmere quest beat (a flag such as `orra_asked`), at the Row, using her existing `turtle_orra_*` sprites (check that `hero.gd build_hero()` can take a non-calling sheet; if not, give `Ally` a resident-sprite fallback).
4. Dismiss and re-recruit via the existing "waits in the square" logic; save the party id in the same `party` array.
5. Tests: selftest still 0 failures; a new companion smoke test (recruit, fight one wave, ward absorbs, save and load keeps her); C03.7 harness records her fight numbers.
6. Retire the frog allies only after all five species companions exist.
