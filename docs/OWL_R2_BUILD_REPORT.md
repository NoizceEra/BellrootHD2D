# Bellroot Owl R2 — Art Refinement Build Report

Date: 2026-12-06 | Scope: original art only | Source: `tools/render_owl_npcs.py`
Original owl art baseline: commit `f11d1c3`.
Milestone: [OWL_REFINEMENT_MILESTONE.md](OWL_REFINEMENT_MILESTONE.md) | Tasks: [OWL_REFINEMENT_TASKS.md](OWL_REFINEMENT_TASKS.md)

## Implemented in this wave

- **Anatomy/silhouette:** revised owl head proportions (rounder archivist vs slimmer wayfinder); stronger pale facial discs with a shaded surrounding ring; hooked beak; rear crown feathers and cheek ruff; distinct breast plumes; three-tipped feather wings instead of round hand shapes.
- **Outfit silhouettes:** rain outfit gains a folded cape, shoulder cowl and fastening; festival outfit gains an asymmetrical raised sash, bell clasp and trailing pennant. Both change sprite opacity silhouettes rather than merely recoloring existing cloth.
- **Profession props:** bound folio and record case on the archivist; travel bag, map tube and cross-body strap on the wayfinder, visible from more camera angles.
- **Idle/locomotion:** individual brow/eyelid elements with a deliberate closed-eye frame; asymmetrical four-frame idle and more stable six-frame walk head motion. Existing attack/hurt frame compatibility is retained; these are still NPC-first animations, not approved playable combat rigs.
- **Six regenerated RGBA sheets**, all at 1200x640, 80x80 cells, eight directions and 15 animation columns. Six 48x48 transparent portraits regenerated.
- **Review outputs** `art/owls/owl_r2_before_after.png` (v1 vs R2 front/side/back), `owl_r2_species_scale.png` (native size against frog/turtle), `owl_wardrobe_review.png` (six looks), `owl_species_review.png` (all cardinal orientations), `owl_r2_idle.gif` (real animated frames).

## Actual automated checks completed

```text
OWL_ART_PASS: 6 sheets x 120 frames, 6 portraits, genuine turnarounds, three costumes, concept reviews
OWL_R2_PASS: changed 3D silhouettes, wardrobe shapes, nonrepeated animated poses, six portraits and review
VISUAL_WAVE_STATIC_PASS: V01-V08 presence, gear presets and model assets verified
```

The R2 test compares the rendered files against the immutable v1 `f11d1c3` commit, verifies real alpha-silhouette changes in both species and each costume variant, checks front/back and animated-frame differences, and confirms the portrait dimensions.

## R2.1 planted-talon walking polish (December 6, 2026)

- Refined the two owl rigs' existing six-frame walking poses in the same Blender pipeline: each advancing talon now rises and moves forward a small amount, while the other stays planted. Wings continue to counter-swing and heads remain relatively stable.
- Regenerating all six work/rain/festival sheets preserves the established 15-column, eight-direction contract and makes this improvement consistent across outfits.
- This remains an **art-only** motion upgrade. It does not introduce owls into the world, establish owl canon, alter classes or add playable species. Native Godot/WebGL motion review remains pending.

## Validation still pending / intentionally excluded

- Owner review of the actual before/after sprite appearance and role silhouettes.
- In-game Godot import, animated NPC scene screenshots, WebGL/physical-phone performance and exact foot-ground contact review. No new owls have been spawned into the world.
- Individually hand-retouched combat-direction animations and cross-species wearable equipment/portrait expressions beyond the current closed-eye idle.
- Canon owl homeland, named NPCs, owl playable-species unlocks and related save changes. **None authorized or implemented.**

Art-only merge into `main` makes the files available for future reviewed NPC implementation; it is not a deployed or live owl encounter.
