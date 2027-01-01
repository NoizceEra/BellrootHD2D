#!/usr/bin/env python3
"""Read-only C04 Phase B1 source overlap audit; never modifies scene or art.

This is a conservative candidate finder, not proof of actual mesh ownership:
StaticBatch's material fingerprint, eligibility and absorption matter.
The companion native closure smoke checks actual final vertex/index membership.
"""
import json
import math
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[1]


def audit(root: pathlib.Path = ROOT) -> dict:
    scenery = (root / "scripts/scenery.gd").read_text(encoding="utf-8")
    batch = (root / "scripts/static_batch.gd").read_text(encoding="utf-8")
    size_match = re.search(r"^const LANDMARK_CELL := ([0-9.]+)$", batch, re.M)
    if not size_match:
        raise ValueError("missing exact landmark cell rule; do not assume size")
    cell_size = float(size_match[1])
    cell = lambda x, z: (math.floor(float(x) / cell_size), math.floor(float(z) / cell_size))
    plans = re.findall(r"(?ms)^const WILLOWMERE_BATCH([2-6])_PLAN := \[(.*?)^\]", scenery)
    if sorted(name for name, _ in plans) != list("23456"):
        raise ValueError("expected exactly five authored pilot plans")
    row = re.compile(r'\["([^"]+)",\s*(-?[0-9.]+),\s*(-?[0-9.]+),')
    pilot: dict = {}
    for name, lines in plans:
        entries = row.findall(lines)
        if len(entries) != 12:
            raise ValueError(f"expected 12 actual rows in batch {name}")
        for asset, x, z in entries:
            pilot.setdefault(cell(x, z), []).append(f"willowmere_batch{name}/{asset}")
    story_rx = re.compile(r'landmark\("willowmere_story/([^"]+)", Vector3\((-?[0-9.]+), 0, (-?[0-9.]+)\)')
    story: dict = {}
    for asset, x, z in story_rx.findall(scenery):
        story.setdefault(cell(x, z), []).append(f"willowmere_story/{asset}")
    IDs = [asset for group in pilot.values() for asset in group]
    if len(IDs) != 60 or len(set(IDs)) != 60:
        raise ValueError("pilot manifest is incomplete or has duplicate IDs")
    overlap = set(pilot) & set(story)
    return {
        "cell_size": cell_size,
        "pilot_rows": len(IDs),
        "pilot_cells": len(pilot),
        "story_landmarks": sum(map(len, story.values())),
        "shared_cells": len(overlap),
        "pilot_rows_in_shared_cells": sum(len(pilot[k]) for k in overlap),
        "story_rows_in_shared_cells": sum(len(story[k]) for k in overlap),
        "cells": [
            {"cell": list(k), "pilot": pilot[k], "story": story.get(k, [])}
            for k in sorted(pilot)
        ],
        "scope": "authored origin overlap, NOT runtime material/batch membership",
    }


if __name__ == "__main__":
    print(json.dumps(audit(), indent=2))

