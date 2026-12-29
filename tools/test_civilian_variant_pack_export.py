"""Fail-closed regional civilian atlas guard and exact exported-byte receipt."""
import hashlib
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

import split_web_pack as s
from test_cloud_trial_pack_export import inventory, later_pack


def owners_fixture():
    return ["art/capital_pixel/roam_var_" + id + ".png"
            for id in s.DETACHED_CIVILIAN_VARIANTS | s.RESIDENT_CIVILIAN_VARIANTS
            for _ in range(2)]


class GuardTests(unittest.TestCase):
    def fixture(self, edit=None, extra=None, owners=None):
        keep = ("roam_var_", "res://scripts/capital_species_3d.gd", "lebellia_population.json", "res://scripts/cloudgrove_celestial.gd", "res://scripts/cloudgrove_life_wave2.gd", "res://scripts/town_commons.gd", "res://scripts/town_domestic_courts.gd")
        guards = {"scripts/game.gd", "scripts/lebellia.gd", "scripts/settlement_ecosystem.gd",
                  "scripts/underroot/refuge_life.gd", "scripts/region_stream.gd"}
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for folder, ext in [("scripts", "*.gd"), ("content", "*.json")]:
                for path in (s.PROJECT / folder).rglob(ext):
                    name = path.relative_to(s.PROJECT).as_posix()
                    text = path.read_text(encoding="utf-8")
                    if not (name in guards or any(k in text for k in keep)):
                        continue
                    if edit and edit[0] == name:
                        text = edit[1](text)
                    target = root / name
                    target.parent.mkdir(parents=True, exist_ok=True)
                    target.write_text(text, encoding="utf-8")
            if extra:
                target = root / extra[0]
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_text(extra[1], encoding="utf-8")
            with patch.object(s, "PROJECT", root):
                return s.civilian_variant_atlases(owners_fixture() if owners is None else owners)

    def test_full_tree_membership(self):
        move, keep = s.civilian_variant_atlases(owners_fixture())
        self.assertEqual(len(move), 17)
        self.assertEqual(len(keep), 7)
        self.assertFalse(move & keep)
        self.assertTrue({"art/capital_pixel/roam_var_rat_russet.png",
                         "art/capital_pixel/roam_var_turtle_olive.png",
                         "art/capital_pixel/roam_var_rat_silver.png"} <= keep)
        self.assertEqual(self.fixture(), (move, keep))

    def test_new_literal_reader(self):
        with self.assertRaisesRegex(RuntimeError, "new source reader"):
            self.fixture(extra=("scripts/new.gd", 'var id="roam_var_owl_barn"'))

    def test_new_dynamic_reader(self):
        with self.assertRaisesRegex(RuntimeError, "resolver consumer graph"):
            self.fixture(extra=("scripts/new.gd", 'const C=preload("res://scripts/capital_species_3d.gd")'))

    def test_new_cloud_builder_reader(self):
        with self.assertRaisesRegex(RuntimeError, "region builder consumer changed"):
            self.fixture(extra=("scripts/new.gd", 'const Cloud=preload("res://scripts/cloudgrove_celestial.gd")'))


    def test_early_companion(self):
        with self.assertRaisesRegex(RuntimeError, "eager actor"):
            self.fixture(edit=("scripts/data.gd", lambda t: t.replace("roam_var_rat_russet", "roam_var_rat_blue")))

    def test_lite_fallback(self):
        with self.assertRaisesRegex(RuntimeError, "eager actor or fallback"):
            self.fixture(edit=("scripts/capital_species_3d.gd", lambda t: t.replace("roam_var_owl_snow", "roam_var_owl_barn")))

    def test_mainland_row(self):
        with self.assertRaisesRegex(RuntimeError, "ungated settlement"):
            self.fixture(edit=("scripts/town_commons.gd", lambda t: t.replace('"chimecross":["roam_farmer"', '"chimecross":["roam_var_frog_amber"')))

    def test_catalogue_change(self):
        with self.assertRaisesRegex(RuntimeError, "authored catalogue changed"):
            self.fixture(edit=("content/regions/lebellia_population.json", lambda t: t.replace("roam_var_rat_blue", "roam_var_rat_russet")))

    def test_gate_change(self):
        with self.assertRaisesRegex(RuntimeError, "travel or resolver gate|travel or resolver guard"):
            self.fixture(edit=("scripts/lebellia.gd", lambda t: t.replace('and not game.require_later_pack():', ':')))

    def test_missing_import(self):
        owners = owners_fixture()
        owners.remove("art/capital_pixel/roam_var_rat_blue.png")
        with self.assertRaisesRegex(RuntimeError, "closure changed"):
            self.fixture(owners=owners)


def check(base, candidate):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    move, keep = s.civilian_variant_atlases([x[0] for x in [*b.values(), *bl.values()]])
    moved = b.keys() - n.keys()
    assert moved == nl.keys() - bl.keys()
    assert {b[x][0] for x in moved} == move and len(moved) == 34
    assert all(b[x] == nl[x] for x in moved)
    assert all(bl[x] == nl[x] for x in bl)
    assert all(n[x] == b[x] for x in n)
    assert keep <= {row[0] for row in n.values()}
    assert not move & s.preloaded()
    others = lambda r: {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                        for p in (r / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert others(base) == others(candidate)
    assert (base / "index.wasm").read_bytes() == (candidate / "index.wasm").read_bytes()
    print(f"CIVILIAN_VARIANT_PACK_OK {len(move)} sources; {len(moved)} entries; {sum(b[x][1] for x in moved)} original bytes; all other payloads unchanged")


if __name__ == "__main__" and len(sys.argv) == 3:
    check(Path(sys.argv[1]), Path(sys.argv[2]))
