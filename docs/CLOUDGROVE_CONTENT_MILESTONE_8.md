# Cloudgrove Content Milestone 8 — Residents, Regional Quests and Gathering

Built onto the original **single-player Cloudgrove** region, including the sky islands and enterable buildings of Milestone 7. The optional online training-cell chat system is not changed.

## Five new named inhabitants

- **Luma**, Cloud Gardener at Dewdrift Nursery, tells of seeds drifting away from the roots.
- **Finch**, Kitewright at Kitefen Terraces, repairs kites and debates the meaning of sky tethers.
- **Mira**, Archivist at Driftglass Quay, studies the routes and exchanges of the old branch.
- **Bellin**, Bell-Tuner near Cloudbell Overlook, hears two voices in the same chime.
- **Aster**, Sky Cartographer beside Zephyr Observatory, wonders about a missing year.

They use the existing frog NPC animation, conversation, quest-marker and proximity interaction systems.

## Five new Cloudgrove quests

- **Seeds That Learned to Fly** (Luma): bring two Dewdrift Seeds found in the Conservatory.
- **A Stitch Across the Sky** (Finch): bring two Kitefen Silk spools from the Atelier.
- **The Routes We Forgot** (Mira): bring two Driftglass Fragments from the Archive.
- **The Bell With Two Voices** (Bellin): after Quiet the Chimes, defeat four sky Wisps.
- **The Missing Year's Wind** (Aster): after Clear the Skyway, defeat four sky bats.

All five use the established quest system for acceptance, quest tracking, hand-in, experience, Chimes and Cloudgrove standing. Their narratives preserve disagreement about whether the branch's drift was a loss or a chosen freedom.

## Gathering and crafting

Three existing enterable rooms now have two glowing **one-time discovery caches** apiece. Press E close to the cache to collect one unit. The existing save-file `flags.chests` array records each pickup, preventing duplication across saves and reloads without adding a save schema.

Three new material IDs use existing inventory/icon art: Dewdrift Seed, Kitefen Silk and Driftglass Fragment. The three material-gathering quests together consume two of each.

To prevent irreversible resource scarcity, the forge/cauldron includes **repeatable refinements** that convert ordinary feather/mist/shard drops into each Cloudgrove material. Two optional equipment recipes use these materials to craft existing Tide Charm and Silverpeal Pendant gear.

## Validation

- `tools/cloudgrove_content_smoke.gd`: six unique cache pickups saved once, three repeatable material refinements, and five quest/NPC mappings.
- Full Godot regression includes Cloudgrove navigation to all five new NPCs and original/new doors, plus quest and cache registration.
- Manual camera and player interaction QA remains valuable before merge, particularly cache visibility and character positioning.

## Release boundary

This is authored single-player region content. The new quests and personal gathering discoveries are **not** server-synchronized among online players. No public chat/account moderation, server persistence, main-branch merge or Render deployment was performed.
