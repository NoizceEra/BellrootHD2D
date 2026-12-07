# Briarhand — Bellroot storybook typography

Briarhand is Bellroot's in-game type system: rounded, uneven storybook serif letters with gentle hand-cut edges, paired with its parchment panels, flowering roots and fairy-tale HUD.

## Source and attribution

The earlier **Briarhand Type Specimen** and **Bellroot Briarhand Title** images are visual design references, **not distributable TTF/OTF font files**. This repository therefore contains a functional, independently compiled **Briarhand adaptation** based on **Averia Serif Libre** by Dan Sayers, whose source fonts are licensed under the **SIL Open Font License 1.1**.

The font source files are retained as `_base_regular.ttf` and `_base_bold.ttf`, with their full original `OFL.txt` license. We changed and recompiled the outlines, renamed the family and PostScript names to **Briarhand** (to honor the source's Reserved Font Name restriction), and added repeatable per-glyph irregularity based on the Bellroot reference. This is a **derived, attributed font**, not an assertion that the exact illustrated glyphs in the concept image were vectorized or that the original source was drawn entirely from scratch.

Run `python art/fonts/build_briarhand.py` to regenerate the tracked `Briarhand-Regular.ttf` and `Briarhand-Bold.ttf`.

## In-game use

| Use | Resource | Treatment |
| --- | --- | --- |
| HUD body copy, dialogues, parchment buttons, descriptions and talents | `Briarhand-Regular.ttf` | Designed for readable compact text on parchment |
| Book/chapter headings, class names, combat numbers, world nameplates, curved map labels | `Briarhand-Bold.ttf` | Stronger, friendly storybook display weight |
| Unsupported glyphs and localization | Godot embedded fallback font | The original font's Latin coverage is supplemented at runtime |

`scripts/hud.gd` assigns both font variants through the shared HUD theme and explicit heading/label/button overrides. The same fonts reach the entire Skills/Talents screen, Field Journal plaques, tutorial windows, quest dialogs, parchment buttons, skill tooltips and most 3D text; `scripts/minimap.gd` and game combat callouts also use Briarhand.

**Accessibility:** Avoid undersizing labels and avoid light ink on cream parchment. This first implementation does not claim full international-script coverage; missing glyphs use the game fallback. The physical iOS/Android typography and long-text localization QA remain release gates.

## Visual proof

The screenshot below is from a real Godot Compatibility-renderer session after Briarhand was installed; it shows the level-40 skill and talent panel with the new storybook text rather than a mocked-up overlay.

![Briarhand in the actual Bellroot Skills and Talents screen](../../docs/images/briarhand_talent_ui.png)

## Validation

- Run `godot --headless --path . --script res://tools/briarhand_ui_smoke.gd` for font metadata, English glyph coverage and actual loaded title/body/button/skill UI checks.
- Run `godot --headless --path . --script res://tools/skills_talent_panel_smoke.gd` to verify all five classes' real SkillPanel and save/reload behavior.
- Visual proof: `godot --path . --script res://tools/skills_talent_ui_capture.gd`, and the existing title/HUD capture tools.

This typography integration is independent of the C07–C12 combat polish and M1–M25 release acceptance. Existing saves and ability IDs are not altered.
