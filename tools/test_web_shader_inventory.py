"""Offline attribution contract tests (synthetic, not rendered-game proof)."""
import unittest
import web_shader_inventory as inv


def totals():
    return {name: {"count": calls, "sum_ms": ms, "max_ms": mx} for name, calls, ms, mx in (
        ("compileShader", 4, 0.4, 0.1), ("getShaderParameter", 4, 40, 20),
        ("linkProgram", 2, 0.2, 0.1), ("getProgramParameter", 2, 150, 100),
    )}


def pair(tag="a"):
    return [
        {"shader_id": 2, "shader_type": 35633, "source_length": 100, "fingerprint": tag},
        {"shader_id": 3, "shader_type": 35632, "source_length": 300, "fingerprint": "f"},
    ]


def link(pid=1, at=11, shaders=None):
    return {"program_id": pid, "phase": "pre-draw", "start_ms": at - 1, "end_ms": at,
            "shaders": pair() if shaders is None else shaders}


def slow(pid=1, at=12, ms=50, pname=35714):
    return {"name": "getProgramParameter", "subject_id": pid, "pname": pname,
            "phase": "pre-draw", "start_ms": at, "end_ms": at+ms, "duration_ms": ms}


class ShaderInventoryTests(unittest.TestCase):
    def test_legacy_only_aggregate(self):
        r = inv.analyze_trace({"totals": totals()})
        self.assertFalse(r["attribution_available"])
        self.assertBothEqualities(r)

    def assertBothEqualities(self, r):
        self.assertTrue(r["count_equalities"]["program_query_count_equals_links"])
        self.assertTrue(r["count_equalities"]["shader_query_count_equals_compiles"])

    def test_same_sampled_pair_distinct_program_ids(self):
        a = inv.analyze_trace({
            "totals": totals(), "program_links": [link(1), link(4, 64, list(reversed(pair())))],
            "slow_calls": [slow(1), slow(4, 65, 100)],
            "phase_totals": {"pre-draw": {"getProgramParameter:0x8b82": {"count": 2, "sum_ms": 150, "max_ms": 100}}},
        })
        self.assertTrue(a["attribution_available"])
        self.assertEqual(a["phase_rows"][0]["pname"], "LINK_STATUS")
        self.assertEqual(a["complete_sampled_signature_families"], 1)
        g = a["sampled_families"][0]
        self.assertEqual(g["distinct_session_program_ids"], [1, 4])
        self.assertTrue(g["possible_repeat_across_program_ids"])
        self.assertEqual(g["captured_link_status_ms_lower_bound"], 150)

    def test_relink_same_program_matches_latest_ending_link(self):
        a = inv.analyze_trace({
            "totals": totals(), "phase_totals": {},
            "program_links": [link(8, 5, pair("old")), link(8, 50, pair("new"))],
            "slow_calls": [slow(8, 6, 30), slow(8, 51, 90, "0x8b86"), slow(7, 1, 30)],
        })
        self.assertEqual(a["distinct_session_program_ids"], 1)
        self.assertEqual(a["complete_sampled_signature_families"], 2)
        first, second = a["sampled_families"]
        self.assertEqual(first["sampled_signature"][1]["fingerprint"], "new")
        self.assertEqual(first["captured_slow_status_ms_lower_bound"], 90)
        self.assertEqual(first["captured_link_status_ms_lower_bound"], 0)
        self.assertEqual(second["captured_link_status_ms_lower_bound"], 30)
        self.assertFalse(first["possible_repeat_across_program_ids"])
        self.assertEqual(len(a["unattributed_slow_program_queries"]), 1)

    def test_incomplete_pairs_not_grouped(self):
        a = inv.analyze_trace({
            "totals": totals(), "phase_totals": {},
            "program_links": [link(1, 2, []), link(2, 3, [pair()[0]])],
            "slow_calls": [slow(1), slow(2)],
        })
        self.assertEqual(a["incomplete_pair_signatures"], 2)
        self.assertEqual(a["sampled_families"], [])
        self.assertEqual(len(a["unattributed_slow_program_queries"]), 2)

    def test_partial_schema_rejected(self):
        with self.assertRaisesRegex(ValueError, "partial attribution"):
            inv.analyze_trace({"totals": totals(), "phase_totals": {}})

    def test_invalid_duration_rejected(self):
        call = slow()
        call["duration_ms"] = 2000
        with self.assertRaisesRegex(ValueError, "inconsistent status call"):
            inv.analyze_trace({"totals": totals(), "phase_totals": {}, "program_links": [link()], "slow_calls": [call]})

    def test_source_parity_not_assumed(self):
        data = {"trials": [{"trial": "cold", "trace": {"totals": totals()}}], "source_hashes": {"index.js": "x"}}
        self.assertFalse(inv.analyze_export_report(data)["official_hashes_unchanged_as_reported"])
        data["after_hashes"] = {"index.js": "x"}
        self.assertFalse(inv.analyze_export_report(data)["official_hashes_unchanged_as_reported"])
        data["source_hashes"] = {key: "a"*64 for key in ("index.js", "index.html", "index.pck", "index.wasm")}
        data["after_hashes"] = dict(data["source_hashes"])
        self.assertTrue(inv.analyze_export_report(data)["official_hashes_unchanged_as_reported"])

    def test_throw_is_not_pair_or_successful_relink(self):
        failed = dict(link(1, 20), link_returned=False)
        a = inv.analyze_trace({"totals": totals(), "phase_totals": {},
                               "program_links": [link(), failed],
                               "link_records_omitted": 2, "slow_calls": [slow(1, 21)]})
        self.assertEqual(a["link_wrapper_throws"], 1)
        self.assertEqual(a["omitted_link_records"], 2)
        self.assertEqual(len(a["unattributed_slow_program_queries"]), 1)
        self.assertEqual(a["sampled_families"][0]["captured_slow_status_count"], 0)

if __name__ == "__main__":
    unittest.main()