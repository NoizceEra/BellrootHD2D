# Bellroot - Playable Species and Story Perspective
Status: owner decision pending; no species-selection code enabled.

## Recommended strategy: frog-first, origin-ready
Keep Chimecross's primary campaign in a frog/toad Bellkeeper perspective. Introduce turtles and other peoples first as independent NPCs and distinct settlements. Later, if approved, support optional species origins at new-character creation after a culture has been discovered; never retroactively rewrite existing protagonists.

The two concepts are separate: a character's physical species is not the story perspective. A frog who visits Reedmarsh discovers turtle customs; a future turtle-origin player already knows them, so introductory NPC dialogue and journal notes must adapt. Equivalent gameplay progression should not depend on a species choice.

## Engine requirements before playable species
- Existing sprites use 80x80 cells, eight directional rows and fifteen animation columns: idle 0-3, walking 4-9, attacks 10-13, hurt 14. Validate future turtle animations with: python tools/validate_species_sheet.py art/heroes/<future_turtle_sheet>.png. This checks frame dimensions and nonempty directional poses, not art quality or gear alignment.
- Build species art on the same movement and gear-compatible silhouette contract or explicitly implement an adapter. Don't ship beautiful portraits without compatible walk/combat frames.
- Species should not lock class, weapon, attribute, equipment weight or spell mix. Body appearance and cultural origin can differ, while broad progression remains available.
- Future save migration, only if approved: separate origin_id, species_id, and body_visual_id fields; existing saves default to frog Chimecross origin. No fields are added in this draft.
- Origin-specific narrative text is required to avoid first-contact contradictions. A later turtle-origin player should experience a homecoming rather than meeting turtles "for the first time".
- Account unlocks and MMO registration require authoritative server checks, avatar state replication and per-character persistence. No online entitlement is built.
- An unlock should offer a NEW character rather than force the established campaign hero to change species.

## Proposed turtle cast and production art
- Orra: upright turtle ferry guide; reed-braided work attire, sturdy boots, practical route gear; records flood and bloom cycles.
- Hesh: upright turtle surveyor; weatherproof coat and satchel; questions whether past cycles can predict a dangerous crossing.
- They can disagree as people without treating turtles as universally patient or ancient. Add at least three clothing variants and the full 8-by-15 animation poses before evaluating a playable avatar variant.
- Match the frog hero's rendering scale, eye and facial readability and 3D sprite plane placement. Test actions and equipment occlusion in the live scene, not only a static portrait.

## Release gates
Main frog story stays coherent; alternate origin text is not contradictory; different starting origins retain comparable rewards and access; saves and multiplayer identity do not mix characters' bodies; accessibility on desktop and touch is checked.

## Unresolved decisions
Whether any new species will be playable; which ones; whether species are story-unlocked, expansion-unlocked or selectable from the start; character slots and account policy; and the canonical protagonist's identity. These are NOT approved mechanics yet.
