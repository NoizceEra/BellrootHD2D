"""Validate the actual exported prologue split and path/digest disjointness."""
import hashlib
import json
import sys
from pathlib import Path
from split_web_pack import PROLOGUE, read_pack, sources

def check(folder):
    manifest = json.loads((folder / "packs/manifest.json").read_text())
    record = manifest["prologue"]
    pack = folder / "packs" / record["file"]
    assert record["bytes"] == pack.stat().st_size
    assert hashlib.sha256(pack.read_bytes()).hexdigest() == record["sha256"]
    boot, late = folder / "index.pck", folder / "packs" / manifest["later"]["file"]
    paths = []
    owners = []
    for file in (boot, late, pack):
        data = file.read_bytes()
        entries = read_pack(data)
        paths.append({entry[0] for entry in entries})
        owners.append(set(sources(data, entries)))
    assert not any(PROLOGUE.fullmatch(path) for path in owners[0] | owners[1])
    expected = {f"art/prologue/{kind}_{n}.jpg" for kind in ("page", "sheet") for n in range(1, 7)} | {f"art/narration/p{n}.ogg" for n in range(1, 7)}
    assert owners[2] == expected
    assert not (paths[0] & paths[1] or paths[0] & paths[2] or paths[1] & paths[2])
    assert "art/narration/bed_dusk.ogg" in owners[0]
    assert "scripts/prologue_book.gd" in owners[0]
    chapter1 = folder / "packs" / manifest["chapter1"]["file"]
    chapter1_data = chapter1.read_bytes()
    chapter1_paths = set(sources(chapter1_data, read_pack(chapter1_data)))
    assert all("art/chapter1/" + name + ".jpg" in chapter1_paths for name in ("wheel", "rain", "light"))
    assert not any(path.startswith("art/chapter1/") for paths_set in owners for path in paths_set)
    print(f"PROLOGUE_EXPORT exact {len(expected)} source assets, {len(paths[2])} entries, {record['bytes']} bytes; independent of core and later")
if __name__ == "__main__":
    check(Path(sys.argv[1]))
