#!/usr/bin/env python3
"""Smoke-matrix coverage audit: which smokes does CI actually run?

Retro checklist 55 (2026-12-22): "Smoke file != smoke run" --
emote_chat_smoke ran nowhere in CI until #771 added it to the
proof-run matrix. At audit time 712 tools/*_smoke.gd existed and
only 58 were executed by any CI workflow (proof-run.yml 25 unique,
tools/audit_m1_m25.ps1 via m1-m25-certification.yml 33,
m25-solo-release-candidate.yml 2; overlaps 2). The other 654 are
lane-only: run once by their author, regression-blind after.

This audit makes that gap visible and ratchets it shut without
blocking lanes: adding a smoke never fails here (orphans are
reported, not punished), but removing one from a CI matrix,
pointing a matrix at a deleted smoke, or duplicating a proof-run
case name does. Raise COVERED_MIN in the same PR that wires a new
smoke into CI so the gain is locked in.

Floor history:
  2026-12-22  COVERED_MIN = 58 (seed; 712 total, 654 orphan)

Usage:
  python3 tools/smoke_matrix_audit.py            # report + gate
  python3 tools/smoke_matrix_audit.py --orphans  # full orphan list
  python3 tools/smoke_matrix_audit.py --json PATH
Test: python3 -m unittest discover -s tools -p test_smoke_matrix_audit.py
"""
import argparse
import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COVERED_MIN = 58

SMOKE_REF_RE = re.compile(r"([a-z0-9_]+_smoke)\.gd")
RUN_CASE_RE = re.compile(r"^\s*run_case\s+(\S+)\s+(\S+)", re.M)
PS1_STEM_RE = re.compile(r"'([a-z0-9_]+)'")


def _tracked_smokes(root):
    """Smoke stems from the git index when available (disk-exists
    checks passed untracked sidecars before -- Dec 21 lesson);
    filesystem glob for synthetic trees / no-git checkouts."""
    try:
        out = subprocess.run(
            ["git", "-C", str(root), "ls-files", "tools/*_smoke.gd"],
            capture_output=True, text=True, timeout=30)
        names = [Path(line).stem for line in out.stdout.splitlines() if line]
        if out.returncode == 0 and names:
            return sorted(names)
    except (OSError, subprocess.SubprocessError):
        pass
    return sorted(p.stem for p in (root / "tools").glob("*_smoke.gd"))


def _workflow_refs(root):
    """{workflow filename: set of smoke stems it names}."""
    refs = {}
    wf_dir = root / ".github" / "workflows"
    if wf_dir.is_dir():
        for wf in sorted(wf_dir.glob("*.yml")):
            found = set(SMOKE_REF_RE.findall(wf.read_text(errors="replace")))
            if found:
                refs[wf.name] = found
    return refs


def _ps1_refs(root):
    """Stems in audit_m1_m25.ps1 $groups (script path is built as
    tools/$($name)_smoke.gd, so stems carry no _smoke suffix)."""
    ps1 = root / "tools" / "audit_m1_m25.ps1"
    if not ps1.is_file():
        return set()
    text = ps1.read_text(errors="replace")
    block = re.search(r"\$groups\s*=\s*@\{(.*?)\n\}", text, re.S)
    if not block:
        return set()
    stems = set()
    for line in block.group(1).splitlines():
        # group keys are quoted too ('M11'=@(...)); stems follow =@(
        _, _, rest = line.partition("=@(")
        stems.update(f"{s}_smoke" for s in PS1_STEM_RE.findall(rest))
    return stems


def _proof_case_names(root):
    proof = root / ".github" / "workflows" / "proof-run.yml"
    if not proof.is_file():
        return []
    return [name for name, _ in RUN_CASE_RE.findall(
        proof.read_text(errors="replace"))]


def audit(root=ROOT, covered_min=COVERED_MIN):
    smokes = _tracked_smokes(root)
    smoke_set = set(smokes)
    sources = _workflow_refs(root)
    ps1 = _ps1_refs(root)
    if ps1:
        sources["audit_m1_m25.ps1"] = ps1
    covered = set().union(*sources.values()) if sources else set()
    problems = []
    for source, refs in sorted(sources.items()):
        for missing in sorted(refs - smoke_set):
            problems.append(
                f"{source} references missing smoke {missing}.gd")
    covered_existing = covered & smoke_set
    if len(covered_existing) < covered_min:
        problems.append(
            f"CI-covered smokes {len(covered_existing)} < floor "
            f"{covered_min} (a smoke left a CI matrix; restore it or "
            f"record the regression in the PR)")
    cases = _proof_case_names(root)
    dupes = sorted({c for c in cases if cases.count(c) > 1})
    for dupe in dupes:
        problems.append(f"proof-run.yml duplicate run_case name {dupe!r}")
    orphans = sorted(smoke_set - covered)
    return {
        "total_smokes": len(smokes),
        "covered": len(covered_existing),
        "covered_min": covered_min,
        "orphans": orphans,
        "orphan_count": len(orphans),
        "coverage_pct": round(100 * len(covered_existing) / max(len(smokes), 1), 1),
        "sources": {k: sorted(v) for k, v in sorted(sources.items())},
        "proof_cases": len(cases),
        "problems": problems,
    }


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--orphans", action="store_true",
                    help="list every lane-only (CI-orphan) smoke")
    ap.add_argument("--json", metavar="PATH", help="write JSON report")
    args = ap.parse_args(argv)
    result = audit()
    for source, refs in result["sources"].items():
        print(f"  {source}: {len(refs)} smokes")
    print(f"smokes {result['total_smokes']}, CI-covered "
          f"{result['covered']} ({result['coverage_pct']}%, floor "
          f"{result['covered_min']}), lane-only orphans "
          f"{result['orphan_count']}, proof-run cases "
          f"{result['proof_cases']}")
    if args.orphans:
        for name in result["orphans"]:
            print(f"  orphan {name}")
    elif result["orphans"]:
        sample = ", ".join(result["orphans"][:5])
        print(f"  orphan sample: {sample} ... (--orphans for all)")
    if args.json:
        Path(args.json).write_text(json.dumps(result, indent=2) + "\n")
    for problem in result["problems"]:
        print(f"FAIL: {problem}")
    print("smoke_matrix_audit: " + ("FAIL" if result["problems"] else "PASS"))
    return 1 if result["problems"] else 0


if __name__ == "__main__":
    sys.exit(main())
