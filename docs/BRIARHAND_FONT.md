# Bellroot Briarhand

Original storybook display lettering made for Bellroot. Broad-nib strokes, gently uneven crossbars, and leaf-shaped finials are built into the outlines. This is an actual TrueType font, not a title image or a modification of another font.

- Storybook uses it on the title screen, larger menu/section headings, and chapter and location banners.
- Small labels, dialogue, stats, and buttons keep the existing text faces. Classic uses its original display and combat fonts, and the combat-numbers setting still applies.
- The first release covers A–Z, a–z, tabular 0–9, and common punctuation. Unsupported characters fall back to the existing heading face in-game. It is not a full localization font.
- The editable source is `tools/draw_briarhand.py`. Run with Python, fontTools and Shapely to rebuild `art/fonts/BellrootBriarhand.ttf`. These packages are authoring dependencies only.
- To verify in Godot, set `BELLROOT_QA_SAVE_ROOT` to a scratch directory and run `godot --path . --script tools/briarhand_visual_capture.gd` with a graphical renderer.

## Bellstrike combat type

Storybook uses Bellstrike for floating hits, heals, dodges and other combat callouts. Rounded, forward-leaning lettering, tabular numerals, and a dark outline keep the text legible over spell effects. Critical and shatter callouts get a brief scale accent. No assets from Ragnarok Online are bundled.

Rebuild the original font with python tools/draw_bellstrike.py using the same authoring dependencies as Briarhand. The visual script checks both faces, the Classic skin, and the combat numbers toggle.
