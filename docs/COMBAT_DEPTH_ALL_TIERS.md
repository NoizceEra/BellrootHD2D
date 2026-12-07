# Bellroot combat-depth wave — all five callings, all advancement tiers

**Status:** first full-depth implementation, with verified local Godot 4.7.2 compile, five-calling three-tier smoke, SkillPanel and persistence smoke, full native regression, 15-effect renderer capture and successful Web export. Final owner balance/feel and phone QA remain separate; M1–M25 solo-release certification is not automatically passed. This combat wave does not automatically pass that certification.

## Design contract

- The existing **five playable frog/toad callings** remain Lumi/Bellstaff, Fern/Bow, Zappa/Blades, Bram/Hammer and Pip/Windhook. Turtles and owls remain NPC/art-only; no new player species.
- Each calling retains its six starting-kit actions and advancement paths: **three choices at level 16**, each branching into **two choices at level 40**. Existing saved skill IDs (0–23) and path IDs are unchanged, preserving older builds.
- Existing level-16 and level-40 paths already grant **two distinct tactical skills per branch** (one signature plus one companion). Total across the five callings: 45 advanced identities and 90 advanced actions.
- Existing Fury/Guard/Flow talent trees, attributes, cross-class learning, weapon mastery, ability ranks, and modifiers remain available.

## New traits by tier

All calling-specific talents use the **existing one point per level**, cost one point per rank, have two ranks, are restricted to their own calling, and do not unlock before a chosen advancement at the appropriate level.

| Calling | Starting tier (level 1) | First advancement (level 16) | Second advancement (level 40) |
| --- | --- | --- | --- |
| Bellstaff | **Gentle Resonance:** 12% stronger heals/shields per rank | **Circle of Bells:** 16% wider resonance and area effects per rank | **Everlasting Chorus:** 12% shorter party healing/shield cooldowns per rank |
| Bow | **Second Feather:** +1 chained target per rank | **Far Sight:** +9% arrow range per rank | **Storm Quiver:** +12% blast-arrow damage per rank |
| Blades | **Quick Clapper:** 8% shorter close-strike cooldowns per rank | **Rolling Thunder:** +10% damage from chains/charges per rank | **Lightning Shadow:** 12% shorter dash/leap cooldowns per rank |
| Hammer | **Iron Toll:** +13% shield amount per rank | **Cracking Peal:** +11% close-strike/shockwave damage per rank | **Living Belfry:** 10% shorter shield cooldowns per rank |
| Windhook | **Gale Grasp:** +12% pull/blast/nova radius per rank | **Lingering Rime:** +12% slow/freeze duration per rank | **Windborne:** 11% shorter leap/pull cooldowns per rank |

These are actual gameplay data transformations in `scripts/calling_traits.gd`, applied by `Skills.effective()`. The skill window presents their names, ranks, tier requirements and spend actions. Save data uses existing `build.talents`; no new save migration or renamed ability IDs are required.

## Pixel-art VFX deepening

- `scripts/calling_vfx.gd` maps each calling's **base**, **first advancement**, and **second advancement** into **distinct, real** `art/vfx/` pixelfx spritesheets. Source remains the project's existing pixel FX pipeline, not unrelated concept art or stock images.
- Combat chooses the sheet from the caster's original calling, attack/support type and highest advancement. Heal, shield and resonance effects use dedicated healing/defense visuals.
- Effect height steps from 2.2 to 2.55 to 2.9 world units as the calling advances; **Lite mode caps height to 2.35**, preserving reduced-spec visuals. Existing damage resolution, radius markers, particle budgets and timing are unchanged.
- Each effect uses `PixelFX.spawn` and `auto_free()`, with zero persistent particles or network state. The VFX never changes an enemy's actual hitbox or power.

## QA and acceptance

- [x] Clean Godot 4.7.2 import: **0 script errors**.
- [x] `tools/skills_tiers_vfx_smoke.gd`: **5/5 callings PASS**, 15 new traits, correct level/path gates, no cross-class spending, changed real skill stats, 45 paths, 90 advanced skills and three sprite FX sets per calling.
- [x] Full current-source Godot 4.7.2 native regression: **selftest failures: 0**.
- [ ] Run 30 focused M1–M25 regression tests or relevant portions after source merge.
- [x] Web export + SHA-256 bundle audit **PASS** (85.084 MiB), Lite-size cap preserved. All 15 stage-specific pixel-sprite VFX produced an actual Godot Compatibility-renderer image: [five callings by three tiers](images/skill_vfx_5x3_in_engine.png).
- [x] Actual SkillPanel for all five callings at tiers 1/16/40; points are spent and traits survive real save/reload. [In-engine talent UI](images/skill_talent_tier_ui.png).
- [x] No skill/path IDs renamed; older generic talent-tree test cases and full native regression pass. Trait ranks are stored in the existing `build.talents` map. Full historic-save edge-case review remains part of the M1–M25 audit.
- [ ] Owner accepts gameplay balance/feel and visual distinctness; actual phone controls/rendering are still separate device gates.

This is the first mechanically integrated combat-depth wave, not a claim that every possible future combo attack, animation or art variation has been authored.
