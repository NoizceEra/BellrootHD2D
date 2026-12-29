# C04 Wave 20 — preserve regional civilian variants in gated far lands

Scope: Web package layout only, no art, gameplay, renderer, source texture, NPC identity, save, authority or account changes. Base exact staged #869 e00534870e922fd9d3a6570d8c82a2c250d0892c (tree 57e7e1fff5ebf2d52dd387aca6290e0d343fc9be); actual prior official Web export is its runtime-identical tested parent ec01f6f2 (the child was QA/docs-only).

## Dependency boundary

Move 17 named baked 80x80/8-direction/10-pose civilian atlas PNG remap/import pairs into the existing far lands pack. No source exclusions, no broad roam_ glob, no additional network pack or replacement art. Keep four Lite fallback atlases (frog jade, owl snow, rat silver, turtle jade), eagerly constructed Rook (rat russet), and shared Willowmere variants (turtle coral/olive); all seven remain available before mount. The actual civilian roster catalogue has all 24 ids.

The selected art is owned by the existing Cloudgrove resident tables, capital population and Underroot-only commons/courts rows. Those destinations are reached through existing pack-gated routes. Web's ordinary background cloud preparation is disabled until explicit travel; the native diagnostic does not claim to test physical Web GPU behaviour. Fail closed on changed authored inventory, early companion/fallback use, ungated settlement rows, a new source/dynamic resolver/region-builder reader, missing remap/import closure or changed travel/selector guard. SideTales/preloaded keep fence remains intact. If another design begins using these assets on the mainland, re-audit instead of silently moving them.

## Actual same-source diagnostic

| Metric | Baseline | Candidate |
|---|---:|---:|
| Boot PCK bytes | 63,072,572 | 61,730,948 |
| Far PCK bytes | 51,842,880 | 53,184,504 |
| Essential decoded bytes (HTML/JS/WASM/PCK) | 102,913,403 | 101,571,779 |
| Local Brotli quality 5 estimate | 68,075,957 | 66,731,903 |

Boot PCK falls 1,341,624 bytes (2.13%). Local Brotli Q5 essential estimate falls 1,344,054 bytes (1.97%), not a measured actual transfer. Strict M25 pass 96.866/110 MiB. Full diagnostic folder 216.521 MiB / 90 files; the donor folder now additionally contains generated static import sidecars from local QA, not a fresh official publish output. All 86 other complete files unchanged, including 30 other PCKs and exact WebAssembly. Manifest/HTML changed only in far pack descriptor and boot byte count. 34 original entries/1,337,592 payload bytes moved exactly; all other payload bytes, MD5/flags and UID unchanged. Actual input/output SHA256s:

- Original boot 0349af8360034aa5047b19e534de5c4d847798dc34c82a13a7412143b2c57a68
- Candidate boot 8347017d5632e19163f52aa2fccb70b91b40a205ff2d422e4a082db3ae4062da
- Original far 30ca7288c18b5f15fff15bc15f2775a1eeca2b0f8089f1bd2d7f7da40bc3fa88
- Candidate far 1a85883dc79670d9c24972f616e3f7df2ce7bbdc58c961dc1c1bc2758f9c5c6c
- WASM fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0

Candidate is diagnostic re-split of actual exported boot+far, not a fresh official editor build or published release. Exact final-source integrated export remains the coordinator gate.

## Actual compiled receipts

Four independent stock Godot 4.7.2 native headless runs directly load the actual baseline/candidate exported PCKs: Standard 2,879 checks each and Lite 2,627 checks each, total 11,012/11,012, no engine warnings/errors. Baseline and candidate raw stdout identical per profile; Standard hash 2d37e3e00d59e372b982d3722689445db00e2609891ed7fa69056bc6c4794a49, Lite f8b838be16fdeaa43bf69593f9ad7caa4d0d718df527bad43153408b7084783a. Test verifies absent/present actual imported assets before mount, no eager decoding of 17 moved atlases, Rook exact original selected atlas before mount, genuine fresh starter checkpoint and Continue, paid capital denial without changing hero/currency/save, actual far PCK mount/checkpoint unchanged, actual Wayfarer Gate and Sky Ferry after mount, exact all 24 source pixel SHA plus 1,920 selected directional/pose hashes per profile, actual 24 capital resident identities and actual Cloudgrove original roster and frame source/scale/alpha/nearest filter, and return to starter. The fixture's gate-opening story receipt is explicitly synthetic and isolated, not earned campaign. Underroot shared tables are statically guarded and selected atlas frames restored; this specific fixture does not independently travel Underroot. Ten source guard regressions and export_filter_audit pass. The physical 60/30 FPS and ~35 MB real initial network budget remain open; local estimate still 66.73 MB. No production changes.
