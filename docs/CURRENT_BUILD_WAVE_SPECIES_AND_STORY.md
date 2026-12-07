# Bellroot — Current Build Wave: Species QA and Converging Accounts

Branch: `feature/roadmap-build-dec06`; December 6, 2026.

## What is implemented

- Added `scripts/story_convergence.gd` for **read-only, player-discovered regional evidence** from Amber Fields, Glasswater Shore, Emberdeep, Starfall Heights and Silent Root.
- In the Field Journal's Field Notes page, a new *Converging Accounts* section shows original witness records only after the player has personally discovered them. Missing regions/undiscovered steps remain hidden. It awards no loot, changes no quests, and makes no claims about who created the Great Bell or the meaning of any disputed observations.
- Added `tools/story_convergence_smoke.gd` to confirm empty discoveries reveal no text, partial discoveries reveal exactly those items, and viewing them does not mutate saved flags.
- Added `tools/build_species_gate_review.py`, which samples Bellroot's **actual 80×80 sprite atlas tiles** and produces `art/reviews/species_gate.png`: front, side, back and reverse-side views of the playable Bellstaff frog, existing Orra turtle, R1 Bracken/Talla turtles and R2 Archivist/Wayfinder owls. This is not concept art.
- Gallery explicitly compares older Orra artwork to the current 3D-built production sprites, revealing a style mismatch. Orra and Hesh must remain existing NPCs while their visual remake is developed separately.

## Story limits

This is **M24 presentation groundwork**, not an M24 ending. The Chimecross climax, its cost, final reward, dialogue and final unresolved hook still require separate owner approval and full runtime QA. Cloudgrove's tie/free choice is preserved; no logic rewrites that decision. Species release gate remains intact: Bracken, Talla and owls remain art-only and absent from NPC registry.

## Completion gates

- [x] Generate exact-sheet review with no imaginary or AI-generated sprite assets.
- [x] Run existing owl R2 and turtle R1 Python image tests and the save fixture unit tests.
- [x] Run existing visual static tests.
- [x] Godot 4.7.2 imported project assets and `--headless --path . --script res://tools/story_convergence_smoke.gd` printed `CONVERGENCE_PASS` (December 6).
- [x] Full native Godot 4.7.2 `--headless --path . -- --selftest` completed on this code with `selftest failures: 0` (December 6). The existing game tests passed, but new/legacy save file recovery and manual journal UI/screenshot QA remain separate unchecked gates.
- [ ] Run actual browser/WebGL and physical phone checks.
- [ ] Owner approves final species style against frog baseline and potential remake of Orra/Hesh.
- [ ] Owner confirms M24 practical ending objective and narrative resolution before implementing final quest and ending.

No staging artifact is the same as a deployed, playable production release.
