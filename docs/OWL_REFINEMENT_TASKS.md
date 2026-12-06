# OWL-R2 Production Board — Exact Asset and Implementation Checklist

Status: R2-A/B and part of R2-C implemented in code and rendered. See [the R2 build report](OWL_R2_BUILD_REPORT.md) for verification. Unchecked tasks remain outstanding until explicitly verified.
Specification: [OWL_REFINEMENT_MILESTONE.md](OWL_REFINEMENT_MILESTONE.md)
Baseline: art-only commit `f11d1c3` — two owl designs × three costumes = six full sheets.

## Execution order / ownership

### R2-A: Anatomy, facial silhouette and feathers (P0)
- [x] **A01** Create `feature/owl-r2-anatomy` from current `origin/main`; save before/after enlarged reference panels for `archivist` and `wayfinder`.
- [x] **A02** In `tools/render_owl_npcs.py:build(kind, variant)`, refine facial disc offset/contrast and brows. Keep pupil visibility at cardinal and diagonal directions.
- [x] **A03** Reshape beak as a recognizably avian hooked silhouette; test at native 80px, not merely enlarged renders.
- [x] **A04** Reshape tufts, cheek ruff and crown so heads are distinct. Check front (direction 0), profile (2/6), rear (4), all diagonals.
- [x] **A05** Split anatomical feather motifs from garments: layered breast feather V-pattern, wing-tip edges and back scapular feathers. Avoid dense tiny geometry that collapses to flickering 1px noise.
- [x] **A06** Adjust torso/wing/root pivots for Archivist stocky vs Wayfinder lean outline; ensure hands/wing tips, feet and tails don't read as frog anatomy.
- [x] **A07** Run `--preview`; inspect both 320×80 turnaround PNGs, comparison against `art/heroes/bellstaff.png` and `art/heroes/turtle_orra_work.png`.
- [ ] **A08** Approve exact silhouettes before outfit stage; produce screenshots showing native and 4× art.

**R2-A acceptance:** distinctive silhouette in grayscale and at 80px; beak, two facial discs and two wing outlines visible with no clipping. Both front/back/owl profile differ meaningfully. No frog/turtle assets modified.

### R2-B: Six outfits and equipment props (P0)
- [ ] **B01** Separate `build()` anatomy from outfit assembly via `build_owl_clothes(rig, kind, variant)` or equivalent helper; no duplicated base models.
- [x] **B02** Archivist work: visible book spine, thin quill, folio clasp; rear harness visible.
- [x] **B03** Wayfinder work: map tube, compass frame, belt satchel; rear pack recognizable.
- [x] **B04** Rain: hood/cowl that does not occlude facial discs, layered cape and rain hem on both roles; review side/rear. Should read as rainwear with color removed.
- [x] **B05** Festival: decorative contrasting sash, small bell pin, shoulder/neck braid; keep elements >=2 rendered pixels where possible; avoid sparkling bloom.
- [x] **B06** Audit color roles: body and head remain unchanged across variants; cloth recolor applies only to costume geometry. Prevent colored feather/shell bleed.
- [x] **B07** Render all six sheets and `owl_wardrobe_review.png`; compare pairs without reading their labels.
- [ ] **B08** Check props never clip eyes/head/wing, go through robes or disappear in all eight directions.

**R2-B acceptance:** each costume identifiable by geometry; all 6 filenames unchanged; art reviewer can recognize each at 80px front, profile and back.

### R2-C: Expressions, motion and portraits (P1)
- [x] **C01** In `pose(rig, col)`, improve 4-frame idle (0–3): head/eyelid variations, occasional blink, asymmetry, non-repeating micro-movement.
- [ ] **C02** Improve six walk frames (4–9): alternating planted talons, subtle torso counter-roll, head stabilization, wings folded.
- [ ] **C03** Improve 4 attack frames (10–13) and hurt (14) as NPC placeholder gesture, no gameplay timing changes.
- [ ] **C04** Re-render at native resolution; inspect per-frame alignment, transparency and feet baseline for visible jitter, clipping and pop.
- [x] **C05** In `tools/build_owl_variant_previews.py`, tune transparent 48×48 portrait crop/padding for six looks. Maintain `Hero.portrait` compatibility.
- [x] **C06** Extend `tools/build_owl_previews.py` and `tools/build_owl_variant_previews.py` to produce review boards with four directions, six looks and native scale closeups.
- [x] **C07** Add tests to `tools/test_owl_art.py` for 80px cell occupancy, head/wing visibility, alpha boundaries, actual pose variation and costume shape difference; avoid brittle exact pixel snapshots.
- [x] **C08** Validate no PNG has lost transparency or undergone antialias interpolation; nearest-neighbor at asset use sites.

**R2-C acceptance:** new idle and walk motions reviewable at 1×/4×; all 720 frames and 6 portraits valid; no misleading claim of independent owl combat production rigs.

### R2-QA: Release gates and integration (P0)
- [x] **Q01** Run Blender with the project's checked art pipeline from repo root:
```powershell
$repo = (Get-Location).Path
$blender = 'D:/tools/blender-4.5.14-windows-x64/blender.exe'
& $blender -b --factory-startup -P "$repo/tools/render_owl_npcs.py" -- --preview
& $blender -b --factory-startup -P "$repo/tools/render_owl_npcs.py" -- --full
python tools/build_owl_previews.py
python tools/build_owl_variant_previews.py
```
- [x] **Q02** Run per-sheet and owl-specific checks:
```powershell
python tools/validate_species_sheet.py art/heroes/owl_archivist.png art/heroes/owl_archivist_rain.png art/heroes/owl_archivist_festival.png art/heroes/owl_wayfinder.png art/heroes/owl_wayfinder_rain.png art/heroes/owl_wayfinder_festival.png
python tools/test_owl_art.py
python tools/check_visual_wave.py
```
- [x] **Q03** Compare owl `art/owls/owl_species_review.png` and `art/owls/owl_wardrobe_review.png` against frog and turtle sizes and contrast at actual screen resolution.
- [ ] **Q04** If available, run headless Godot import and capture 1280×720 and 926×428 character/dialogue previews without adding live NPC spawns.
- [ ] **Q05** Request owner review of design, roles and final outfits. Optional owl NPC debut is a **separate** narrative decision.
- [ ] **Q06** `git diff --check` + scoped review of only `tools/render_owl_npcs.py`, `tools/build_owl_*.py`, `tools/test_owl_art.py`, `art/heroes/owl_*.png`, `art/owls/`, owl docs. Do not include Python cache files or `.vercel`.
- [ ] **Q07** Commit in isolated branch, merge after checks; push main only once scope confirmed. Git push does not mean Godot Web/Vercel deployment.

## File ownership matrix

| File/path | Producer | Expected change |
| --- | --- | --- |
| `tools/render_owl_npcs.py` | R2-A/B/C | geometry, garment meshes, pivots, animation |
| `tools/render_heroes.py` | Reference only | **Do not edit** frog toon/outline pipeline |
| `tools/render_reedmarsh_npcs.py` | Reference only | **Do not edit** turtle generator |
| `art/heroes/owl_*.png` | Blender R2 | six regenerated 1200×640 RGBA sheets |
| `art/owls/owl_*_portrait.png` | Preview R2 | six 48×48 RGBA portraits |
| `art/owls/owl_*_turnaround.png` | Blender R2 | regenerated cardinal directions |
| `art/owls/owl_*_review.png` | Preview R2 | comparison contact boards |
| `tools/build_owl_previews.py` | R2-C | front/side/back review sheet |
| `tools/build_owl_variant_previews.py` | R2-C | portraits and outfit board |
| `tools/test_owl_art.py` | R2-C/Q | static image correctness tests |
| `docs/OWL_SPECIES_ART.md` | Documentation | update when art is actually approved |

## Excluded from this milestone

- New in-game NPCs, NPC names, owl home kingdom, owl dialogue, lore truth or Owl Bell history
- Playable owls, species-selection UI, cross-species equipment rules or new save fields
- Changes to existing playable frog/toad assets, Orra/Hesh turtle sheets, quests, maps or weather
- Claims about a successful game build based only on Python sprite tests

## Progress convention
Use `[x]` only after the task output exists and its acceptance check has been run. Record failed attempts and any deliberate visual exceptions directly in the PR or milestone log. The previous v1 owl art is complete; **R2 deep refinement is not yet complete**.
