# Species R1: fox, mouse, salamander, beetle

Status: **art-only**. Per `SPECIES_ART_APPROVAL_GATE.md`, none of these is registered as an NPC, spawned, or given dialogue until the owner approves the art.

| Species | Name | Silhouette cue | Carried tool |
| --- | --- | --- | --- |
| Fox | Rowan | tall pointed ears, long white-tipped tail, teal scarf | rolled map, satchel |
| Mouse | Tuck | huge round ears, long curling tail, goggles on forehead | wrench, tool apron |
| Salamander | Marl | broad flat head, side eyes, external gills, spotted back, long tail | lantern pole |
| Beetle | Brindle | glossy split wing-cases, club antennae, mandibles | trowel, harness |

## Pipeline
- `tools/render_species_r1.py` builds real Blender rigs from the same helpers as the frog heroes and turtles, and renders the 15 x 8 x 80 px sheet to `art/heroes/<species>_<name>.png`.
- Tail, gills, antennae and wing-cases are separate pivots that sway with the idle, walk and attack frames.
- `tools/build_species_r1_previews.py` writes the 48 px portraits, turnarounds and `art/species/species_r1_review.png`.
- `tools/test_species_r1.py` checks transparency, animated walk, attack and idle in all eight directions, no sprite touching the cell edge, four distinct figures, and that no NPC was registered.
- Names avoid existing NPCs (a frog clerk Sorrel exists, so the fox is Rowan).

## Not done
- No in-engine preview, no work/rain/festival outfit variants, no wardrobe layers (the frog hero's modular system is not reused), no browser or phone check.
- Anatomy and silhouette still need the owner's review; the salamander gills and beetle wing-case read least clearly.
