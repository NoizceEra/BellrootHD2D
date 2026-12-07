# Milestone 16 — Amber Fields Preservation Mystery
Status: MERGED FIRST SLICE / NATIVE TARGETED PASS; native visuals and mobile review open (December 6, 2026).
**Current main integration note:** This status supersedes historical branch/PR wording below. Native focused checks verified; full release and physical mobile gates remain separate. See [Pre-M24 Gate Report](PRE_M24_GATE_REPORT.md).
Dependency: M15's native save/touch/performance fixes and the physical mobile QA gate remain unresolved. This separate branch starts independent optional story content but must not bypass that release policy.

## Player experience: The Kept Seed
An optional three-record trail in level-17 Amber Fields introduces preservation as a material, local concern, not proof of cosmic history.
1. The Honeyed Seed — a seed sealed in resin, marked by Ilex, a naturalist. It does not sprout and its age is unknown.
2. Bram's Salvage Cut — salvage worker Bram finds a similar pattern in dead wood and disputes that the resin holds living growth.
3. The Rootlet Beneath the Resin — two observations disagree over dormancy versus mineral staining. Neither proves revival.

Each clue uses the existing Trail/Field Notes system, one-time chests and familiar normal material rewards. Steps become visible sequentially, can be revisited as nonpaying recollections and persist through existing saves. The region's existing weather and level-17 creatures do not change. No new racial traits or settled dates are inferred.

## Scope delivered by this slice
- Third region-specific trail added to WorldMoments and generated amber-gold visual clues.
- Three discoverable optional evidence records, Field Journal entries and no-spoiler gating.
- Both local observers are identified in found records, **not** yet spawned as speaking NPCs.
- Tests cover geographic placement, step gating, anti-duplicate claims and JSON save persistence.

## Remaining M16 acceptance gates
- Native scene visual/collision/walkability and reachable Clue E interaction check.
- Actual talkable Ilex and Bram NPCs, with differentiated appearances and evidence-dependent dialogue.
- One local herbalist or resin-craft commission using actual player items, with balance/first-time reward checks.
- WebGL/browser and real-device gameplay regression; XP/material use reviewed with M15 economy.
- Full integrated Godot 439+ regression, preview READY and explicit release approval.

Owner lore review: do not claim the seed predates the Bell or was revived; the records contain competing explanations rather than definitive cosmology.

### Second slice: living Amber Fields witnesses and local commission
- Ilex, a naturalist in farmer colors, and Bram, a salvage worker in tinker clothing, appear as named talkable NPCs only after the first and second recorded clues respectively. Their statements change after all three records, never claiming a definitive origin or revived seed.
- Ilex offers the optional single-completion **Preserve the Evidence** field commission only after all three records: 5 real Rootbark consumed for one Tonic, 180 Chimes and 300 XP. The existing quest completion flag prevents claiming twice.
- `tools/m16_npc_smoke.gd`: verifies region coordinates, staged reveal, no unseen testimony, quest unlock, real materials and repeat-reward denial. Native Godot smoke PASS. Physical playability and full post-change regression still required.
