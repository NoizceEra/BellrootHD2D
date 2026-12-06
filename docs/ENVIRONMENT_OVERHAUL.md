# Bellroot — Environmental Art and Rendering Overhaul
Date: December 6, 2026 | Branch: feature/environment-vistas (stacked on visual-overhaul)

## Visual art direction
Keep the existing HD-2D painterly look and handcrafted model work. Improve water legibility and identity in each of the six Far Reaches environments; do not introduce generic blockout structures, blocked paths or unapproved lore.

## Changes
- **Water**: river mesh supplies true normalized bank UVs; shader combines river-current motion, deeper/shallow color variation, soft bank foam and subtle sky reflections without screen/depth samplers. Wave displacement remains tiny enough for the fixed bridge geometry.
- **Regional flora**: deterministic, seed-stable MultiMesh undergrowth palette for Reedmarsh, Amber Fields, Glasswater Shore, Emberdeep, Starfall Heights and the Silent Root. Each zone has its own natural palette, reduced instance count in lite/mobile builds and foliage suppressed along the main roads.
- **Distinctive scenery**: existing HD-2D scene models reused for each region's visual identity, with small nonblocking wayfinder stones. No region receives any new collision or gameplay triggers.
- **Lighting/performance**: disable unsupported SSAO and volumetric fog in lite/GL compatibility, reduce rain/gust/snow/firefly particles for lite mode, retain established fixed regional weather and existing sun/fog moods.
- **Presentation**: builds on the storybook UI PR; no changes to the player species, turtle NPC story, Cloudgrove choice, item economy, maps or save schema.

## Acceptance and checks
- [x] Environment scene smoke: exactly six scenic vistas, unique instances, no StaticBody3D, river bank UVs, dry-stream quest preserved.
- [x] Environment smoke passes with --lite.
- [x] Native 1280×720 Vulkan captures of all six far regions, visually inspected.
- [ ] Final 439-test integrated selftest run (0 fails).
- [ ] World/UI/turtle smoke again on final revision.
- [ ] Vercel preview READY and website smoke.
- [ ] Production READY after sequential release merges.
- [ ] Real mobile WebGL session: still a distinct M15 gate, not falsely certified.

## Release ordering
Milestone 14 PR #8 -> visual foundation PR #9 -> this environment PR. Merge in order only after checks; verify https://bellroot-hd2d.vercel.app. Any future complete region rebuilding, advanced water reflections or real mobile performance changes require a separate tracked milestone and screenshot/perf comparison.
