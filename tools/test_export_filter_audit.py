"""Contract for tools/export_filter_audit.py on synthetic trees.

Run: python3 -m unittest discover -s tools -p test_export_filter_audit.py -v
"""
import tempfile
import unittest
from pathlib import Path

import export_filter_audit as audit_mod


def _write(root: Path, relative: str, data: bytes = b"x" * 64) -> None:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


class ExportFilterAudit(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        _write(self.root, "export_presets.cfg", (
            'include_filter="art/vfx/*.json"\n'
            'exclude_filter="art/vfx/fire/brazier/brazier.*, '
            'art/ambience/dead.ogg"\n').encode())
        _write(self.root, "scripts/combat.gd",
               b'const FX := ["fire/fireball"]\n')
        _write(self.root, "scripts/sfx.gd",
               b'const BEDS := {"village": "res://art/ambience/home.ogg"}\n')
        _write(self.root, "art/vfx/fire/fireball/fireball.png")
        _write(self.root, "art/vfx/fire/brazier/brazier.png")
        _write(self.root, "art/ambience/home.ogg")
        _write(self.root, "art/ambience/dead.ogg")
        self._essential = audit_mod.ESSENTIAL_VFX
        audit_mod.ESSENTIAL_VFX = ("fire/fireball",)

    def tearDown(self):
        audit_mod.ESSENTIAL_VFX = self._essential
        self.tmp.cleanup()

    def test_classified_tree_passes(self):
        result = audit_mod.audit(self.root)
        self.assertEqual(result["problems"], [])
        self.assertEqual(result["vfx"]["unclassified"], [])
        self.assertEqual(result["ambience"]["dead_shipped"], [])

    def test_new_vfx_defaulting_in_fails(self):
        _write(self.root, "art/vfx/ice/newfx/newfx.png")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["vfx"]["unclassified"],
                         ["art/vfx/ice/newfx/newfx.png"])
        self.assertTrue(result["problems"])

    def test_unreferenced_ambience_shipping_fails(self):
        _write(self.root, "art/ambience/orphan.ogg")
        result = audit_mod.audit(self.root)
        self.assertEqual(result["ambience"]["dead_shipped"],
                         ["art/ambience/orphan.ogg"])

    def test_stale_allowlist_entry_fails(self):
        audit_mod.ESSENTIAL_VFX = ("fire/fireball", "holy/gone")
        result = audit_mod.audit(self.root)
        self.assertTrue(any("holy/gone" in p for p in result["problems"]))


if __name__ == "__main__":
    unittest.main()
