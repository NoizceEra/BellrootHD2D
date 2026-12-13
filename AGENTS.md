# Bellroot agent brief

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
