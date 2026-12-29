# Wave 18 — earned Bow Northwatch / survey lift handoff (2026-12-28)

Scope: C02.5 / C03. Genuine synthetic QA save continuity on exact merged main
`b11e84a1de1910ecea2917c4d879e6c0cd267d39`. No gameplay source, content,
art, balance, map or release configuration edits. Do not count this as browser
or five-calling campaign certification.

## Proven input

Original Wave 17 archive SHA-256
`b4eb27986306a413beb4f73b24fdfa557198b4ad645fc5c0b2c8790e64dd31bf`,
CRC clean, nested Chapter III council/record/Rook/survey raw receipts.
Its actual Bow checkpoint (Lv 33; XP 690; 7,880 Chimes; Drizzlet; mainland
checkpoint (3,8.5)) SHA-256
`7acb7b915d0e37f24dfd66a9f70e6772a78eed5436060c3c65856dd71b675109`.
The immutable source archive was copied, never reconstituted from flags.

## Actual game source replay

Official Godot 4.7.2 `ed1daf0bf`, isolated user profile, offline
`--world-url=off`, Lite, real Main scene, inherited real collision-query
navigation and analog physics input. Relative clock accelerated test-only;
interactions use ordinary proximity and `g.interact()`. No grants, direct
player movement placement, artificial damage, inventory or save flag edits.

- 37 gameplay checks passed, zero failed; 11 collision path segments; no health
  loss. Earlier lift is unavailable until Pell opens the lower road.
- Pell introduction and Sallow introduction left flags and saved SHA unchanged.
  The actual road-opening and narrated lift interactions append precisely one
  flag each and immediately persist.
- Walked repeat interaction distances were 0.0734949559 m and 0.9595503807 m,
  inside authored 1.1 m radius; neither repeated interaction grants anything
  or rewrites the save. No collision radius or geometry changes.
- Independent 14-point reclassification passed: all save fields and all
  flags unchanged except checksum/save date and the precise ordered two
  new flags. Level, XP, Chimes, gear, build, materials, testimony,
  prior choices and Drizzlet unchanged. Save/reload returns to the
  documented mainland checkpoint with Chapter III complete.
- Independent classifier tests 11/11: rejects duplicate marker/flag, error
  diagnostics, failed exit, prior gate not tested, out-of-radius repeat,
  material/XP grant, artificial teleport and early charter.
- City story step empty; `Chain.underroot_open` true; charter still unoffered.
  This is the authored **narrated** survey lift descent, not physical
  embarkation into Lower Survey Landing. The untagged native game reports
  “Kept by Hand”; public Web / `standalone_saga` tagged campaign must next
  validate Scout Mica's actual charter UI and physical route. Other four
  callings not freshly replayed this slice.

Raw log SHA-256
`d32110025eabae1f6627436a44c393d0ea33588c4b76140cc8ea72666188b4fd`.
Genuine saved output SHA-256
`2c9b352f3710294c5e83d8fe58d99b86ae9fc83ea082ab72729247323e16ae6b`.
Portable archive Wave18_Genuine_Bow_Completed_Lebellia.zip SHA-256
`bd46d43b11277e14be8d8c3a1e7892f390a78344e589f23e560bc99235516996`.
It retains actual input and output saves, raw native log, explicit classifier
receipt, scripts, nested earlier proof and per-file hashes. CRC verified.

Reproduce with the actual prior archive:
```sh
python tools/run_earned_northwatch.py --godot /path/to/godot_console --archive /path/to/Wave17_Genuine_Bow_Northwatch_Final.zip --evidence /new/private/dir
python -m unittest discover -s tools -p test_run_earned_northwatch.py
```
