# Bellroot agent brief

- Godot 4.7.2, GDScript, everything built in code. Design authority: `Bellroot_Master_GDD` (Google Drive) plus `docs/DECISIONS.md`, which wins where they differ.
- Weather is fixed per region (`scripts/weather.gd`). The owner rejected player-switched bell weather; do not reintroduce it.
- Five callings are starting kits (`skills.gd` KITS); builds mix freely. Keep skill ids: "0".."5" own kit, "kit:n" learned. Murmurs are our own addition: the GDD does not define them.
- `scripts/scenery.gd` region dressing; keep roads and the camera line clear.
- `scripts/main.gd` map and atmosphere; `game.gd` story flags, items, crafting, save; `chorling.gd` companions; `data.gd` balance.
- MMO-style systems: `items.gd` (items, recipes, shops, NPCs, quests, inventory rules), `town.gd` (NPCs, loot, quests, trade), `windows.gd` (bag, talk, shop, craft, journal). Inventory is saved inside `game.flags`. Still single-player.
- `tools/render_icons.py` item and skill icons, `tools/build_props.py` town props.
- Art: `tools/render_heroes.py`, `render_enemies.py`, `build_art.py`, `build_bellroot.py`, `build_scenery.py` (Blender headless); `tools/build_ui.sh` (ImageMagick UI frames).
- Run the selftest after changes; it must report 0 failures.
- `10-projects/games/frog-diorama` is the separate predecessor. Leave it as is.
- Maintain the active Renaissance closure ledger in docs/RENAISSANCE_ROADMAP.md. Prefer updating it over creating a new per-wave report; preserve historical evidence in Git and archive completed Obsidian notes. Never count an implementation slice as certified release.
