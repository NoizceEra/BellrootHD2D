"""Exact archive parity and mixed-region room ownership regression tests."""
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
        paths = {"scripts/game.gd", "scripts/interiors.gd", "scripts/lebellia.gd"}
        paths |= {"scripts/" + builder for builder, _, _ in splitter.DETACHED_ROOM_KITS.values()}
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            for item in paths:
                body = (splitter.PROJECT / item).read_text(encoding="utf-8")
                if edit and edit[0] == item:
                    body = edit[1](body)
                target = root / item
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(body, encoding="utf-8")
            for kit, (_, all_rows, _) in splitter.DETACHED_ROOM_KITS.items():
                for id in (x for ids in all_rows.values() for x in ids):
                    target = root / "art/models" / kit / (id + ".glb")
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.touch()
            if extra:
                target = root / extra[0]
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(extra[1], encoding="utf-8")
            with patch.object(splitter, "PROJECT", root):
                return splitter.detached_room_glbs()

    def test_exact_membership(self):
        selected = self.fixture()
        self.assertEqual(len(selected), 42)
        self.assertNotIn("art/models/smithy_throne_interiors_b14/smithy_tuning_fork_bench.glb", selected)
        self.assertIn("art/models/smithy_throne_interiors_b14/skyhall_petition_scroll_table.glb", selected)
        for kit, (_, rows, late) in splitter.DETACHED_ROOM_KITS.items():
            for room, ids in rows.items():
                for id in ids:
                    self.assertEqual(f"art/models/{kit}/{id}.glb" in selected, room in late)

    def test_new_consumer_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=("scripts/starter.gd", 'var k="smithy_throne_interiors_b14"'))

    def test_new_builder_caller_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=("scripts/early_room.gd", 'load("res://scripts/smithy_throne_b14_interior_props.gd").build(world, "throne", c)'))

    def test_room_move_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/interiors.gd", lambda s:s.replace('Vector3(-20, 0, -176.5)', 'Vector3(0, 0, 0)')))

    def test_new_plan_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/smithy_throne_b14_interior_props.gd", lambda s:s.replace('"smithy": [','"inn": [')))

    def test_builder_bypass_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/smithy_throne_b14_interior_props.gd", lambda s:s.replace('for row in PLAN[id]:','for row in PLAN.throne:')))

    def test_sky_gate_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/game.gd", lambda s:s.replace('if not require_later_pack():','if false:')))

    def test_capital_gate_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(edit=("scripts/lebellia.gd", lambda s:s.replace('and not game.require_later_pack():','and false:')))


def check(base, candidate):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    selected = splitter.detached_room_glbs()
    moved = b.keys() - n.keys()
    assert moved == nl.keys() - bl.keys()
    assert {b[x][0] for x in moved} == selected
    assert all(b[x] == nl[x] for x in moved), "authored GLB import/remap payload changed"
    assert all(bl[x] == nl[x] for x in bl)
    assert all(b[x] == n[x] for x in n), "unrelated boot payload changed"
    assert not selected & splitter.preloaded()
    retained = {v[0] for v in n.values()}
    for kit, (_, rows, late) in splitter.DETACHED_ROOM_KITS.items():
        for room, ids in rows.items():
            for id in ids:
                assert (f"art/models/{kit}/{id}.glb" in retained) == (room not in late)
    other = lambda r: {p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in (r / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert (base / "index.wasm").read_bytes() == (candidate / "index.wasm").read_bytes()
    print(f"DETACHED_ROOM_PACK_OK {len(selected)} sources, {len(moved)} entries, {sum(b[x][1] for x in moved)} original bytes; no other changes")


if __name__ == "__main__" and len(sys.argv) == 3:
    check(Path(sys.argv[1]), Path(sys.argv[2]))
