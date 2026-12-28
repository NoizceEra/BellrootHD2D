# C04.3 Cloudgrove trial atlas defer (Wave 6, Dec 28)

Scope: dependency-safe initial Web transfer reduction only. Exact prior draft #838 candidate 9a13e1b5c89800f8d749bbc639e936829bcba002. No gameplay script, collider, placement, RNG, texture pixels, native packaging, save or route rule changes. Do not mark C04.3 complete.

The seven named encounter aliases in `cloudgrove_forgotten.gd`, `grandmaster_trial.gd`, and `eternal_trial.gd` are requested only within the Forgotten Citadel, Grandmaster Sanctum, and Eternal Scholars interior encounters. They are resolved dynamically by `enemy.gd::variant_for`. Ordinary echoburl, cloudray, and starspool textures remain resident. The real Sky Ferry checks `require_later_pack()` before travel or charging the fee; genuine far-region Continue remains fenced by the previous candidate. No global enemy regex or preload removal. The pack builder rejects a missing or newly hard-preloaded alias. The native export retains all originals.

## Actual fresh export

Pinned official Godot 4.7.2 ed1daf0bf; old combined QA export preserved separately before fresh output; reused isolated importer cache; no generated import metadata committed. Export started from c4b74bfed6079571ff8cb69f67a8e0612af7e416 (the final external test harness needed an explicit String annotation, no shipping code differences). Boot title smoke passed. Strict M25 gate passed with 68-file fresh payload:

| Metric | Prior candidate | Wave 6 |
|---|---:|---:|
| Bootstrap PCK bytes | 74,881,968 | 73,503,436 |
| Later PCK bytes | 39,293,000 | 40,671,532 |
| Essential decoded MiB | 109.408 | 108.094 |
| Local Brotli q5 essential bytes | 79,178,365 | 77,778,675 |

Moved 14 packed entries (7 source images and import remaps) totaling 1,376,913 payload bytes. Byte-for-byte SHA-256 equality on moved entries and every prior far entry; every other boot entry identical apart from the test UID cache. No model geometry, collider, animation or art change. Content-addressed far PCK 60fe5426057f8bfa5f8e1eb4a33d1dd33ed973092c81838da074a59865c13700; boot PCK 0eee88a6eb25ef4c141bfefa2f0b3179e68a0415e2a828fb24718f0feaed5066; WASM unchanged fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0; chapter1 and prologue unchanged. Local Q5 compression diagnostic is not hosted wire transfer. The 35 MB initial target remains open; the far pack grows by the bytes saved at startup.

## Actual engine tests

- `cloud_trial_atlas_pack_smoke.gd` executed as an external script from an empty workdir with only the exact exported boot PCK, offline synthetic save and real exported later PCK. **68/68** exit 0: all seven aliases absent initially; ordinary sheets present; actual Sky Ferry rejected absent pack without changing scene/position/coins/save; exact far PCK copied and mounted; actual Sky Ferry reached Cloudgrove and charged only the expected fee; all seven original alias images loaded, selected by actual game spawn, and installed as the live enemy's atlas. Synthetic story gate receipt, not earned campaign evidence. One diagnostic native boot 12,060 ms / mount 17 ms, not network or FPS.
- Exact boot-only starter resume 70/70 exit 0 (one intentional failure/retry warning).
- Source startup closure 762/762 exit 0, 369 resources, 330 scripts, 9,514,447 source bytes, same as preceding candidate. Diagnostic main load 19,068 ms/title setup 12,003 ms while concurrent workloads active; do not infer device speed from headless timings.
- Actual pack parity rerunnable with `python tools/test_cloud_trial_pack_export.py <prior-export> <candidate-export>`; read-only. No new eager dependencies or changed runtime source. 
- Exact local logs: cloud-atlas 17B98F3F84DEBAFFD6C40C4A0D442AB0D93D14FCEB215A6D3B1F5670D8EABD11; payload parity D17BB95AC8B2AA6E9C2AAC29FD2FBC7D4B4DABEE7B1E3087449FE1907D0F863E; M25 18A5F1EE09FD84C791F686945816452A714C08D22686A4CAF8C8E0902D4FB2D9; fresh export 9313F5DC251C999D8C117BF2E7688F679485A2E005EA689326F9B3A173CE9A1C. Local QA only; no network or physical-device certification.

Do not publish this isolated export. Coordinated draft integration pending. No owner checkout, production or main changes.
