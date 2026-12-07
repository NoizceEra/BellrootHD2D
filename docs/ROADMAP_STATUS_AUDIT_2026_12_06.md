# Bellroot Production Audit — December 6, 2026

**Baseline verified:** `origin/main` at `43f97e0` when this audit began. This report reconciles the versioned documents with the actual merged feature history; it does not claim current browser/Godot builds were tested in this audit. It uses [MILESTONE_LEDGER](MILESTONE_LEDGER.md), [ROADMAP](ROADMAP.md), [NARRATIVE_GDD](NARRATIVE_GDD.md) and [VISUAL_BEAUTIFICATION_ROADMAP](VISUAL_BEAUTIFICATION_ROADMAP.md).

## Status vocabulary
- **SHIPPED (ledger historical):** production deployment previously confirmed for that milestone; not necessarily verified again today.
- **MERGED / QA OPEN:** source/assets landed on `main`, but new combined native regression, rendered UI review and physical WebGL tests are not confirmed. Do **not** call this shipped.
- **FIRST SLICE / QA OPEN:** the documented experience is partially implemented and not fully accepted.
- **PLANNED:** design work or future engineering without approved production implementation.
- **CONDITIONAL:** owner and infrastructure decisions needed.

## Solo game, M-series

| ID | Current verified status | Source reality and next release gate |
| --- | --- | --- |
| M11–M14 | Historically SHIPPED according to ledger | Chimecross/Cloudgrove, regional notes and Orra/Hesh's Reedmarsh stages. The real-device mobile caveat remains. |
| M15 | MERGED / QA OPEN | Save-backup, touch and lite source slices were merged with M16–M23 integration in prior production push; final IndexedDB save/recovery, context-loss and actual touch hardware QA still needed. |
| M16 | MERGED FIRST SLICE / QA OPEN | Amber Fields evidence records and NPC witness data; native story/region walkthrough and mobile checks missing. |
| M17 | MERGED FIRST SLICE / QA OPEN | Glasswater conflicting reflection records and witnesses; verify optional triggers, environment and witness choices. |
| M18 | MERGED FIRST SLICE / QA OPEN | Emberdeep records and finite kiln-stewardship action; verify resource sink and story. |
| M19 | MERGED FIRST SLICE / QA OPEN | Starfall records, witnesses and finite survey; verify reward and route. |
| M20 | MERGED FIRST SLICE / QA OPEN | Silent Root three records and quiet-ledger commission; verify traversal and unresolved lore. |
| M21 | MERGED PILOT / QA OPEN | Four resource-funded field professions, not full fishing/profession minigames. |
| M22 | MERGED FIRST SLICE / QA OPEN | Finite dungeon first-clear caches; repeatable existing rewards remain. |
| M23 | MERGED FIRST SLICE / QA OPEN | Party HP-ratio scaling and companion overhead HP display; full native and mobile HUD check pending. |
| M24 | PLANNED | First-game climax remains *unapproved*. See [candidate convergence treatment](M24_STORY_CONVERGENCE_TREATMENT.md). No ending code should be represented as complete. |
| M25 | PARTIAL MERGED / RELEASE GATE OPEN | Save-fixture Python checker and six passing unit tests exist. Full migration, packaging, native Godot regression, mobile iOS/Android/desktop sessions and production readiness missing. |
| M26–M32 | CONDITIONAL | Server-authoritative multiplayer, moderation, privacy, identity, budgets and launch require separate consent and operations. No public MMO assumed. |

## Visual track, V-series

| ID | Current status | Remaining quality gate |
| --- | --- | --- |
| V01, V02 | MERGED FIRST SLICE / QA OPEN | Palette and foliage, lite-safe scenic code; native/web rendering quality not fully reviewed. |
| V03 | MERGED FIRST SLICE / QA OPEN | Regional wardrobe and production frog, owl and turtle assets; equipment in-world occlusion and new species review required. |
| V04 | MERGED FIRST SLICE / QA OPEN | Field-journal wood, parchment and ribbon HUD/menu styling; focus/touch and small-screen legibility need live inspection. |
| V05 | MERGED FIRST SLICE / QA OPEN | Impact ring and Lite particle budgets; play/combat feedback review required. |
| V06 | MERGED FIRST SLICE / QA OPEN | Regional nonblocking architecture; verify visual density, clipping and navigability. |
| V07 | MERGED FIRST SLICE / QA OPEN | First-arrival region cards; no full cinematics, camera staging or dialog framing accepted yet. |
| V08 | MERGED FIRST SLICE / QA OPEN | Map travel-chart details; discovered-only logic and mobile usage require live review. |
| V09 | PARTIAL / QA OPEN | Static source gates and save unit tests exist, but native/current production Godot regression and browser/mobile evidence remain required. |

## Species-art track and owner release gate

- **Frogs and toads:** official playable anchor and visual-scale baseline.
- **Orra/Hesh turtles:** currently introduced NPCs; original older portrait-derived sheets, candidates for future real Blender replacement subject to dialogue/quest preservation.
- **Bracken/Talla turtles:** real Blender R1 rigs, two 1200×640 sheets and portraits, Python validation passed; **art-only**, never auto-introduce without owner approval. Their short-lived NPC entries were withdrawn in `43f97e0`.
- **Archivist/Wayfinder owls:** six true Blender sprite sheets and six portraits with R2 polish; currently **art-only**, no owl civilization or NPC code approved.
- **Salamanders, mice, beetles, foxes:** worldbuilding examples, **not yet built or approved species**.

See [species approval gate](SPECIES_ART_APPROVAL_GATE.md), [turtle production](TURTLE_R1_PRODUCTION.md) and [owl R2 report](OWL_R2_BUILD_REPORT.md).

## Recommended build order

1. **Species polish:** complete native-scale turtle shell/eye/foot motion; owl wing and planted-talon motion; regenerate actual Blender sheets and review at 80px with the frog reference. Keep all unapproved species art-only.
2. **Art review gate:** run sheet/alpha/movement tests, show two species review boards and Godot scene preview, decide when each model is acceptable.
3. **M15 + M25 reliability:** actual native Godot regression of combined main, save migration/recovery, browser WebGL, mobile iOS/Android and visual/touch performance. No unsupported release claim.
4. **M16–M23 content acceptance:** test each optional witness, resource sink, first-clear rewards, companion scaling and interregional quests with fresh and old saves.
5. **M24 design approval:** choose a practical Chimecross first-game conclusion that respects Cloudgrove's persisted tie/free choice and leaves the Bell's origin open; then implement and test.
6. **Only after:** new species world debuts and further conditional multiplayer planning.

## Risk register
- **Current CI coverage gap:** Python static tests do not replace Godot import, screenshots or playtesting; renderer output confirms art format, not in-world correctness.
- **Roadmap debt:** older milestone sections still describe pre-merge branches as active; use this audit and the ledger's new merged/QA-open statuses as current. Do not erase historical notes.
- **Narrative debt:** `NARRATIVE_GDD.md` uses provisional ages and realm names; a stored Master GDD may impose additional canon not independently inspected here.
- **Release debt:** Vercel `main` pushes and live deployment state are separate; the site should be checked before announcing new builds as live.
- **Species governance:** visual approval for a sprite set is distinct from approval to add a new species' culture, spawns or playable origin.
