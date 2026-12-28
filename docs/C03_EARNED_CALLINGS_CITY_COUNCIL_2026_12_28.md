# C03.1 - Earned road counts, council and archive (Wave 14, Dec 28 2026 MST)

Base draft #839 `a2d5359b24cbc961c56c8c2b6018b4266390b1b2`; executable test-only commit `4dadb081e477ddecba76d29b2ba582b4a754952d`, tree `e3b33761b7ff60ea2170bce7577f38cb3d649fd5`. Official native Godot `4.7.2.stable.official.ed1daf0bf`, Windows headless Lite.

**5/5 genuine Wave 13 outputs, 350/350 checks, all exit 0.** The launcher pins the exact source manifest, reclassifies each prior raw log and output save, verifies SHA-256, copies immutable saves into isolated offline QA profiles, and independently compares every surviving input/output field. From the authored mainland checkpoint each character enters through the actual free wayfarer gate, visits the original capital, and verifies no duplicate film/discovery. Attempting the premature council hearing provides its authored road-notice instruction without saving or progressing. All three notices are reached with ordinary collision-respecting player input and read via the actual context interaction, in two different unordered sequences; each is saved exactly once, and only the third opens the hearing. Both actual lectern outcomes are exercised (three one-calendar, two many-calendar); the council proceeds, the prior earned evidence is present, and repeat narration cannot double the flag or rewards. Luma's ledger reveals the leaf, then Wren's letter opens the actual archive record objective. Repeat reading grants nothing. The normal durable save/reload restores the authored mainland checkpoint, original gear, Drizzlet, XP, currency, build, quest and earlier choice information; exactly seven additional chest keys and no other gameplay fields change. The lower road remains locked. No seeded progress, fixture grant, transform override, synthetic damage, live account or server use.

## Exact executable source SHA-256

- `tools/lebellia_earned_council_route.gd` `57c13d537871bfb07e7afd0009b898db9d972907fb0594278a4f8430cd021706`
- `tools/run_earned_city_council.py` `41deb398b635020b38f18220e6b06ed908d8c249630bb97777cb8bb750beca41`
- `tools/test_run_earned_city_council.py` `a206000b5363267c01d4b86adce6ac4822e0eac027ac6fff55b73eb7139baa03`

| Calling | Checks | Lv / XP | Council | Chimes | Log SHA-256 | Output save SHA-256 |
|---|---:|---:|---|---:|---|---|
| bellstaff | 70 | 27 / 1099 | one | 5282 | `3bad2b90a6fd57d378d67b027775225bdbdbdacb2a624c82bf792f32f8419ae8` | `2edf1b9752b73dc1a17020275441fc1aef75a3c46213906e09963d8395edb65b` |
| bow | 70 | 31 / 1491 | many | 7116 | `54cef93fa1179c2b09a9623ddf93d2149d328336ac8fcf0ebbbc225c6778c4ea` | `4cfb3d13b5f2bf1a7bb375dac337d623ab0b29a269e953da9b4acf4969cbce0a` |
| blades | 70 | 25 / 443 | one | 4179 | `fa5e242fbcc11669ae327c509e903c8dd2e9c4936c02b73811a1ffd5bbd81f92` | `66b5bd7a030f2d7c5ba6b04e9b23ba05cc09f4bdf933b1102d495c0f99d455fb` |
| hammer | 70 | 25 / 1323 | many | 4642 | `7549a91e65228ed6ab20496bfaa8f17e28b609387e10a914b1df12ad605bfddf` | `fc0d0573bb61f6364ce40fbcfb3a2f877cec17705b3556f8d0ae643dba608bae` |
| windhook | 70 | 25 / 1474 | one | 4601 | `f72dc6e0a39dbfe32088e492595a77535d733cb5f67857d3a9986722ae627d32` | `a3bec278f25dda2e8f81fd7ac22888facac5c44e21c3b222ab28ff79e41cc801` |

Exact independent manifest SHA-256 `0d5eefea0db53b6be8990682d548e2cc393a24f09762cc76cc96171f1a72ab60`; exact prior city entry manifest `7ea3e539d3ebda07490d0055caef4c26b1d868688e0cb655bd852ec95c079748`. All five raw focused logs contain zero ERROR, SCRIPT ERROR, WARNING, or FAIL lines; every character kept full recorded health. Six strict unit tests PASS (negative receipts, wrong count or hearing choice, prior hash forgery, extra flags/currency and duplicate diagnostics). Reproduction:

```
python -m unittest discover -s tools -p test_run_earned_city_council.py
python tools/run_earned_city_council.py --godot <official-4.7.2-console-binary> --manifest <exact-city-entry-manifest.json> --source-root <explicit-prior-QA-root> --jobs 3 --output <isolated-QA-parent>
```

Full native source selftest on the exact tested commit, isolated profile, exit 0: 737 PASS, 0 FAIL, 0 SCRIPT ERROR; legacy 3,360 identical compressed-image blit diagnostics remain in the standalone campaign lane (not a clean graphics certification). Selftest raw log SHA-256 `649f04f481f9256cf2d0cff466b0445efcda86731935a3ff1fc3fb7a0e808b31`. Test/receipt only; no gameplay/asset/server changes. Next: main record/choice, post tubes and tunnel, rounds, marks, Rook, survey, bells, gatehold, Northwatch, lift, then remaining chapters. Optional quests, balance, hardware performance, persistent multiplayer and release remain separate open gates. No main/production claim.
