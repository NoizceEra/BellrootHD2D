# C03.1 opening checkpoint — earned calling matrix

This is a **test-only**, first-Chimecross slice toward C03.1, not the five-chapter
C02.5/C03.1 certificate. The earlier earned opening smoke assumed a Bow and did
not approach opponents for the short-range callings. The new matrix uses each
calling's actual starter weapon, armour and attributes, no unlocked/borrowed
skills or gifted gear, the normal starting Drizzlet and no recruited species
companion. Each case has a different new profile and character save.

The route flows from normal Wren interaction, through the opening hunt and
physical gathering, to saving and reloading. Traversal writes the game's existing
keyboard-style forced input and touch input vectors (not OS-level real phone
touch). Target selection and skill activation use the game's existing
`nearest_foe` and `cast_slot`; healing and potions use the existing ability and
inventory path. Blades, Hammer and Windhook close distance by moving, whereas
Bow and Bellstaff maintain a greater preferred distance. Actual cooldown, mana,
damage, enemy behaviour, XP and save rules still apply. Charge is only used in
engagement, not while following an exploration waypoint.

The test starts a new character directly through `new_game`, dismisses the
optional introductory presentation and uses Lite, reduced motion and 3x test-only
simulation speed. It does not grant flags, level/XP, items or direct damage,
teleport, resurrect or refill in combat. It is not manual human-play,
browser/hardware, end-to-end title flow, or performance evidence. The result
requires four earned defeats, level > 1, an exercised basic attack, first wood,
unchanged starter gear, a live hero and exact saved/reloaded earned values.
Per-case logs retain minimum sampled HP fraction, potion count, actual casts,
XP/level, Chimes and gear; timings are not a ranking of skill balance.

## Reproduction

Import once with pinned official Godot 4.7.2; then run:

```sh
python -m unittest discover -s tools -p test_run_earned_callings.py
python tools/run_earned_callings.py --godot /path/to/Godot_v4.7.2-stable_linux.x86_64
# optional --calling hammer (repeat for a defined subset)
```

The launcher creates disposable new isolation directories, strips the
shared-world URL and stores actual logs and a strict JSON receipt. Missing or
duplicate receipts, an incorrect or partial earned outcome, script failures,
a timeout, setup skip and wrong engine cannot be misreported as pass. It never
uses live saves or writes to main.

**Remaining:** extend genuinely earned route to all chapters and callings,
admit legitimate recruited species companions at their authored story gates,
C03.7 matched solo/companion boss fights, all-calling gear/boss balance,
and a clean full browser + physical device release gate. Keep the master
checklist OPEN until the agreed acceptance evidence exists.

## Runtime evidence (2026-12-27)

Base main `42e2545fa655ba41065a95523fbed81c0576bbf3`; test implementation
`f3a1969ae0e9d3c83a5d9eda1f6a847192f60950`. Godot
`4.7.2.stable.official.ed1daf0bf`, native headless on the cloud, isolated
profiles. Engine resource import exited 0; generated `.import` metadata is not
part of this patch. Exact test/launcher source SHA-256:
`534498a94de764049c6adb1b5baa6b642f25e6ecf4e5e7c1bce96c8e6bd070c5` /
`942132965b4972d7e9a5d3aa72f79ad74f035d515204a2583e8fd59163586832`.

**5/5 calling cases passed, 115/115 assertions.** Bow first as a pilot; remaining
four ran sequentially, in the same engine/test implementation and distinct
fresh profiles. All reached the Bellsmithing objective and first wood, saved
and reloaded, had exactly four earned defeats, no potion use, survived, kept
their original gear, and retained the standard Drizzlet. No script errors,
FAIL markers, or timeouts in those runs.

| Calling | Level / XP | Gear weapon / armour | Successful casts slots 0 / 1 / 2 / 3 | Min sampled HP | Chimes |
|---|---:|---|---:|---:|---:|
| Bellstaff | 2 / 0 | w_staff0 / a_light0 | 11 / 0 / 1 / 0 | 93.6% | 68 |
| Bow | 2 / 30 | w_bow0 / a_medium0 | 8 / 1 / 2 / 0 | 100% | 75 |
| Blades | 2 / 30 | w_sword0 / a_medium0 | 11 / 2 / 1 / 0 | 69.7% | 75 |
| Hammer | 2 / 30 | w_hammer0 / a_heavy0 | 7 / 2 / 2 / 1 | 100% | 75 |
| Windhook | 2 / 0 | w_hook0 / a_medium0 | 7 / 1 / 0 / 1 | 87.9% | 68 |

The Bellstaff heal condition was not reached during its single case. Different
ordinary opponents yielded different XP/Chimes; Blades had lower sampled HP
than the others. These are observations to inform repeated future combat
checks, not balance prescriptions (no balance values changed). A successful
cast count measures accepted normal casts, not damage per second.

Raw runner summary JSON digests: Bow
`d42aaf30a8f6f0dcb3a6f19239052f73e0920474bb359410877bd8d43a567836`;
other four
`ea4b11302665e583818a00078b7281b542a5be510ff6e503c14c48326020ca47`.
Five Python receipt-classifier unit tests passed, including negative controls
for missing/duplicate/malformed evidence, process failure/timeout, script
errors and invalid earned results. Existing native selftest separately
certifies regression scope (see below).

Full original native `--selftest --world-url=off` on the same pinned engine
and isolated profile: **733 PASS, selftest failures: 0, process exit 0,
no SCRIPT ERROR**. It still emits the 3,360 historical compressed-image
`Cannot blit_rect in compressed image formats` messages; these are a
pre-existing import/format issue tracked separately and must not be presented
as an entirely clean renderer log. Selftest log SHA-256
`70ed73ad10679ec95660fd7e1d771f7ec2babf8fb8d9009a0d519379e5423f98`.
No source art, runtime scripts, save rules or balance numbers edited by this
test-only change; the full campaign and real hardware gates remain open.
