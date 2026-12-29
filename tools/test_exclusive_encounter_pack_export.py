"""Exact Web archive audit and source guard for optional encounter art."""
import hashlib
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import split_web_pack as splitter
from test_cloud_trial_pack_export import inventory, later_pack


class GuardTests(unittest.TestCase):
    def fixture(self, edit=None, extra=None):
        # Minimal real production subset: preserve actual audited profile rows,
        # gate definitions, own-data and exact consumer files.
        paths = {"scripts/game.gd", "scripts/enemy.gd", "scripts/underroot/plains_watch.gd",
                 "scripts/underroot/plains_roadwork.gd"}
        paths |= {"scripts/" + file for file in splitter.EXCLUSIVE_PROFILES}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for item in paths:
                body = (splitter.PROJECT / item).read_text(encoding="utf-8")
                if edit is not None and item == edit[0]:
                    body = edit[1](body)
                target = root / item
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(body, encoding="utf-8")
            if extra:
                target = root / extra[0]
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(extra[1], encoding="utf-8")
            with patch.object(splitter, "PROJECT", root):
                return splitter.exclusive_encounter_atlases()

    def test_exact_membership(self):
        chosen = self.fixture()
        self.assertEqual(len(chosen), 16)
        self.assertNotIn("art/enemies/flourpuffmarmot.png", chosen)
        self.assertNotIn("art/enemies/dripglass_choir.png", chosen)
        self.assertNotIn("art/enemies/fen_rainwick.png", chosen)

    def test_new_runtime_reader_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=("scripts/new_early.gd", 'const FOE="veinlight_borewyrm"'))

    def test_new_server_reader_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=("multiplayer/server/new.js", 'const art="rushclaw_grazer";'))

    def test_native_preview_gate_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/game.gd", lambda s: s.replace('if OS.has_feature("web") or not "--regional-exclusive-preview" in OS.get_cmdline_user_args():', 'if not "--regional-exclusive-preview" in OS.get_cmdline_user_args():')))

    def test_watch_region_gate_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/game.gd", lambda s: s.replace('current==PlainsWatch.region(id) and world.region_stream.live.has(current) and PlainsWatch.eligible(flags,id)', 'PlainsWatch.eligible(flags,id)')))

    def test_profile_membership_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/region_exclusive_surface.gd", lambda s: s.replace('"sailwhorl": {', '"starter_sailwhorl": {')))

    def test_init_caller_rejects(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=("scripts/new.gd", 'func init(e):\n\te.init_regional("other", {})\n'))


def check(base, candidate):
    boot0, far0 = inventory(base / "index.pck"), inventory(later_pack(base))
    boot1, far1 = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    selected = splitter.exclusive_encounter_atlases()
    moved = boot0.keys() - boot1.keys()
    assert len(moved) == len(selected) * 2 == 32
    assert moved == far1.keys() - far0.keys()
    assert {boot0[p][0] for p in moved} == selected
    assert all(boot0[p] == far1[p] for p in moved), "original imported textures/remaps must match"
    assert all(far0[p] == far1[p] for p in far0)
    assert set(boot1) <= set(boot0)
    changed = {p.rstrip(b"\0").removeprefix(b"res://") for p in boot1 if boot1[p] != boot0[p]}
    assert changed <= {b".godot/uid_cache.bin"}, changed
    assert not selected & splitter.preloaded()
    retained = {v[0] for v in boot1.values()}
    for name in ("flourpuffmarmot", "dripglass_choir", "fen_rainwick", "fen_echoburl", "fen_lanternsnail", "boss", "imp", "cloudray", "skeleton"):
        assert f"art/enemies/{name}.png" in retained
    # All independently packaged artifacts must be byte unchanged.
    other = lambda r: {p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in (r / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert (base / "index.wasm").read_bytes() == (candidate / "index.wasm").read_bytes()
    print(f"EXCLUSIVE_ENCOUNTER_ATLAS_PACK_OK {len(moved)} entries, {sum(boot0[x][1] for x in moved)} original bytes; other changes {changed}")


if __name__ == "__main__" and len(sys.argv) == 3:
    check(Path(sys.argv[1]), Path(sys.argv[2]))
