"""Classification contract for tools/run_smokes.py (no Godot needed).

Run: python3 -m unittest discover -s tools -p test_run_smokes.py -v
"""
import unittest

import contextlib
import io
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from unittest.mock import patch

from run_smokes import (Case, case_command, case_save_environment, classify,
                        discover, display_available, failed_count, load_batch,
                        load_plan, main, matches_engine_version)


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


class LoadBatch(unittest.TestCase):
    def test_parses_comments_blanks_gd_suffix_and_dupes(self):
        with tempfile.TemporaryDirectory() as tmp:
            batch = Path(tmp) / "core.txt"
            batch.write_text("# header\n\nalpha_smoke\nbeta_smoke.gd  # note\nalpha_smoke\n")
            self.assertEqual(load_batch(batch), ["alpha_smoke", "beta_smoke"])


class StrictPlan(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.path = self.root / "plan.json"
        self.cases = [
            {"name": "touch-standard", "smoke": "m15_touch_smoke",
             "display": "headless", "args": [], "success": ["TOUCH_PASS"]},
            {"name": "touch-lite", "smoke": "m15_touch_smoke",
             "display": "headless", "args": ["--lite"], "success": ["TOUCH_PASS"]},
            {"name": "layout", "smoke": "m25_ui_layout_smoke",
             "display": "graphical", "args": [], "success": ["M25_MOBILE_CALLINGS_PASS"]},
        ]
        self.known = {"m15_touch_smoke", "m25_ui_layout_smoke"}

    def write(self, cases=None):
        self.path.write_text(json.dumps({"schema": 1, "godot_version": "4.7.2",
                                         "cases": self.cases if cases is None else cases}))
        return self.path

    def test_duplicate_smoke_profiles_have_distinct_case_names(self):
        version, cases = load_plan(self.write(), self.known)
        self.assertEqual(version, "4.7.2")
        self.assertEqual(cases, [Case("touch-standard", "m15_touch_smoke", success=("TOUCH_PASS",)),
                                 Case("touch-lite", "m15_touch_smoke", args=("--lite",), success=("TOUCH_PASS",)),
                                 Case("layout", "m25_ui_layout_smoke", "graphical", success=("M25_MOBILE_CALLINGS_PASS",))])

    def test_engine_version_matching_is_not_a_prefix_test(self):
        self.assertTrue(matches_engine_version("4.7.2.stable.official.test", "4.7.2"))
        self.assertTrue(matches_engine_version("4.8.stable.official.test", "4.8"))
        self.assertFalse(matches_engine_version("4.7.2.stable.official.test", "4.7"))
        self.assertFalse(matches_engine_version("4.7.20.stable.official.test", "4.7.2"))
        self.assertFalse(matches_engine_version("4.8beta", "4.8"))

    def test_checked_in_ui_foundation_plan_starts_real_smokes(self):
        path = Path(__file__).parent / "qa_plans" / "ui_foundation.json"
        version, cases = load_plan(path, set(discover([])))
        self.assertEqual(version, "4.7.2")
        self.assertEqual(len(cases), 7)
        self.assertEqual(sum(c.display == "graphical" for c in cases), 1)
        touch = [c for c in cases if c.smoke == "m15_touch_smoke"]
        self.assertEqual([c.args for c in touch], [(), ("--lite",)])
        audio = next(c for c in cases if c.smoke == "ui_touch_audio_smoke")
        self.assertIn("UI_TOUCH_RELEASE_PASS", audio.success)
        self.assertEqual(audio.forbidden, ("ObjectDB instances were leaked", "ObjectDB instance was leaked",
                                          "resources still in use at exit", "resource still in use at exit"))
        guidance = next(c for c in cases if c.smoke == "campaign_guidance_smoke")
        self.assertEqual(guidance.args, ("--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains"))

    def test_rejects_empty_duplicate_unknown_and_unsafe(self):
        for bad in ([], [self.cases[0], self.cases[0]],
                    [dict(self.cases[0], name="../outside")],
                    [dict(self.cases[0], smoke="missing_smoke")],
                    [dict(self.cases[0], display="auto")],
                    [dict(self.cases[0], args=["--world-url=wss://example.com"])],
                    [dict(self.cases[0], args=["--lite", "--lite"])],
                    [dict(self.cases[0], args="--lite")],
                    [dict(self.cases[0], args=[{}])],
                    [dict(self.cases[0], success=[])],
                    [dict(self.cases[0], success=["x", "x"])],
                    [dict(self.cases[0], success="PASS")],
                    [dict(self.cases[0], forbidden="leak")],
                    [dict(self.cases[0], forbidden=[""])],
                    [dict(self.cases[0], forbidden=["leak", "leak"])],
                    [dict(self.cases[0], forbidden=["TOUCH_PASS"])],
                    [dict(self.cases[0], forbidden=[None])],
                    [dict(self.cases[0], ignored=True)]):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                load_plan(self.write(bad), self.known)

    def test_launch_options_are_not_engine_flags_for_mobile_and_campaign(self):
        case = Case("guidance", "campaign_guidance_smoke", args=(
            "--qa-underroot-charter", "--qa-underroot-routes", "--qa-great-plains"))
        cmd = case_command("godot", case, self.root)
        self.assertEqual(cmd[:2], ["godot", "--headless"])
        self.assertEqual(cmd[-4:], ["--", *case.args])
        layout = case_command("godot", Case("layout", "m25_ui_layout_smoke", "graphical"), self.root)
        self.assertNotIn("--headless", layout)
        self.assertIn("gl_compatibility", layout)
        strict_layout = case_command("godot", Case("layout", "m25_ui_layout_smoke", "graphical"), self.root, isolated=True)
        self.assertEqual(strict_layout[-2:], ["--", "--chimecross-playtest"])

    def test_linux_missing_display_is_not_a_pass(self):
        self.assertFalse(display_available({}, "linux"))
        self.assertTrue(display_available({"WAYLAND_DISPLAY": "wayland-0"}, "linux"))
        self.assertTrue(display_available({"DISPLAY": ":99"}, "linux"))
        self.assertTrue(display_available({}, "win32"))

    def test_fresh_isolated_saves_and_no_shared_world_url(self):
        with patch.dict(os.environ, {"BELLROOT_WORLD_URL": "wss://example.com"}):
            env, first = case_save_environment(self.root, "x", True)
            (first / "save.json").write_text("disposable fixture")
            env2, second = case_save_environment(self.root, "x", True)
        self.assertNotEqual(first, second)
        self.assertFalse((second / "save.json").exists())
        self.assertNotIn("BELLROOT_WORLD_URL", env2)
        self.assertEqual(env["BELLROOT_QA_SAVE_ROOT"], str(first))
        self.assertEqual(env2["BELLROOT_QA_SAVE_ROOT"], str(second))
        for key in ("XDG_DATA_HOME", "XDG_CONFIG_HOME", "XDG_CACHE_HOME", "APPDATA", "LOCALAPPDATA"):
            self.assertNotEqual(env[key], env2[key])
            self.assertTrue(Path(env2[key]).is_dir())
            self.assertEqual(Path(env2[key]).parent, second.parent)
        self.assertNotEqual(env["HOME"], env2["HOME"])
        self.assertEqual(env2["HOME"], env2["USERPROFILE"])

    def test_strict_failure_count_includes_skips_and_timeouts(self):
        counts = {"PASS": 3, "FAIL": 0, "SKIP": 1, "TIMEOUT": 1}
        self.assertEqual(failed_count(counts, True, True), 2)
        self.assertEqual(failed_count(counts, False, False), 1)
        self.assertEqual(failed_count(counts, False, True), 0)

    def test_actual_cli_strict_gate_does_not_call_graphical_case_without_display(self):
        self.write()
        report = self.root / "result.json"
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot",
                "--keep-logs", str(self.root / "logs"), "--json", str(report)]
        calls = []

        def fake_run(cmd, **kwargs):
            calls.append((cmd, kwargs))
            if "--version" in cmd:
                return subprocess.CompletedProcess(cmd, 0, "4.7.2.stable.official.test\n", "")
            return subprocess.CompletedProcess(cmd, 0, "TOUCH_PASS", "")

        with patch.object(sys, "argv", argv), patch("run_smokes.subprocess.run", side_effect=fake_run), \
                patch("run_smokes.display_available", return_value=False), contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(main(), 1)
        self.assertEqual(len(calls), 3)  # version plus two headless cases.
        self.assertEqual(calls[2][0][-3:], ["--", "--chimecross-playtest", "--lite"])
        data = json.loads(report.read_text())
        self.assertTrue(data["strict"])
        self.assertEqual(data["engine_version"], "4.7.2.stable.official.test")
        self.assertEqual(data["counts"], {"PASS": 2, "FAIL": 0, "SKIP": 1, "TIMEOUT": 0})
        self.assertEqual([row["case"] for row in data["rows"]], ["touch-standard", "touch-lite", "layout"])
        self.assertTrue(all(Path(row["log"]).is_file() for row in data["rows"]))
        self.assertIn("no display available", data["rows"][-1]["line"])

    def test_cli_rejects_wrong_engine_and_partial_strict_plan(self):
        self.write()
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot"]
        for extra in (["--filter", "touch"], ["--timeout-ok"], ["--shard", "1/2"]):
            with patch.object(sys, "argv", argv + extra), contextlib.redirect_stderr(io.StringIO()), \
                    self.assertRaises(SystemExit) as exc:
                main()
            self.assertEqual(exc.exception.code, 2)
        with patch.object(sys, "argv", argv), patch("run_smokes.engine_version", return_value="4.8.stable"), \
                contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit) as exc:
            main()
        self.assertEqual(exc.exception.code, 2)

    def test_exit_zero_without_completion_marker_fails_strict_plan(self):
        self.write([self.cases[0]])
        report = self.root / "no-marker.json"
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot",
                "--keep-logs", str(self.root / "logs"), "--json", str(report)]

        def fake_run(cmd, **kwargs):
            if "--version" in cmd:
                return subprocess.CompletedProcess(cmd, 0, "4.7.2.stable.official.test\n", "")
            # A clean engine exit alone is not evidence the assertion ran.
            return subprocess.CompletedProcess(cmd, 0, "Godot Engine", "")

        with patch.object(sys, "argv", argv), patch("run_smokes.subprocess.run", side_effect=fake_run), \
                contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(main(), 1)
        data = json.loads(report.read_text())
        self.assertEqual(data["counts"]["FAIL"], 1)
        self.assertIn("completion evidence absent", data["rows"][0]["line"])

    def test_completed_receipt_does_not_mask_script_errors_or_blit_warning(self):
        self.write([self.cases[0]])
        report = self.root / "script-error.json"
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot",
                "--keep-logs", str(self.root / "logs"), "--json", str(report)]
        fixtures = [
            ("TOUCH_PASS\nSCRIPT ERROR: Parse Error: invalid token", 1),
            ('TOUCH_PASS\nERROR: Failed to load script "res://x.gd" with error "Parse error".', 1),
            ("TOUCH_PASS\nERROR: Image is compressed; blit_rect is not supported.", 0),
        ]
        for output, result in fixtures:
            def fake_run(cmd, **kwargs):
                if "--version" in cmd:
                    return subprocess.CompletedProcess(cmd, 0, "4.7.2.stable.official.test", "")
                return subprocess.CompletedProcess(cmd, 0, output, "")

            with self.subTest(output=output), patch.object(sys, "argv", argv), \
                    patch("run_smokes.subprocess.run", side_effect=fake_run), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(main(), result)

    def test_case_specific_shutdown_leak_is_not_a_strict_pass(self):
        forbidden = ["ObjectDB instances were leaked", "resources still in use at exit"]
        self.write([dict(self.cases[0], forbidden=forbidden), self.cases[1]])
        report = self.root / "audio-reject.json"
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot",
                "--keep-logs", str(self.root / "logs"), "--json", str(report)]
        for marker in forbidden:
            # A valid completion receipt and zero process exit cannot mask
            # explicitly forbidden engine shutdown evidence. Another case
            # without the restriction preserves prior legacy classification.
            def fake_run(cmd, **kwargs):
                if "--version" in cmd:
                    return subprocess.CompletedProcess(cmd, 0, "4.7.2.stable.official.test", "")
                return subprocess.CompletedProcess(cmd, 0, "TOUCH_PASS", "WARNING: 16 " + marker)
            with self.subTest(marker=marker), patch.object(sys, "argv", argv), \
                    patch("run_smokes.subprocess.run", side_effect=fake_run), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(main(), 1)
            data = json.loads(report.read_text())
            self.assertEqual(data["counts"], {"PASS": 1, "FAIL": 1, "SKIP": 0, "TIMEOUT": 0})
            self.assertEqual(data["rows"][0]["forbidden_evidence"], forbidden)
            self.assertIn("forbidden evidence observed", data["rows"][0]["line"])
            self.assertEqual(data["rows"][1]["forbidden_evidence"], [])

    def test_environmental_skip_and_timeout_still_fail_strict_cli(self):
        self.write([self.cases[0]])
        report = self.root / "strict-failure.json"
        argv = ["run_smokes", "--plan", str(self.path), "--godot", "fake-godot",
                "--keep-logs", str(self.root / "logs"), "--json", str(report)]
        for mode in ("SKIP", "TIMEOUT"):
            def fake_run(cmd, **kwargs):
                if "--version" in cmd:
                    return subprocess.CompletedProcess(cmd, 0, "4.7.2.stable.official.test", "")
                if mode == "SKIP":
                    return subprocess.CompletedProcess(cmd, 2, "fixture unavailable", "")
                raise subprocess.TimeoutExpired(cmd, 150, output=b"started", stderr=b"stalled")

            with self.subTest(mode=mode), patch.object(sys, "argv", argv), \
                    patch("run_smokes.subprocess.run", side_effect=fake_run), contextlib.redirect_stdout(io.StringIO()):
                self.assertEqual(main(), 1)
            data = json.loads(report.read_text())
            self.assertEqual(data["counts"][mode], 1)
            if mode == "TIMEOUT":
                self.assertIn("stalled", Path(data["rows"][0]["log"]).read_text())


if __name__ == "__main__":
    unittest.main()
