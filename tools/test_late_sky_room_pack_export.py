
"""Verify exact boot/far movement of the late sky kits.

For official same-source builds pass two exported directories. In the lane
the already-certified split input can also be reassembled and split again,
proving payload preservation without re-importing or rebuilding any assets.
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

from split_web_pack import (late_sky_room_glbs, late_sky_resident_atlases, preloaded, read_pack, sources, split,
                            split_chapter1, split_prologue, write_pack)
from test_cloud_trial_pack_export import inventory, later_pack


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def check(base, candidate, restoration=None):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    selected = late_sky_room_glbs()
    moved = set(b) - set(n)
    assert len(selected) == 48 and len(moved) == 96
    assert {b[x][0] for x in moved} == selected
    resident_atlases = late_sky_resident_atlases()
    restored = set(nl) - set(bl) - moved
    assert len(restored) == 2
    assert {nl[x][0] for x in restored} == resident_atlases
    assert not any(x[0] in resident_atlases for x in list(b.values())+list(bl.values()))
    if restoration:
        donor = inventory(restoration)
        assert all(nl[x] == donor[x] for x in restored)
    assert moved | restored == set(nl) - set(bl)
    assert all(b[x] == nl[x] for x in moved)
    assert {x: b[x] for x in b if x not in moved} == n
    assert {x: nl[x] for x in nl if x not in moved | restored} == bl
    assert not (selected & preloaded())
    assert not (set(n) & set(nl))
    other = lambda r: {p.name: sha(p) for p in (r / "packs").glob("*.pck")
                       if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert sha(base / "index.wasm") == sha(candidate / "index.wasm")
    print(f"LATE_SKY_ROOM_PACK_OK {len(selected)} assets, {len(moved)} entries, "
          f"{sum(b[x][1] for x in moved)} original payload bytes; "
          f"boot { (base/'index.pck').stat().st_size } -> { (candidate/'index.pck').stat().st_size }; "
          f"far { later_pack(base).stat().st_size } -> { later_pack(candidate).stat().st_size }; "
          f"restored resident {sum(nl[x][1] for x in restored)} B / {len(restored)} entries; "
          "all other pack payloads, UID map, art and WASM identical")


def reassemble(base, candidate, restoration):
    """Only use a new output folder; preserve the certified donor."""
    if candidate.exists():
        raise FileExistsError(candidate)
    shutil.copytree(base, candidate)
    manifest_path = candidate / "packs/manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf8"))
    original = manifest["later"]
    original_boot = (base / "index.pck").stat().st_size
    packs = [base / "index.pck", later_pack(base)]
    packs.extend(base / "packs" / manifest[k]["file"] for k in ("prologue", "chapter1"))
    data = bytearray()
    entries = []
    for pack in packs:
        raw = pack.read_bytes()
        entries.extend((name, len(data)+offset, size, tail)
                       for name, offset, size, tail in read_pack(raw))
        data.extend(raw)
    if restoration is None:
        raise ValueError("Reassembly requires a separately exported original Lark sprite pack")
    raw = restoration.read_bytes()
    donor_entries = read_pack(raw)
    resident_atlases = late_sky_resident_atlases()
    selected = [e for e, owner in zip(donor_entries, sources(raw, donor_entries))
                if owner in resident_atlases]
    assert len(selected) == 2, "restored original imported texture and remap"
    entries.extend((name, len(data)+offset, size, tail)
                   for name, offset, size, tail in selected)
    data.extend(raw)
    assert len({e[0] for e in entries}) == len(entries)
    write_pack(candidate / "index.pck", data, data, entries)
    manifest["later"] = split(candidate)
    assert split_prologue(candidate) == manifest["prologue"]
    assert split_chapter1(candidate) == manifest["chapter1"]
    manifest_path.write_text(json.dumps(manifest)+"\n", encoding="utf8")
    # Keep the certified donor's runtime source identity; this is only a
    # test fixture, not a deployable release or claim of a fresh export.
    new_boot = (candidate / "index.pck").stat().st_size
    html_path = candidate / "index.html"
    html = html_path.read_text(encoding="utf8")
    html = html.replace(original["file"], manifest["later"]["file"])
    html = html.replace(original["sha256"], manifest["later"]["sha256"])
    html = html.replace(str(original["bytes"]), str(manifest["later"]["bytes"]))
    assert f'"index.pck":{original_boot}' in html
    html = html.replace(f'"index.pck":{original_boot}', f'"index.pck":{new_boot}')
    html_path.write_text(html, encoding="utf8", newline="\n")
    release_path = candidate / "release.json"
    release = json.loads(release_path.read_text(encoding="utf8"))
    release["pck_bytes"] = new_boot
    release_path.write_text(json.dumps(release)+"\n", encoding="utf8")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("base", type=Path)
    p.add_argument("candidate", type=Path)
    p.add_argument("--reassemble", action="store_true")
    p.add_argument("--restore-from", type=Path, help="separate official pack containing original restored sprite")
    args = p.parse_args()
    if args.reassemble:
        reassemble(args.base, args.candidate, args.restore_from)
    check(args.base, args.candidate, args.restore_from)
