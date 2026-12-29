"""Classifier tests only: these fabricated dictionaries are never loaded in game."""
import copy
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

import run_earned_northwatch as target

class ReceiptTests(unittest.TestCase):
    def setUp(self):
        self.scratch = tempfile.TemporaryDirectory()
        self.addCleanup(self.scratch.cleanup)
        p = Path(self.scratch.name)
        self.src, self.out = p/"input.json", p/"output.json"
        self.old = {"class":"bow","level":33,"xp":690,"pos":[3,8.5],
                    "_checksum":"old","saved_at":1,
                    "flags":{"chests":["prior"],"gear":{"weapon":"w_bow0"},
                             "companion":"drizzlet","sky":"free","coins":7880,
                             "bag":{"shard":6}}}
        self.new = copy.deepcopy(self.old)
        self.new["_checksum"], self.new["saved_at"] = "new", 2
        self.new["flags"]["chests"] += target.FLAGS
        self.report = {"passed": True, "failures":0, "alive":True, "checks":40,
                       "input_sha256":target.SAVE_SHA,"steps":["reentry","northwatch","lift"],
                       "gated_lift":True,"underroot_open":True,"city_owed":"",
                       "charter":"unoffered","repeat_distances":[.95,1.0],
                       "calling":"bow","level":33,"xp":690,"coins":7880,
                       "gear":{"weapon":"w_bow0"},"companion":"drizzlet","choice":"free"}

    def check(self, expected, code=0, tail=""):
        self.src.write_text(json.dumps(self.old))
        self.out.write_text(json.dumps(self.new))
        log = target.MARKER + json.dumps(self.report) + "\n" + tail
        with patch.object(target,"digest",side_effect=lambda p:target.SAVE_SHA if p==self.src else "output"):
            found=target.classify(log,code,self.src,self.out)
        self.assertEqual(found["status"],expected,found)

    def test_valid(self): self.check("PASS")
    def test_duplicate(self):
        self.new["flags"]["chests"].append(target.FLAGS[0])
        self.check("FAIL")
    def test_early_charter(self):
        self.new["flags"]["underroot_charter"]={"accepted":True}
        self.check("FAIL")
    def test_xp_grant(self):
        self.new["xp"]+=1
        self.report["xp"]+=1
        self.check("FAIL")
    def test_material_grant(self):
        self.new["flags"]["bag"]["shard"]+=1
        self.check("FAIL")
    def test_teleport(self):
        self.new["pos"]=[395,-57]
        self.check("FAIL")
    def test_gate_not_tested(self):
        self.report["gated_lift"]=False
        self.check("FAIL")
    def test_repeat_outside_radius(self):
        self.report["repeat_distances"]=[1.101,.9]
        self.check("FAIL")
    def test_bad_exit(self): self.check("FAIL",code=1)
    def test_duplicate_marker(self): self.check("FAIL",tail=target.MARKER + json.dumps(self.report))
    def test_error_diagnostic(self): self.check("FAIL",tail="SCRIPT ERROR: Parse Error: failure")

if __name__=="__main__":
    unittest.main()
