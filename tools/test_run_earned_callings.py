"""The earned-route orchestrator must fail closed on incomplete receipts."""
import json
import unittest
from run_earned_callings import MARKER, MATERIALS, classify_case


class ReceiptTests(unittest.TestCase):
    def setUp(self):
        self.report = dict(calling="bow", stage="opening", passed=True, alive=True, failures=0,
                           checks=18, level=2, xp=26, kills=4, wood=1,
                           opening_verified=True, rain_bell=False, chorling="drizzlet",
                           casts_by_slot=[7, 1, 1, 0], gear={"weapon":"w_bow0", "armour":"a_medium0"})

    def row(self, patch=None, code=0, suffix=""):
        return classify_case(MARKER + json.dumps(dict(self.report, **(patch or {}))) + "\n" + suffix, code, "bow")

    def test_valid(self):
        self.assertEqual(self.row()["status"], "PASS")

    def test_invalid_process_exit_or_timeout(self):
        for code in (1, 2, None):
            self.assertEqual(self.row(code=code)["status"], "FAIL")

    def test_missing_or_duplicate_receipt(self):
        self.assertEqual(classify_case("PASS", 0, "bow")["status"], "FAIL")
        self.assertEqual(self.row(suffix=MARKER + json.dumps(self.report))["status"], "FAIL")

    def test_script_error_even_with_good_receipt(self):
        self.assertEqual(self.row(suffix="SCRIPT ERROR: invalid call")["status"], "FAIL")
        self.assertEqual(self.row(suffix="ERROR: Failed to load script from resource")["status"], "FAIL")

    def test_missing_actual_earned_evidence(self):
        for patch in ({"level":1}, {"kills":3}, {"wood":0}, {"casts_by_slot":[0,1,1,1]},
                      {"alive":False}, {"failures":1}, {"calling":"hammer"}, {"checks":0},
                      {"passed":False}, {"level":"2"}, {"kills":True}, {"gear":None},
                      {"gear":{"weapon":"w_bow1", "armour":"a_medium0"}},
                      {"opening_verified":False}, {"chorling":"mossbell"}, {"stage":"bellsmith"}):
            self.assertEqual(self.row(patch)["status"], "FAIL", patch)

    def bellsmith_row(self, patch=None, stage="bellsmith", code=0, suffix=""):
        report = dict(self.report, stage="bellsmith", wood=0, silver=0, rain_bell=True,
                      materials_verified=True, durable_bell=True, taken=list(MATERIALS),
                      sluices=[], potions_bought=3)
        return classify_case(MARKER + json.dumps(dict(report, **(patch or {}))) + "\n" + suffix,
                             code, "bow", stage)

    def test_valid_bellsmith_and_stage_mismatch(self):
        self.assertEqual(self.bellsmith_row()["status"], "PASS")
        self.assertEqual(self.bellsmith_row(stage="opening")["status"], "FAIL")
        self.assertEqual(self.bellsmith_row(patch={"stage":"opening"})["status"], "FAIL")

    def test_bellsmith_requires_all_earned_materials_and_durable_craft(self):
        for patch in ({"materials_verified":False}, {"durable_bell":False}, {"rain_bell":False},
                      {"taken":list(MATERIALS[:-1])}, {"taken":[*MATERIALS, "wood1"]},
                      {"wood":3}, {"silver":1}, {"silver":False}, {"sluices":["south"]},
                      {"potions_bought":0}, {"opening_verified":False}, {"chorling":"mossbell"}):
            self.assertEqual(self.bellsmith_row(patch)["status"], "FAIL", patch)

    def test_bellsmith_no_pass_on_runtime_errors_or_timeout(self):
        self.assertEqual(self.bellsmith_row(code=None)["status"], "FAIL")
        self.assertEqual(self.bellsmith_row(suffix="SCRIPT ERROR: invalid call")["status"], "FAIL")

    def water_row(self, patch=None, code=0, suffix=""):
        report = dict(self.report, stage="water", wood=0, silver=0, rain_bell=True,
                      materials_verified=True, durable_bell=True, taken=list(MATERIALS),
                      sluices=["south", "north"], potions_bought=3, durable_south=True,
                      durable_water=True, tower_open=True, warden=False, objective="The Bell Tower")
        return classify_case(MARKER + json.dumps(dict(report, **(patch or {}))) + "\n" + suffix,
                             code, "bow", "water")

    def test_water_requires_earned_bell_and_each_durable_sluice(self):
        self.assertEqual(self.water_row()["status"], "PASS")
        for patch in ({"durable_south":False}, {"durable_water":False}, {"tower_open":False},
                      {"warden":True}, {"sluices":["north", "south"]}, {"sluices":["south"]},
                      {"sluices":["south", "south"]}, {"durable_bell":False}, {"stage":"bellsmith"},
                      {"objective":"Water Routes"}, {"chorling":"mossbell"}, {"potions_bought":0}):
            self.assertEqual(self.water_row(patch)["status"], "FAIL", patch)

    def test_water_no_pass_on_runtime_errors_or_timeout(self):
        self.assertEqual(self.water_row(code=None)["status"], "FAIL")
        self.assertEqual(self.water_row(suffix="SCRIPT ERROR: invalid call")["status"], "FAIL")
        self.assertEqual(self.bellsmith_row(stage="water")["status"], "FAIL")

    def homecoming_row(self, patch=None, code=0, suffix=""):
        report = dict(self.report, stage="homecoming", wood=0, silver=0, rain_bell=True,
                      materials_verified=True, durable_bell=True, taken=list(MATERIALS),
                      sluices=["south", "north"], potions_bought=3, durable_south=True,
                      durable_water=True, tower_open=True, warden=True, durable_warden=True,
                      homecoming=True, durable_homecoming=True, warden_casts=10,
                      warden_start_hp=1200.0, objective="The Other Bells")
        return classify_case(MARKER + json.dumps(dict(report, **(patch or {}))) + "\n" + suffix,
                             code, "bow", "homecoming")

    def test_homecoming_strict_evidence(self):
        self.assertEqual(self.homecoming_row()["status"], "PASS")
        for patch in ({"durable_warden": False}, {"durable_homecoming": False}, {"warden": False},
                      {"homecoming": False}, {"warden_casts": 0}, {"warden_casts": True},
                      {"warden_start_hp": 0}, {"warden_start_hp": True},
                      {"objective": "Homecoming"}, {"durable_water": False}, {"rain_bell": False},
                      {"alive": False}, {"gear": {"weapon": "w_bow1", "armour": "a_medium0"}}):
            self.assertEqual(self.homecoming_row(patch)["status"], "FAIL", patch)
        self.assertEqual(self.homecoming_row(code=None)["status"], "FAIL")
        self.assertEqual(self.homecoming_row(suffix="SCRIPT ERROR: invalid call")["status"], "FAIL")


    def test_otherbells_receipt(self):
        report = self.homecoming_row()["report"]
        report.update(stage="otherbells", objective="The Chorus", chorus=False,
                      durable_guardians=["rimewarden", "fogwarden", "stormwarden"],
                      guardian_casts={"rimewarden": 20, "fogwarden": 30, "stormwarden": 40},
                      guardian_full_hp={"rimewarden": 1000, "fogwarden": 1100, "stormwarden": 1200})
        def classify(patch):
            return classify_case(MARKER + json.dumps(dict(report, **patch)), 0, "bow", "otherbells")["status"]
        self.assertEqual(classify({}), "PASS")
        for patch in ({"durable_guardians":["rimewarden", "fogwarden", "fogwarden"]},
                      {"guardian_casts":{"rimewarden": 20, "fogwarden": 30, "stormwarden": 0}},
                      {"guardian_casts":{"rimewarden": 20, "fogwarden": 30, "stormwarden": 1.5}},
                      {"guardian_full_hp":{"rimewarden": 1000, "fogwarden": 1100}},
                      {"guardian_full_hp":{"rimewarden": 1000, "fogwarden": 1100, "stormwarden": float("inf")}},
                      {"chorus":True}, {"durable_homecoming":False}, {"objective":"The Other Bells"}):
            self.assertEqual(classify(patch), "FAIL", patch)

if __name__ == "__main__":
    unittest.main()
