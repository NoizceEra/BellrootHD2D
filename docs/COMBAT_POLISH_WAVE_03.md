# Bellroot — combat polish Round 3: skill identity, persistent fields, phone UI and balance QA

**Branch:** `feature/combat-expansion-c01-c10`. This pass preserves the existing class-local 0–43 skill IDs, advancement choices, loadouts, and character save format. It is not an authorization to merge or deploy.

## Implemented

- **220 distinct 64px icons** for five callings × 44 abilities per calling. Each combines Bellroot's existing pixel gameplay glyphs with newly drawn class palettes, botanical flourishes, per-ability runes, contrasting silhouette outlines and miniature numeric crests. They are **procedurally composed pixel-art variants**, not 220 individually hand-painted illustrations. Samples: [contact sheet](images/skill_identity_220_preview.png) and [actual in-engine Skills panel](images/skill_identity_in_game.png). The original generic icons remain as fallback assets.
- **Identity follows the actual skill ID**, including borrowed abilities (`bow:0`), in Skills/Advancement panels, equipped desktop hotbars and mobile action buttons. New images live at `art/storybook/icon_skill_<calling>_<index>.png` and are deliberately regenerated from stable ability metadata without renumbering saved skills. `scripts/skill_art.gd` centralizes icon naming.
- **Sustained elemental field pulses:** delayed-area skills can play their calling-specific pixel-sheet VFX at successive damage ticks (blizzard, lightning and others). Lite/mobile mode retains the existing cast animation but omits the extra repeated overlays. Elemental impact audio remains integrated.
- **Detailed advanced skill tooltips** include base ability power, radius, reach, travel, targets, pulses and status duration instead of generic setup/follow-up text. Gameplay math is unchanged.
- **Responsive Skills/Talents panels** change wide desktop columns to stacked sections when Godot's *logical* viewport width is under 850px. Narrow-screen tabs are split from stat headers, skill categories use a smaller grid, selected talent details move ahead of their long trees, and narrow menu buttons display concise titles. Touch skill buttons have at least 44 logical pixels of height.
- **Touch optimization:** active skill icons use the same individual image resources as desktop; mobile checks cooldown and resource availability without recoloring original palettes. Layout hit testing computes a single layout per pointer check, and hotbar draw reuses the current build once per frame.

## Asset pipeline

1. `godot --headless --path . --script res://tools/export_skill_icon_catalog.gd` refreshes `tools/skill_icon_catalog.json` directly from the Godot skill definitions.
2. `python tools/generate_skill_icons.py` creates all 220 icons plus the preview contact sheet using Pillow and the existing game images. No external asset downloads or services required.
3. Open Godot for resource import; run `tools/skill_identity_mobile_smoke.gd` to check the full imported corpus, shared HUD and both desktop/touch presentation.

## Balance review

`python tools/combat_balance_audit.py` writes [COMBAT_BALANCE_ROUND3.md](COMBAT_BALANCE_ROUND3.md), checking cooldown/cost/strength/radius/target validity and comparing class + advancement tiers. It reports theoretical raw throughput, not measured fight DPS or actual boss difficulty. The script does **not** rebalance live numbers automatically, because movement, enemy resistance, hit chance, healing demand and crowd-control uptime require playtesting.

## Verification evidence (Godot 4.7.2 on Windows)

- Imported all 220 new 64×64 PNG resources with no script/import errors.
- Eight targeted smoke tests passed: combat expansion, unique icon/mobile navigation, 70-rank UI save/load, baseline touchscreen control/overlap test, Briarhand theme integration, audio/tooltips/focus regression, legacy SkillPanel save/load and VFX tier compatibility.
- The 480px logical-viewport UI test confirms vertically stacked skill/talent sections, imported icons in desktop and touchscreen controls, borrowed calling art lookup, and 44px mobile Skills button hit heights. The older 640px control test confirms no overlapping targets.
- Actual in-engine OpenGL screenshot captured in the Skills panel; harmless renderer warning that depth-of-field needs Forward+/Mobile.
- Web export passed; generated `index.pck` **49,979,188 bytes** in the temporary export directory, not deployed.
- Complete native `godot --headless --path . -- --selftest` regression passed with **0 failures**.
- Automated static balance audit passed all 220 skill definitions with zero blocking numeric errors and zero review flags; live encounter tuning is still open.

## Acceptance still open

Hand-painted final icons per named spell, bespoke animations for each action, actual 60-second DPS/heal/control fight benchmarks, boss and encounter tuning, physical iOS/Android browser performance and accessibility tests, production deployment and owner signoff. Avoid interpreting a clean static or Godot headless test as completion of those gates.
