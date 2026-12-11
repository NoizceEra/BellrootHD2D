"""Cross-version M25 validation contract: mirror scripts/save_store.gd."""
import copy
import unittest
from check_save_fixtures import check_save

BASE = {
    "class": "bellstaff", "level": 1, "xp": 0,
    "pos": [0.0, 5.0], "flags": {}, "party": [],
    "waystones": ["Chimecross"], "builds": {}, "options": {},
}

class SaveFixtureChecks(unittest.TestCase):
    def valid(self, changes):
        data = copy.deepcopy(BASE)
        data.update(changes)
        self.assertEqual(check_save(data), [])

    def invalid(self, *path_and_value):
        data = copy.deepcopy(BASE)
        *path, value = path_and_value
        obj = data
        for key in path[:-1]:
            obj = obj.setdefault(key, {})
        obj[path[-1]] = value
        self.assertNotEqual(check_save(data), [], str(path))

    def test_current_minimal_save(self):
        self.valid({})

    def test_legacy_class_with_required_flags(self):
        self.valid({"class": "priest", "party": ["archer"], "options": {}})
        self.valid({"class": "ice", "flags": {"talked": True}})

    def test_legacy_absent_optional_fields(self):
        self.assertEqual(check_save({k: BASE[k] for k in
                                    ("class", "level", "xp", "pos", "flags")}), [])

    def test_known_class_rejection(self):
        self.invalid("class", "staff")
        self.invalid("class", "")

    def test_missing_required_flags(self):
        data = copy.deepcopy(BASE)
        del data["flags"]
        self.assertNotEqual(check_save(data), [])

    def test_invalid_position(self):
        for v in ([0], [float("nan"), 2], [float("inf"), 0],
                  [True, 2], [0, "bad"]):
            self.invalid("pos", v)

    def test_invalid_numeric_values(self):
        for v in (True, -1, 1.5, float("inf"), float("nan")):
            self.invalid("xp", v)
        for v in (False, 0, 2.5, float("inf")):
            self.invalid("level", v)

    def test_invalid_core_containers(self):
        for field, bad in (
            ("flags", []), ("party", {}), ("party", [5]),
            ("waystones", [False]), ("builds", {"bellstaff": []}),
            ("options", []),
        ):
            self.invalid(field, bad)

    def test_invalid_flags_containers(self):
        for field, bad in (("quests", []), ("bag", []),
                           ("roster", {}), ("murmurs", {}),
                           ("look", []), ("bells_restored", {}),
                           ("dungeons", [])):
            self.invalid("flags", field, bad)

    def test_invalid_flags_counters_and_conditions(self):
        self.invalid("flags", "coins", -3)
        self.invalid("flags", "belfry", 2.5)
        self.invalid("flags", "done", 1)
        self.invalid("flags", "sky", 9)
        self.invalid("flags", "sky", "unknown")
        self.invalid("flags", "regional_resonance", {"Chimecross": -2})
        self.invalid("flags", "bag", {"shard": False})
        self.invalid("flags", "gear", {"weapon": 7})
        self.invalid("flags", "look", {"field_wardrobe": ["bad"]})
        self.invalid("flags", "look", {"field_wardrobe": {"head": 1}})

    def test_bad_quest_records(self):
        for value in (None, "done", {"n": -1}, {"n": 1.5},
                      {"done": 1}, {"n": 0}, {"done": False}):
            self.invalid("flags", "quests", {"m24_lantern": value})

    def test_bad_roster_and_murmurs(self):
        self.invalid("flags", "roster", ["a"])
        self.invalid("flags", "roster", [{"level": 0}])
        self.invalid("flags", "roster", [{"class": "bellstaff", "level": 2, "xp": 0, "build": {}}])
        self.invalid("flags", "roster", [{"mastery": {"staff": -5}}])
        self.invalid("flags", "murmurs", [None])

    def test_bad_options(self):
        self.invalid("options", {"music": 4})
        self.invalid("options", {"volume": float("inf")})
        self.invalid("options", {"touch": 9})

    def test_valid_field_wardrobe_visual_save(self):
        self.valid({"flags": {"look": {"head": "horns", "dye": "",
            "field_wardrobe": {"head": "mistcap", "staff": "foxfire-staff"}}}})

    def test_m24_completed_and_finite(self):
        self.valid({"flags": {"done": True, "chorus": True,
                             "quests": {"m24_watch": {"n": 3, "done": True},
                                        "m24_lantern": {"n": 0, "done": True}},
                             "sky": "tie", "bag": {"potion_red": 2}}})

    def test_unknown_new_optional_keys_preserved(self):
        self.valid({"flags": {"future_chapter": {"mystery": True}},
                    "future_root": {"available": True}})

    def test_w23_legacy_oath(self):
        sites = ["orchard_marker", "root_tablet", "fog_milestone", "rime_reliquary", "storm_lens"]
        seals = ["siltvault", "sunken", "forge", "deep"]
        self.valid({"flags": {"renaissance": {"expeditions": 9}}})
        self.valid({"flags": {"restored_sites": sites, "renaissance": {
            "expeditions": 4, "expedition_seals": seals, "pledge": "keepers", "legacy_oath": "keepers"}}})
        for bad in (["sunken", "sunken"], ["missing"], [{}], "sunken"):
            self.invalid("flags", "renaissance", {"expeditions": 4, "expedition_seals": bad})
        self.invalid("flags", "renaissance", {"expeditions": 0, "expedition_seals": ["sunken"]})
        self.invalid("flags", "renaissance", {"legacy_oath": "keepers", "pledge": "keepers"})

    def test_w23_oath_trial(self):
        sites = ["orchard_marker", "root_tablet", "fog_milestone", "rime_reliquary", "storm_lens"]
        seals = ["siltvault", "sunken", "forge", "deep"]
        for oath in ("keepers", "wayfarers"):
            flags = {"restored_sites": sites, "renaissance": {"expeditions": 4, "expedition_seals": seals, "pledge": oath, "legacy_oath": oath, "oath_trial": oath}}
            self.valid({"flags": flags})
            flags["renaissance"]["oath_trial"] = "invalid"
            self.assertTrue(check_save({**BASE, "flags": flags}))
        self.invalid("flags", "renaissance", {"oath_trial": "keepers"})

    def test_living_world(self):
        self.valid({"flags": {"restored_sites": ["orchard_marker"], "community_tiers": {"orchard_marker": 3},
                              "chorlings": ["mossbell"], "chorling_bond": {"mossbell": 30},
                              "living_world": {"commissions": {"orchard_marker": {"week": 2990, "renown": 3}}, "evolved": ["mossbell"]}}})
        for bad in ({"evolved": ["mossbell"]}, {"evolved": ["mossbell", "mossbell"]},
                    {"commissions": {"missing": {"week": 1, "renown": 3}}},
                    {"commissions": {"orchard_marker": {"week": -1, "renown": 3}}},
                    {"commissions": {"orchard_marker": {"week": 1, "renown": 100}}}, []):
            self.invalid("flags", "living_world", bad)

    def test_bad_root(self):
        self.assertTrue(check_save(["not a save"]))

if __name__ == "__main__":
    unittest.main()
