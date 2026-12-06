# Bellroot — Owl Peoples | Original NPC Art Pack v1

**Status:** Art-only production package / proposal, not official NPC characters or a playable origin.
**Authored:** 2026-12-06, directly in the Bellroot repository with Blender 4.5.14 and the existing `render_heroes.py` renderer.
**Owners' species constraint:** Frog/toad Bellkeepers playable only; turtles currently NPCs. Owl civilization and names require future lore approval.

## Style matching / assets inspected
- `tools/render_heroes.py` establishes Blender cel-shaded orthographic rendering, a one-pixel dark silhouette, 80×80 sprite frames, 15 animation columns and eight directions. Frog sheets use actual rotated rigs.
- `tools/render_reedmarsh_npcs.py` uses Orra and Hesh's 48×48 portraits with six stationary NPC sheet variants. Turtle sheets mirror and sway a portrait instead of true 3D turnarounds.
- This owl pack builds *original Blender geometry*, not recolored frogs or third-party stock sprites, and reuses the frog rig camera, toon materials, orthographic projection and outline treatment.

## Original visual concepts
1. **Archivist Owl** — stocky russet and cream head, dark curved wing-shoulders, amber eyes, teal workwear, bronze quill/book, long silhouette-preserving ear tufts. This is an unnamed cultural role study, not a universal scholarly caste.
2. **Wayfinder Owl** — muted snow-gray and blue plumage, pale facial discs, cyan irises, purple traveling robes, satchel and compass. Offers a distinct palette and equipment outline.

Both support **work, rain, and festival** clothing variants. Rain adds a heavier cape/cowl. Festival adds bright sash and brass pin. No variant affects game stats. Both variants are optional NPC wardrobe assets, and not promises of class-locked species behavior.

## Asset layout
- `art/heroes/owl_archivist.png` and `owl_wayfinder.png`: work variants, 1200×640 RGBA (8×15 true rig perspectives/poses).
- `art/heroes/owl_{archivist,wayfinder}_{rain,festival}.png`: additional apparel variants in the same sheet format.
- `art/owls/owl_{archivist,wayfinder}[_rain|_festival]_portrait.png`: 48×48 RGBA closeups, aligned to the turtle portrait dimensions.
- `art/owls/owl_{archivist,wayfinder}_turnaround.png`: four cardinal 80×80 views for art review.
- `art/owls/owl_species_review.png`: comparison of full four-direction designs.
- `art/owls/owl_wardrobe_review.png`: six-look clothing comparison.

## Reproducible workflow
```powershell
& 'D:/tools/blender-4.5.14-windows-x64/blender.exe' -b --factory-startup -P tools/render_owl_npcs.py -- --preview
& 'D:/tools/blender-4.5.14-windows-x64/blender.exe' -b --factory-startup -P tools/render_owl_npcs.py -- --full
python tools/build_owl_previews.py
python tools/build_owl_variant_previews.py
python tools/validate_species_sheet.py art/heroes/owl_archivist.png art/heroes/owl_wayfinder.png art/heroes/owl_archivist_rain.png art/heroes/owl_wayfinder_rain.png art/heroes/owl_archivist_festival.png art/heroes/owl_wayfinder_festival.png
```

## Refined owl art (R2)
The R2 pass improves owl facial discs, feather and beak shapes, work/rain/festival silhouettes, props and idle blink, and regenerates all six hero sheets and portraits. Review [before/after and source-art QA report](OWL_R2_BUILD_REPORT.md). Owl NPCs remain unspawned and unapproved.

## Future implementation acceptance
- Present these sheets for owner visual approval and choose **characters**, roles, regional homes and differing testimonies separately from the art pack.
- For stationary NPCs, reuse normal `Hero.portrait`, `Hero.sheet_frame` and the 80×80 billboard rendering contract. No race selector or playable owl handling.
- Test game import, in-world placement, nameplates and storybook dialogue at 1280×720, 926×428 and mobile WebGL before wiring any NPCs.
- These models have independent turnarounds and animated poses but no engineered owl-specific combat rig/individually hand-retouched animation. Do not claim production-ready playable owl races or world NPCs based on art alone.
