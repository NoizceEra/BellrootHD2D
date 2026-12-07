# Bellroot Briarhand

Original storybook display lettering made for Bellroot. Broad-nib strokes, gently uneven crossbars, and leaf-shaped finials are built into the outlines. This is an actual TrueType font, not a title image or a modification of another font.

- Storybook uses it on the title screen, larger menu/section headings, chapter and location banners, and floating combat feedback.
- Small labels, dialogue, stats, and buttons keep the existing text faces. Classic uses the existing display and combat fonts, and the combat-numbers setting still applies.
- The first release covers A–Z, a–z, tabular 0–9, and common punctuation. Unsupported characters fall back to the existing heading face in-game. It is not a full localization font.
- The editable source is `tools/draw_briarhand.py`. Run with Python, fontTools and Shapely to rebuild `art/fonts/BellrootBriarhand.ttf`. These packages are authoring dependencies only.
- To verify in Godot, set `BELLROOT_QA_SAVE_ROOT` to a scratch directory and run `godot --path . --script tools/briarhand_visual_capture.gd` with a graphical renderer.
