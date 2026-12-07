# Bellroot: Combat & Calling Expansion (C01–C12)

**Implementation branch:** `feature/combat-expansion-c01-c10`

**Parent revision:** `0179e9a`

**Scope:** All five playable frog/toad callings, all fifteen level-16 and thirty level-40 advancements. This is an independent combat feature track; it does **not** certify solo milestones M1–M25, change species policy, or authorize a production release.

## Integrated combat contract

- **220 callable abilities**: eight per starting calling (40), four per advancement identity (180). Previously saved IDs `0..23` remain unchanged. New base ability IDs `24..25` and appended advanced IDs `26..43` are allocated **per calling**; selected paths grant the four matching advancement abilities. Existing four-slot loadouts, modifier system, ranks, weapon mastery and attributes remain.
- **210 calling/advancement talents**: six innate traits per calling (30), four branch-exclusive traits per advancement (180). Talents cost an existing point per rank, have two ranks, require the selected level-16/40 advancement where relevant, and are stored in `build.talents` rather than a new save schema.
- **Progression remains five callings -> three level-16 branches each -> two level-40 branches each.** The resulting 45 advanced identities retain their original names, permanent path choices and existing signature/companion actions.
- **Status interactions**: frost on slowed enemies triggers a freeze; lightning on slowed enemies interrupts; wind/earth area control gains a modest bonus on slowed enemies; strikes against armor-broken enemies receive a breach bonus. Existing boss crowd-control resistance still applies via `Unit.apply_status()`.
- **VFX upgrade**: cast windups and secondary pixel-sprite overlays use existing, real `art/vfx` sheets. Tier and calling dictate the effect. Mobile/Lite skips secondary overlays and cast windups to protect WebGL performance; effects auto-free.
- **Skill UI**: eight base skills displayed for current calling, four actions per earned advancement, newly purchasable calling traits and branch-exclusive masteries shown under Talents, with level, rank and advancement gating.

## Code entry points

| Area | Implementation |
| --- | --- |
| 100 newly appended abilities | `scripts/advanced_arts.gd`; `scripts/paths.gd`; `scripts/skills.gd` |
| 180 branch talents | `scripts/branch_mastery.gd`; `scripts/skills.gd` |
| 15 more innate talents | `scripts/calling_traits.gd` |
| Status reactions | `scripts/combat_reactions.gd`; `scripts/combat.gd` |
| Layered casting VFX | `scripts/calling_vfx.gd`; `scripts/combat.gd` |
| Talent/ability screen | `scripts/skill_panel.gd` |

## C01–C12 acceptance status

| Milestone | Status | Evidence / follow-up |
| --- | --- | --- |
| C01 — existing architecture audit | Implemented | Inspected skill ID/save/branch and VFX contracts |
| C02 — eight abilities per base calling | Implemented and targeted smoke PASS | New IDs 24–25 across five callings |
| C03 — four abilities in each first advancement | Implemented and targeted smoke PASS | 15 first-stage paths |
| C04 — four abilities in each final advancement | Implemented and targeted smoke PASS | 30 final-stage paths |
| C05 — calling and branch talents | Implemented and targeted smoke PASS | 30 innate + 180 advancement-exclusive, real stat application |
| C06 — skill/status combinations | Initial implementation PASS | Deterministic enemy status reaction smoke; combat balance review open |
| C07 — weapon mastery / basic attack combos | **Partial** | Existing weapon mastery maintained; dedicated combo-chain mechanics remain future work |
| C08 — skill VFX overhaul | **Partial** | Layered sheets and windups implemented; individually authored sprites/animations and visual signoff remain open |
| C09 — combat audio | **Open** | Existing SFX reused; no individually recorded/mastered new cast sounds |
| C10 — UI, icons and tooltips | **Partial** | Functional talent/skill UI and descriptive tooltips; unique illustrated skill icons and layout/phone acceptance open |
| C11 — enemy AI / balance | **Open** | Requires DPS/heal/control benchmarking, boss/encounter difficulty, QA and owner playtests |
| C12 — regression / release gate | **Engineering QA ongoing** | Full-native regression and Web export to be recorded separately; physical device and production acceptance remain open |

## Tests

- `godot --headless --path . --script res://tools/combat_expansion_smoke.gd` — **PASS**: five callings, 45 branches, 220 abilities, 210 talents, rank purchases and unlock gates, stat changes, VFX sheet resolution and reaction rules.
- `godot --headless --path . --script res://tools/skills_tiers_vfx_smoke.gd` — **PASS**: original advancement/trait/VFX contract.
- `godot --headless --path . --script res://tools/skills_talent_panel_smoke.gd` — **PASS**: original three-stage UI/save roundtrip, five callings.
- `godot --headless --path . --script res://tools/combat_expansion_ui_save_smoke.gd` — **PASS**: expanded SkillPanel, 70 purchased trait instances across five class scenarios, equipped new abilities, real game save/reload. An initial panel error from missing optional `need` was found and corrected; the final rerun shows zero script errors.

### Not yet accepted

Real owner gameplay feel, comprehensive cross-skill combinations, uniquely authored FX and sound per action, full balance pass, physical iOS/Android browser, deployed Vercel smoke, and final branch CI review. The earlier M1–M25 certification and M25 production acceptance are independent gates; do not mark those complete based on this feature work alone.

**Preservation rule:** Do not renumber existing paths or skill IDs, reclass another species as playable, delete older save keys, or ship a build that fails a native, persistence, Web export, or mobile gate.
