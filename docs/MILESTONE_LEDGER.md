# Bellroot: Milestone Ledger and Release Gates
Version 1.0 | December 6, 2026 | Engineering plan, not automatic canon approval

Canonical forward-looking queue. Read with ROADMAP.md, NARRATIVE_GDD.md, WORLD_AND_MULTIPLAYER_GDD.md, DECISIONS.md, and the Master GDD when available. Established frog/toad protagonists, Cloudgrove choice, local quest gates, and fixed regional weather remain unchanged.

## Status meanings
- SHIPPED: merged to main and production Vercel READY, not merely a successful PR.
- READY: code and core automated tests pass, release checks pending.
- ACTIVE: work underway on a feature branch.
- PLANNED: proposed sequential scope, not a release-date or lore commitment.
- CONDITIONAL: owner decision, server operations and budget required.
Track every milestone via docs/MILESTONE_NN.md, linked PR, tests, deferred items, production SHA, and dated status changes.

## Sequencing
M11 -> M12 -> M13 -> M14 -> M15 (platform gate) -> M16-M24 (solo content/story) -> M25 (solo release candidate). M26-M32 are conditional online expansion, not a promised MMO launch. Parallel art/narrative/test work is allowed; merge feature branches sequentially when dependency checks pass.

## Main solo-game milestone queue
| ID | Status | Deliverable | Must pass before merge |
|---|---|---|---|
| M11 | SHIPPED | Cloudgrove routines, 5 Sky Echoes, Fogwood/Roots clues, gatherings | Saved evidence, one-time rewards, tested and deployed |
| M12 | SHIPPED | Wick/Morel dialogue, recollections, regional stewardship | 437 regressions; production READY at 5543fc2 |
| M13 | SHIPPED | Reedmarsh three-stage contact, Orra/Hesh NPCs, three outfits each | PR #6 merged; included in production, native QA passed; physical mobile WebGL still unverified |
| M14 | SHIPPED | Three-step safe-passage restoration, real materials and ribbons | PR #8 merged, live with visual and environmental releases; native tests passed |
| M15 | ACTIVE (draft PRs #11-13) | Validated save backups, touch focus/joystick safety, lite particle budgets | 439 native integrated tests PASS; hardware iOS/Android session, IndexedDB/context loss and final preview release gate outstanding |
| M16 | ACTIVE (first slice) | Amber Fields: The Kept Seed, three sequential records with Ilex/Bram conflicting viewpoints | MILESTONE_16.md; native scene, talkable witnesses, resin-craft commission, platform QA remain |
| M17 | ACTIVE (first slice) | Glasswater Shore: The Shore That Keeps Two Faces, three sequential reflections and two disputed accounts | MILESTONE_17.md; actual witness actors, shore restoration work, zone/visual QA and mobile gate outstanding |
| M18 | ACTIVE (first slice) | Emberdeep — The Furnace Ledger: three ordered records and Cinder and Ashen NPCs | MILESTONE_18.md; real Bank the Kiln material sink, world smoke, full regression, manual/mobile gates |
| M19 | ACTIVE (first slice) | Starfall Heights — The Falling Measure: three staged sky records, Lyra/Fen NPC witnesses and finite survey commission | MILESTONE_19.md; full integration regression, manual walkability and mobile gates |
| M20 | ACTIVE (first slice) | Silent Root: The Interval Without an Echo, Nima/Kell's disputed measurements and a finite preservation commission | MILESTONE_20.md: native regression, mobile/late-game navigation and lore acceptance |
| M21 | ACTIVE (pilot) | Professions: four resource-funded region-locked Field Journal actions | See MILESTONE_21.md; inventory/serialization checks, native journal QA and actual mobile release gate |
| M22 | ACTIVE (first slice) | Finite dungeons: first-clear biome cache without removing repeatable gear rewards | MILESTONE_22.md; six one-time material reward tests, native 449 PASS, mobile review pending |
| M23 | ACTIVE (first slice) | Party scaling preserves injured HP ratios and downed state; overhead ally health indicators | MILESTONE_23.md; five calling tests and full native 449 PASS, physical readability/party QA outstanding |
| M24 | ACTIVE (foundation) | State-derived first-game climax journal, Cloudgrove callback and open mystery hook | MILESTONE_24.md; owner-approved narrative outcome, intact regional choices, satisfying local resolution |
| M25 | PLANNED | Solo beta/release candidate, save migrations, accessibility and packaging | No severe regressions, desktop and mobile actual playthroughs, tested recovery and publishing checklist |

## Conditional hosted multiplayer, not currently public MMO
| ID | Status | Objective and gate |
|---|---|---|
| M26 | CONDITIONAL | Owner approves co-op scope, cost, identity/privacy model and threat assessment after M25 |
| M27 | CONDITIONAL | Server-authoritative room/session transport, validated identity, reconnect and termination |
| M28 | CONDITIONAL | Server-validated combat, inventories, reward provenance and anti-dupe / lag testing |
| M29 | CONDITIONAL | Bounded replicated Resonance Events, global stewardship without weather control or griefing |
| M30 | CONDITIONAL | Bellkeeper Orders/Bellhalls, moderation, reports, mute, safe chat and privacy |
| M31 | CONDITIONAL | Private multiplayer alpha, load tests, operational dashboards and rollback drills |
| M32 | CONDITIONAL | Owner-gated wider online release, operations budget and launch criteria |

## Optional independent backlog, NOT authorized
Additional playable races or turtle unlocks, account-wide species unlocks, player housing ownership, unrestricted trading, future kingdoms, additional protagonist campaigns, definitive answers to Great Bell cosmology, live raid schedules, or monetization. Approval requires separate GDD decisions and tests. Turtles are NPCs; frog/toad protagonists only for now.

## Parallel responsibilities (not a claim of spawned agents)
Gameplay/world: quest gates, rewards, items, collision, save migrations.
Narrative/art: individual cultural voices, ambiguity, animation and wardrobe, owner lore review.
QA/platform: dedicated scripts, 439+ regression, native capture, physical mobile WebGL, performance.
Release/infrastructure: PR graph, preview build, production readiness, rollback, server security.
This chat has no confirmed actual subagent-spawn tool. These are parallel workstreams for a future agent runtime or collaborators.

## Definition of done on every milestone
1. Update ROADMAP.md and the relevant GDD, with scope, dependencies, risks, and owner decision points.
2. Pass dedicated new-game/save/reload/duplicate-reward tests and complete Godot regression (zero failures).
3. Check fresh assets/import, scene geometry/interactions, HUD/mobile view and story correctness.
4. Stage only intentional source/assets/docs, check git whitespace, link PR and verified preview.
5. Merge in order after requirements pass. Confirm production deployment READY and record commit SHA.
6. Do not call an untested platform supported or a local multiplayer prototype a public MMO.
