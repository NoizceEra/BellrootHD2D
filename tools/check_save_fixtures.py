#!/usr/bin/env python3
"""Bellroot M25: validate JSON save fixtures before release."""
import argparse
import json
import math
from pathlib import Path

KNOWN_CLASSES = {"staff", "bow", "blades", "hammer", "hook", "priest", "archer", "knight", "mage", "rogue", "warrior"}
REQUIRED = {"class", "level", "xp", "pos"}
OPTIONAL_TYPES = {"flags": dict, "builds": dict, "options": dict, "party": list, "waystones": list}

def check_save(data):
    issues = []
    if not isinstance(data, dict):
        return ["save root must be a JSON object"]
    for name in REQUIRED - data.keys():
        issues.append(f"missing required field: {name}")
    role = data.get("class")
    if not isinstance(role, str) or not role.strip():
        issues.append("class must be a nonempty string")
    for field in ("level", "xp"):
        value = data.get(field)
        if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
            issues.append(f"{field} must be a finite number")
        elif value < (1 if field == "level" else 0) or int(value) != value:
            issues.append(f"{field} must be a nonnegative integer (level >= 1)")
    pos = data.get("pos")
    if not isinstance(pos, list) or len(pos) != 2 or any(
        isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v) for v in pos
    ):
        issues.append("pos must contain two finite coordinates")
    for field, typ in OPTIONAL_TYPES.items():
        if field in data and not isinstance(data[field], typ):
            issues.append(f"{field} must be {typ.__name__}")
    for field in ("party", "waystones"):
        values = data.get(field, [])
        if isinstance(values, list) and any(not isinstance(v, str) for v in values):
            issues.append(f"{field} entries must be strings")
    return issues

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("files", nargs="+", type=Path, help="JSON fixtures to validate (never modified)")
    args = parser.parse_args()
    failed = False
    for path in args.files:
        try:
            issues = check_save(json.loads(path.read_text(encoding="utf-8")))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            issues = [f"unreadable or invalid JSON: {exc}"]
        if issues:
            failed = True
            print(f"FAIL {path}: " + "; ".join(issues))
        else:
            print(f"PASS {path}")
    return 1 if failed else 0

if __name__ == "__main__":
    raise SystemExit(main())
