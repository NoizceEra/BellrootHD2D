# C03.1 — fresh earned Bellsmithing calling matrix

This is the next tested slice of the five-calling progression work after
[C03 opening](C03_EARNED_CALLINGS_OPENING_2026_12_27.md). It **does not** close
C02.5 or C03.1, and changes no production balance, art, quest, save, map or
combat code. The same launcher keeps its original `opening` default. Choose
`--stage bellsmith` to take a brand-new hero through the opening, the actual
material hunt, Bramble's shop, natural out-of-combat recovery and the Rain
Bell workbench. Every calling still uses its own starting weapon, armour and
attributes, the normal Drizzlet, and no recruited species companion. No
test-granted items, levels, XP, quest flags, damage, health, respawn,
collision changes or teleportation are used. The normal initial and final
checkpoint reloads exercise the existing reload behavior, including its
normal health restoration. This is not uninterrupted human play.

## Earned evidence and fail-closed receipt

- The opening's first wood is already earned and reloaded; each of the four
  remaining actual gathering sites must add exactly one material and be
  immediately present in the actual save file (no manual retry save to hide
  a failed interaction).
  Recheck the exact 3 wood and 2 silver, five distinct `taken` records, and
  `can_craft_rain` before crafting.
- Purchase Berry Tonics through the actual Bramble handler, within his
  permitted range and price rules, from ordinary starting purse and loot.
  Confirm purchased inventory and debited Chimes were saved. Follow the
  village road west and wait for the pursuit to end and natural recovery;
  normal defensive casts, healer skills and shields, and real consumables
  are available where appropriate. No combat state is cleared by the test.
- Walk to the real workbench, check its Rain Bell prompt, and interact.
  Immediately assert a durable Rain Bell and single consumption of all five
  gathered materials; load the checkpoint, retain the same earned level/XP,
  original starter gear and Drizzlet, and verify the next objective is Water
  Routes. Both sluices and the tower must still be locked.
- The launcher isolates HOME, XDG and Windows profile fallbacks as well as
  the save path. It logs ordered process output on disk even if a timeout
  occurs. An exact stage marker, complete outcome, correct calling/gear,
  Drizzlet, material uniqueness and durable craft are required; an opening
  receipt cannot satisfy the Bellsmithing gate. Eight receipt tests include
  malformed and incomplete evidence, wrong stage, gear, companion, material
  counts, premature sluices and runtime errors/timeouts.

The prior straight Rimeshelf path came from an older split Bow run. On this
source revision the first fresh Bow probe earned four of five materials but
stopped at (-9,-13.42), matching the existing hanging porch lantern at
(-9,-14) and its collider. A separate read-only static physics grid probe
(0.5m samples, 0.48m sphere, no player relocation) located the actual narrow
x=-8 garden passage. Precise walked waypoints avoid that prop and the wall
in both directions, without removing or moving geometry. The corrected Bow
pilot reached the Rain Bell. Four other initial trials stopped alive at
Bramble's recovery guard with a lingering combat target; walking west to a
clearer village rest point before recovery removed the test harness
assumption that a merchant approach instantly clears combat. These partial
or superseded runs are diagnostic records, not included in final passing
metrics.

## Reproduction

Official Godot 4.7.2, imported resources, isolated new character profiles.
The test uses the project's existing keyboard/touch input vectors, normal
nearest-foe targeting and real cast methods. The native Lite scene advances
with test-only 3x simulation speed; optional story presentation is skipped
by existing QA behavior. These are neither operating-system phone touches
nor timing, browser, hosted co-op, or physical-device tests.

```sh
python -m unittest discover -s tools -p test_run_earned_callings.py
python tools/run_earned_callings.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64 --stage bellsmith
# default --stage opening remains available; repeat --calling for a subset
```

## Runtime evidence (December 27, 2026 MST)

Base staged saga draft #839 `f3be94d034bbc63ad89ab41e678065b9a452e3da`
(main parent `42e2545fa655ba41065a95523fbed81c0576bbf3`). Engine
`4.7.2.stable.official.ed1daf0bf`, copied immutable cache from the verified
same-art-tree pinned import, then an independent import exited 0. Source
art and shader trees unchanged. Generated importer metadata is excluded
from the patch.

Exact implemented script and launcher SHA-256:
`fec604d5946fea37cd8c33735a31ca374b346330a71b3b73df39b3d1005b27d0` /
`d143d1ac1133c2a0189b297555c56e8e6bed35f3095f4c52ed595a4d9c0672d4`.

**5/5 final calling cases passed, 486/486 checks** (one Bellstaff run then
the four other callings serially, all the same final source; five fresh
disposable profiles). No script/parse errors, timeouts or failed assertions.
All five survived, acquired all five materials, spent earned Chimes on real
provisions and crafted the Rain Bell, which persisted before the explicit
reload. All verified original gear, Drizzlet and the next Water Routes
objective with the tower closed.

| Calling | Checks | Level / XP | Starter weapon / armour | Accepted casts 0 / 1 / 2 / 3 | Min sampled HP | Tonics bought / used | Chimes |
|---|---:|---:|---|---:|---:|---:|---:|
| Bellstaff | 97 | 2 / 156 | w_staff0 / a_light0 | 61 / 1 / 5 / 0 | 71.4% | 3 / 0 | 31 |
| Bow | 98 | 6 / 84 | w_bow0 / a_medium0 | 53 / 6 / 9 / 0 | 81.4% | 5 / 0 | 225 |
| Blades | 97 | 3 / 58 | w_sword0 / a_medium0 | 30 / 6 / 1 / 0 | 75.7% | 4 / 0 | 24 |
| Hammer | 97 | 3 / 156 | w_hammer0 / a_heavy0 | 16 / 7 / 7 / 2 | 100% | 5 / 0 | 23 |
| Windhook | 97 | 3 / 148 | w_hook0 / a_medium0 | 26 / 6 / 0 / 3 | 87.9% | 5 / 0 | 20 |

The opening quest's four-kill counter is capped by the game. Additional
ordinary combat affects earned XP, inventory and Chimes, not that counter.
Bow reached a notably higher level and retained more Chimes on this route,
while Bellstaff survived at level 2 with one accepted healing slot. Different
engagement ranges, enemy behavior and route combat mean these are not
matched encounters or a DPS ranking. No balance values should be tuned from
this single sample. For C03.7, measure matched ordinary encounters and
guardian fights separately, including genuinely recruited companions at
their authored gates (not a grant in Chapter I). Water Routes, Warden,
Homecoming, Chorus, crossing and all later chapters remain OPEN for this
all-five-calling matrix.

Raw summary JSON digests: Bellstaff
`3e74adeb404af33e86bc594ccc223536e6628fea80f4c5a25b68c416dfa81f52`;
other four `3177e5a1a8e9d4e32e5105b067089f72f74ed4a78319eb306d194c500e5ee5fa`.
The actual disposable post-craft save SHA-256 values, not user saves or
committed fixtures:

| Calling | SHA-256 |
|---|---|
| Bellstaff | `6a458a338448c6f352d79c49e714cb8e1c715f10daa5a6258c719b38a6b60d2c` |
| Bow | `80024a37ccc5af581dff6c85800f5bbe60af13d7b663b2e89096d7456fd3662f` |
| Blades | `bb52eeb9528f8ca0facf529f79576de0dff42b1960e118a7689288d60b631071` |
| Hammer | `3c52f7beade845ff52f25b583c4671853d2bf06d4780625d3247963be9646dfa` |
| Windhook | `53dbabf582ea67547281b7e358ba6812605ee5a9d669798c0123035f3ed6e1ff` |

These ephemeral profiles can be regenerated with the launcher instead of
fabricating a continuation checkpoint. No remote deployment or release
certification was attempted.

### Regression verification

- The unmodified default invocation (`--calling bow`, no stage option)
  completed the fresh opening with **23/23 checks**, strict receipt PASS,
  level 2 XP30, one real wood and Rain Bell not crafted. Exit 0.
- Full native `--selftest --world-url=off` on pinned 4.7.2 and another
  disposable profile: **733 PASS / 0 failures**, exit 0, zero script/parse
  errors. Log SHA-256
  `70ed73ad10679ec95660fd7e1d771f7ec2babf8fb8d9009a0d519379e5423f98`
  matches the previous unchanged-runtime baseline. It still reports 3,360
  historical compressed-image blit diagnostics; do not describe this as
  an error-free rendering log.
