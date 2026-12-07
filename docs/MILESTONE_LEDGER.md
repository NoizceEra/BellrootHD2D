# Bellroot: Milestone Ledger and Release Gates
Version 1.1 | December 6, 2026 | Engineering status reconciled with main, not automatic canon approval
Current checkpoint: [ROADMAP_STATUS_AUDIT_2026_12_06.md](ROADMAP_STATUS_AUDIT_2026_12_06.md). Historical native test counts are not fresh combined-main validation.

Canonical forward-looking queue. Read with ROADMAP.md, NARRATIVE_GDD.md, WORLD_AND_MULTIPLAYER_GDD.md, DECISIONS.md, and the Master GDD when available. Established frog/toad protagonists, Cloudgrove choice, local quest gates, and fixed regional weather remain unchanged.

## Status meanings
- SHIPPED: merged to main and production Vercel READY, not merely a successful PR.
- READY: code and core automated tests pass, release checks pending.
- MERGED / QA OPEN: source landed on main; combined native, browser, and physical device gates are still unverified.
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
| M15 | MERGED / QA OPEN | Validated save backups, touch focus/joystick safety, lite particle budgets | Source first slices on main; combined native/IndexedDB/context-loss and iOS/Android touch QA remain |
| M16 | MERGED FIRST SLICE / QA OPEN | Amber Fields: The Kept Seed; three records, Ilex/Bram disagreement | In-world scene, regional progression and platform checks pending |
| M17 | MERGED FIRST SLICE / QA OPEN | Glasswater Shore: The Shore That Keeps Two Faces | Witness/shore restoration, environment and mobile gates pending |
| M18 | MERGED FIRST SLICE / QA OPEN | Emberdeep: The Furnace Ledger and finite kiln upkeep | Resource sinks, native/full regression and mobile QA pending |
| M19 | MERGED FIRST SLICE / QA OPEN | Starfall Heights: The Falling Measure and survey commission | Solo walkthrough, finite rewards and mobile QA pending |
| M20 | MERGED FIRST SLICE / QA OPEN | Silent Root: The Interval Without an Echo and quiet ledger | Native/late-game navigation, story and mobile QA pending |
| M21 | MERGED PILOT / QA OPEN | Four resource-funded region-locked Field Journal professions | Save/serialization, economy, native journal and mobile UI acceptance pending |
| M22 | MERGED FIRST SLICE / QA OPEN | First-clear finite dungeon biome caches preserving repeatable drops | Duplicates, integrated native regression and mobile checks pending |
| M23 | MERGED FIRST SLICE / QA OPEN | Companion HP-ratio preservation, overhead health and downed state | Calling regression, overhead accessibility and actual mobile party QA pending |
| M24 | PREPARATORY JOURNAL SLICE / CLIMAX PLANNED | Cross-region Converging Accounts displays only discovered records; first-game climax and Cloudgrove callback not implemented | Owner-approved ending, gameplay, save and native/mobile QA pending; see CURRENT_BUILD_WAVE_SPECIES_AND_STORY.md |
| M25 | PARTIAL MERGED / RELEASE GATE OPEN | Offline save-fixture checker; full solo beta/release still pending | Godot 4.7.2 main-derived selftest completed with zero failures on Dec 6; Python save fixtures passed; representative legacy/current saves, recovery, physical mobile and publishing pending |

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
