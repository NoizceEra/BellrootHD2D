# Species R1: fox, mouse, salamander, beetle

Status: **art-only**. Per `SPECIES_ART_APPROVAL_GATE.md`, none of these is registered as an NPC, spawned, or given dialogue until the owner approves the art.

| Species | Name | Silhouette cue | Carried tool |
| --- | --- | --- | --- |
| Fox | Rowan | tall pointed ears, fluffy white-tipped tail, cheek ruffs, teal scarf | rolled map, satchel |
| Mouse | Tuck | huge round ears, long curling tail, goggles on forehead | wrench, tool apron |
| Salamander | Marl | axolotl-style: wide head, feathery coral gills, pink body, leaf tunic | lantern pole |
| Beetle | Brindle | round head, glowing antenna tips, mint wing-cases with spots | trowel, harness |

## Style (revised)
Chibi storybook proportions: head about as wide as the whole body, short stubby limbs, large glossy eyes with two highlights, blush cheeks, a small smile, pastel colours and a glowing accent on each (star charm, goggle lens, lantern, antenna tips).

## Outfits
Each species renders twice: a **dressed** sheet (`<species>_<name>.png`, starter outfit and tool) and a **base** sheet (`<species>_<name>_base.png`, bare body) so clothes can be layered on the base later. 

## Modular outfit and hat layers
Every species has a body layer, **three outfits, three hats and three carried tools**, each its own 15 x 8 x 80 px sheet in `art/species/layers/`. Nine outfit and hat mixes per species (36 looks) times three tools.

| Species | Outfits | Hats | Tools |
| --- | --- | --- | --- |
| Fox Rowan | courier, woodland, festival | feathered cap, flower wreath, star circlet | wand, short sword, shepherd's crook |
| Mouse Tuck | tinker, baker, squire | goggles, toque, acorn helm | wrench, needle sword, mallet |
| Salamander Marl | leaf, star robe, shell coat | lily pad, pearl tiara, mushroom cap | lantern pole, trident, reed flute |
| Beetle Brindle | gardener, knight, herald | straw hat, steel helm, petal bonnet | trowel, spear, buckler |

- `tools/render_species_layers.py` renders each garment with the bare body as a *holdout*, so a cape still hides behind the tail and a sleeve still sits behind an arm, but only the garment's own pixels are written.
- Stack order is body, outfit, hat. `tools/build_species_looks.py` composites and outlines once, writes the three default looks per species (`art/heroes/<species>_<name>_<outfit>_<hat>_<tool>.png`) and `art/species/species_variants_review.png`.
- Tools hang off an arm pivot, tilted outward so the big head does not hide them, and swing with the attack frames. A tool on the far side of the body is legitimately hidden from some angles.
- Layers have no outline of their own; the outline is added after compositing.
- `tools/test_species_layers.py` checks every layer in all 8 directions, that variants differ, and that all 36 mixes are distinct.
- Sheet rows: row 0 faces the camera and rows turn through the 8 directions.

## In the engine
- `scripts/species_look.gd` composes a dressed sprite from the layers. Id format: `species:<species>.<outfit>.<hat>.<tool>`, with `none` for an empty slot (for example `species:fox.courier.cap.wand`).
- `Hero.sheet_frame()` and `Hero.portrait()` accept those ids, so any code that draws a hero or NPC sheet can draw a species.
- `-- --shot x.png --species-preview` drops the four species, two kits each, into the village square as plain sprites. They are not NPCs.
- The selftest checks that all 12 default looks and the bare bodies draw and differ, that bad ids draw nothing, and that no species is in `Items.NPCS`.

## Pipeline
- `tools/render_species_r1.py` builds real Blender rigs from the same helpers as the frog heroes and turtles, and renders the 15 x 8 x 80 px sheet to `art/heroes/<species>_<name>.png`.
- Tail, gills, antennae and wing-cases are separate pivots that sway with the idle, walk and attack frames.
- `tools/build_species_r1_previews.py` writes the 48 px portraits, turnarounds and `art/species/species_r1_review.png`.
- `tools/test_species_r1.py` checks transparency, animated walk, attack and idle in all eight directions, no sprite touching the cell edge, four distinct figures, and that no NPC was registered.
- Names avoid existing NPCs (a frog clerk Sorrel exists, so the fox is Rowan).

## Not done
- Not wired into the wardrobe, shops, the player's character, or any NPC. Species need the approval gate and lore before they appear in the world.
- No browser or phone check, and no lite-mode cost measurement for the extra frame composition.
- Species sprites are not yet checked in the dungeon or night lighting.
- Anatomy and silhouette still need the owner's review; the salamander gills and beetle wing-case read least clearly.
