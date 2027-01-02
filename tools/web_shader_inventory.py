"""Offline analysis of Bellroot's private WebGL startup trace.

No browser, downloads, GPU calls, source retention, or product modifications.
Sampled shader fingerprints suggest families, never prove byte-identical GLSL,
material ownership, or that programs can be removed/shared. Slow-call capture
is bounded; its sums are lower bounds, not total cost for a shader family.
"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import hashlib
import json
import math
import re
from pathlib import Path

STATUS = {
    0x8B81: "COMPILE_STATUS",
    0x8B82: "LINK_STATUS",
    0x8B83: "VALIDATE_STATUS",
    0x8B84: "INFO_LOG_LENGTH",
    0x8B85: "ATTACHED_SHADERS",
    0x8B86: "ACTIVE_UNIFORMS",
    0x8B89: "ACTIVE_ATTRIBUTES",
    0x8A36: "ACTIVE_UNIFORM_BLOCKS",
    0x91B1: "COMPLETION_STATUS_KHR",
}
NAMES = ("compileShader", "linkProgram", "getProgramParameter", "getShaderParameter")


def number(value, label):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value) or value < 0:
        raise ValueError(f"invalid {label}")
    return value


def count(value, label):
    if isinstance(value, bool) or not isinstance(value, int) or value < 0:
        raise ValueError(f"invalid {label}")
    return value


def enum(value):
    if isinstance(value, bool):
        raise ValueError("invalid GL enum")
    if isinstance(value, str):
        value = int(value, 0)
    return count(value, "GL enum")


def enum_name(value):
    value = enum(value)
    return STATUS.get(value, hex(value))


def summarize_totals(totals):
    if not isinstance(totals, dict):
        raise ValueError("invalid GL totals")
    out = {}
    for key in NAMES:
        if key not in totals:
            continue
        v = totals[key]
        calls = count(v["count"], key + " count")
        total = number(v["sum_ms"], key + " sum")
        maximum = number(v["max_ms"], key + " maximum")
        if maximum > total + 0.01 or (not calls and total):
            raise ValueError("inconsistent timing totals")
        out[key] = {"count": calls, "sum_ms": total, "max_ms": maximum}
    return out


def phases(data):
    result = []
    for phase, stats in data.items():
        if not isinstance(phase, str) or not isinstance(stats, dict):
            raise ValueError("invalid phase rows")
        for key, row in stats.items():
            name, sep, pname = key.partition(":")
            if name not in NAMES:
                continue
            result.append({"phase": phase, "name": name,
                           "pname": enum_name(pname) if sep and pname else None,
                           "count": count(row["count"], "phase count"),
                           "sum_ms": number(row["sum_ms"], "phase sum"),
                           "max_ms": number(row["max_ms"], "phase max")})
    return sorted(result, key=lambda r: (-r["sum_ms"], r["phase"], r["name"], r["pname"] or ""))


def signature(shaders):
    # Omit incomplete signatures instead of grouping all unknowns together.
    if not isinstance(shaders, list) or len(shaders) != 2:
        return None
    entries = []
    for row in shaders:
        fingerprint = row.get("fingerprint")
        length = row.get("source_length")
        stage = row.get("shader_type")
        if not isinstance(fingerprint, str) or not fingerprint or isinstance(length, bool) or not isinstance(length, int) or length <= 0 or stage is None:
            return None
        entries.append((enum(stage), length, fingerprint))
    # Only a vertex/fragment pair is meaningful for this GL renderer.
    if {r[0] for r in entries} != {0x8B31, 0x8B30}:
        return None
    return tuple(sorted(entries))


def analyze_trace(trace):
    totals = summarize_totals(trace.get("totals", {}))
    out = {
        "scope": "offline local diagnostic; not presented FPS, production benchmark, or resource identity",
        "aggregate": totals,
        "count_equalities": {
            "program_query_count_equals_links": (totals["getProgramParameter"]["count"] == totals["linkProgram"]["count"])
            if {"getProgramParameter", "linkProgram"} <= totals.keys() else None,
            "shader_query_count_equals_compiles": (totals["getShaderParameter"]["count"] == totals["compileShader"]["count"])
            if {"getShaderParameter", "compileShader"} <= totals.keys() else None,
        },
        "attribution_available": False,
    }
    keys = {"phase_totals", "slow_calls", "program_links"}
    present = keys & trace.keys()
    if not present:
        out["note"] = "legacy aggregate-only trace; cannot attribute enum, phase, program or exact shader identity"
        return out
    if present != keys:
        raise ValueError("partial attribution schema; missing " + ", ".join(sorted(keys - present)))
    if not isinstance(trace["phase_totals"], dict) or not isinstance(trace["slow_calls"], list) or not isinstance(trace["program_links"], list):
        raise ValueError("invalid attribution schema")
    out["phase_rows"] = phases(trace["phase_totals"])
    by_program = defaultdict(list)
    groups = defaultdict(list)
    incomplete = 0
    thrown_links = 0
    for i, row in enumerate(trace["program_links"]):
        pid = count(row["program_id"], "program id")
        start = number(row["start_ms"], "link begin")
        end = number(row["end_ms"], "link end")
        if end < start:
            raise ValueError("link ends before begin")
        # A wrapper throwing is not a successfully returned GL call. Nor is
        # return == true proof of LINK_STATUS; preserve this distinction.
        returned = row.get("link_returned")
        if returned is not None and not isinstance(returned, bool):
            raise ValueError("invalid link_returned flag")
        if returned is False:
            thrown_links += 1
        pair = signature(row["shaders"]) if returned is not False else None
        link = {"program_id": pid, "phase": row["phase"], "start_ms": start,
                "end_ms": end, "signature": pair, "event_index": i}
        by_program[pid].append(link)
        if pair is None:
            incomplete += 1
        else:
            groups[pair].append(link)
    for links in by_program.values():
        links.sort(key=lambda r: (r["end_ms"], r["event_index"]))

    waits = defaultdict(list)
    unmatched = []
    slow_count = 0
    for row in trace["slow_calls"]:
        if row["name"] != "getProgramParameter":
            continue
        slow_count += 1
        pname = enum_name(row["pname"])
        start = number(row["start_ms"], "status begin")
        end = number(row["end_ms"], "status end")
        duration = number(row["duration_ms"], "status duration")
        if end < start or abs((end - start) - duration) > 0.1:
            raise ValueError("inconsistent status call duration")
        pid = row.get("subject_id")
        link = next((link for link in reversed(by_program.get(pid, [])) if link["end_ms"] <= start), None)
        item = {"program_id": pid, "pname": pname, "phase": row["phase"],
                "start_ms": start, "duration_ms": duration}
        if link is None or link["signature"] is None:
            unmatched.append(item)
        else:
            waits[link["signature"]].append(item)

    candidates = []
    for pair, links in groups.items():
        ids = sorted({r["program_id"] for r in links})
        own_waits = waits[pair]
        candidates.append({
            "sampled_signature": [{"stage": hex(stage), "source_length": length, "fingerprint": fp}
                                  for stage, length, fp in pair],
            "observed_link_events": len(links),
            "distinct_session_program_ids": ids,
            "possible_repeat_across_program_ids": len(ids) > 1,
            "link_phase_counts": dict(Counter(r["phase"] for r in links)),
            "captured_slow_status_count": len(own_waits),
            "captured_slow_status_ms_lower_bound": sum(r["duration_ms"] for r in own_waits),
            "captured_link_status_ms_lower_bound": sum(r["duration_ms"] for r in own_waits if r["pname"] == "LINK_STATUS"),
        })
    candidates.sort(key=lambda r: (-r["captured_slow_status_ms_lower_bound"], -len(r["distinct_session_program_ids"]), str(r["sampled_signature"])))
    out.update({
        "attribution_available": True,
        "program_link_records": len(trace["program_links"]),
        "omitted_link_records": count(trace.get("link_records_omitted", 0), "omitted link records"),
        "link_wrapper_throws": thrown_links,
        "distinct_session_program_ids": len(by_program),
        "incomplete_pair_signatures": incomplete,
        "complete_sampled_signature_families": len(candidates),
        "captured_slow_program_queries": slow_count,
        "unattributed_slow_program_queries": unmatched,
        "sampled_families": candidates,
        "note": "bounded slow-status and link capture; sampled fingerprint equality is not byte identity, and IDs are session-local, not material/asset IDs",
    })
    return out


def analyze_export_report(data):
    if not isinstance(data.get("trials"), list):
        raise ValueError("missing trials")
    reported = data.get("source_hashes")
    expected = {"index.js", "index.html", "index.pck", "index.wasm"}
    valid_hashes = (isinstance(reported, dict) and set(reported) == expected
                    and all(isinstance(h, str) and re.fullmatch(r"[0-9a-f]{64}", h) for h in reported.values()))
    return {
        "source_hashes": reported,
        "official_hashes_unchanged_as_reported": bool(valid_hashes and reported == data.get("after_hashes")),
        "browser_errors": data.get("errors"),
        "off_origin": data.get("off_origin"),
        "trials": [{"trial": row["trial"], **analyze_trace(row["trace"])} for row in data["trials"]],
    }


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("trace", type=Path)
    p.add_argument("--output", type=Path)
    args = p.parse_args()
    raw = args.trace.read_bytes()
    result = analyze_export_report(json.loads(raw))
    result["input_sha256"] = hashlib.sha256(raw).hexdigest()
    report = json.dumps(result, indent=2, ensure_ascii=True) + "\n"
    if args.output:
        with args.output.open("x", encoding="utf-8") as f:
            f.write(report)
    else:
        print(report, end="")


if __name__ == "__main__":
    main()