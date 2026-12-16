# Travel memory and construction wave - 2026-12-15

Base f6e865567be798c2e46df7e8c2c5dbb13f7a766c. Isolated travel candidate, no production deployment.

- Split Academy district construction into nine ordered slices and hinterland sites into five additional slices; existing district geometry and synchronous construction order preserved.
- Added per-slice elapsed timings to the stream report.
- Lite decoded-sheet cache limits: Look 40 -> 12 and SpeciesLook 24 -> 8. Both now promote accessed entries before eviction. Full profile counts and rendered-frame budgets unchanged.
- Release sky atlas cache entries when Cloudgrove is detached; live sprites retain their references.
- Native lite journey 37/37; 40 Cloudgrove slices per visit versus 27 previously, 1232 streamed children unchanged. Worst sampled slice during the first two journeys 51.4 ms versus 94.669 ms in previous comparable run. Variable native observations, not a controlled mobile benchmark.
- Stream smoke 13/13 and browser shell contract 24/24 passed; browser graphics events synthetic.
- Existing REN06 wardrobe smoke in lite profile: 320 composites, 122 imported, zero failures, cache=12.
- Dedicated cache fixture was not run. Actual mobile GPU memory and species-specific cache eviction still need direct tests. Headless shutdown still reports 11 material, 3 shader, 13 texture RIDs, 51 ObjectDB instances and 5 resources at exit, versus 50 objects and 4 resources before this wave. No leak-resolution claim. Full native, multiplayer and physical-device validation outstanding.

Keep this candidate separate until release gates pass.
