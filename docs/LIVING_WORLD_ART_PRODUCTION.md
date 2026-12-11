# Living World art production ? first asset batch

2026-12-10 | branch living-world/spec-dec10 | parent dd4a94c.
48 actual generated source assets (30 PNG, 11 GLB, 7 WAV), all loaded in isolated Godot 4.7.2 project. Art-only, not runtime integration or lore approval. Three UI layouts (noticeboard, collection journal, marketplace) remain planned; their behavior depends on the corresponding gameplay implementation.

## Art direction and provenance
- Original procedural geometry, no downloaded or third-party image references. Used installed UPBGE Blender 5.0.1 at D:/ai-studio/upbge-0.50-windows-x64/blender.exe with Bellroot render_heroes.py toon shading, render_enemies.py pose contract, render_chorling_renewal.py 8-up frame strategy, build_art.py prop helpers and Pillow-based icon pipeline.
- Bosses: mossbound_colossus, skyglass_roc, hollow_toll. Three 2880x1536 sheets, 192px cells. Two companion variations on the original Mossbell/Lilychime rigs, 1440x768 sheets, 96px cells. Eight directional rows and 15 animation columns (idle 0?3, walk 4?9, attack 10?13, hurt 14). Roc wing flaps use existing pose contract; dedicated flight/landing/phase-specific combat animation, hitboxes, balance and in-game scale remain to implement. No lore IDs or new gameplay rewards registered.
- Faction portraits are proposed looks derived from existing lamplighter/tinker/hermit frog sprites, not new independent NPC character rigs. Boss portraits are nearest-neighbor crops of the actual new sprites. Icon names are art identifiers only.
- Settlement kits are cumulative three visual stages, then caravan, four seasonal banner variants, three optional shrine/landmark props. Placement and collision/road/camera acceptance still required. GLB re-import reports 128?1724 triangles per model; props contain intended overlapping/intersecting primitive assemblies, not a single watertight manufacturing mesh. Separate audio cues and three mathematically periodic synth loops, 22.05kHz mono PCM; gameplay timing, mix, looping settings and accessibility not yet verified.
- VFX are three 8-frame alpha textures: root sweep, armor opening and resonance ring; actual timing/size/readability during combat still to test.
- Source and generators: art/living_world/, tools/render_living_world.py, build_living_world_props.py, build_living_world_icons.py, review_living_world_props.py, audit_living_world_art.py, living_world_asset_import_smoke.gd. New source directory excluded from core Web export until runtime integration and package budget verification. No old asset replacement, no production or live data changes.

## QA and actual visual evidence
- All 600 creature frames have binary alpha, nonempty contents, clear cell margins, at least three distinct attack frames per direction; 112?120 unique frames per sheet. Fixed one Roc hurt-pose margin and degenerate beveled prop triangles; rerendered/reimported. A legacy helper imported with side effects regenerated old props in the isolated worktree; restored those exact baseline files and switched to definitions-only helper loading. Nonfatal UPBGE add-on registration warning handled without accepting a failed render.
- Eleven GLB reimports validated finite vertices, nonzero triangle areas, assigned materials, bounds and triangle count; 11 three-quarter previews visually reviewed. Full topology, in-game collision, lighting and low-spec frame-time acceptance deferred.
- Reviewed creature, model, icon and portrait contact sheets. Godot 4.7.2 isolated import and resource-load test passed 30 PNG / 11 GLB instantiated with meshes / 7 WAV; corrected initial QA-script type inference error. No full game or browser export certification from this art-only test.
- [Creature frames](images/living-world-creature-review.png) ? [Models](images/living-world-model-review.png) ? [Icons](images/living-world-icon-review.png) ? [Portraits](images/living-world-portrait-review.png)
- Machine-readable QA and per-file SHA256/byte counts: LIVING_WORLD_ART_MANIFEST.json. Backlog maps each completed art-production unit to actual paths; status generated_verified_import does not mean gameplay acceptance.

## Reproduce
From isolated repository root:
```powershell
$b='D:\ai-studio\upbge-0.50-windows-x64\blender.exe'
& $b -b --factory-startup --python-exit-code 1 -P tools/render_living_world.py -- art/living_world/sprites
& $b -b --factory-startup --python-exit-code 1 -P tools/build_living_world_props.py -- art/living_world/models
& 'C:\Python314\python.exe' tools/build_living_world_icons.py
& $b -b --factory-startup --python-exit-code 1 -P tools/review_living_world_props.py -- art/living_world/models build/qa/living-world-art/model-previews
& 'C:\Python314\python.exe' tools/audit_living_world_art.py
```
Run the import smoke in a disposable Godot project containing a copy of art/living_world after --headless --editor --import; use --headless --script res://smoke.gd with a copy of tools/living_world_asset_import_smoke.gd. Keep QA artifacts out of shipping package. Full gameplay integration requires new capability flags, real server authority, physical device and release gates from the expansion spec.
