# C03.1 - Earned conclusion of the Owls' Post (Wave 12, Dec 28 2026 MST)

Base draft #839 `0ea6b11aae622953c2cbf9d0e3ad8ad31896a911`; executable test-only commit `79e30eee36a54db2d2ddc4bd8cc3eeaef92b6ad2`, pinned Godot `4.7.2.stable.official.ed1daf0bf`, native Windows headless Lite. Prior exact five Regent outputs independently SHA-verified and reclassified, copied to isolated profiles, originals rehashed after. No runtime, lore, stats, reward table, art, save schema, or export changes.

**5/5 actual earned conclusion of Chapter II, 853/853 checks, all exit 0.** Every calling preserves original equipment, Drizzlet, actual prior earned attribute/talent build, quest receipts, dungeon clear, original Regent choice (3 tie / 2 free), previous story keys and regional discoveries. The true east/south/north/west perches are reached using ordinary movement and proximity; authored rhyme is read, first ring plus deliberately wrong west ring causes a genuine persisted reset without reward, then correct four-ring sequence persists [0,1,2,3,4]. Real old owl confession and answer, repeat lantern dialogue no duplicate. All five ordered feather-trail interactions, then actual two authored roost waves [2,3] with five unique spawned/defeated identities, no revived wave enemy, real player casts. Bow's fewer per-target checks (169 vs 171) comes from legitimate AoE defeats; all five identities still required. Actual catch-breath scene persists the roost exactly once. Actual sender-less seal read and repeat, five-lantern clue and authored three pulls yield [2,2,5] lit counts. Real young wayfinder ask, answer and repeat lantern narration persist the handoff and cannot duplicate flags, XP, coins or saved state. Each immediate narrative interaction verifies no unearned XP/coins; combat yields ordinary enemy rewards including incidental nearby enemies, not a synthetic story payout. Final normal reload to the actual saved near-wayfinder location advances the main objective to `III - The Charter of Open Roads`, `testimonies` owed; Lebellia is unlocked, never visited. Exactly 22 new story keys independently verified, all prior completed quests/build/dungeon receipts unchanged.

### Exact source SHA-256

- `tools/cloudgrove_earned_final_route.gd` `818cf9a9dbcfe6c4046790189391ae1576ba488eebd2c11d05e02fa069014c27`
- `tools/run_earned_cloud_final.py` `4e9e7e622869832c3b16e69315ebe5a8b39cf33a80ae8f9c7c3ef82bdc77500e`
- `tools/test_run_earned_cloud_final.py` `0b466cff53a2841fb4208a158bc90694a1edf34fabdb49eefce2e26ca3cd1a66`

| Calling | Checks | Level / XP | Choice | Real roost casts | Minimum HP | Log SHA-256 | Output save SHA-256 |
|---|---:|---:|---|---:|---:|---|---|
| Bellstaff | 171 | 27 / 1099 | tie | 21 | 92.0% | `60bbedd3534f922526ec23ab883628ea6478d8991933709d5d7c0605186e64bc` | `d02db351656b821c682c14e89e6b610aff7d3e5ca41f49764a8f0f0aaca8d9e6` |
| Bow | 169 | 31 / 1491 | free | 18 | 100% | `211f9d571a9e4990ba511f7927ab66d93f442bdf19c889638bb1197a4362cc65` | `a703fc97d76fd75fd6fe5a0c0f336cf8976b66a91c9fe81f46ebc7d691009c73` |
| Blades | 171 | 25 / 443 | tie | 16 | 94.4% | `049db1fa8a0b82b981986826945c2d8ac33daa5acd466d5ab1261e112fe20ce1` | `c5d6212dc8f5c40a86deefe6879e61903b152a1dd1bcade929b8152df2a5c88a` |
| Hammer | 171 | 25 / 1323 | free | 15 | 100% | `9707b05c2fe8d834dce1c7e7641ff40cda6fa847e03f6896f5282c88228dc608` | `00b8b7a0257ab05a0a7149cd5cc2f70b1e06fd614ad6dd4b7b76c7f94c48c756` |
| Windhook | 171 | 25 / 1474 | tie | 28 | 97.6% | `ee2d68fba9ffc89f4a77a9a30d785ba82598ff6e8861ed99fea0bc4c821c0aa9` | `f8653f38dc6c768d5f827ca1c9cac95fb0fcf09f108bffc6655611044dfd2caf` |

Exact independent manifest SHA `f3c1c8eedee766fdb1a876e092451c55498adf5146b82901b8dae92db9e7e31f`; prior exact Regent manifest `14ad95cf4c3e90c8c81e7238db977692b9b60e088c8ac9150d8ae755ff61c096`. Five strict receipt unit tests PASS (incorrect puzzle/wave receipts, missing/duplicate persisted keys, wrong choice/quest/region/position, process error, duplicate marker, forged prior hash). Reproduction: `python -m unittest discover -s tools -p test_run_earned_cloud_final.py`; `python tools/run_earned_cloud_final.py --godot <official-4.7.2-console-binary> --manifest <prior-exact-Regent-evidence.json> --source-root <explicit-QA-root> --jobs 3 --output <isolated-QA-parent>`.

### Exploratory proximity diagnostics (not a runtime defect)

First Bow pilot completed authentic Chapter III handoff but the final wayfinder repeat required the harness's overly conservative .65m approach rather than the authored 1.1m; log `da842cc92454694f48aa5da1ce2d99e59545222db1e0bc7ec7a2fffb467387a1`. With authored radius, Bow passed; first matrix Hammer stopped at (8.104807,-179.3737), 1.105m from (7,-179.4), just outside the repeat prompt, and coarse grid found no legal candidate; log `ca9ef17b2c304c01f5a5de61f6d1bc6ec4b64b38edc28dd3653db91d147d2db6`. Test-only fine .25-cell / .29-capsule query (actual player .28 radius), small local region, ordinary analog walk brought Hammer via (8.018784,-179.8878) to (7.111639,-180.0022), actual repeat prompt and no extra reward; successful exploratory log `11ecb796f29b37a1b8dba83762523e8f69052e36f31ccfd4674f3859d5c28562`. Final full exact common-source rerun on all five validates this fallback and all original checks; only final receipts counted. No collision, character, or runtime modifications.

### Open gates

This is Chapter II main-road completion and Chapter III unlock, not physical entry to Lebellia or the complete saga. Next: actual city travel and testimonies, then the remaining Lebellia, Underroot, Great Plains chapters. Optional quests, matched skill balance, device performance and production readiness remain open. Test-only scope; no broad selftest claimed. No main merge or production deployment.
