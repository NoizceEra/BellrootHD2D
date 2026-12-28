# C04.3 Live SideTales Web art repair (Wave 10, Dec 28)

Exact draft parent #838 739baeb424208fdc9e362b540bb6d3c7dd3445e2. Correctness-first repair; no gameplay script, save schema, art pixel edits, region or collision changes. Original authored PNGs retained. Separate #840 desktop icon issue is outside this isolated patch; future combined candidate must exclude `art/standalone_icon.ico` from Web only and preserve Windows branding.

## Proven initial failure and cause

`SideTales.refresh` in `scripts/side_tales.gd` iterates all unlocked tales and builds named `_figures` globally, even when their disconnected destination is not streamed. It calls `Hero.sheet_frame` on the exact sheet ID. `export_presets.cfg` Web [preset.0] incorrectly excluded `art/heroes/turtle_hesh_festival.png` (Pebble's aunt, ferry_cushion) and `art/heroes/owl_wayfinder_rain.png` (Lamplighter owl, ribbon_name). The old DEAD_EXCLUDED census caught the reanimated Hesh token but missed the older owl exclusion.

Actual baseline exported PCK SHA 1a270c73e59a1014f0ccc0d262eb93c848dc7cf1dd0c199987bac0eaa855ec2f, external `side_tale_web_art_smoke.gd` with synthetic authored unlock receipts and genuinely absent far PCK: **17/17 expected-negative checks**, exit 0. Both actual named figures exist without original atlas, with two demonstrated `ERROR: Resource file not found` calls from `Hero.sheet_frame -> SideTales._figures -> SideTales.refresh`. Source filter audit failed on Hesh (exit 1). This is an actual defect, not a hypothetical optimization.

## Repair and guards

Removed exactly the two Web exclusions and stale Hesh DEAD_EXCLUDED entry; no art deletes or source modifications. Added explicit live SideTales figure source audit (all six literal PNG paths, skip composited look:/species: IDs), rejecting missing or excluded sources including owl. Added split builder boot membership dependency fence for every literal SideTales sheet; dynamic global figures must not be lost merely because their geographic home is in a late region. The original far pack and other boot content are unchanged.

Source audit after: PASS (66/84 hero sheets shipped, no dead-but-shipped, 0 missing import sidecars; previously 64/84). Synthetic export-filter unit suite 54/54 PASS, including live figure positive, both false-exclusion negatives, and missing-source negative. Source PNG SHA-256 preserved: Hesh D2C77C99B2A9F950C5E5CEEC386F67B728D750F717F0AF7D512FB408D88E686D; Owl 1D2D0275216FFCE8189F9DA5E810FE40BD4A0593A2BAE90B5980CA143B2BF6A8.

## Actual fresh export and exact original art proof

Pinned Godot 4.7.2 ed1daf0bf, export source commit 9098fb94b1b8b2dfa311abb6d53b7318f99ff92f. Previous output retained outside isolated checkout. Fresh 68-file export, boot-title validation and strict M25 passed:

| Metric | Prior draft | Restored art |
|---|---:|---:|
| Boot PCK bytes | 69,234,764 | 69,404,348 |
| Later PCK bytes | 44,940,204 | 44,940,204 |
| Essential decoded MiB | 104.023 | 104.184 |
| Local Brotli q5 bytes | 73,931,840 | 74,102,718 |

Exact 4 new boot entries (2 original imported textures and remaps), 169,042 payload bytes, matching each original cached Godot .ctex byte SHA. No old boot entry removed, other old boot payload all identical except test UID cache. All six actual direct figure paths present. Exact later SHA unchanged 090fafaecee1ac4681cae77e0557455cb3d9f96cc93347af678e2cfc10b977db, boot SHA 069eb895d974666982dcb58ca5267a49ce2d3a7cee52aca6480d2147fa70fabe; WASM unchanged fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0. Full payload 215.957 MiB. Small increase is necessary content correctness; no nominal compression or pixel compromise. Q5 is local, not live network/real-device; ~35 MB initial target remains open.

## Actual repaired boot and route validation

External fixture `side_tale_web_art_smoke.gd` in empty workdir with actual exported boot/far and isolated offline new save. Standard 69/69 and Lite/mobile-capital 69/69, **138/138**, exit 0, no missing-resource errors. Both actual named sprites refreshed before any far pack, original AtlasTexture paths, frame crop, nearest filter and pixel scale intact. Both travel gates blocked while absent, no movement/fee/checkpoint change; exact original far PCK mounted; actual Willow and Sky Ferry travel, real tale prompts and first interactions persisted stage and rebuilt the same original sprite artwork on refresh. Synthetic story unlock keys only; not earned campaign certification. Initial external positive fixture compared single-precision pixel size by exact decimal equality, corrected to approximate float comparison; all actual atlas identity and travel checks were already passing. No shipped code or archive change required for fixture correction.

Reproducible read-only pack proof: `python tools/test_side_tale_web_pack_export.py <prior export> <new export>`. Local log SHA-256: expected-negative 5A5BD9D72EF7D4E78A1B1E6670FF5067BCBAB8CF6A3DCDC95C244494635AAC7B; both positive modes D3A6DB9F31B1EE2831550B2BC25C53A9CD5B328B9B49B13C30F3FF1EAABD3737; audit units 729E6277184CC460A86166ABDAE39682A6483EDEB1708267FA7E99F0F25D7E05; source audit pass 5BB229771EAD6425F51C9E6738FCF1C127F99FE7458DE01B3990AFC58F4D1FBA; actual pack parity FB24E82AB953EA78E0A498199F5E810BAE3A37789509DB324A2BCAAEE1398DCF; local Q5 950DE198589AD8E8BF823BA23F37968308B10F8B91C0BEE65CA3171C911E2020; M25 3916C434011D99AC4766FA233E02F3118D9C2B23C06F3AE1D4DF53BCE0262853; fresh export 79B59757ACD756C5F50FF60FD9BC16D69C73259AE995DBCDF6AE3D454E9B0B91.

Candidate-only, no owner checkout, main or production changes.
