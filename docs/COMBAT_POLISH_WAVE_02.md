# Bellroot combat presentation polish — second pass

This pass adds usability and feel to the existing C01–C12 combat expansion without changing combat math, saved skill IDs, advancement paths, player species, or saved build schema.

## Implemented

- **Briarhand readability and touch:** the uncommitted first-pass adjustments are incorporated: storybook button type no longer has a halo outline, skill/talent action buttons are 36 px high, active action labels use Briarhand Bold, and skill tiles show a visible gold focus ring for keyboard navigation.
- **Yggdrasil talent roots:** `SkillPanel.TalentRoot` renders tapered walnut-colored branching stems, distinct muted locked roots and colored live branches with leaves and buds. The root widget is decorative, lightweight, not animated per frame, and ignores pointer input.
- **Contextual hints:** all learnable skill tiles, ability loadout previews, general talents, innate calling traits and branch mastery buttons explain names, effects, ranks and basic availability without requiring permanent extra screen width. Existing selection and two-tap purchase mechanics are unchanged.
- **Procedural combat audio:** `SFX` precomputes seven new short cast/impact sounds for holy bells, frosty wind, wind, lightning and earth. `CallingVFX.cast_sound` and `impact_sound` choose effects from calling, kind and element; the same `game.sfx` volume/pitch controls remain. Unknown sound IDs are ignored safely rather than causing an index error. These are synthesized timbres, not fully custom recorded or mastered music/assets.
- **Visual proof:** `docs/images/combat_polish_talent_roots.png` is captured from a real Godot 4.7.2 OpenGL Compatibility session at level 40, showing the parchment SkillPanel with Briarhand, updated buttons, roots and calling/mastery choices.

## Verification

- `tools/combat_expansion_smoke.gd`: five calling scenarios, 45 advancements, 220 actions, 210 talents, VFX and status reactions — PASS.
- `tools/combat_expansion_ui_save_smoke.gd`: five classes, 70 trait purchases and existing skill loadout save/reload — PASS.
- `tools/briarhand_ui_smoke.gd`: loaded UI theme, headlines and accessibility font fallback — PASS.
- `tools/combat_polish_smoke.gd`: sounds resolve for all five callings, tooltips and keyboard tile focus — PASS.
- Godot 4.7.2 real renderer visual capture: PASS (the renderer warns that depth-of-field requires Forward+/Mobile; it does not prevent capture).
- Godot Web export: PASS, produced `index.pck` (49,715,016 bytes).

## Remaining release gates

Individual illustrated skill icons, uniquely authored spell animation sheets, fully mastered audio per skill, comprehensive DPS/healing/CC encounter benchmarks, physical mobile/browser accessibility playtests, and owner-approved production deployment. This pass is a feature-branch contribution, not a claim that PR #25 is merged or that C07–C12 are release accepted.
