# M25 — Save fixture integrity gate

Run `python -m unittest discover -s tools -p 'test_check_save_fixtures.py' -v` to verify validation logic.
Run `python tools/check_save_fixtures.py path/to/save.json` against copies of representative save files before packaging the solo beta.

The checker reads fixtures only and reports malformed JSON, missing **flags/class/level/XP/pos**, invalid unsupported current/legacy classes, finite and integral numeric fields, malformed nested bag/roster/quest/wardrobe state and wrong optional container types. New optional fields remain optional for older formats. Actual synthetic current/legacy/M24 snapshots are in `tools/fixtures/` and are exercised by native `tools/m25_save_contract_smoke.gd`. Read the full [M25 gate](MILESTONE_25.md). The checker does not change player data or replace Godot's full save/load and migration tests.

Gate: unit tests pass, representative fresh/legacy/current fixtures pass, native Godot load/save smoke and real mobile/WebGL session run. Real-device QA is still required.
