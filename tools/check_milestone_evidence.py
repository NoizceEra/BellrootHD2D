#!/usr/bin/env python3
"""Structural evidence gate for Bellroot M1-M25 certification.

PASS means all 25 have explicit audit records and test mappings are present.
It does NOT certify historical provenance or physical/owner acceptance.
"""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
TOOLS = ROOT / "tools"

def main():
    issues = []
    for index in range(1, 26):
        file = DOCS / f"MILESTONE_{index}.md"
        if not file.is_file():
            issues.append(f"M{index}: no milestone record")
            continue
        body = file.read_text(encoding="utf-8-sig")
        if len(body.strip()) < 150:
            issues.append(f"M{index}: milestone record empty/incomplete")
        if index <= 10 and "UNDEFINED" not in body:
            issues.append(f"M{index}: undocumented original definition cannot be certified")
    for file in ("GOAL_M1_M25_CERTIFICATION.md", "M1_M25_EVIDENCE_MATRIX.md",
                 "MILESTONE_LEDGER.md", "M1_M25_DEEP_AUDIT_PRELIMINARY.md"):
        if not (DOCS / file).is_file():
            issues.append(f"Missing audit source: {file}")
    ledger = (DOCS / "MILESTONE_LEDGER.md").read_text(encoding="utf-8-sig")
    for index in range(11, 33):
        rows = re.findall(rf"^\| M{index} \|", ledger, flags=re.MULTILINE)
        if len(rows) != 1:
            issues.append(f"M{index}: expected exactly one ledger row, found {len(rows)}")
    runner = (TOOLS / "audit_m1_m25.ps1").read_text(encoding="utf-8-sig")
    matches = re.findall(r"'([a-z0-9_]+)'", runner)
    scripts = sorted({name for name in matches if (TOOLS / f"{name}_smoke.gd").is_file()})
    for name in scripts:
        src = (TOOLS / f"{name}_smoke.gd").read_text(encoding="utf-8-sig")
        if re.search(r'\b[A-Za-z]:/tmp/.*\.json', src, re.IGNORECASE):
            issues.append(f"{name}: machine-specific temporary-save path")
    if len(scripts) < 30:
        issues.append(f"Focused audit has {len(scripts)} test scripts, expected at least 30")
    if issues:
        for issue in issues:
            print("CERTIFICATION_STRUCTURE_FAIL:", issue)
        return 1
    print("CERTIFICATION_STRUCTURE_PASS: 25 milestone records, 22 ledger rows, "
          f"{len(scripts)} focused scripts and portable test-save paths")
    print("CERTIFICATION_LIMIT: M1-M10 original definitions, physical devices and "
          "owner acceptance are NOT yet certified")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
