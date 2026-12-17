# Bellroot agent brief

## Read first (every agent, every session)

1. **Main copy:** GitHub `NoizceEra/BellrootHD2D`, branch `main`. It is the live game at bellroot.fun. Work on a branch off `main` and open a pull request; nothing merges to `main` or deploys without the owner's yes.
2. **Story:** `docs/STORY_BIBLE.md`. Read it before writing dialogue, quests, journal or marketing text. Items marked PROPOSED are not canon yet.
3. **Scope and status:** `docs/BELLROOT_MASTER_GDD_ROADMAP.md`, then `docs/DECISIONS.md`.
4. **Feel and weight:** light, cozy, storybook. Don't stack more decoration on an area; see checklist C04.7 and C04.8.
5. **What to do next:** `docs/MILESTONE_CHECKLIST.md`. Take the first item whose needs are met; don't start work outside it without asking. Daily rhythm: `docs/WAVE_PLAN.md`.
5. **Lanes:** one agent per lane. Willowmere belongs to the Hermes lane. Check open pull requests before touching a file another branch is changing.

- Godot 4.7.2, GDScript, everything built in code. Design authority: latest owner decisions, `docs/BELLROOT_MASTER_GDD_ROADMAP.md` (active consolidated control document), and `docs/DECISIONS.md`. Preserve unresolved original Google Drive GDD canon until reconciled.
- Weather is fixed per region (`scripts/weather.gd`). The owner rejected player-switched bell weather; do not reintroduce it.
- Five callings are starting kits (`skills.gd` KITS); builds mix freely. Keep skill ids: "0".."5" own kit, "kit:n" learned. Murmurs are our own addition: the GDD does not define them.
- `scripts/scenery.gd` region dressing; keep roads and the camera line clear.
- `scripts/main.gd` map and atmosphere; `game.gd` story flags, items, crafting, save; `chorling.gd` companions; `data.gd` balance.
- MMO-style systems: `items.gd` (items, recipes, shops, NPCs, quests, inventory rules), `town.gd` (NPCs, loot, quests, trade), `windows.gd` (bag, talk, shop, craft, journal). Inventory is saved inside `game.flags`. Local campaign and persistent shared-world candidate modes are distinct.
- `tools/render_icons.py` item and skill icons, `tools/build_props.py` town props.
- Art: `tools/render_heroes.py`, `render_enemies.py`, `build_art.py`, `build_bellroot.py`, `build_scenery.py` (Blender headless); `tools/build_ui.sh` (ImageMagick UI frames).
- Run the selftest after changes; it must report 0 failures.
- `10-projects/games/frog-diorama` is the separate predecessor. Leave it as is.
- Maintain the active master GDD/roadmap and C01–C06 in docs/BELLROOT_MASTER_GDD_ROADMAP.md. Preserve detailed existing milestone ledgers and update their evidence; preserve historical evidence in Git and archive completed Obsidian notes. Never count an implementation slice as certified release.

## Cautions

- No `Engine.time_scale` hit-stop. It also slows the selftest's `wait()` timers and is wrong in shared-world play; hold the hit actor's pose instead. (Smokes that speed themselves up with `time_scale` are test-only.)
- Art comes from the Blender render scripts, not image-generation pipelines.
- MusicGen/AudioGen output is non-commercial (CC-BY-NC): never ship it. New audio needs a committed score script or a recorded licence; see `docs/underroot/AUDIO_WORKFLOW.md`. Audit 2026-12-15: all 116 audio files under `art/` trace to synthesis scripts in `tools/`, none to a music model. The AAC track in `web/*.mp4` and `marketing/week1/*.mp4` has no recorded source; confirm it before further promotion.
- Two Godot MCPs exist: the enabled `addons/godot_ai` plugin here and the separate `godot-mcp` in `studio-game-toolchain`. Never run both at once against this project.
- The web build uses the Compatibility renderer, which has no depth of field or volumetric fog (`scripts/web_dof.gd` fakes the depth blur with screen bands; retune `shaders/web_tilt_shift.gdshader` if the camera angle or FOV changes). Check visual changes there too: `godot --rendering-method gl_compatibility --path . -- --shot out.png` (not `--headless`).

## Art tools

- Blender is `D:\ai-studio\blender.exe` (5.2.1, not on PATH): `python tools/run_blender.py tools/render_enemies.py -- imp`. `BLENDER` overrides the path.
- `tools/build_ui.sh` needs ImageMagick 7 `magick` (PATH or `MAGICK`); it was not installed on the studio machine on 2026-12-15.
- Render acceptance gate, before committing new renders: `python tools/art_gate.py art/enemies/imp.png` compares with the committed sheet (size, alpha edges, scale, pivot, palette) and writes a 1:1 contact sheet to `build/art_gate/`. `--against DIR` for renders kept elsewhere. A pass is not owner art approval. Test: `python -m unittest discover -s tools -p test_art_gate.py` (needs Pillow).
