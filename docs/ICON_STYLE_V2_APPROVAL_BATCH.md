# Icon Style v2 — Ten-Ability Approval Batch
**Status:** OWNER APPROVED. All ten 64×64 PNGs are now assigned to their exact named abilities in the runtime. [Implementation and tests](ICON_STYLE_V2_IMPLEMENTATION.md). Date: 2026-12-07.

This sample intentionally covers ten distinct semantic shapes with **two per calling**: a signature attack/control and a support or elemental counterpart. The sample art is a directional concept, not a final export-quality set.

| Sheet slot | Calling | Stable skill ID | Actual skill name | Gameplay identity | Emblem to approve |
|---|---|---:|---|---|---|
| 1, top left | Bellstaff | 0 | Chime Strike | damage bolt | single gold handbell + two resonance strokes |
| 2, top second | Bellstaff | 1 | Mending Peal | healing | open four-petal bloom + one warm center |
| 3, top third | Bow | 0 | Ricochet Shot | chain projectile | lone diagonal arrow + green turning arc |
| 4, top fourth | Bow | 4 | Sleet Arrow | frost projectile | single blue-tipped arrow + one snowflake |
| 5, top fifth | Blades | 0 | Twin Clap | melee strike | clean crossed violet short blades |
| 6, bottom left | Blades | 2 | Thunder Rush | charge | white-violet bolt over one motion trail |
| 7, bottom second | Hammer | 1 | Shockwave | radial ground attack | one stone hammer + single fracture fan |
| 8, bottom third | Hammer | 3 | Bulwark | defense | compact shield + one simple leaf rune |
| 9, bottom fourth | Windhook | 0 | Hook Lash | striking hook | curved silver hook + swept turquoise arc |
| 10, bottom fifth | Windhook | 5 | Frost Cyclone | area frost | one curling ice gust + small snowflake |

The [three-way comparison board](images/icon_v2_three_way_comparison.png) shows the original procedural, currently live detailed, and proposed simplified V2 visuals side by side. It was generated from the historical Git textures and ten review-only PNGs (builder and staging copies removed 2026-12-21; the board itself remains). The ten candidate sources are **now active game art** for their named abilities; the historic side-by-side comparison remains a reference. They were cropped from one AI-generated concept sheet and resized to 64×64, not ten independently commissioned paintings.

## Comparison rubric (five-point scales)
Evaluate every candidate next to the same ability's two current assets, using actual `art/storybook/icon_skill_<calling>_<id>.png` and `docs/images/illustrated_skill_icons_50_preview.png`:

- **Instant meaning (5):** action immediately distinguishable with no label at 32–40px.
- **Bellroot fit (5):** visual complexity comparable to Frog/Toad sprites and Briarhand/Storybook HUD.
- **Five-calling family fit (5):** hue and silhouette consistent without interchangeable art.
- **Icon craft (5):** cohesive stroke, border, shape, highlight and legibility in 64px.
- **Small-screen clarity (5):** works in touch buttons, hotbar disabled state and keyboard focus.

Approval needs 4/5 or higher on semantic meaning, Bellroot fit, and small-screen clarity for all ten. Keep all 50 live illustrated assets intact until explicitly approved. Rejecting or revising a concept costs no gameplay change.

## Next action when approved
Generate or finalize original **individual** 64px RGBA textures for these ten named skills, store the source manifest and pixel digests, preview against the game UI, verify all 220 resources and their stable IDs, then expand by batches of 10–20 only after explicit visual approval. Do not use procedural geometry to simulate approved illustrated asset creation.
