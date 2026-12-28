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
  2026-12-22  COVERED_MIN = 67 (party_ping #785, ready-check #787);
              BATCH_MIN = 42 (core_qa batch 1, orphan burn-down)
  2026-12-28  COVERED_MIN = 67 (coverage landed on main since
              Dec 22 without ratchet; proof-run now 34);
              BATCH_MIN = 42 (save_stream_qa batch 2, +9)
  2026-12-28  BATCH_MIN = 42 (story_assets_qa batch 3, +8
              template *_story_assets_smoke, 720 checks)
  2026-12-28  BATCH_MIN = 44 (known-red trio: repaired
              combat_expansion_ui_save + renaissance_input
              join save_stream_qa, retro #851 checklist 68)
  2026-12-28  BATCH_MIN = 45 (m31_dungeon_ui_smoke joins
              save_stream_qa with the dungeon UI gate)
  2026-12-28  BATCH_MIN = 60 (ui_qa batch 4, +15 UI/panel
              smokes, w21_home stale repair)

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
COVERED_MIN = 67
# Batch manifests (tools/qa_batches/*.txt) are the lane/nightly
# orphan burn-down: smokes run as a named batch via
# run_smokes.py --batch, NOT CI-covered (workflow scope blocked,
# #780) -- counted separately, never as CI coverage. Raise
# BATCH_MIN in the PR that adds a batch/family.
BATCH_MIN = 60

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


def _batch_refs(root):
    """{batch filename: [smoke stems]} from tools/qa_batches/*.txt.
    One stem per line, # comments/blanks ignored, order kept so
    duplicates are detectable (run_smokes dedupes at run time)."""
    refs = {}
    batch_dir = root / "tools" / "qa_batches"
    if batch_dir.is_dir():
        for batch in sorted(batch_dir.glob("*.txt")):
            names = []
            for line in batch.read_text(errors="replace").splitlines():
                name = line.split("#", 1)[0].strip()
                if name.endswith(".gd"):
                    name = name[:-3]
                if name:
                    names.append(name)
            refs[batch.name] = names
    return refs


def _proof_case_names(root):
    proof = root / ".github" / "workflows" / "proof-run.yml"
    if not proof.is_file():
        return []
    return [name for name, _ in RUN_CASE_RE.findall(
        proof.read_text(errors="replace"))]


def audit(root=ROOT, covered_min=COVERED_MIN, batch_min=BATCH_MIN):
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
    batches = _batch_refs(root)
    batch_all = [n for names in batches.values() for n in names]
    for batch, names in sorted(batches.items()):
        for missing in sorted(set(names) - smoke_set):
            problems.append(f"qa_batches/{batch} references missing smoke {missing}.gd")
        for dupe in sorted({n for n in names if names.count(n) > 1}):
            problems.append(f"qa_batches/{batch} duplicate smoke {dupe}")
    cross = sorted({n for n in batch_all if batch_all.count(n) > 1})
    for dupe in cross:
        if not any(dupe in p and "duplicate" in p for p in problems):
            problems.append(f"qa_batches duplicate smoke across batches {dupe}")
    batch_existing = set(batch_all) & smoke_set
    for name in sorted(batch_existing & covered):
        problems.append(
            f"qa_batches smoke {name} is already CI-covered; "
            "remove it from the batch (no double-counting)")
    if len(batch_existing) < batch_min:
        problems.append(
            f"batch-covered smokes {len(batch_existing)} < floor "
            f"{batch_min} (a smoke left a qa batch; restore it or "
            "record the regression in the PR)")
    orphans = sorted(smoke_set - covered)
    return {
        "batch_covered": len(batch_existing),
        "batch_min": batch_min,
        "batches": {k: sorted(set(v)) for k, v in sorted(batches.items())},
        "unbatched_orphans": sorted(set(orphans) - batch_existing),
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
    for batch, names in result["batches"].items():
        print(f"  qa_batches/{batch}: {len(names)} smokes")
    print(f"smokes {result['total_smokes']}, CI-covered "
          f"{result['covered']} ({result['coverage_pct']}%, floor "
          f"{result['covered_min']}), batch-covered "
          f"{result['batch_covered']} (floor {result['batch_min']}, "
          f"not CI), lane-only orphans {result['orphan_count']} "
          f"({len(result['unbatched_orphans'])} unbatched), "
          f"proof-run cases {result['proof_cases']}")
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
