"""Read-only audit of exact prior/candidate exports for Cloud room-kit move.

Both exports must use the same pinned runtime source/toolchain.
python tools/test_cloud_room_kit_pack_export.py <base export> <new export>
"""
import sys
from pathlib import Path

from split_web_pack import cloud_room_glbs, preloaded
from test_cloud_trial_pack_export import inventory, later_pack


def check(base, new):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(new / "index.pck"), inventory(later_pack(new))
    moved = set(b) - set(n)
    expected = cloud_room_glbs()
    assert len(expected) == 108
    assert moved == set(nl) - set(bl)
    assert {b[x][0] for x in moved} == expected
    assert len(moved) == 2 * len(expected), "each original imported scene and remap"
    assert all(b[x] == nl[x] for x in moved), "all original GLB scene bytes unchanged"
    assert set(bl) <= set(nl) and all(bl[x] == nl[x] for x in bl), "old far payload unchanged"
    assert not (expected & preloaded()), "late room props must not be hard-preloaded"
    assert not (expected & {v[0] for v in n.values()})
    changed = {x.rstrip(b"\0").removeprefix(b"res://") for x in n if n[x] != b.get(x)}
    assert changed <= {b".godot/uid_cache.bin"}, f"unrelated boot payload changed: {changed}"
    print(f"CLOUD_ROOM_KIT_PACK_PARITY_OK {len(moved)} entries, {sum(b[x][1] for x in moved)} exact bytes; other changes {changed}")
    print(f"boot {(base/'index.pck').stat().st_size} -> {(new/'index.pck').stat().st_size}")
    print(f"far {later_pack(base).stat().st_size} -> {later_pack(new).stat().st_size}")


if __name__ == "__main__":
    check(Path(sys.argv[1]), Path(sys.argv[2]))
