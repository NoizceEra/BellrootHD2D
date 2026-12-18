#!/usr/bin/env python3
"""Quality ratchet: fail if a tracked Bellroot metric regresses.

The recursive-improvement loop (docs/RECURSIVE_IMPROVEMENT.md): every
wave measures against docs/quality-ledger.json, improves the
lowest-scoring dimension or a regression, locks the gain in with a
smoke/audit, and updates the ledger. This tool is the lock for the
automated metrics — a PR that makes colour failures appear, kit
props heavier on average, or smoke coverage shrink fails here
instead of silently shipping.

Usage:
  python3 tools/quality_ratchet.py            # check vs ledger (exit 1 on regression)
  python3 tools/quality_ratchet.py --json     # machine-readable report
  python3 tools/quality_ratchet.py --update   # ratchet ledger to current
                                              # values, improving direction only
  python3 tools/quality_ratchet.py --selftest # prove regression detection works
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEDGER = ROOT / "docs" / "quality-ledger.json"

# metric -> (direction, ledger key). "max": current must be <= ledger.
# "min": current must be >= ledger.
RULES = {
    "colour_failures": ("max", "colour_failures_max"),
    "kit_glb_count": ("min", "kit_glb_count_min"),
    "kit_avg_bytes": ("max", "kit_avg_bytes_max"),
    "kit_avg_tris": ("max", "kit_avg_tris_max"),
    "total_glb_count": ("min", "total_glb_count_min"),
    "smoke_file_count": ("min", "smoke_file_count_min"),
}


def measure():
    audit = subprocess.run(
        [sys.executable, str(ROOT / "tools" / "glb_color_audit.py"), "--json"],
        capture_output=True, text=True, cwd=ROOT)
    data = json.loads(audit.stdout)
    kits = max(data["total_files"], 1)
    return {
        "colour_failures": len(data["failures"]),
        "kit_glb_count": data["total_files"],
        "kit_avg_bytes": round(data["total_bytes"] / kits),
        "kit_avg_tris": round(data["total_tris"] / kits),
        "kit_total_bytes": data["total_bytes"],
        "kit_total_tris": data["total_tris"],
        "total_glb_count": len(list((ROOT / "art").rglob("*.glb"))),
        "smoke_file_count": len(list((ROOT / "tools").glob("*smoke*.gd"))),
    }


def check(current, ledger):
    """Return list of regression strings (empty = ratchet holds)."""
    auto = ledger["automated"]
    regressions = []
    for metric, (direction, key) in RULES.items():
        limit, value = auto[key], current[metric]
        if direction == "max" and value > limit:
            regressions.append(f"{metric} regressed: {value} > ledger max {limit}")
        if direction == "min" and value < limit:
            regressions.append(f"{metric} regressed: {value} < ledger min {limit}")
    return regressions


def ratchet(current, ledger):
    """Move ledger thresholds to current values, improving direction only."""
    auto = ledger["automated"]
    changed = []
    for metric, (direction, key) in RULES.items():
        value = current[metric]
        if (direction == "max" and value < auto[key]) or \
           (direction == "min" and value > auto[key]):
            changed.append(f"{key}: {auto[key]} -> {value}")
            auto[key] = value
    return changed


def selftest():
    ledger = {"automated": {
        "colour_failures_max": 0, "kit_glb_count_min": 10,
        "kit_avg_bytes_max": 1000, "kit_avg_tris_max": 1000,
        "total_glb_count_min": 20, "smoke_file_count_min": 5}}
    good = {"colour_failures": 0, "kit_glb_count": 12, "kit_avg_bytes": 900,
            "kit_avg_tris": 900, "total_glb_count": 25, "smoke_file_count": 6}
    bad = dict(good, colour_failures=2, kit_avg_bytes=1500, smoke_file_count=4)
    assert check(good, ledger) == [], "good state must pass"
    found = check(bad, ledger)
    assert len(found) == 3, f"expected 3 regressions, got {found}"
    changed = ratchet(good, ledger)
    assert ledger["automated"]["kit_avg_bytes_max"] == 900
    assert ledger["automated"]["kit_glb_count_min"] == 12
    assert check(bad, ledger), "ratcheted ledger must still catch regressions"
    print(f"quality_ratchet selftest: PASS ({len(changed)} thresholds ratcheted, "
          f"3/3 synthetic regressions caught)")
    return 0


def main(argv):
    if "--selftest" in argv:
        return selftest()
    ledger = json.loads(LEDGER.read_text())
    current = measure()
    regressions = check(current, ledger)
    if "--update" in argv:
        if regressions:
            print("refusing to ratchet over regressions:")
            [print("  " + r) for r in regressions]
            return 1
        changed = ratchet(current, ledger)
        LEDGER.write_text(json.dumps(ledger, indent=2) + "\n")
        print("ledger ratcheted:" if changed else "ledger already at current values")
        [print("  " + c) for c in changed]
        return 0
    if "--json" in argv:
        print(json.dumps({"current": current, "ledger": ledger["automated"],
                          "regressions": regressions}, indent=2))
    else:
        print(f"kit GLBs {current['kit_glb_count']} "
              f"({current['kit_total_bytes'] / 1e6:.2f} MB, avg "
              f"{current['kit_avg_bytes'] / 1024:.1f} KB / "
              f"{current['kit_avg_tris']} tris), colour failures "
              f"{current['colour_failures']}, total GLBs "
              f"{current['total_glb_count']}, smoke files "
              f"{current['smoke_file_count']}")
        if regressions:
            print("RATCHET FAILED — tracked metric regressed:")
            [print("  " + r) for r in regressions]
            print("Fix it, or record an explicit regression note in the PR "
                  "and ledger history (docs/RECURSIVE_IMPROVEMENT.md).")
        else:
            print("ratchet holds: no tracked metric regressed")
    return 1 if regressions else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
