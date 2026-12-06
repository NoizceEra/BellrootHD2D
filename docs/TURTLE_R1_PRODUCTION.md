# TURTLE-R1 — Production Turtle Sprite Sheets (Reedmarsh)

Status: Original Blender art complete, **art-only staging**. Bracken/Talla NPC registration intentionally withdrawn pending species approval and native Godot QA.
Assets: art/heroes/turtle_bracken.png, art/heroes/turtle_talla.png
Technical source: tools/render_turtle_r1.py (uses render_heroes.py).
Comparison: art/turtles/turtle_r1_model_review.png

## Goal
Replace conceptual image-only turtle direction with genuine 3D Blender character rigs rendered as crunchy Bellroot gameplay pixels, matching the frog and refined-owl animation contract. Reuse the established Godot codepath for NPC billboards and preserve existing Orra and Hesh.

## Art and gameplay contracts
- Models: Bracken (olive turtle Tide Archivist, purple cap, spectacles, open folio, segmented amber shell), Talla (jade turtle Boardwalk Mender, orange cap, work apron, wrench, green segmented shell).
- 80×80 pixel frame with 1px outline, toon shading via the unchanged frog renderer.
- One 1200×640 RGBA sheet per turtle, 8 distinct world-facing directions, 15 frames per direction (idle 4, walk 6, action 4, hurt 1).
- Fully physical 3D shell/body/props: rear and side angles rotate real meshes rather than mirroring a portrait.
- Two 48×48 transparent character portraits for possible dialogue use.
- Bracken/Talla are NOT registered or spawned until art approval. Existing Orra/Hesh remain registered; their crossing narrative stays unchanged.
- Neither turtle is playable, equipped by the player, added to party, or used to unlock a new race.

## Reproduction
From repository root:
\`\`\`powershell
& 'D:/tools/blender-4.5.14-windows-x64/blender.exe' -b --factory-startup -P tools/render_turtle_r1.py -- --preview
& 'D:/tools/blender-4.5.14-windows-x64/blender.exe' -b --factory-startup -P tools/render_turtle_r1.py -- --full
python tools/build_turtle_r1_previews.py
python tools/test_turtle_r1.py
python tools/validate_species_sheet.py art/heroes/turtle_bracken.png art/heroes/turtle_talla.png
\`\`\`

## Acceptance
1. Blended previews show recognizably different front/profile/back shell and props.
2. Sheets have all 240 populated cells; 80px gameplay rendering without image-generation collage.
3. Nonidentical directional alpha silhouettes and animated walk/idle frames.
4. Both 48px portraits have nonempty alpha.
5. Frog, owl and existing Orra/Hesh assets remain unchanged.
6. New NPCs must remain unregistered until approval; Orra/Hesh sheets and NPC entries stay intact.
7. Native Godot import/render and web/mobile testing are still required before claiming a verified live encounter.

## Follow-up
Improve eye expression readability at native scale, add sculpted shell scute variation and grounded stepping; then consider true weather/festival outfit variants or extra turtle archetypes (guardian, village elder). Those are not part of this R1 two-NPC release.
