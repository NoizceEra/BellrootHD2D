# Bellroot Icon Style v2 — Storybook Emblems
**Status:** PROPOSED art direction; approval batch not yet installed. **Updated:** 2026-12-07. **Base:** unified `main` (`9581843` at authoring).

## Why this pass exists
The original 220 glyph-based skill icons are readable but insufficiently expressive; Batch 01's 50 richly illustrated icons look excellent at full size, yet contain scene composition, intricate highlights and a frame complexity beyond Bellroot's comparatively simple HD-2D sprites. We need **graphic, legible emblems**: glyph clarity plus one piece of characterful fantasy illustration. The imported 50 stay in-game until the owner approves replacements.

## Visual contract
1. **One clear subject** (bell / arrow / blade / hammer / hook) occupying 60–76% of the icon; a **single secondary action cue** (ring, petal, crack, trail or frost gust). No landscapes, characters, scenery, mini-compositions, or competing foreground elements.
2. **Strong silhouette at 32 pixels.** Thumbnail test at 24, 32, 40 and 64px; user must identify the action before reading the label.
3. **Color budget:** per icon 1 dark background, 1 calling identity hue, 1 action highlight, 1 neutral metal/parchment; a few tone ramps are allowed, but target 10–16 distinct perceived color groups. No gradients sprayed across the tile, photorealism or high-frequency noise.
4. **Highlight and depth budget:** three value bands for the subject (dark/mid/light), single focal sparkle or impact, maximum one shadow and one bright rim; no full-scene dramatic lighting.
5. **Line discipline:** 1–3 actual-pixel outline where appropriate; rounded, handmade pixel silhouettes, no smoothed antialiasing / tiny subpixel filigree. Scale with nearest-neighbor.
6. **Ornament:** only tiny shared upper corner accents or a compact double-line brass/wood outline; avoid ornate illustrated gold picture frames inside the texture because the HUD itself already supplies slot borders.
7. **Silhouette family identity:** Bellstaff bell/radiant circle + butter-yellow/leaf-green; Bow arrow/leaf shape + verdant green; Blades diagonal pair/slash + plum/violet; Hammer mass/block/sunder + ember-ochre; Windhook curved hook/cyclone + teal/ice-blue. These identities should remain legible with color de-emphasized.
8. **Gameplay semantics:** attack visually points outward; shield has enclosing contour; heal reads open/blooming; mobility has directional trail; area effects use radiating ring; control/pull shows inward arc. Respect the actual ability's mechanics.
9. **Canvas and export:** 64×64 RGBA PNG masters for gameplay, optional 128×128 nearest-neighbor preview only. Target opaque matte background or clean alpha per UI fit; do not leave transparent noise. **No text, ID numbers, rank pips or ability names baked into icons.**
10. **Shared language:** same background strength, border weight, subject scale, edge contrast and lighting across all 220; the icon is one unit inside the existing Storybook HUD, not an independent poster.

## Explicit anti-patterns
- Current Batch 01: dramatic miniature paintings with several special-effect focal points or character silhouettes, too much jewelry in the frame.
- Original glyph pack: same generic base glyph with different numbers/ornament, insufficient instant identification.
- Generic UI emoji, gradients, ornate bevel, tiny in-icon lettering, near-identical art for unrelated mechanics.

## Approval and implementation gate
A ten-icon **concept study** was generated, converted into ten 64×64 PNG candidates, and staged in the repository under `docs/images/icon_style_v2_candidates/`. See the [candidate list](ICON_STYLE_V2_APPROVAL_BATCH.md) and [three-way comparison](images/icon_v2_three_way_comparison.png). This is visual exploration: **no v2 candidate is installed in `art/storybook/` or used by the game**. Compare side-by-side with original procedural and Batch 01 illuminated icons in the real Skills/HUD at 64/40/32px. Record owner verdict (accept/revise/reject) and rank semantic legibility, class consistency, silhouette, style match and accessibility, each 1–5. Any candidate scoring below 4 for silhouette/semantic accuracy needs rework. Obtain owner approval before replacing original game texture paths.

Upon acceptance, store **individual verified icon PNGs** in the repository with stable `icon_skill_<calling>_<id>.png` IDs, update the manifest and generator protection, run `tools/illustrated_icon_smoke.gd`, `tools/skill_identity_mobile_smoke.gd`, full native selftest, web export, real browser and mobile QA. Preserve saves and progression. Hand-painted art should **not** be redrawn procedurally when the generator runs.

## Status vocabulary
- **Integrated baseline:** 50 richly illustrated + 170 procedural assets, 220 unique icons; tested, merged to `main`.
- **Style v2 concept:** ten individual review-only 64×64 PNGs and three-way comparison committed to `main`; owner art approval pending. No game runtime replacement.
- **Rollout:** 0/220 Style v2 replacements approved or shipped. Do not mark otherwise.
