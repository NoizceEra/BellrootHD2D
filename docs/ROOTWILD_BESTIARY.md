# Rootwild: Field Bestiary I

| Creature | Habitat | Counterplay | Crafting loop |
| --- | --- | --- | --- |
| Lantern Snail | Reedmarsh | Withdraws behind a temporary shell shield. Step beyond the amber ring before the shell opens. | Lantern Amber + Mist Drop at a cauldron makes Lantern Broth, which clears slow and shields for 22% max HP. |
| Rimeback Hare | Glasswater Shore | Locks a small frost burst to where its target was standing. Keep moving or interrupt the tell. | Rime Tuft + Discord Shard at a forge makes the level-22 Rimeglass Loop (haste and ward). |
| Kitefin Ray | Galecrest Verge, Cloudgrove | Locks a narrow wind lane that applies slow. Sidestep the strip instead of running along it. | Kitefin Veil + Gale Feather at a forge makes the level-12 Gale-Thread Charm (cheaper skills and faster movement). |

Each creature has three homes. Common drops are guaranteed from these three families. The two ground regions use existing spawn slots and keep their elder encounters. Cloudgrove's older spawns remain. No new advancement, save version, or third-party assets are required.

## Asset pipeline

The original Blender builders emit the standard 8 directions × 15 frames, with distinct idle, movement, attack and hurt poses. Item art uses the existing Blender icon renderer. Regeneration, from the project root:

    blender -b --factory-startup -P tools/render_enemies.py -- lanternsnail rimehare cloudray
    blender -b --factory-startup -P tools/render_icons.py -- lantern_amber rime_quill kite_membrane lantern_broth rimeglass_loop gale_thread

## Verification

Set BELLROOT_QA_SAVE_ROOT to an existing scratch directory, then run:

    godot --headless --path . --fixed-fps 30 --script tools/rootwild_smoke.gd

Omit --headless to render an in-game model lineup. The test checks spawn locations, the attack trigger, evasions, interruption, status effects, loot, brewing, and smithing.
