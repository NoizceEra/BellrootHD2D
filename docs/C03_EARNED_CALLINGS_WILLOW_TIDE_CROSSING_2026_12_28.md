# C03.1 - earned Pebble and early Willowmere tide crossing (Wave 8, Dec 28 2026 MST)

Base draft #839 `851cc73e30cf0749d1f24b1078d859901d868955`; exact test-only commit `cf7fe06dd02ebdf832daadfcbf8016efdabc766a`, Godot `4.7.2.stable.official.ed1daf0bf`, native Windows headless Lite 3x in disposable isolated profiles. No runtime, save schema, collision, story, rewards, combat balance, or asset changes; three QA files only. #840 `2f770fe6ed8ef22393831568b2322ec2292a8dbc` independently verified but not represented by these executed source bytes.

**5/5 actual continuations from previous genuine earned Chapter I immutable save copies, 540/540 checks (108 each), zero failures.** Each prior native archive log independently reclassified with strict Chorus parser and exact input save SHA; original inputs untouched. Ordinary collision-aware player movement from each actual ferry checkpoint, real proximity prompts and authored ferry transfer (never direct QA warp); original gear and Drizzlet retained. Pebble find and return exactly once including repeat narration without duplicate flags, real ferry/discovery persisted. Landing kettle genuine two-step (sit, wait) commits only after wait, Bracken tide-letter explanation and both repeat narration checks preserve exact once story keys and no unearned XP/coins. Four real quayside nets yield actual counts [2,4,6,7] and the three signal lamps in authored order lily/shell/reed complete tide crossing once. Correct next activity `choir` and main objective `II - The Turtles' Road`. All five lived; no forced damage, materials, stat, flag, or equipment grants.

### Exact executable source SHA-256

- `tools/willowmere_earned_route.gd` `0b6b5a6373746e8273e93ee1e228c7d0d4c3b68599902e5fa7bdf4d43a648762`
- `tools/run_earned_willowmere.py` `8d7f4e136ad763a00aa57cb359869936ae8abc8744ffac4da6d7c5a954ec85b0`
- `tools/test_run_earned_willowmere.py` `dc1ddc650548c65bf8705e2746cd59e13c62830a2f0dcda059d2f7b4d5ac8fe3`

| Calling | Checks | Level / XP | Actual waypoints | Log SHA-256 | Output save SHA-256 |
|---|---:|---:|---:|---|---|
| bellstaff | 108 | 20 / 502 | 48 | `abd812a5c3fab4925708c6c47a69fd09f4d34eb4e79338430ba8e95410442782` | `818507bfed595b0556ec5291fb464506270d4670e214e5df4efd3a4825ce3981` |
| bow | 108 | 25 / 603 | 48 | `0b88251d19972d3822d9b99d7e2b1058d95e5a9b4dbc8dbdecfb04a4b31e1a6e` | `d77334dc7e9f1c7076ed7ee0c61c051c2331feb4c8fbd0ef1b2731a3677c142c` |
| blades | 108 | 18 / 986 | 48 | `41d63f214b5d78268ae0642c58a87015bf02dc6f762589526d0b0438b30bb85a` | `666ad149d405c676f1e9ad8a581d56be2a535fd818a34f10acb098d2ae52a89b` |
| hammer | 108 | 19 / 657 | 48 | `fdc9377252a3425c9c9df653aa878b0fa63e5311b7afa47dee8fc3dd1f03fa66` | `ed19a6b08e5e786da0aef824171bd0e65d14c44b6ba5021be9d4c738f4338a67` |
| windhook | 108 | 19 / 211 | 48 | `b230c8c210d9f69922f1dd1f3657ccb8990cf1603a0744f9ede919725f412ec8` | `f876f9b5c7b4fb2a499e15d0181356109fce0193722ef538dfcbd6c2bbbc7708` |

Exact independent native evidence manifest SHA `5669d5d55f30f57000d297c14b79b36a1f84d73196bc91d948a1474b3358972f`; prior original Chapter I Crossing evidence manifest SHA `5dd90e8ac70c7f5c62fa173f5147e74dd9f66e5dd2d929bbc82e8f8da188c9ba`. All output saves independently reclassified from archived log and on-disk data. Five strict receipt unit tests passed. Reproduce: `python -m unittest discover -s tools -p test_run_earned_willowmere.py`; `python tools/run_earned_willowmere.py --godot <official-4.7.2-console-binary> --manifest <previous-exact-Chorus-Crossing-evidence.json> --source-root <explicit-QA-root> --jobs 3 --output <isolated-QA-parent>`. No user save overwritten.

### Actual route diagnostics; no game bug inferred

Initial Bow exploratory approach required .8 world-unit distance to the Pebble hatchling, too strict for pond-side geometry. The actual authored interaction radius is 2.3; collision-compliant walk within 2.15 then the real prompt succeeded (no scenery change). Subsequent pilot completed all early Willowmere events but expected a reload inside Reedgate, contradicting existing `game.gd:3385–3386` compatibility policy storing disconnected Willowmere saves at `Willowmere.return_spot()` (actual disk -8,2.3). The final test verifies correct documented mainland ferry checkpoint and all persisted story progress, then actually re-ferries via real prompt and validates same flags, one Willowmere discovery, no duplicate reward/XP/coin and next choir. Both earlier failures are transparent QA assumptions, not runtime defects. No change to compatibility behavior.

### Still open

The dusk Quiet Chorus at Shellsong Cairn, turtle count, reeds and marker lamps, turtle send-off and later Cloudgrove/Lebellia/Underroot/Great Plains remain open. This is early Chapter II only, not full Willowmere, overall campaign or physical graphics/performance certification. Prior Wave 7 legacy selftest on unchanged runtime reported 737 PASS/0 FAIL/0 SCRIPT ERROR with historical standalone #839 3,360 compressed-blit diagnostics; no fresh full selftest claimed for these QA-only files. No production promotion, main merge or unrelated changes.
