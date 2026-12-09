# Bellroot — Refinement & Growth Roadmap
## Post-release framework companion | December 8, 2026
Baseline: Studio 2 / e517f74. This is the next development leg, not a claim of public release. Preserve stable IDs, player ownership, solo campaign and the verified source/vault recovery checkpoints. Production database backup/restore, migration and matched deployment gates remain HOLD.

## Vision and creative principles
Bellroot is a cozy, mysterious, cooperative woodland fantasy RPG with deep character development. Frogs and toads remain the established playable species; other species are discoveries and story cultures until explicitly approved. Ancient bells, exploration and handcrafted spaces are the identity. Make Chimecross the quality benchmark before expanding the world indiscriminately. Grow depth rather than mandatory grinding or pay-to-win.
- Chimecross: moss green, amber lanterns, carved wood and stone; warmth, home, community.
- Cloudgrove: pale sky blues, wind, suspended trees, airy gardens and wind chimes.
- Reedmarsh: teal waterways, reeds, flooded ruins, mist, bioluminescence.
- Underroot: dark roots, ancient stone, copper/amber runes, forgotten bell machinery.
Art target: cohesive storybook HD-2D, pixel silhouettes, layered depth, readable attack anticipation, intentional lighting, regional sounds and weather. Preserve low-spec mode, bounded textures and visual readability. Art is not gameplay authority.

## Architecture and production
Studio authors versioned definitions; the compiler checks references, stable IDs, assets, geometry and migration contracts. Godot owns rendering, input and solo simulation; authoritative Node server owns shared movement, rewards, combat, trade and events; Supabase owns persistent account/character records. Share IDs and vocabulary, not necessarily the same tuning. Keep Studio private and use drafts/review/test/staging before publication. Add asset dependency inventory, region streaming, event contracts, save migrations, feature flags and profiling incrementally; never rebuild Godot inside Studio. Retain Vercel and Supabase; plan one always-on Railway or equivalent Node host after recovery and hosted tests, no unapproved billing.

## Milestones (R-series; parallel game and Studio workstreams)
| ID | Game deliverable | Studio / quality gate |
|---|---|---|
| R1 | Release integrity, prediction, performance, recovery and architecture | Exact release identity, verified production restore, staging, dependency checks, player diagnostics |
| R2 | Regional artistic identity, sound, creature silhouettes, animations, equipment visuals and character wardrobe | Art direction guide, asset browser/preview, dependency checks, accessibility and low-spec profile |
| R3 | Combat feel, hit feedback, readable telegraphs, new monsters and regional loot; horizontal and bounded gear progression | Combat/loot editor, test encounters, regression and balance checks |
| R4 | Weather, day/night, NPC routines, roaming merchants and world disturbances | Validated event conditions/actions, schedules and placement; no arbitrary scripts |
| R5 | Narrative depth, dialogue, hidden passages, discoveries, puzzles and cooperative expeditions | Dialogue graphs, quest producers, playtest scenarios, save compatibility |
| R6 | Social identity, guild halls, housing, crafting professions and community restoration | Audited support and ownership rules, economy simulation, content and moderation workflows |
| R7 | Bestiary, relics, titles, collections, regional reputation, expedition variants and festivals | Collection/reward definitions, repeatable event operations, optional engagement |
| R8 | Unified skill/talent identities, ability effects, animation and VFX, visual map/NPC/editor tooling | Typed ability contracts, test harness, editor undo, safe retirement and migration |
| R9 | Scalability, always-on hosting, staged rollouts, telemetry and recovery | Capacity gates, regional routing only with coordination, incident dashboards, rollback drills |

## Content expansion program
Initial proposed targets (not promises or shipped counts): 3 regional monster families plus elite variants first; at least one distinct new behavior per future family; 3 region-specific materials and 8 craftable gear upgrades first. Follow with multiple sidegrades per calling, accessories/cosmetics, consumables only after effect contracts, and distinct new weapon/armour silhouettes. Add skill/talent branches incrementally across Bellstaff (resonance/support), Bow (precision/control), Blades (mobility/combo), Hammer (impact/protection), Windhook (displacement/control); preserve existing 220 abilities/advancement identities. Design new skills as typed effects with explicit cost, cooldown, targeting, VFX, status and server authority; do not invent IDs with no implementation. Customization: first synchronize existing field wardrobe pieces for capable peers, then expand layered outfits, dyes, headwear, faces and weapon art with asset checks. Cosmetics never grant power.
Core loop: explore -> encounter/investigate -> earn gear/knowledge -> develop specialized builds -> return/socialize. Progression spans minutes (loot), sessions (quests), weeks (mastery), months (community world), and lasting account collections. Build replayable optional content instead of compulsory daily chores.

## First implementation slice R2/R3-A — Regional craft trail
Add authored monster encounters to the three supported shared regions using existing original solo sprite sheets (not new artwork). Give each a bounded regional material payout through the existing receipt system; craft one new tier of five weapon families and three armour families. Keep old recipes and old IDs; no new schema. Add wardrobe protocol capability so existing local field options can appear to other capable players, with legacy fallback and no stat effects. Chimecross is the first visual/playtest benchmark. New skills/talents, new art, audio, terrain, event scripting and persistent cosmetics ownership are later slices, not certified by this one.

## Definition of done
For each slice: record IDs, test validation and real engine behavior, check assets and performance, test old saves and mixed clients, run relevant native/Web/browser QA, commit exact source, save Obsidian note and verified Git/vault archive. Production requires separate recovery, matched frontend/backend and real hosted/device certification. Preserve unrelated worktree changes. Record actual outcomes and unresolved gates rather than mark a proposal complete.

## R3/R8-B design queue — calling identity (proposals, not implemented)
| Calling | New active concept | Talent directions |
|---|---|---|
| Bellstaff | Echo Ward: timed protective resonance zone | Ward persistence; resonance recovery |
| Bow | Briar Pin: aimed shot with brief movement control | Precision after reposition; marked-target support |
| Blades | Twinstep: short combo follow-up with clear recovery | Combo timing; critical follow-through |
| Hammer | Rootbreak: charged stagger with visible anticipation | Stagger resistance; cooperative guard |
| Windhook | Gale Anchor: bounded pull toward a safe location | Displacement precision; crowd-control duration |
These names and effects need an audit against existing skills before adoption to avoid duplicates. Define effects, counters, cooldowns, animation, accessibility and authority in typed contracts, then implement/test all five in isolated scenarios. Preserve existing skill IDs and 220 authored definitions. Talent bonuses must be bounded and explicit; do not create client-only multiplayer damage or unvalidated displacement.

## R2/R3-A implemented content
- Pealbud (orchard_pealbud), Starspool (sky_starspool), Fogwarden (marsh_fogwarden): 76/92/112 HP respectively; existing original sprite sheets, regional positions validated by server geometry; existing AI patterns with distinct stats and pulse timing. Not new AI algorithms.
- Peal Petal, Star Silk, Fog Amber: one material per valid monster reward receipt, 18 XP, 3 Bells. Existing minute-bucket receipt behavior retained.
- Five weapons and three armour pieces (tier 4), each requires three associated regional materials, two Iron Blooms, one Vault Shard, 28 Bells. Tier 4 grants +35% damage or pulse-energy ward (not general damage reduction); tier 3 remains +30%. Economy schema 004 must be enabled for crafting/equipping. New unique equipment art remains open.
- 3 regional wardrobe presets from existing layers: Pealwood Keeper, Starweave Pilgrim, Fogwarden. Optional field_wardrobe_v1 protocol supports 22 existing field choices across seven slots. No new stat effects or ownership claims. Legacy clients get base look; invalid suffixes rejected. Current client sends extended appearance after negotiation.
- Registry 7ede0c93c102f00e: 48 items/gear, 32 recipes, 9 regional creatures, 6 gathering sites. New stable IDs recorded; Studio loot and tier-4 editing available. Existing content retained.

### R2/R3-A local acceptance
- Backend full regression 155/155 passed; focused expansion suite 4/4 (all three actual encounter payouts, replay-safe repository craft/equip, wardrobe validation, mixed WebSocket clients); previous focused 22/22. Isolated Studio API 1/1 and Edge workbench smoke passed. Native game 468/468 assertions passed, zero failures; release Web export completed. Local pg-mem test is not production PostgreSQL certification. New creature art is existing art; no new skills/talents executed or new gear art rendered. Hosted stress test and post-change two-browser actual game journey remain open. No production deployment, migration or billing. Preserve original M35 recovery gate.

## Coordinated R1–R9 wave
See [R1–R9 execution ledger](R1_R9_EXECUTION_LEDGER.md) for actual implementation and outstanding acceptance gates: five shared tactical arts, two mastery ranks, region guides/bestiary, five additional quest objectives and two derived titles, Studio economy planning, and fresh production audit. This is a local release candidate, not full R1–R9 completion.
