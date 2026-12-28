"""Read-only proof of the two restored original SideTales Web boot sheets."""
import sys
from pathlib import Path
import hashlib

from export_filter_audit import side_tale_figure_sources
from test_cloud_trial_pack_export import inventory, later_pack

EXPECTED = {"art/heroes/turtle_hesh_festival.png", "art/heroes/owl_wayfinder_rain.png"}
ROOT = Path(__file__).resolve().parents[1]


def check(base, new):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(new / "index.pck"), inventory(later_pack(new))
    added = set(n) - set(b)
    assert set(b) <= set(n), "nothing removed from essential pack"
    assert len(added) == 4
    assert {n[x][0] for x in added} == EXPECTED
    assert bl == nl, "original later package entries unchanged"
    assert side_tale_figure_sources(ROOT) <= {v[0] for v in n.values()}
    changed = {x.rstrip(b"\0").removeprefix(b"res://") for x in b if b[x] != n[x]}
    assert changed <= {b".godot/uid_cache.bin"}, f"other boot payload changed: {changed}"
    for name in added:
        path = name.rstrip(b"\0").decode().removeprefix("res://")
        if path.startswith(".godot/imported/"):
            data = (ROOT / path).read_bytes()
            assert (len(data), hashlib.sha256(data).hexdigest()) == n[name][1:]
    print(f"SIDE_TALE_WEB_PACK_PARITY_OK {len(added)} exact new boot entries, {sum(n[x][1] for x in added)} bytes; other changes {changed}")
    print(f"boot {(base/'index.pck').stat().st_size} -> {(new/'index.pck').stat().st_size}")
    print(f"far {later_pack(base).stat().st_size} -> {later_pack(new).stat().st_size}")


if __name__ == "__main__":
    check(Path(sys.argv[1]), Path(sys.argv[2]))
