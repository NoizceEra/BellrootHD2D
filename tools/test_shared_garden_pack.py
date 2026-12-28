"""Exact exported garden stage parity / private missing-scene fixture.

  python tools/test_shared_garden_pack.py split <candidate-boot> <without> <restore>
  python tools/test_shared_garden_pack.py compare <baseline-log> <candidate-log>
  python tools/test_shared_garden_pack.py packs <baseline-boot> <candidate-boot>

Never modify the original pack. Keep generated fixture PCKs out of release.
"""
import json
import sys
from pathlib import Path
from split_web_pack import read_pack, sources, write_pack
from test_cloud_trial_pack_export import inventory


def split(source, withheld, restored):
    assert len({p.resolve() for p in (source, withheld, restored)}) == 3
    assert not withheld.exists() and not restored.exists()
    data = source.read_bytes()
    entries = read_pack(data)
    missing = "art/living_world/models/resting_garden_stage_2.glb"
    removed = []
    keep = []
    for entry, path in zip(entries, sources(data, entries)):
        (removed if path == missing else keep).append(entry)
    assert len(removed) == 2, "stage 2 must have original scene and remap"
    write_pack(withheld, data, data, keep)
    write_pack(restored, data, data, removed)
    print("GARDEN_FAULT_FIXTURE: exact two stage-two entries restored separately")


def compare(base, cand):
    def rows(path):
        return [
            json.loads(line.split(" DATA ", 1)[1])
            for line in path.read_text(encoding="utf-8").splitlines()
            if line.startswith("GARDEN_STAGE ")
        ]
    b, a = rows(base), rows(cand)
    assert len(b) == 4 and b == a
    assert [len(r["shapes"]) for r in a] == [0, 34, 54, 75]
    assert all(r["collision_count"] == 0 for r in a)
    print("GARDEN_PARITY: exact original stage scene, mesh transforms/AABBs/materials, points, and no collision")


def packs(base, cand):
    b, a = inventory(base), inventory(cand)
    assert set(a) == set(b)
    changed = {x.rstrip(b"\0").removeprefix(b"res://") for x in a if a[x] != b[x]}
    assert b"scripts/world_settlement_view.gdc" in changed
    assert changed <= {b"scripts/world_settlement_view.gdc", b".godot/uid_cache.bin"}
    print(f"GARDEN_PACK_PARITY: all other payloads exact; changed {changed}")


if __name__ == "__main__":
    {"split": split, "compare": compare, "packs": packs}[sys.argv[1]](*map(Path, sys.argv[2:]))
