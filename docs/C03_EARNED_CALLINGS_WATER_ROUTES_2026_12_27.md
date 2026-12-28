# C03.1 — earned Water Routes (Wave 4)
 
This is the next bounded native earned progression slice after [the Rain Bell](C03_EARNED_CALLINGS_BELLSMITH_2026_12_27.md), not a full campaign, balance, browser or physical-device certificate. No production game behavior, art, collision, map, save rules or combat balance is changed in this draft. The existing launcher now accepts `--stage water` with the original opening and bellsmithing defaults/behavior preserved.

Each run starts with a genuinely new level-one calling, original equipment and Drizzlet in a disposable local profile; it completes Wren, four ordinary defeats, five material pickups, legitimate purchases and Rain Bell crafting. Walking the existing roads using the keyboard/touch input vector and actual casts continues from that durable save. Southern sluice at Weeping Roots must be the nearby available interaction, write exactly one south entry to the actual save before any manual save, leave the Bell Tower sealed, and point Water Routes at the north sluice. The northern interaction at Storm Crown must persist exactly the ordered south/north pair and unlock only the Bell Tower; Warden has not been defeated. Reload verifies the same earned level, XP, kills, calling, equipment and Drizzlet. No teleportation, flag seeding, granted materials/levels, forced damage, refills or resurrection. The existing legitimate checkpoint reload does restore health normally. Headless Lite test-only 3x simulation speed, not a matched balance comparison.

Receipt classifier refuses missing/duplicate/malformed markers, wrong stage or gear, incomplete materials, either unverified sluice, wrong order, premature Warden, wrong objective, script errors, nonzero exit or timeout. Ten Python unit tests passed. Original opening/bellsmith marker contracts still run in those stages.

## Actual native runs — Dec 27, 2026 MST

Pinned official Godot 4.7.2.stable.official.ed1daf0bf; SHA-256 verified engine archive and fresh import exited zero. Base draft #839 `5ff072d01cd1cc624e7d505480cf0b15ed3f6f47`; exact test-source SHA-256:
 
- GDScript 30be04edb7efa4fa3f37f4e3c636eb0dfae355621e06d1c29581d9a40529c7d8
- launcher 43ac55e5bd84677fb1324335d10e7fddfe9b21bbdc258db6845d871edfa337c1
- receipt tests 01d8f5f7beecba4cd4e469965537a1480d375c23cf87ee4c491b98d7d68b818c

**5/5 calling runs, 641/641 checks; all survived and neither consumed a tonic nor changed their starter kit.** No source art changes. Known pinned importer removes 28 legacy metadata lines; excluded.

| Calling | Checks | Level / XP | Casts 0 / 1 / 2 / 3 | Minimum sampled HP | Tonics bought / used | Chimes |
|---|---:|---:|---|---:|---:|---:|
| bellstaff | 128 | 3 / 154 | 95 / 1 / 8 / 0 | 65.7% | 3 / 0 | 73 |
| blades | 128 | 3 / 58 | 40 / 9 / 1 / 0 | 70.3% | 4 / 0 | 24 |
| bow | 129 | 7 / 269 | 92 / 10 / 14 / 0 | 81.4% | 5 / 0 | 372 |
| hammer | 128 | 4 / 81 | 20 / 10 / 10 / 3 | 100.0% | 5 / 0 | 63 |
| windhook | 128 | 3 / 178 | 41 / 10 / 0 / 4 | 87.9% | 5 / 0 | 27 |

A second, independently isolated exact combined source tree with prior performance candidate #838 `f384f6511ff08c5d1fbed7cb6f5a440a03d081e0` (only its roadmap prose excluded to avoid conflicting authorship), local source `a338e178450c534644b3f2794887dec5b753a2c5` tree `3c3a80931622a61833815a3fb9a1cb50199c75e5`, reran the entire five-calling matrix: **5/5, 641/641**.

| Calling | Checks | Level / XP | Casts 0 / 1 / 2 / 3 | Minimum sampled HP | Tonics bought / used | Chimes |
|---|---:|---:|---|---:|---:|---:|
| bellstaff | 128 | 3 / 124 | 96 / 1 / 7 / 0 | 71.4% | 3 / 0 | 66 |
| blades | 128 | 3 / 58 | 39 / 9 / 1 / 0 | 76.2% | 4 / 0 | 24 |
| bow | 129 | 7 / 405 | 90 / 10 / 14 / 0 | 81.4% | 5 / 0 | 406 |
| hammer | 128 | 4 / 0 | 21 / 10 / 10 / 3 | 100.0% | 5 / 0 | 43 |
| windhook | 128 | 3 / 178 | 41 / 10 / 0 / 4 | 87.9% | 5 / 0 | 27 |

Combined and separate sorted machine-readable proof SHA-256 respectively `5a5767b5a2f098e258283c8ed7265f115c0d104df0690829b5c217dcc0e66696` and `752b28924144757e7e6582431e62c3a1dc6e33bb334694fbea4abbc7bab7d195`. Metrics vary naturally by combat engagement; no matched balance conclusion. Full native selftest on #839 source before docs: **737 PASS / zero failures**, zero script/parse errors; log SHA `892ccb2d48399bbcf9716903ac5c4069cf32b698cb347767247262a5b5486ea2`, byte-identical to previous receipt, historical 3,360 compressed-image blit errors remain open.

## Exact combined export and graphical entry

Actual pinned Web export/boot-only smoke and default unaltered M25 passed: **114,671,913 bytes essential (109.36 MiB / 110 MiB); 215.746 MiB full**. 31 content-addressed optional pack records, original 7,573 source paths retained by split. PCK 74,831,728 B SHA `845402835dde6a8cd49b3b7f0fb82307c1cbe15085aaba35d16adf5550abd742`, WASM 39,514,754 B SHA `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`. Far-lands 39,292,616 B SHA `117c2d796564b5e20b469dab319bdfa5aaf837e33d4e20f8e8356064ec6800bf`; fresh import can change generated pack metadata, no claim of identical exported asset bytes to prior wave.

Actual managed Chrome local browser, build label a338e178: landing page → saved synthetic Bow hero WillowQA title → Preparing journey → actual "Later-region pack mounted" → Continue Chimecross → held D moved camera/hero/target distance, Journal opened/closed, pause menu and Save and return to title. Separate empty localhost origin protected the prior synthetic save: fresh title → New Journey → all five original calling cards fully visible → Surprise me (Juniper) → Bellstaff → original arrival card → Skip tour → original Bellstaff, Drizzlet and starting objective, held A moved. Zero game-page console warnings/errors in observed limited log; browser extension metadata messages separate. No hosted account access, production mutation, cold network throughput/FPS/physical touch, or full graphical regression certification. Candidate retains isolated soloQA launcher and cannot be promoted as production.

Visual follow-up: the pause "Music", "Screen shake", "Damage numbers" labels are white-on-parchment in real Chrome; actual `CheckButton` controls omit the `ui_button` and readable-body styling applied to ordinary buttons. Fix/test contrast for both skins and mobile next. The saturated purple Hollow Belfry is authored in zones.gd (not evidence of missing art); investigate softer presentation only if performance permits. Do not add decorations or remove geometry.

## Remaining acceptance

C02.5/C03.1 still OPEN: Warden, Homecoming, Chorus, crossing, remainder of five chapters; actual earned comparative boss/companion balance and physical/hosted tests. C04.3 remains OPEN: roughly ≤35 MB compressed first transfer, starter-returner dependency splitting (real browser still waited for all far lands despite Chimecross save), actual clean cold/warm network and frame pacing. Reedmarsh batch2–6 must keep collider and grove-avoidance order when splitting visuals. No main merge or live deploy. Public release.json verified main `42e2545fa655ba41065a95523fbed81c0576bbf3` remained unchanged.

Reproduce: `python -m unittest discover -s tools -p test_run_earned_callings.py`; `python tools/run_earned_callings.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 --stage water`.
