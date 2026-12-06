"""Unit tests for the M25 save fixture integrity checker."""
import unittest
from check_save_fixtures import check_save

BASE = {
    "class": "staff", "level": 1, "xp": 0,
    "pos": [0.0, 5.0], "flags": {}, "party": [],
    "waystones": ["Chimecross"], "builds": {}, "options": {}
}

class SaveFixtureChecks(unittest.TestCase):
    def test_good_current_save(self):
        self.assertEqual(check_save(BASE), [])

    def test_older_save_without_optional_fields(self):
        self.assertEqual(check_save({k: BASE[k] for k in ("class", "level", "xp", "pos")}), [])

    def test_invalid_position(self):
        self.assertTrue(check_save({**BASE, "pos": [0]}))
        self.assertTrue(check_save({**BASE, "pos": [float("nan"), 2]}))

    def test_invalid_numeric_values(self):
        self.assertTrue(check_save({**BASE, "level": True}))
        self.assertTrue(check_save({**BASE, "xp": -1}))

    def test_invalid_nested_fields(self):
        self.assertTrue(check_save({**BASE, "flags": []}))
        self.assertTrue(check_save({**BASE, "party": [5]}))

    def test_bad_root(self):
        self.assertTrue(check_save(["not a save"]))

if __name__ == "__main__":
    unittest.main()
