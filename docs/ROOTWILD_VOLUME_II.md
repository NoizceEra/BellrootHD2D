# Rootwild II: The Far Reaches

| Creature | Habitat | Counterplay | Crafting |
| --- | --- | --- | --- |
| Kilnback Salamander | Emberdeep | Its back plates glow before it locks a fan of fire. Move around the cone. | Kiln Pepper + Ember Pith → Kilnwake Draught. Clears burn and restores 70% resource. |
| Starspool Spider | Starfall Heights | The web lands in a ring. The close centre is safe from the web itself, but not from basic attacks. | Starspool Silk + Gale Feather + Discord Shard → level-34 Starweft Treads. Move faster and recharge skills faster. |
| Hushbloom Mimic | The Silent Root | Two locked pollen pockets briefly break armour. Step sideways instead of backing into the second circle. | Hush Pollen + Mist Drop + Discord Shard → level-42 Hushbloom Mantle. Resistance and cheaper skills instead of extra health. |

Three spawns per species replace repeat encounters, leaving the existing elder fights intact. All three species guarantee their regional reagent. These are gear sidegrades and a consumable, not a new equipment tier.

The six Rootwild fights share the same rooted tell and interruption lifecycle. Volume II adds a fan, an annulus with a true safe centre, and two separate impact pockets. The visible ground footprint and actual hit check use the same fixed angle, centre and sizes.

## Regeneration and checks

    blender -b --factory-startup -P tools/render_enemies.py -- kilnback starspool hushbloom
    blender -b --factory-startup -P tools/render_icons.py -- kiln_pepper star_silk hush_pollen kilnwake starweft_treads hushbloom_mantle

The shared Rootwild smoke test exercises all six creatures, damage, dodges, interruption, recipes, consumables and salvage. See ROOTWILD_BESTIARY.md for the command.
