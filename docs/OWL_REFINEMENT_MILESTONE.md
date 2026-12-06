# OWL-R2 — Deep Owl Species Art Refinement Milestone

Status: FIRST R2 ART PASS IMPLEMENTED — generated and validated; owner visual approval and in-game/mobile QA remain outstanding. See [build report](OWL_R2_BUILD_REPORT.md).
Created: 2026-12-06
Parent: [OWL_SPECIES_ART.md](OWL_SPECIES_ART.md) | [Visual Beautification Roadmap](VISUAL_BEAUTIFICATION_ROADMAP.md)
Deliverables checklist: [OWL_REFINEMENT_TASKS.md](OWL_REFINEMENT_TASKS.md)

## Intent

Make Bellroot's two current owl studies feel as intentional and distinctive as its frogs and Reedmarsh turtles while retaining the original Bellroot HD-2D pixel-rendering language. Improve **the six existing owl costume sheets**; do not add owl NPCs, new player races, stats, equipment permissions, quests or unapproved cultures.

The approved starting assets are the two original Blender-built owl NPC silhouettes:
- **Archivist**: tawny face, amber eyes, stocky profile, teal workwear, book/quill.
- **Wayfinder**: light blue-gray head, cyan eyes, slimmer travel profile, purple garments, compass/satchel.
- Both currently have work, rain and festival appearances, six 1200×640 sheets and six 48×48 portraits. The sheets have real eight-direction rigged views and 15 populated columns (idle 0–3, walk 4–9, attack 10–13, hurt 14).
These are visual character archetypes, not biological personality rules or committed lore.

## Visual specification and priorities

### R2-A — Species silhouettes and faces (P0)
1. Preserve a strong **round head and bilateral facial discs** at 80×80. Strengthen the two disc boundaries using slightly offset cream midtone, cool shadow under brow and high-contrast but not excessively large beak.
2. Preserve **ear-tuft / brow contour**, especially profile and back, without confusing the species with horned mammals. The archivist has a broad, grounded head and rounded shoulders; the wayfinder has a narrower head and slightly elongated cloak/backpack contour.
3. Make **eyes and expressions** readable in 48×48 portraits. Eyes must remain on the visible near side at side angles; no disembodied pupils through the head.
4. Split **feather and cloth silhouettes**: layered breast plumes under the robe collar, three distinct wing tip feathers, subtle scapular/back tufts. Avoid noisy micro-feathers smaller than one rendered pixel.
5. Keep a visible beak, wings, short taloned feet, and owl proportions in all 8 turn directions, not frog hands/legs with an owl head.
6. Ensure the two roles remain identifiable if garments are rendered in grayscale: head profile, wing/shoulder mass, and props differ independently of palette.

### R2-B — Functional apparel and cultural detail (P0)
**Work:** Archivist gets more readable book binding, quill shaft, rolled record or clasp; wayfinder gets route token, compass rim, visible map tube and side satchel.
**Rain:** Each needs an unmistakable hood/cowl, water-shedding folded cape, thicker rain hem and darker non-shiny fabric. Maintain eye and beak visibility. Keep travel props accessible.
**Festival:** Differ from work beyond hue: embroidered tab/sash, small bells or clasp, woven shoulder trim and brighter ceremonial stitch marks. Use no more than 2–3 memorable accents per outfit at sprite scale.
**Back views:** Show book harness vs field pack, rain cape attachment and festival trim, so rear three-quarters remain legible.
**Palette:** Preserve existing tawny/teal and pale/purple contrast; use warm parchment cream, aged gold, moss/teal and walnut accents from the UI. No glow/bloom except a deliberately limited object highlight.

### R2-C — Portrait and motion polish (P1)
- Portraits use original **48×48 RGBA** output, no baked opaque board; crop based on actual sprite alpha, with consistent baseline and margins. Distinguish Archivist from Wayfinder by brow, eye and posture.
- Idle: asymmetrical soft head tilt, occasional short blink, very small breathing/wing motion; avoid robotic identical four-frame oscillation.
- Walk: deliberate talon placement and body counter-sway; head stabilization characteristic of birds. No feet floating for all six walk frames.
- Attack/hurt columns retain existing file layout for engine compatibility; do not present them as playable-species-complete combat rigs.
- Reduce repetitive palette flicker / 1-pixel popping frame-to-frame; preserve crisp nearest-neighbor resampling and a 1-pixel dark outer contour.
- Consider an offline-only enlarged 4× review GIF or labeled contact-sheet for motion review; no new UI effects or gameplay.

## Asset and implementation contract

Do not rename or remove any existing `art/heroes/owl_*.png` or `art/owls/owl_*_portrait.png` file.
- Renderer: `tools/render_owl_npcs.py`, sharing `tools/render_heroes.py` camera, shading and outline logic.
- Render helpers: `tools/build_owl_previews.py`, `tools/build_owl_variant_previews.py`.
- Native sheet validator: `tools/validate_species_sheet.py` checks 120 occupied frames at 80×80.
- Owl QA: `tools/test_owl_art.py` checks outfits, portraits, directional and frame variation.
- Reference sheets: `art/owls/owl_species_review.png` and `art/owls/owl_wardrobe_review.png`.
- Optional further test: side/front/back differences, costume silhouette differences **not just RGB palette**, transparent margins and body occupancy, baseline stability, no clipping.
- Six sheet filenames: `owl_archivist.png`, `owl_archivist_rain.png`, `owl_archivist_festival.png`, `owl_wayfinder.png`, `owl_wayfinder_rain.png`, `owl_wayfinder_festival.png`.
- Art remains **NPC-first**, not a sixth calling or an unlockable owl species. The frog/toad protagonist decision, turtle NPC status and save formats remain untouched.

## Acceptance gates

1. **Source:** code runs with the checked Blender version, renderer comments show what was changed, no destructive changes to frog/turtle generators.
2. **Dimensions:** all six sheets exactly 1200×640 RGBA, each of 8 rows × 15 columns contains a nonempty 80×80 sprite; six 48×48 transparent portraits.
3. **Visual:** art director compares front/side/back, 3/4 view and both species roles at native 80px and 4×; wings, beak, talons, props and head all distinguishable. Review rain vs festival without reading the label.
4. **Animation:** idle, walk, attack and hurt survive render; visual review checks foot contact and temporal flicker; physical gameplay animation not claimed complete.
5. **Contrast:** check on Bellroot's light parchment dialogue and dark outdoor scenes; no role only distinguishable through color.
6. **Game preview:** optional art-only Godot import and dialogue portrait test; do not wire into `scripts/items.gd` or spawn owl NPCs without separate narrative approval.
7. **Safety:** no extra playable species, creature taxonomy, cultural truth claims or save data. Native and mobile web QA remain required before announcing in-game release.

## Sequencing and decision gates

- **Wave A / R2-A:** fix structural silhouette, facial discs, beak, feather organization and owl anatomy. Re-render work variants and review all angles first.
- **Wave B / R2-B:** build shape-distinct rain and festival outfits; ensure front/back visibility and accessory occlusion. Re-render all six.
- **Wave C / R2-C:** polish portraits and animated poses; produce comparison boards; strengthen automated frame and silhouette tests.
- **Wave D / R2-QA:** compare existing frog and turtle sheets at actual pixel scale; obtain owner approval of looks, then consider a separate owl NPC GDD milestone. Do not silently introduce an owl homeland or named characters.

Completion means **approved owl character art**, not approval for owl characters in the playable world.
