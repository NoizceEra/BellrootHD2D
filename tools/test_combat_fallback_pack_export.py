"""Exact fallback VFX residency guard and actual PCK movement receipt."""
import hashlib
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import split_web_pack as splitter
from test_cloud_trial_pack_export import inventory, later_pack


def authored_ids():
    moved, primary = set(), set()
    for rows in splitter.COMBAT_FALLBACK_ROWS.values():
        for _, first, ids in rows:
            moved.update(ids)
            primary.add(first)
    return moved, primary


def fixture_owners():
    moved, primary = authored_ids()
    return [source for source in splitter.combat_sheet_sources(moved | primary)
            for _ in range(2 if source.endswith(".png") else 1)]


class GuardTests(unittest.TestCase):
    def fixture(self, edit=None, extra=None, owners=None):
        paths = ["scripts/combat.gd", "scripts/calling_vfx.gd", "scripts/pixelfx.gd", "scripts/main.gd"]
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for name in paths:
                text = (splitter.PROJECT / name).read_text(encoding="utf-8")
                if edit and edit[0] == name:
                    text = edit[1](text)
                target = root / name
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(text, encoding="utf-8")
            if extra:
                target = root / extra[0]
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(extra[1], encoding="utf-8")
            with patch.object(splitter, "PROJECT", root):
                return splitter.combat_fallback_sources(fixture_owners() if owners is None else owners)

    def test_membership(self):
        moved, first = self.fixture()
        m, f = authored_ids()
        self.assertEqual(len(m), 7)
        self.assertEqual(len(f), 6)
        self.assertEqual(moved, splitter.combat_sheet_sources(m))
        self.assertEqual(first, splitter.combat_sheet_sources(f))
        self.assertFalse(moved & first)
        self.assertIn("art/vfx/ice/ice-spikes/ice-spikes.png", moved)
        self.assertIn("art/vfx/nature/tornado/tornado.png", first)

    def test_priority_change_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "row changed"):
            self.fixture(edit=("scripts/combat.gd", lambda t: t.replace('"fire/fireball", "fire/flame-pillar"', '"fire/flame-pillar", "fire/fireball"')))

    def test_calling_fallback_priority_change_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "row changed"):
            self.fixture(edit=("scripts/calling_vfx.gd", lambda t: t.replace('"nature/tornado", "ice/ice-spikes"', '"ice/ice-spikes", "nature/tornado"')))

    def test_new_literal_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "new consumer"):
            self.fixture(extra=("scripts/other.gd", 'var id="ice-spikes"'))

    def test_new_generic_dynamic_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "dynamic selector"):
            self.fixture(extra=("scripts/other.gd", 'var fx = PixelFX.spawn(self, dynamic_id, position)'))

    def test_new_aliased_pixel_fx_script_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "script consumer changed"):
            self.fixture(extra=("scripts/other.gd", 'const Aliased = preload("res://scripts/pixelfx.gd")'))

    def test_new_direct_asset_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "new consumer"):
            self.fixture(extra=("content/skills/new.json", '{"fx":"art/vfx/fire/fire-ring/fire-ring.png"}'))

    def test_different_pick_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "selector changed"):
            self.fixture(edit=("scripts/pixelfx.gd", lambda t: t.replace('for id in candidates:', 'for id in candidates.duplicate().reverse():')))

    def test_missing_primary_import_rejected(self):
        owners = fixture_owners()
        owners.remove("art/vfx/nature/tornado/tornado.png")
        with self.assertRaisesRegex(RuntimeError, "closure changed"):
            self.fixture(owners=owners)

    def test_missing_primary_metadata_rejected(self):
        owners = fixture_owners()
        owners.remove("art/vfx/fire/fireball/fireball.json")
        with self.assertRaisesRegex(RuntimeError, "closure changed"):
            self.fixture(owners=owners)

    def test_missing_fallback_metadata_rejected(self):
        owners = fixture_owners()
        owners.remove("art/vfx/fire/fire-ring/fire-ring.json")
        with self.assertRaisesRegex(RuntimeError, "closure changed"):
            self.fixture(owners=owners)


def check(base, candidate):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    owners = [row[0] for row in b.values()] + [row[0] for row in bl.values()]
    selected, primary = splitter.combat_fallback_sources(owners)
    moved = b.keys() - n.keys()
    assert moved == nl.keys() - bl.keys()
    assert {b[x][0] for x in moved} == selected and len(moved) == 21
    assert all(b[x] == nl[x] for x in moved), "original fallback bytes changed"
    assert all(bl[x] == nl[x] for x in bl), "unrelated far payload changed"
    assert all(n[x] == b[x] for x in n), "unrelated boot payload changed"
    assert primary <= {row[0] for row in n.values()}
    assert not selected & splitter.preloaded()
    other = lambda r: {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                       for p in (r / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert (base / "index.wasm").read_bytes() == (candidate / "index.wasm").read_bytes()
    print(f"COMBAT_FALLBACK_PACK_OK {len(selected)} source paths, {len(moved)} entries, {sum(b[x][1] for x in moved)} original bytes; no other changes")


if __name__ == "__main__" and len(sys.argv) == 3:
    check(Path(sys.argv[1]), Path(sys.argv[2]))
