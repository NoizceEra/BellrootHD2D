"""Classification contract for tools/run_smokes.py (no Godot needed).

Run: python3 -m unittest discover -s tools -p test_run_smokes.py -v
"""
import unittest

import tempfile
from pathlib import Path

from run_smokes import classify, discover, load_batch


class Classify(unittest.TestCase):
    def test_clean_pass(self):
        self.assertEqual(classify(0, "smoke: 12 checks, 0 failures"), "PASS")

    def test_environmental_skip(self):
        self.assertEqual(classify(2, "fixture absent"), "SKIP")

    def test_two_failures_is_not_a_skip(self):
        # Regression: smokes that quit(failures) exit 2 on exactly two
        # failures; the runner used to report SKIP and exit 0.
        self.assertEqual(classify(2, "x_smoke: 2 failure(s)"), "FAIL")
        self.assertEqual(classify(2, "ROOTWILD FAILURES 2"), "FAIL")
        self.assertEqual(classify(2, "failures: 2"), "FAIL")

    def test_failure_markers_beat_exit_zero(self):
        self.assertEqual(classify(0, "ROYAL_AUDIO_FAIL bed"), "FAIL")
        self.assertEqual(classify(0, "FAIL: nope"), "FAIL")
        self.assertEqual(classify(0, "SCRIPT ERROR: boom"), "FAIL")

    def test_nonzero_exit_fails(self):
        self.assertEqual(classify(1, ""), "FAIL")
        self.assertEqual(classify(3, ""), "FAIL")


class Discover(unittest.TestCase):
    def test_discovers_repo_smokes(self):
        names = discover([])
        self.assertGreater(len(names), 300)
        self.assertIn("royal_music_smoke", names)

    def test_filter(self):
        names = discover(["underroot_vault_*"])
        self.assertTrue(names)
        self.assertTrue(all(n.startswith("underroot_vault_") for n in names))


if __name__ == "__main__":
    unittest.main()


class LoadBatch(unittest.TestCase):
    def test_parses_comments_blanks_gd_suffix_and_dupes(self):
        with tempfile.TemporaryDirectory() as tmp:
            batch = Path(tmp) / "core.txt"
            batch.write_text("# header\n\nalpha_smoke\nbeta_smoke.gd  # note\nalpha_smoke\n")
            self.assertEqual(load_batch(batch), ["alpha_smoke", "beta_smoke"])
