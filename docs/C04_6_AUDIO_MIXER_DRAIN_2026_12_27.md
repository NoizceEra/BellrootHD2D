# C04.6 — touch-audio smoke shutdown and evidence

**27 December 2026, Wave 2 QA.** Candidate source based on draft #839,
`f3be94d034bbc63ad89ab41e678065b9a452e3da`; no gameplay, audio asset,
sound settings, save schema, network, production or artist changes.
This is test-harness debt closure within C04.6, not a runtime memory,
device performance or campaign gate.

## Reproduction and root cause

Pinned official Godot `4.7.2.stable.official.ed1daf0bf` reproduced
the prior touch-audio log exactly: existing assertions report 33
checks and zero failures, while the engine reports 16 ObjectDB
instances leaked and seven resources still in use on exit. A minimal
probe copied the exact `sfx.gd`, `civic_soundscape.gd`, test and audio
imports from the candidate rather than recreating fake resources. Its
verbose log identifies seven `AudioStreamPlaybackWAV` objects, the
Ogg Vorbis playback and packet sequence, and associated stream
references. The same leak was reproduced twice with the baseline
test in the actual repository project settings.

The smoke was stopping eight real audio playbacks and freeing the
test node on the same sequence of scene frames before AudioServer
completed deferred stop/release. A simple 150ms wait eliminated the
symptoms in the minimal probe, but an unconditional delay is not an
assertion and is not shipped. The committed test keeps weak references
to active playbacks, disables the test sound node's process loop,
stops/unsets its streams, clears local stream caches, and polls the
observed release with a one-second real-time bound. The test fails if
no active playbacks were captured or any survive that deadline. It
then verifies the test node is freed. Original 33 functional tests
and their sound assets are unchanged; two teardown checks added.

The conclusion is narrow: **the reproducible shutdown warnings from
this particular synchronous test were caused by teardown timing**.
It is not proof that persistent gameplay audio has no leak. Existing
physical 20-minute device soak and runtime memory gates remain open.

## Regression guard

The named strict plan extends its compatible schema with optional
per-case literal `forbidden` markers. It rejects malformed, repeated or
contradictory evidence definitions, and a nominal pass plus forbidden
evidence is a failure. The report records the expected forbidden
markers for each case. Touch-audio now requires
`UI_TOUCH_RELEASE_PASS`, the ordinary zero-failure receipt, and no
ObjectDB/resource-leak shutdown messages (singular or plural). Other
cases retain their prior rules; legacy generic smoke classification
and existing compatibility behavior are unchanged. Python tests cover
both conditions, including a successful receipt followed by an engine
shutdown warning, and confirm other cases retain prior classification
rather than silently broadening or weakening the gate.

## Observed evidence

| Run on official pinned Godot | Functional checks | Playback references | Shutdown warning |
|---|---:|---|---|
| Minimal exact-source baseline | 33/33 | No drain | 16 objects, 7 resources |
| Repository baseline, two fresh roots | 33/33 each | No drain | 16 objects, 7 resources each |
| Minimal candidate, five fresh process runs | 35/35 each | 8 → 0 each (56–98 ms) | None |
| Actual repository settings candidate, three fresh roots | 35/35 each | 8 → 0 each (29–104 ms) | None |

All audio inputs were verified byte-identical (99 original audio/manifest
sources in the diagnostic subset). The tracked art and audio script
index digest matches the parallel performance checkout:
`65e6d95d6330465963cc0fa9c8bf7ddc04feb5bff4d7304ca98b86ea9ecaac89`.
No source asset was regenerated. The tests ran headless, isolated
`BELLROOT_QA_SAVE_ROOT`, fresh native XDG/HOME data on full project
runs, no world URL, and direct `--script res://tools/ui_touch_audio_smoke.gd`
using the actual project settings. These are not audible playback
quality tests or browser/physical device tests.

Python strict runner tests: **22/22 pass**. The no-display native Xorg
attempt fails before window creation with "Cannot establish any
listening sockets"; a second attempt with a fresh local display and
the temporary socket directory, and a specifically scoped local-only
display request, returned the same failure. The native graphical
title/calling layout remains an explicit SKIP, which fails the strict
overall gate. Do not replace it with a headless 64x64 viewport or call
a browser simulation a physical device test.

Representative raw log receipts (SHA-256, isolated local QA artifacts):
- Actual repository baseline (both identical): `bf8c242741e8bfe669d4faa1c420913bf745c505261258ee6b156119391731fc`.
- Actual repository candidate 1: `965f93a776e3143fb8a41241e8b7569700eb96ec0ab8191e4988f5b44f15966f`.
- Actual repository candidate 2: `35635249266c4c633f17bff94e6373370ce5167f7e1cfa8186226bde7d4eda6b`.
- Actual repository candidate 3: `e8691a3b11f65a1e21568637ed413e218e6130f2fed5e5e1e65058a3abb4364c`.

Next: continue the pinned full UI foundation plan in a verified
complete import, independently verify exact combined build/browser,
complete actual graphical 390/640/1280 native layout and physical
device input/readability/soak tests. No production promotion.
