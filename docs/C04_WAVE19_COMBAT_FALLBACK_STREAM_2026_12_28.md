# C04 Wave 19 - ordered combat VFX fallback residency (2026-12-28)

## Scope and proof

Source parent is the exact staged Wave 18 draft #868, `5fd71b3506ea61aaa973a3aa566125b2cb509844` / tree `3ce7c1296ae481ed1685bd7e3b41efd7ef98f001`. The independent diagnostic uses its tested runtime parent `060f50d5c006ad51d9ea2cdb66548da4c0f76e5e` official Godot 4.7.2 Web artifact; the final Wave 18 child changed only QA/docs. This change modifies only the export split guard, audit documentation and regression tooling. No game runtime/skill/collision/texture/source-art changes. It does not alter the approved live release.

The previous boot inventory was 65,914,620 B (models 17.54 MB, classic layers 11.01 MB, VFX 7.31 MB, heroes 5.85 MB, ambience 3.55 MB, enemies 3 MB; remaining groups smaller). Mainland geometry is currently generated before the title; indiscriminate region-model removal would break authored placement/collision. Classic layers can serve any equipped/network player and must not disappear. Current WASM 39,514,754 B raw / 8,300,310 B local Brotli Q5; boot PCK dominated by precompressed art. The initial-transfer target of roughly 35 MB compressed remains open and requires further supported streaming or architecture changes, not lower visual fidelity or looser gates.

Seven existing imported combat sheets are never selected under the actual ordered `PixelFX.pick` rows: flame-pillar, fire-ring, ice-spikes, snowflake-burst, sword-slash, earth-spike, arcane-orb. Six checked dominant alternatives remain resident: fireball, frost-nova, hit-spark, quake, mana-burst, tornado. The repeated ice-spikes row is dominated by tornado in Windhook, frost-nova in elemental fallback. The seven sheets retain original .ctex, .import and frame .json bytes in the existing far pack. A new direct/aliased/dynamic consumer, changed ordering/selector, missing dominant metadata or import, or a selected asset leaving boot fails the splitter. The original native/full export remains untouched; no effect is removed from source.

## Same-source diagnostic PCK test

| Artifact | Before | After |
|---|---:|---:|
| boot PCK | 65,914,620 B | 63,072,348 B |
| far PCK | 49,000,608 B | 51,842,880 B |
| essential decoded | 100.856 MiB | 98.146 MiB |
| full decoded | 216.501 MiB | 216.501 MiB |
| local Brotli Q5 essential | 70,742,988 B | 68,075,643 B |

Boot is 2,842,272 B smaller (-4.31%); estimated local compressed essential is 2,667,345 B smaller (-3.77%). Not actual CDN bytes, browser/network time or mobile FPS. Strict M25 98.146/110 MiB pass. Exactly 14 source paths/21 entries/2,839,967 original imported payload bytes moved. Every other boot/far entry (including compiled scripts and UID), 30 non-far packs, WASM and 64/68 whole files are byte-identical. Only boot, old/new far, and exact far manifest/size fields differ. No extra total payload. Actual before SHA256 boot `18fd8eebd5cf4d59f8ce76da6dfb89f55ab0cac2a6d8306d909165daad86cfbc`, far `f02fb6d5d83d7f4b68f531d2969291d6130cee0879cf0dc1da2a6ec28538aec3`. Candidate SHA256 boot `2240ae51c0c3004867ffa6fe39c2a68987b8db3156103e5ca98c25c8da1b251c`, far `357337e7eafa8a49497bed63dc5095053511d2d771ad340324dc2ad751d4b09b`. WASM unchanged `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`.

11 independent negative/positive source guards pass. Actual compiled Godot native-loader diagnostic: baseline/candidate Standard 7363/7363 checks each, Lite 7361/7361 each (29,448 total), zero diagnostics. Raw baseline/candidate logs byte-identical per profile. The real `CallingVFX` and `PixelFX` selectors exercise 3,600 unique calling/tier/kind/element combinations before and after mount; selected 17 original sheets/texture pixels/frame metadata hash identically, all seven moved fallback originals are restored and load with identical image/frame hashes. Actual `Combat.skill_fx` casts for five elemental fallbacks and Windhook tier 1 use the same selected paths in Standard, same existing procedural flashes in Lite. Full actual selector digest `df4602f89aea199d7a121057b0a1b0b2988fbc2d21972a1876558cdd9f6b6b9d`, selected image/frame digest `c7015ceb3c928470ab2664db262f0c8825e3081c6ecbad5665adddeee468cb3e`, restored fallback digest `ceed069f8218be8760148247c7fedc034c1097b468765e38de218ae916eeadf6`. Standard raw log `0f40577b0e78af69c4368ad370ab18bfec31fc4597ff4ba24cfe8815dbcfd5f3`; Lite `f2199468670ad5dd4d40f1368fc62d6b35d149f68d16c5d74fbee1c5276d4ce2`.

Re-run guard: `python -m unittest discover -s tools -p test_combat_fallback_pack_export.py -v`. For actual builds run `python tools/test_combat_fallback_pack_export.py <same-source-prior-split> <candidate>` and native official Godot `--headless --main-pack <index.pck> --script <absolute tools/combat_fallback_pack_smoke.gd> -- <far.pck> --world-url=off`; add `--expect-resident` for baseline and `--lite` for Lite. External test script is not shipped in game PCK. Exact four-run logs and package hash receipt are archived. A new combined official editor export, wider fresh browser/physical device runtime metrics, actual network transfer, and 35 MB target are separate remaining gates.

Source export_filter_audit also PASS: 25 pre-split exported VFX effects, zero unclassified; 1426 images/119 audio/1852 GLBs/5 fonts all pinned imports present. This preserves the existing complete export set prior to safe relocation.
