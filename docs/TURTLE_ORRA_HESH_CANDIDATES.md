# Bellroot — Orra and Hesh Turtle Remake Candidates

**Date:** 2026-12-06 | **Status:** Production-art candidates, NOT in-game replacements.

These two candidates were built with the same Blender 4.5.14 toon render pipeline used for playable frogs, Bracken/Talla and R2 owls. They were created after the six-species comparison showed that the original Orra/Hesh sprite sheets look markedly different from the game's current pixel language.

## New candidate studies

| Existing NPC | Proposed production model | Art |
| --- | --- | --- |
| Hesh — Reedmarsh Surveyor | Quiet sage-green turtle, muted blue weather coat, survey chart, sight-glasses, measuring equipment and raised shell scutes | `art/heroes/turtle_hesh_candidate.png` |
| Orra — Reedmarsh Ferry Guide | Green turtle, reed/wood-colored work attire and hat, long ferry pole, segmented shell, compact practical silhouette | `art/heroes/turtle_orra_candidate.png` |

- Actual 1200×640 RGBA sheets: 15 sprite columns × 8 distinct facing rows × 80×80 pixels = **240 rendered frames in total**.
- Two 48×48 transparent portraits and two 320×80 cardinal direction strips.
- Compare actual game pixels in `art/turtles/turtle_incumbents_review.png`.
- Regeneration via `tools/render_turtle_incumbents.py` followed by `tools/build_turtle_incumbents_previews.py`.
- `tools/test_turtle_incumbents.py` checks alpha, nonempty frames, true front/back differences, walking poses and explicitly that the candidate sprite IDs are not registered in `scripts/items.gd`.

## Approval / compatibility blockers

1. **Art director review:** These are first-pass adaptations of the actual R1 turtle rig. Confirm Orra's ferry gear and Hesh's survey equipment, age/body proportions, shell patterns and personality are distinct enough from Bracken and Talla. Refine before final.
2. **Outfits:** Existing Orra/Hesh NPCs currently use work/rain/festival variants. Before replacing their sheets, produce and validate all corresponding real Blender outfit variants. A single new work sheet is NOT a complete migration.
3. **Narrative:** Preserve Orra/Hesh's individual dialogue, first-contact gate, safe-passage milestone, existing save state and positions. No new NPCs or race unlocks.
4. **Engine:** Run native Godot in-world screenshot and mobile WebGL review of real sprite planes in both daylight/night scenes. Test sprite baseline, shadow, interaction and direction.
5. **Owner sign-off** on the three outfit variants per NPC before swapping the `sheet` references.

Do not rename these candidates to the current NPC sheet IDs or alter `scripts/items.gd` until all these gates have passed.
