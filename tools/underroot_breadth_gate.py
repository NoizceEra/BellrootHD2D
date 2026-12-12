"""Read-only audit for the canonical Bellroot Underroot milestone tracker."""
import argparse
import json
import sys
from collections import Counter
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
CANONICAL_IDS = {f"UR{i:02d}.{j}" for i in range(8) for j in range(1, 5)} | {
    "G01", "G02", "G03"
}
VALID_STATUSES = {
    "Planned",
    "In progress",
    "Partial",
    "Blocked",
    "Implemented",
    "Local verified",
    "Hosted verified",
    "Accepted",
}
EVIDENCE_FIELDS = ("deliverable", "acceptance", "evidence")


class AuditError(ValueError):
    """Tracker structure is malformed and cannot be trusted."""


def _text(row, field):
    value = row.get(field)
    return value.strip() if isinstance(value, str) else ""


def audit(tracker):
    if not isinstance(tracker, dict) or not isinstance(tracker.get("milestones"), list):
        raise AuditError("tracker.milestones must be a list")
    rows = tracker["milestones"]
    if len(rows) != 35:
        raise AuditError(f"expected 35 milestones, found {len(rows)}")
    if any(not isinstance(row, dict) for row in rows):
        raise AuditError("every milestone must be an object")

    ids = [row.get("id") for row in rows]
    duplicates = sorted(mid for mid, count in Counter(ids).items() if count > 1)
    missing = sorted(CANONICAL_IDS - set(ids))
    unknown = sorted(set(ids) - CANONICAL_IDS, key=str)
    if duplicates or missing or unknown:
        raise AuditError(
            f"milestone identity mismatch: duplicates={duplicates}, missing={missing}, unknown={unknown}"
        )

    by_id = {row["id"]: row for row in rows}
    problems = []
    graph = {}
    for mid in sorted(CANONICAL_IDS):
        row = by_id[mid]
        status = row.get("status")
        if status not in VALID_STATUSES:
            problems.append(f"{mid}: invalid status {status!r}")
        dependencies = row.get("dependencies")
        if not isinstance(dependencies, list) or any(not isinstance(dep, str) for dep in dependencies):
            raise AuditError(f"{mid}: dependencies must be a list of milestone IDs")
        if len(dependencies) != len(set(dependencies)):
            problems.append(f"{mid}: duplicate dependency")
        unknown_dependencies = sorted(set(dependencies) - CANONICAL_IDS)
        if unknown_dependencies:
            problems.append(f"{mid}: unknown dependencies {unknown_dependencies}")
        graph[mid] = [dep for dep in dependencies if dep in CANONICAL_IDS]

        for field in EVIDENCE_FIELDS:
            if not _text(row, field):
                problems.append(f"{mid}: missing {field}")
        reviewer = _text(row, "reviewer")
        if not reviewer:
            problems.append(f"{mid}: missing acceptance reviewer")
        if status == "Accepted" and reviewer.lower().startswith("unassigned"):
            problems.append(f"{mid}: Accepted without an assigned acceptance reviewer")

    visiting = set()
    visited = set()

    def visit(mid, trail):
        if mid in visiting:
            start = trail.index(mid)
            raise AuditError("dependency cycle: " + " -> ".join(trail[start:] + [mid]))
        if mid in visited:
            return
        visiting.add(mid)
        for dependency in graph[mid]:
            visit(dependency, trail + [mid])
        visiting.remove(mid)
        visited.add(mid)

    for mid in sorted(CANONICAL_IDS):
        visit(mid, [])

    counts = Counter(row.get("status") for row in rows)
    blocked = []
    for mid in sorted(CANONICAL_IDS):
        row = by_id[mid]
        if row.get("status") != "Blocked":
            continue
        unmet = [dep for dep in graph[mid] if by_id[dep].get("status") != "Accepted"]
        blocked.append(
            {
                "id": mid,
                "unmet_dependencies": unmet,
                "action": (
                    "accept prerequisites: " + ", ".join(unmet)
                    if unmet
                    else "resolve the external prerequisite described by the milestone evidence"
                ),
            }
        )

    return {
        "valid": not problems,
        "milestone_count": len(rows),
        "status_counts": {status: counts.get(status, 0) for status in sorted(VALID_STATUSES)},
        "problems": problems,
        "actionable_blocked_prerequisites": blocked,
        "accepted_count": counts.get("Accepted", 0),
    }


def _fixture():
    return {
        "milestones": [
            {
                "id": mid,
                "dependencies": [],
                "status": "Planned",
                "deliverable": "d",
                "acceptance": "a",
                "evidence": "e",
                "reviewer": "Independent reviewer",
            }
            for mid in sorted(CANONICAL_IDS)
        ]
    }


def selftest():
    good = _fixture()
    assert audit(good)["valid"]

    bad_status = _fixture()
    bad_status["milestones"][0]["status"] = "Done"
    assert not audit(bad_status)["valid"]

    bad_evidence = _fixture()
    bad_evidence["milestones"][0]["evidence"] = ""
    assert not audit(bad_evidence)["valid"]

    bad_dependency = _fixture()
    bad_dependency["milestones"][0]["dependencies"] = ["NOT-A-MILESTONE"]
    assert not audit(bad_dependency)["valid"]

    cycle = _fixture()
    cycle["milestones"][0]["dependencies"] = [cycle["milestones"][1]["id"]]
    cycle["milestones"][1]["dependencies"] = [cycle["milestones"][0]["id"]]
    try:
        audit(cycle)
    except AuditError:
        pass
    else:
        raise AssertionError("dependency cycle was not rejected")

    malformed = _fixture()
    malformed["milestones"].pop()
    try:
        audit(malformed)
    except AuditError:
        pass
    else:
        raise AssertionError("wrong milestone count was not rejected")
    return {"selftest": "PASS", "fixtures": 6}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--tracker",
        type=Path,
        default=ROOT / "docs/underroot/UNDERROOT_TRACKER.json",
        help="tracker JSON to audit (read-only)",
    )
    parser.add_argument("--selftest", action="store_true", help="run synthetic malformed fixtures")
    args = parser.parse_args(argv)
    try:
        if args.selftest:
            result = selftest()
        else:
            result = audit(json.loads(args.tracker.read_text(encoding="utf-8")))
    except (AuditError, AssertionError, json.JSONDecodeError, OSError, TypeError) as exc:
        print(f"INVALID TRACKER: {exc}", file=sys.stderr)
        return 1
    print(json.dumps(result, indent=2))
    return 0 if args.selftest or result["valid"] else 2


if __name__ == "__main__":
    sys.exit(main())
