# Rootwild III: The Waking Tree

| Creature | Habitat | Counterplay | Crafting |
| --- | --- | --- | --- |
| Pealbud | Orchard Boughs | A bud found a lost bell and grew around it. Its ringing cross leaves the diagonals safe. | Pealpetal → Budbell Tea. Restores 28% health and 26% of the player’s resource. |
| Rainwick Sprout | Weeping Roots | An unfurling leaf channels a rain-light into two lanes. Step into the dry seam or beyond both lanes. | Rainwick Thread + Rootbark → level-3 Rainwick Wrap, a health/ward sidegrade. |
| Echo Burl | Fogwood | Old wood carrying a trapped voice. Its split antlers send a wave that breaks armour, leaving a safe pocket directly behind it. | Echo Knot + Mist Drop → level-5 Whisper Bell, a haste and skill-cost sidegrade. |

Each species has three clear, region-checked homes and a guaranteed reagent. All previous monsters and their spawns remain intact. Volume III spreads encounter telegraphs into the earlier progression rather than front-loading difficulty in the village. The new attack hit tests share geometry with their warnings.

## Original art and checks

    blender -b --factory-startup -P tools/render_enemies.py -- pealbud rainwick echoburl
    blender -b --factory-startup -P tools/render_icons.py -- pealpetal wickthread echo_knot budbell_tea rainwick_wrap whisper_bell

The shared Rootwild smoke test now exercises all nine species and the three new safe areas, regional homes, loot and recipes. See ROOTWILD_BESTIARY.md for the command.
