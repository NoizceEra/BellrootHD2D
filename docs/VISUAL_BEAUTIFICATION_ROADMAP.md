# Bellroot — Visual Beauty Passes (V01–V09)
Version 1.0 | 6 December 2026 | Visual production plan, supplementary to the GDD

## Art direction
Bellroot is a living illustrated fantasy field guide: hand-crafted HD-2D silhouettes, warm storybook UI, lush yet readable foliage, region-specific light and architecture, mysterious ancient history beneath cozy frog-scale settlements. References for mood only: Octopath Traveler HD-2D lighting, Wind in the Willows woodland architecture, Ni no Kuni warmth, and Trine scenic density. Create original assets and designs, not reproductions of other games.

## Non-negotiable gates
- Frog/toad protagonists only; turtles remain NPCs. No unapproved playable species.
- Fixed regional weather; never let cosmetic light grading change gameplay/weather or imply lore resolution.
- Preserve save schema, Cloudgrove branching choice, quest gates, NPC access, readable silhouettes and nonblocking paths.
- Keep text/HUD legible at 1280×720 and narrow mobile 926×428, provide reduced-motion and lite fallbacks, cap draw calls/particles, measure frame time.
- Each pass: Godot parse/import and dedicated visual regression, full selftest, native desktop screenshots, browser WebGL and physical phone QA before production. No automatic production release.

## Field-Journal interface direction (owner-approved reference)
See [Field-Journal UI GDD](FIELD_JOURNAL_UI_GDD.md) for original wood/plaque, parchment, ribbon, notes, mobile layout and phased integration plan. UI-FJ01–UI-FJ03 begin the live HUD and inventory/journal/wardrobe reskin; UI-FJ04–UI-FJ06 remain planned and require visual/device QA.

## Owl peoples concept art (art only)
The original 3D-rendered owl NPC art pack is documented at [OWL_SPECIES_ART.md](OWL_SPECIES_ART.md). Two independent owl silhouettes (archivist and wayfinder), each with work/rain/festival outfits, have 80x80 x 15 x 8 hero-compatible sheets and 48x48 portraits. This art does not add playable owl origins, NPC spawns, quests or approved owl civilization lore; those are separate future decisions.

**OWL-R2 deeper refinement (planned):** [Milestone specification](OWL_REFINEMENT_MILESTONE.md) and [exact implementation checklist](OWL_REFINEMENT_TASKS.md). Wave A is species silhouette/face/feathers; Wave B is work/rain/festival geometry and props; Wave C is animation/portraits; Wave D is validation, review and optional later NPC approval. R2 art wave now implemented and asset-validated; [see completed-art build report](OWL_R2_BUILD_REPORT.md). Owner visual approval, native Godot preview and actual mobile QA remain pending.

## TURTLE-R1 production NPC art (Blender)
[Production milestone](TURTLE_R1_PRODUCTION.md) and [task checklist](TURTLE_R1_TASKS.md). Bracken and Talla have original rigged 3D turtle bodies, real eight-direction 15-frame sprite sheets, and new portraits; Bracken/Talla NPC registration withdrawn pending the species approval gate; existing Orra/Hesh remain. Godot in-world and browser QA pending. See [Species Art Approval Gate](SPECIES_ART_APPROVAL_GATE.md).

## Current multi-species scale review (development-only)
[Species and story build wave](CURRENT_BUILD_WAVE_SPECIES_AND_STORY.md) now generates an actual 80px frog / Orra turtle / Bracken / Talla / Archivist / Wayfinder comparison image from the existing game atlases. The existing Orra/Hesh sprite style needs careful production remaking without changing their quest/dialogue identity. New turtle and owl archetypes remain art-only pending review.

## Milestone schedule
| ID | Priority | Scope | Deliverables and acceptance |
| --- | --- | --- | --- |
| V01 | P0 | Cinematic atmosphere | Region-sensitive color grading, atmospheric depth, glows, restrained fog transitions; no weather changes or whiteout; lite fallback |
| V02 | P0 | Living ground cover | Efficient noncolliding wind-sway foliage, layered blossoms, drifting motes and water surface polish; roads and NPCs remain unobstructed |
| V03 | P0 | Character identity | Original regional armor and weapons, improved layered character silhouette and equipment visibility, expression and idle animation audit |
| V04 | P1 | Storybook UI 2.0 | Satchel inventory and manuscript journal with parchment/crafted wood, focus and safe touch targets, no unreadable ornamental texture |
| V05 | P1 | Combat readability | Calling-specific hit effects, telegraphs, improved impact cues and critical typography; accessible low-motion fallback |
| V06 | P1 | Cultural architecture | Distinct settlement/region material palettes and original scenic architecture, no unintended collision or canonical lore claims |
| V07 | P2 | Narrative presentation | Illustrated dialogue framing, chapter entrance cards, restrained camera direction and important-discovery staging |
| V08 | P2 | Illustrated exploration map | Hand-drawn style cartography, discoveries and annotations earned by play; no spoiler leakage or changed travel logic |
| V09 | P0 cross-cutting | Performance and accessibility | Native + WebGL + mobile performance profiles, motion/fog/bloom accessibility, visual test matrix, release readiness |

## Implementation waves
- Wave A: V01/V02 atmospheric palette and foliage with V09 lite-safe rendering (first slice on feature/visual-beautification-v1).
- Wave B: V03/V04 visually distinct equipment and manuscript UI with original art + UX tests.
- Wave C: V05/V06 combat and culture/settlement architecture.
- Wave D: V07/V08 cinematic story and map; V09 platform checks throughout.

### Wave A implementation status — first slice on feature/visual-beautification-v1
- V01: `scripts/visual_grade.gd` adds six restrained, cosmetic region presets. `scripts/main.gd` blends saturation and contrast when the player travels; original weather, fog and sun logic remains unchanged. Lite devices use neutral grading.
- V02: `scripts/region_vistas.gd` adds a shared time-based vertex wind shader to existing decorative MultiMesh grass only on full-quality rendering; Lite devices retain the static material. A second single-draw bloom layer adds 64 colorful clusters per region (16 on Lite), alongside three small existing-asset scenic props per region (one on Lite). These props are decorative, nonblocking and placed away from roads; original weather, save schema, encounters and NPCs remain unchanged.
- `tools/visual_beauty_smoke.gd` exercises each palette, lite fallback and both material paths.
- Validation recorded: `git diff --check` clean; native Godot parse/import, smoke, full selftest, screenshots and WebGL/manual checks **not yet run** because no usable Godot executable was found at the checked paths. V01/V02 remain ACTIVE, not shipped.

### Wave B - V04 first slice
- Added compact parchment chapter bands to inventory, journal and wardrobe using existing navigation artwork. No inventory, quest or equipment logic changed.
- V03 remains planned. Native layout, mobile and screenshot QA pending; source only.

### Direct ChatGPT / Remote Desktop visual implementation (2026-12-06)
- V03 first slice: six optional Far Reaches Field Wardrobe outfits remix existing full-frame color/depth sprites, without changing equipment statistics, classes or save keys.
- V05 first slice: a short golden critical-hit ring improves readability; Lite particle budget capped at nine and slash meshes at four, with no changes to damage calculations.
- V06 first slice: two nonblocking existing-model architectural silhouettes per region (one on Lite), away from principal roads.
- V07 first slice: session-only first-entry chapter banners for Far Reaches zones. Existing quest banner takes priority; no narrative gates or persistent tracking.
- V09 source integration checks: tools/check_visual_wave.py checks presets, texture pairs, regional scenic models, and visual hooks. This is a STATIC gate, not a Godot render or actual WebGL/phone test.
- Production release requires native Godot parse/regression, browser WebGL checks and player review; currently native Godot executable not available at the inspected workstation paths.
