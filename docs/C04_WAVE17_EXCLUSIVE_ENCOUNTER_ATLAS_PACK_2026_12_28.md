# C04 — Wave 17 exclusive encounter atlas pack

Scope: an isolated Web export packaging improvement on exact #840 base
`1082723d2812bf8b4f0543e49a6970065cff3c62`. No original art, runtime,
UID source, shader, gameplay, endpoint, native export or existing cache
helper changes. No main, production or hosted load tests.

## Dependency audit

The six authored preview profile tables contain exactly 16 new atlas
sources. Ordinary Web builds cannot enable the native-only regional
preview gate; only the explicit `rushclaw_grazer`, `thistlebeard_bison`,
`prairie_dustcloak` profiles are additionally used by the late detached
Great Plains watch encounters after the appropriate region is live.
The existing checked far-pack/late Continue route gates precede those
regions. All shared, starter, Deep Catalog and Fen art stays in boot.

The pack selector pins profile IDs, exact source readers, the native
preview and live/eligible late watch gates, the linked Underroot route,
the existing Continue fence and both regional visual-init callers. New
consumers fail the export guard instead of silently selecting assets.
The existing preload dependency fence still runs. Both source remap and
imported texture payload move together, into the existing checksummed
far pack; all other pack data is preserved.

## Exported archive proof

Diagnostic re-split of the exact Wave 16 official Web export, preserving
its authentic imported cache bytes, not a fresh official editor export.
The existing `split()` implementation read the recombined original boot
and far archive, validated source payloads, then wrote the candidate.
The new pack audit compares actual original archives against candidate.

| Metric | Baseline | Candidate |
| --- | ---: | ---: |
| boot PCK bytes | 68,162,652 | 65,882,980 |
| far PCK bytes | 46,201,580 | 48,481,252 |
| essential raw bytes | 108,003,483 | 105,723,165 |
| essential MiB | 103.000 | 100.825 |
| local Brotli Q5 essential bytes | 72,973,198 | 70,679,113 |

32 exact remap/import entries, 2,275,987 original payload bytes, moved.
All other boot/far entries unchanged including complete UID cache;
all 30 independently packaged PCK files and the WASM unchanged. Local
Brotli Q5 reduction 2,294,085 bytes (3.14%); no assumption about CDN
compression or real user transfer/time. All assets remain delivered;
larger far pack is an explicit tradeoff. Strict starter compression
<=35 MB and real device 60/30 FPS goals remain open.

- boot baseline SHA256 `64ae4dddef5026850b38992e873ed80fb08b5f6974e83eddd1668e84e351fade`
- boot candidate SHA256 `1705b2f9a4eeeb3206fc287b7190d58d0abe2bb3ddb803009e8723949c2f6d07`
- far baseline SHA256 `4942f48553e422e24f9649dd2316bd9a26179ecabae2229df93f496f030d91c1`
- far candidate SHA256 `a30fc398fbce79141c41cf2bfcb5de02d90d5dc2ff2b2bcbbbb1a71e7bde5d82`
- WASM unchanged SHA256 `fc74679e3b97f76878947fcd4fbe1268cbfa6188182a2e33bbc3f5dc9bfa57d0`

## QA

`python -m unittest discover -s tools -p 'test_*pack_export.py'` passed
12/12 including seven exact ownership and negative gate guard tests.
`python tools/test_exclusive_encounter_pack_export.py BASE_WEB CANDIDATE_WEB`
passed exact 32-entry transfer/payload audit.

Actual compiled Web PCKs tested through pinned Godot 4.7.2 native
headless runtime with isolated empty endpoint/synthetic saves and
actual main scene. Fixture checks boot presence, no preview decode,
new save/starter Continue with unchanged bytes, denied capital and
late Continue (save, fees and position unchanged), real far PCK
copy/hash/mount, late Continue, lawful linked Lower Roads route and
Vault exit, real Frontier/Windgrass watch actors and all 16 authored
atlas images/animation coordinates. Prior campaign receipts are a
labelled synthetic test fixture, not an earned storyline run.
Baseline Standard/Lite and candidate Lite each passed 157/157 without
engine warnings/errors. Candidate Standard is running when the source
commit is prepared; final four-run and decoded-art parity receipts are
recorded separately in the local evidence archive. Native deterministic
headless proof is not browser or device frame-rate measurement.
