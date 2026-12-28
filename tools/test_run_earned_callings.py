"""The earned-opening orchestrator must fail closed on incomplete receipts."""
import json
import unittest
from run_earned_callings import MARKER, classify_case


class ReceiptTests(unittest.TestCase):
    def setUp(self):
        self.report = dict(calling="bow", passed=True, alive=True, failures=0,
                           checks=18, level=2, xp=26, kills=4, wood=1,
                           casts_by_slot=[7, 1, 2, 0], gear={"weapon":"w_bow0", "armour":"a_medium0"})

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

    def test_missing_actual_earned_evidence(self):
        for patch in ({"level":1}, {"kills":3}, {"wood":0}, {"casts_by_slot":[0,1,1,1]},
                      {"alive":False}, {"failures":1}, {"calling":"hammer"}, {"checks":0},
                      {"passed":False}, {"level":"2"}, {"kills":True}, {"gear":None}):
            self.assertEqual(self.row(patch)["status"], "FAIL", patch)


if __name__ == "__main__":
    unittest.main()
