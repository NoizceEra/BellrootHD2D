# Bellroot Icon Style V2 — Base Calling Implementation
**December 7, 2026 | branch `main` | first complete five-calling base-ability art pass**

## Confirmed integration scope
**50 / 220 skill textures** now use generated, simplified V2 illustrated emblems: **10 per calling** (base ability IDs `0..7` plus the new base-skill IDs `24,25`). **170 advancement textures remain on the prior procedural art pipeline.** Each icon is a real standalone 64x64 PNG in `art/storybook/icon_skill_<calling>_<id>.png`, not a thumbnail URL or runtime code drawing. All display paths (Skills/Talents, desktop hotbar, borrowed kits, touch controls) continue to use `scripts/skill_art.gd`.

The owner approved the ten original v2 test icons. These ten are retained byte-for-byte. The additional forty were individually cropped from a newly generated class-row artwork sheet, resized to 64x64 and manually assigned by visual motif to existing named base abilities. All ten original and forty subsequent icons are from AI-generated art; the subsequent forty are **not 40 independent individually commissioned illustrations**. Some concepts are emblematic/interpretive rather than literal (e.g. a ward/group glyph for a defensive skill); art-direction review is still worthwhile at 32px.

![All 50 installed v2 skill icons with actual names](images/icon_v2_50_catalog.png)

![Actual Godot 4.7.2 Briarhand parchment Skills screen displaying installed Style V2 icons](images/icon_v2_50_in_game.png)

**Native screenshot:** captured from the real 1280×720 OpenGL compatibility renderer, not a concept art mockup. Exported Web build includes all game art locally and has a 59,456,076-byte `index.pck`; this does not certify external browser or physical handset behavior.

## Reproducible asset mapping
- `tools/icon_v2_candidate_manifest.json`: historical review set of 10 original AI icon crops.
- `tools/icon_v2_batch02_manifest.json`: 40 generated crops with full source paths and SHA256 digests. Source files are checked into `docs/images/icon_style_v2_batch02`.
- `tools/icon_v2_active_manifest.json`: **authoritative 50 installed texture mappings** by calling, stable skill ID, name, source, path and image digest.
- `tools/install_icon_v2.py`: validates both source manifests against the actual 220-skill metadata catalog, checks 50 source SHA256 values and PNG dimensions, installs the exact source PNGs into game texture paths.
- `tools/register_icon_v2_batch02.py`: one-time source staging from the transferred 40 PNGs; not needed to use/build the checked-in project.
- `tools/verify_icon_v2.py`: independently checks all 50 active source-to-runtime byte-for-byte matches, skill catalog identity and 220 unique 64x64 game textures.
- `tools/build_icon_v2_atlas.py`: creates the 50-icon labeled visual QA sheet from the real installed assets.
- `tools/icon_v2_smoke.gd`: loads all 50 into Godot and checks names, image sizes and 10-per-calling coverage.
- `tools/import_illustrated_skill_icons.py`: retains the historical 50-source manifest but intentionally skips all V2 superseded paths, avoiding accidental restoration of older detailed icons.
- `tools/generate_skill_icons.py`: protects the 50 base ability paths and continues to generate only the **170 procedural advancement** images.

## What has NOT changed
No class progression, skill IDs, costs, status effects, damage, passive talents, hotbar layout, save schema, quest flags, creature policies, or networking behavior. Existing saves/loadouts reference the same skill IDs and discover the new artwork automatically.

## Test and release gates
**Passed on unified `main` source (Godot 4.7.2):** exact hash/skill-name audit of 50 V2 PNGs, 220 unique skill images, editor reimport, 50-V2 resource smoke, 50-base-ability smoke, desktop/touch/borrowed-kit mobile smoke, combat-expansion and 70-talent Save/Continue roundtrip. **Full native selftest: 462 PASS assertions, 0 failures.** Web release export passed (59,456,076-byte PCK). Native 1280×720 OpenGL compatibility Skills screenshot captured successfully.
- 50-source hash and 220-image uniqueness audit; regeneration/legacy-import overwrite checks.
- Godot 4.7.2 editor import, V2 ability-resource smoke, five-class HUD/touch/borrowed-kit smoke, combat expansion / save reload smoke, full native regression and Web release export.
- Actual manual browser/mobile review remains distinct from native success. Verify GitHub CI and deployed production SHA before claiming that Vercel is live; rate limiting may block deployment.

## Next art-production backlog
**170 advancement icons** still need purpose-generated V2 artwork, carefully linked to actual skill names rather than generic recolors; produce in controlled 10–20 art batches with direct QA at 64px and 32px. Boss/VFX/trait art and accessibility are separate passes. Update this document, roadmap and active manifest only when replacements really exist.
