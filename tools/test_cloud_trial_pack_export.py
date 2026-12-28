"""Audit the actual before/after Cloud trial atlas packs, without writing them.

python tools/test_cloud_trial_pack_export.py <base export dir> <new export dir>
The two exports must come from the same runtime source and pinned toolchain.
"""
import hashlib
import sys
from pathlib import Path

from split_web_pack import CLOUD_TRIAL_ATLASES, preloaded, read_pack, sources


def inventory(path):
    data = path.read_bytes()
    entries = read_pack(data)
    return {
        entry[0]: (owner, entry[2], hashlib.sha256(data[entry[1]:entry[1]+entry[2]]).hexdigest())
        for entry, owner in zip(entries, sources(data, entries))
    }


def later_pack(root):
    paths = list((root / "packs").glob("later-*.pck"))
    assert len(paths) == 1, "export must have one content-addressed later pack"
    return paths[0]


def check(base, new):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(new / "index.pck"), inventory(later_pack(new))
    moved = set(b) - set(n)
    assert moved == set(nl) - set(bl), "exactly the removed boot entries must appear in far"
    assert {b[x][0] for x in moved} == CLOUD_TRIAL_ATLASES
    assert len(moved) == 2 * len(CLOUD_TRIAL_ATLASES), "original imported texture and remap per alias"
    assert all(b[x] == nl[x] for x in moved), "original trial payload bytes unchanged"
    assert set(bl) <= set(nl) and all(bl[x] == nl[x] for x in bl), "old far payload unchanged"
    assert not (CLOUD_TRIAL_ATLASES & preloaded()), "later trial aliases must not be hard-preloaded"
    assert not (CLOUD_TRIAL_ATLASES & {v[0] for v in n.values()})
    for ordinary in ("echoburl", "cloudray", "starspool"):
        assert f"art/enemies/{ordinary}.png" in {v[0] for v in n.values()}
    # The editor may emit a UID cache entry for the added external test
    # harness. Nothing else, including authored world/model/collision and
    # all compiled game scripts, should differ from the prior export.
    uid = b".godot/uid_cache.bin"
    changed = {x.rstrip(b"\0").removeprefix(b"res://") for x in n if n[x] != b.get(x)}
    assert changed <= {uid}, f"unrelated boot payload changed: {changed}"
    print(f"CLOUD_TRIAL_PACK_PARITY_OK {len(moved)} entries, {sum(b[x][1] for x in moved)} exact bytes; other changes: {changed}")
    print(f"boot { (base/'index.pck').stat().st_size } -> { (new/'index.pck').stat().st_size }")
    print(f"far {later_pack(base).stat().st_size} -> {later_pack(new).stat().st_size}")


if __name__ == "__main__":
    check(Path(sys.argv[1]), Path(sys.argv[2]))
