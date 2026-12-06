# M25 — Save fixture integrity gate

Run `python -m unittest discover -s tools -p 'test_check_save_fixtures.py' -v` to verify validation logic.
Run `python tools/check_save_fixtures.py path/to/save.json` against copies of representative save files before packaging the solo beta.

The checker reads fixtures only and reports malformed JSON, missing required fields, non-finite position/level/XP, and wrong core container types. Optional fields remain optional to accommodate older formats. The checker does not change player data or replace Godot's full save/load and migration tests.

Gate: unit tests pass, representative fresh/legacy/current fixtures pass, native Godot load/save smoke and real mobile/WebGL session run. Real-device QA is still required.
