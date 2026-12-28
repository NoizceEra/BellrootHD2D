# C03.1 - earned Other Bells (Wave 6, Dec 28 2026 MST)

Base draft #839 `5f473f3e0274e45487fb015fafe79da67cc00d11`; exact test-only commit `2091fa14319ce26d2da16977d3b3c74852cb19b9`, Godot `4.7.2.stable.official.ed1daf0bf`, native Windows isolated profiles and previously imported cache of unchanged authored assets. No runtime, collision, save, art, progression or balance edits. Only three executable test files changed; final strict parser independently reclassified every archived successful exact GDScript run and all 12 Python unit tests passed. Native process exits all 0. No production promotion.

**5/5 actual fresh level-one calling cases, 1,417/1,417 earned checks.** Each starts from original gear + Drizzlet and uses ordinary movement, casts, loot, gathering, merchant purchases, Rain Bell crafting and real interactions, with no grants, seeded flags, teleportation, forced damage, manual refills or resurrection. Three full-health guardians: Rime 3504 HP, Fog 2860 HP, Storm 4984 HP. Each actual defeat writes its ordered unique bell, stats and coins immediately; final actual reload demonstrates all three guardians remain dead and the next objective is The Chorus. Combat is headless Lite 3x, not matched-level comparative balance, graphical QA, or performance.

### Exact source SHA-256

- `chimecross_earned_callings_smoke.gd` `66898dd8e12a1fed3892abfde4f87771fcc956454546855c8534a6ac6e51b14f`
- `run_earned_callings.py` `293215076a320ef9c4bbdd81a17588e6410ff0d99b8fea9cccb7e494089a7c46`
- `test_run_earned_callings.py` `6f9dfd5e4014615572920634d4d9f2d5401407cda27d4b3566f19e8ef648fd8b`

| Calling | Checks | Level / XP | Rime / Fog / Storm casts | Min sampled HP | Red / blue used | Log SHA-256 | Save SHA-256 |
|---|---:|---:|---:|---:|---:|---|---|
| bellstaff | 283 | 15 / 75 | 82 / 35 / 85 | 40.47% | 6 / 1 | `e1e85e21c866ccecd2388f380e371ccf7cb2663191f63000b1be8934cc310c03` | `5bb9d02c45d61b03ee5982c2b3e3580569844427459fc077b57d172be82314a4` |
| bow | 284 | 19 / 61 | 48 / 35 / 34 | 52.77% | 3 / 1 | `ec05e0da7018483e47bc27f684e13fa03e9fefdebaace804af68bab78e70bf85` | `9cca41d2f6bac62905fac6d7380b146750a137c09e09fcd197dcd1f931724e0a` |
| blades | 283 | 14 / 192 | 85 / 57 / 117 | 50.03% | 16 / 1 | `80bdcee7e037bd0256668d1019b86053090fddb077c3d64434492791b854a7b3` | `a8c007a7de5a31052b074d1df89a1bb776a91192f0267c4a26b92e9b11e06f9f` |
| hammer | 284 | 14 / 748 | 24 / 31 / 48 | 75.82% | 0 / 1 | `d6863207aae75da7597d6cea637e7fb13808d48643aafec8cb2bd6f227f06cef` | `457f20bb90fdae28bad47c1e09083a75f8c28bca60cf873f2fa6c6617f7d1ba0` |
| windhook | 283 | 14 / 610 | 131 / 155 / 79 | 53.19% | 3 / 1 | `ee847527fe7b73a5fe00f76233f7467a2e4f4c452242e6d39a0716cd1bf11731` | `54905109019a59b31c8ddec70ece3a2b3027095cbd16b2f34aefb318d6a0c0a4` |

Exact receipt manifest SHA-256 `8ec075015dae5d3b0cef896e6fd4bca08680d2563b70bd35247e5491f483c4df`. Original test saves preserved unchanged and the manifest independently verifies each disk save class/gear, ordered unique bells, no Chorus completion, level/XP and process exit. Reproduce: `python -m unittest discover -s tools -p test_run_earned_callings.py`; `python tools/run_earned_callings.py --godot <official-4.7.2-console-binary> --stage otherbells --jobs 2 --output <isolated-qa-parent>`. Initial revised three cases and later two fresh exact-source reruns share the same GDScript hash; final fail-closed parser replay on all five logs passed. No new full selftest claim (the prior Homecoming source reported 737/737 and historical 3,360 compressed-blit diagnostics).

### Resolution and residual risk

The initial Bellstaff run proved the 600-XP Homecoming dialogue wrote level 7 / XP 318 (Warden backup level 6 / XP 78), but a prior repeat assertion waited two frames and observed +30 runtime XP (348). Disk had the exact intended Homecoming checkpoint unchanged; +30 is consistent with unrelated combat credit but the original log did not identify the source, so do not count it as proven incidental defeat. The revised repeat checks two ordinary synchronous input handlers before any additional physics frame; both live stats and actual disk snapshot must remain identical, retaining strict exact-once reward proof. Fresh Bellstaff and all other cases now pass that assertion. No game code modified. Initial failed run log SHA `5c3350601644e125fe710d83cdd3458991ae44da518cfbffc36a07af42ca4f39`.

The formerly straight northern road is now followed by actual authored `Biome.road_z` waypoints, not warps, scenery/collider removal or direct positions; the previous obstruction near x40 was off-road. Earlier valid Blades run had min sampled HP 10.28%, 17 red / 1 blue while the final fresh run had 50.03%, 16 red / 1 blue. This variability and Windhook cast counts mark comparative boss balance for later matched-level/equipment investigation; all current routes are viable, no balance claim.

### Still open

Chorus not certified; all eight required Chapter I legwork steps, Wren exact-once 1500 XP, Lantern Crossing actual Mina questline/rewards, remaining chapters, boss/companion balance, device/graphical and build gates remain open. Two private Bow exploration probes loaded a hash-pinned copy of the exact earned Other Bells save. First direct off-road return toward (94,36) blocked at (94.0001,32.76604), second route reached (90,24) and (85,24) but was blocked toward (80,24) at (82.98019,24.00009). The original save was not edited. Neither progressed first rain gauge; no authored road or game bug claimed from these off-road attempts. Future work should choose actual paths from saved guardian defeat positions and verify normal interactions, not bypass colliders. No production, main merge, or scope expansion.
