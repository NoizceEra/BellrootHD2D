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
Each species renders twice: a **dressed** sheet (`<species>_<name>.png`, starter outfit and tool) and a **base** sheet (`<species>_<name>_base.png`, bare body) so clothes can be layered on the base later. A modular outfit system like the frogs' is not built yet.

## Pipeline
- `tools/render_species_r1.py` builds real Blender rigs from the same helpers as the frog heroes and turtles, and renders the 15 x 8 x 80 px sheet to `art/heroes/<species>_<name>.png`.
- Tail, gills, antennae and wing-cases are separate pivots that sway with the idle, walk and attack frames.
- `tools/build_species_r1_previews.py` writes the 48 px portraits, turnarounds and `art/species/species_r1_review.png`.
- `tools/test_species_r1.py` checks transparency, animated walk, attack and idle in all eight directions, no sprite touching the cell edge, four distinct figures, and that no NPC was registered.
- Names avoid existing NPCs (a frog clerk Sorrel exists, so the fox is Rowan).

## Not done
- No in-engine preview, no work/rain/festival outfit variants, no wardrobe layers (the frog hero's modular system is not reused), no browser or phone check.
- Anatomy and silhouette still need the owner's review; the salamander gills and beetle wing-case read least clearly.
