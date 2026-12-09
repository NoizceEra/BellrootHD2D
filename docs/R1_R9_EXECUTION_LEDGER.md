# R1–R9 execution ledger — first coordinated release candidate

Baseline: 10da801 (Regional Craft Trail); content revision 9330fe2b05ea7abf. Date: 2026-12-08 Mountain time. This ledger distinguishes delivered slices from full milestone certification. The refinement roadmap is not superseded.

| Milestone | Delivered in this or previous refinement slices | Remaining acceptance gates |
|---|---|---|
| R1 | Read-only exact-release/capability audit, previous motion/transport optimizations, validated content and mixed client protections | Production recovery, migrations, matched deploys, staging, authenticated/physical-device and hosted measurements |
| R2 | Regional theme definitions, field wardrobe ensembles, negotiated seven-slot appearance, time-of-day label palette, tactical feedback rings | New creature and equipment art, animation polish, sound, rendered regional atmosphere, visual/mobile QA |
| R3 | Regional Craft Trail, tier-4 gear, five tactical arts, server-resolved effects and bounded mastery | Combat feel/playtest tuning, true equipment sidegrades, additional monster behaviors and VFX |
| R4 | Deterministic 12-minute day cycle, rotating weather descriptions, proximity-checked field guides, existing cooperative event timing | Actual weather rendering/effects, visible/scheduled/wandering NPCs, broader typed event system |
| R5 | Three regional lore/tip interactions, existing spatial dungeon, research quest journal | Branching dialogue, NPC placement, story choices, hidden passages and puzzle expansion |
| R6 | Regional stewardship objectives and crafting cost/resource planner; prior guild and trade system | Persistent housing/guild halls, professions, shared community restoration, durable support/moderation |
| R7 | Regional bestiary reference, three creature research objectives, two additional stewardship objectives and two derived titles | Discovery-gated collection, title equip/cosmetic system, rare variants, expedition variants, festivals |
| R8 | Studio tactical, lore, weather, quest-reward and economy-planning controls; prior map placement and ability library | Editable solo effects/talent branches, VFX/animation tooling, terrain/interiors, scenario playtest and event graph |
| R9 | Existing bounded transport and metrics, exact live release audit, local regression | Always-on host, verified production restore, real hosted capacity, incident operations, staged rollback drill |

## Implemented combat contract
Five negotiated tactical arts: Echo Ward (18 shield for existing 8-second shield lifetime); Briar Mark (next successful strike +25% within six seconds); Twinstep (165% base strike after a real strike within five seconds); Rootbreak (adds 1500ms once per existing pulse); Gale Anchor (reduces radius by .8 once per pulse, minimum .5). The proposed displacement and immobilization effects were deliberately replaced with safer pulse/mark effects to preserve collision authority. Actual damage still passes through owned gear modifiers. All arts require a matching contributing character, range, active encounter, energy and cooldown; no arbitrary client amounts. Level 5 reduces cost by 3, level 10 reduces cooldown by 1000ms using server trial progression. These are automatic mastery ranks, not selectable talent branches. Tactic deadline shared across all encounters in a single process, keyed by account or signed guest session; server restart or unsigned guest identity change is not durable. Existing encounter-local vitals/normal skill energy remain separate. Legacy clients do not receive tactical action controls. Solo skills and dungeon effects unchanged.

## Field notes and long-term goals
Field guide payload opt-in; region theme, four day phases (3 minutes each), three weather descriptions (4 minutes each), arrival guide and bestiary. No rendered precipitation, dynamic NPC model, or weather-dependent combat. Lore and tip topics require proximity and bounded requests; no arbitrary scripts/rewards. Research records use existing monster reward receipts and a separate quest objective per craft-trail creature. Stewardship records use existing successful two-player attunement receipts, with Chimecross/Cloudgrove new IDs and existing Reedmarsh objective. Three rewarded completions per region earn derived titles, fixed at three regardless of editable journal display goals. No ownership inferred from buying materials. Verified character persistence uses existing schema; guest data is session-only. Title display is in shared journal, not a nameplate/equippable item. New objective IDs extended in compatibility ledger. Studio economy lab computes recipe quantity, known purchase cost, fee and resale; no market simulation or mutations.

## Production go/no-go
Read-only live probe against baseline 10da801 on 2026-12-09T04:30:28Z: 0/5 passed. Frontend SHA b335257291506bcfc04f8f476b89a72646eb11d6 (M33); backend did not expose expected SHA; Chimecross and Cloudgrove missing living_world_v1, Reedmarsh returned Chimecross. No production migrations, account mutations, hosting or billing changes. M35_RELEASE_RUNBOOK recovery gates remain HOLD. Do not equate local tests or Git push with public rollout. Prior seven-table Supabase RLS snapshot is not proof of current schema or production backup.

## Local verification
- 162/162 full backend tests, 7 new tactic/guide/title/cooldown tests; 468/468 native campaign assertions; combat and expanded living-world UI smoke passed. Web release export and shared entry validation passed.
- Isolated Studio API/apply test and Edge workbench walkthrough passed including new guide fields and economy lab. No real catalog edited by QA.
- Historical content compatibility and static asset projection check passed. Local tests do not establish production PostgreSQL durability or hosted capacity. Final actual gameplay browser and physical-device QA remain open.
- Source changes are confined to named files. Preserve unrelated imports and worktree artifacts.

## Next engineering order
1. Resolve R1/R9 recovery and deployment drift before public promotion. Stage, verify recovery, apply reviewed additive migrations, match exact releases, hosted smoke and real device/load checks.
2. R2 visual/audio quality benchmark for Chimecross; original art and actual gameplay captures.
3. R4/R5 native NPC placement, bounded dialogue/event actions and authored scene playtests.
4. R6/R7 durable housing/professions/collections design, economy and permission tests; no destructive player-data operations.
5. R8 typed solo effect and talent authoring with all original identities protected; playtest scenarios before adding mechanics.

- Final 90-client local synthetic test: 20.003 seconds, p99 32.21 ms, max 44.53 ms; zero region leaks, movement drops or slow disconnects. Existing M35 harness tests movement/region/chat, not the new negotiated tactical/guide packet traffic; no hosted capacity certification.

## R2/R4/R5 inhabited-world follow-up
See [Inhabited World and Wardrobe Expansion](R2_R4_INHABITED_WORLD.md): four new native rooms and buildings, eight named NPCs (four walking), readable lore, 18 additional cosmetic variants and matching-family weapon skins; expanded Studio asset browser and three shared collision footprints. Full milestone gates remain open; this is not a production release.

## Movement and Silverwind follow-up
See [Movement, Web loading and Silverwind Gardens](R1_R2_R4_MOVEMENT_AND_SILVERWIND.md). Native static geometry parity, spatially indexed authority, timestamp-aligned movement correction, offscreen NPC throttling, smaller Web ambient atlases, 516 added square world units and three new residents. Production R1/R9 gates still HOLD; full milestone acceptance remains incomplete.

## P-series streaming program
See [P1–P9 Streaming and Release Ledger](P1_P9_STREAMING_AND_RELEASE_LEDGER.md) for measured visual streaming, startup profiles, bounded caches, ambient-pack prototype, Studio diagnostics, release drift and remaining acceptance gates. P1 remains HOLD, with the new candidate isolated from production main.
