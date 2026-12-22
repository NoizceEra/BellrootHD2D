#!/usr/bin/env python3
"""Tests for tools/smoke_matrix_audit.py (retro checklist 55).

Run: python3 -m unittest discover -s tools -p test_smoke_matrix_audit.py -v
"""
import tempfile
import unittest
from pathlib import Path

import smoke_matrix_audit as audit_mod


def make_tree(root, smokes, proof="", extra_workflow="", ps1=""):
    (root / "tools").mkdir(parents=True)
    (root / ".github" / "workflows").mkdir(parents=True)
    for name in smokes:
        (root / "tools" / f"{name}.gd").write_text("extends SceneTree\n")
    if proof:
        (root / ".github" / "workflows" / "proof-run.yml").write_text(proof)
    if extra_workflow:
        (root / ".github" / "workflows" / "rc.yml").write_text(extra_workflow)
    if ps1:
        (root / "tools" / "audit_m1_m25.ps1").write_text(ps1)


PROOF = """jobs:
  proof-run:
    steps:
      - run: |
          run_case alpha alpha_smoke.gd
          run_case beta beta_smoke.gd --share
          run_case beta-mobile beta_smoke.gd --mobile
"""

PS1 = """$groups=@{
 'pre11'=@('gamma','delta')
 'M11'=@('epsilon')
}
foreach($group in $groups.Keys){ $script="tools/$($name)_smoke.gd" }
"""


class SmokeMatrixAuditTest(unittest.TestCase):
    def audit(self, smokes, covered_min=0, **kw):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            make_tree(root, smokes, **kw)
            return audit_mod.audit(root=root, covered_min=covered_min)

    def test_counts_covered_and_orphans_across_sources(self):
        result = self.audit(
            ["alpha_smoke", "beta_smoke", "gamma_smoke", "delta_smoke",
             "epsilon_smoke", "zeta_smoke", "lonely_smoke"],
            proof=PROOF, ps1=PS1,
            extra_workflow="run: godot --script tools/zeta_smoke.gd\n")
        self.assertEqual(result["total_smokes"], 7)
        self.assertEqual(result["covered"], 6)
        self.assertEqual(result["orphans"], ["lonely_smoke"])
        self.assertEqual(result["proof_cases"], 3)
        self.assertEqual(result["problems"], [])

    def test_ps1_group_keys_are_not_stems(self):
        result = self.audit(["gamma_smoke"], ps1=PS1)
        self.assertEqual(result["sources"]["audit_m1_m25.ps1"],
                         ["delta_smoke", "epsilon_smoke", "gamma_smoke"])

    def test_missing_matrix_reference_fails(self):
        result = self.audit(["alpha_smoke"], proof=PROOF)
        self.assertTrue(any("beta_smoke" in p for p in result["problems"]))

    def test_covered_below_floor_fails_but_orphans_do_not(self):
        result = self.audit(["alpha_smoke", "beta_smoke", "orphan_smoke"],
                            covered_min=3, proof=PROOF)
        self.assertEqual(len(result["problems"]), 1)
        self.assertIn("floor", result["problems"][0])
        ok = self.audit(["alpha_smoke", "beta_smoke", "orphan_smoke"],
                        covered_min=2, proof=PROOF)
        self.assertEqual(ok["problems"], [])
        self.assertEqual(ok["orphan_count"], 1)

    def test_duplicate_run_case_name_fails(self):
        proof = PROOF + "          run_case alpha beta_smoke.gd\n"
        result = self.audit(["alpha_smoke", "beta_smoke"], proof=proof)
        self.assertTrue(any("duplicate" in p for p in result["problems"]))

    def test_no_ci_sources_means_all_orphan_no_problems(self):
        result = self.audit(["alpha_smoke"])
        self.assertEqual(result["covered"], 0)
        self.assertEqual(result["orphan_count"], 1)
        self.assertEqual(result["problems"], [])


if __name__ == "__main__":
    unittest.main()
