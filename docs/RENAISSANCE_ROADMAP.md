# Bellroot Renaissance — quality, immersion and longevity
Candidate branch performance/pseries-streaming. Wave 1 starts from 53f7149 and integrates production hotfix b4219e7 via merge 8288c33. Keep mobile/release readiness as a gate, and preserve existing save/authority and stable IDs. Concurrent workstreams, not independently spawned subagents. No public promotion until recovery and compatible deployment.

| Milestone | Wave 1 | Acceptance for completion |
|---|---|---|
| REN-01 Stability | MOB-01 merged; menu coalescing, touch ownership, diagnostics, decoration budgets | Repeat physical mobile Automatic/Performance menu, casting, saving, actual browser navigation/graphics loss; live matched release |
| REN-02 Combat feedback | Capped decorative particles; reaction feedback | Review callings across tiers; readable impact, telegraphs, accessibility and device frame-time |
| REN-03 Customization | 3 presets; 2 palette variants, 4 poses each and depth; server appearance allowlist | New silhouettes, collectible appearance ownership, preview, persistence and legacy-client compatibility |
| REN-04 Ecosystems | Existing enemy telegraphs preserved | Regional creature populations, elites, bestiary, taming, server-authoritative reward/respawn validation |
| REN-05 Environment | Expanded QA-only Willowmere layout | Distinct authored settlements, NPC routines, accessible paths and collision checks |
| REN-06 Audio | 2 short lazy-generated reaction cues | Region-specific themes and ambience, terrain footsteps, transitions, audio budgets |
| REN-07 Skill depth | 2 solo reactions with tooltips and pure tests | All calling/tier balance, status interactions and separate server-authoritative cooperative implementation |
| REN-08 Professions | Not implemented this wave | Gathering/cooking/alchemy/crafting progression, item sinks and idempotent rewards |
| REN-09 Willowmere | 32-placement / 58-child isolated pilot | Independent scene and travel, region collision, NPCs, quests, creatures, saves and optional packs; no public route yet |
| REN-10 Housing | Not implemented | Persistent ownership, decorations, permissions and rollback/recovery |
| REN-11 Social/events | Existing shared infrastructure, no new implementation | Durable events, guild activities, moderation, rewards and real hosted journeys |
| REN-12 Endgame | Not implemented | Repeatable expeditions with varied mechanics, economy and difficulty review |
| REN-13 Narrative | Pilot names only | Actual quest arcs, story choices and secrets with stable flags |
| REN-14 Studio | Read-only pilot map preview | Draft/validate/diff/apply scene module authoring, visual object selection, dependency checks |
| REN-15 Release | Candidate only | Production DB recovery/restore, compatible migrations, exact frontend/server release, full device and hosted acceptance |

## Wave 1 specifics
- Mobile conflict resolution keeps PixelFX metadata LRU and optional sidecars, mobile no-atlas path and bounded one-shots. Imported the previously uncommitted MOB-02 menu/touch changes without replacing distinct skill icons. Direct scripted preview calls retain synchronous rendering; real UI callbacks defer/coalesce. Ownership clears on focus loss and recycled touch index; no direct claim about OS-synthesized mouse events or physical mobile crashes. Local diagnostics retain up to 32 enumerated events, no credentials or network telemetry.
- Steamveil consumes burn for 1.6s slow on ice hit. Cinderwind consumes burn for +16% base hit damage on selected wind area/positioning attacks. Solo only; existing reactions unaffected for nonburning targets. Lazy synthesized short audio cues; skill tooltips clarify. Particle cap 10 Lite/28 full, does not cap enemy warnings. No global hit-stop/time scaling introduced.
- Willowleaf Cap and Reedglass Mask are new palettes of existing original silhouettes; 8 color and 8 matching depth PNGs. Source generator validates alpha and dimensions. Existing 40 cosmetic IDs become 42 client/server; 3 ensembles. No item stats, acquisition gates or new meshes changed. Static art validation now checks correct weapon pose and all four clothing poses. Server compatibility requires coordinated release before sharing new IDs.
- Willowmere pilot adds paths, trees, market planters, lamp fixtures, conservatory and labels. 32 data objects generate 58 direct scene children; collision eviction still works. Isolated tools/fixtures only, no actual kingdom travel or population. Studio preview uses fixed local fixture, read-only schematic, not actual runtime walkability.
- Release manifest independently returned cd7bd90 at audit time even though user observed improved mobile experience. Main b4219e7; previous MOB-02 was uncommitted in separate hotfix worktree. Do not infer public patch from playtest alone. No production DB mutation or main promotion.

## Verification
Initial integrated menu/particle/wardrobe smoke, mobile VFX 120 requests/8 maximum, attribute allocation/refund/save, two reaction tests, 18 VFX sheets, Silverwind 41-child parity, Willowmere pilot eviction, shared catalog compatibility, six focused appearance tests, asset import, visual static check, Studio API passed. Initial polish smoke emitted two ObjectDB shutdown warnings. Final polish smoke passed including new imported textures and lazy audio creation. See build/qa/ren01 for current logs; full acceptance recorded in checkpoint.

![In-engine composed wardrobe preview](images/ren01-wardrobe-ensembles.png)

Preview rows: Willowmere Naturalist (staff), Silverwind Courier (hook), Emberbell Knight (hammer). Generated from actual Godot compositor output; not concept art. Fresh backend 166/166, Studio API and Edge browser passed. First combined native run 514/515: historical assertion expected 40 styles, corrected to exact 42 with all original color/depth pose checks retained. Repeat native and full Web builder checks recorded below when available. Release audit against main: 0/5 (frontend still cd7bd90, backend SHA absent, three regional capability checks fail). No public release claimed.

## Wave 2 — REN-08 first progression slice (2026-12-09)
Existing regional field professions now show Novice/Apprentice/Journeyman/Master ranks at 0/1/5/15 completed practices. Three specialty recipes unlock at five base practices: Lantern Broth (Reedmarsh), Mire Salts (Weeping Roots), Kilnwake Draught (Emberdeep). Existing item, region and action IDs and save counters retained; new specialty counters are optional. Each consumes real materials; wrong region, locked or insufficient inventory rejects without mutation. Historical four recipes are unchanged. No shared economy changes or new free rewards. Focused REN02 and legacy M21 profession smoke tests both passed (exit 0). Full native regression was started; record final result separately. REN-08 remains partial: gathering loops, broader balance and server-authoritative replay-safe transactions remain open. See [RENAISSANCE_CONTEXT.md](RENAISSANCE_CONTEXT.md).
