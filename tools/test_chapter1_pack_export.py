"""Check actual Chapter I split, independent packs and previous immutable media bytes."""
import argparse
import hashlib
import json
from pathlib import Path
from split_web_pack import CHAPTER1_MEDIA, CHAPTER1_SOURCES, read_pack, sources

def load(path):
    raw = path.read_bytes()
    entries = read_pack(raw)
    assert len({e[0] for e in entries}) == len(entries), path
    owners = sources(raw, entries)
    return {e[0]: (owner, hashlib.sha256(raw[e[1]:e[1]+e[2]]).hexdigest(), e[2], e[3])
            for e, owner in zip(entries, owners)}

def check(folder, baseline=None):
    manifest = json.loads((folder / "packs/manifest.json").read_text())
    maps = [load(folder / "index.pck")]
    for name in ("later", "prologue", "chapter1"):
        record = manifest[name]
        pack = folder / "packs" / record["file"]
        assert record["bytes"] == pack.stat().st_size
        assert hashlib.sha256(pack.read_bytes()).hexdigest() == record["sha256"]
        maps.append(load(pack))
    core, late, prologue, chapter = maps
    for i,x in enumerate(maps):
        for y in maps[i+1:]:
            assert not x.keys() & y.keys()
    assert {entry[0] for entry in chapter.values()} == CHAPTER1_SOURCES
    assert all(not CHAPTER1_MEDIA.fullmatch(entry[0]) for m in maps[:3] for entry in m.values())
    boot_owners = {entry[0] for entry in core.values()}
    assert {"scripts/story_pages.gd", "scripts/storybook.gd", "art/narration/bed_dusk.ogg", "art/arrivals/chimecross_painted.png"} <= boot_owners
    if baseline is not None:
        prior = load(baseline)
        historical = {n:e for n,e in prior.items() if CHAPTER1_MEDIA.fullmatch(e[0])}
        assert historical == chapter, "media payload or file metadata changed"
        old_folder = baseline.parent
        old_manifest = json.loads((old_folder / "packs/manifest.json").read_text())
        assert all(manifest.get(name) == value for name, value in old_manifest.items()), "an existing optional pack changed"
        for name in ("later", "prologue"):
            other = load(old_folder / "packs" / old_manifest[name]["file"])
            assert not prior.keys() & other.keys()
            prior.update(other)
        current = core | late | prologue | chapter
        assert prior.keys() == current.keys(), "export path union changed"
        assets = {name:entry for name,entry in prior.items() if entry[0].startswith(("art/", "shaders/", "content/"))}
        assert all(current[name] == entry for name,entry in assets.items()), "non-script asset payload or metadata changed"
        print(f"Exact historical media bytes+MD5/file flags retained: {sum(e[2] for e in chapter.values()):,} bytes")
        print(f"Exact {len(prior)} packed paths; {len(assets)} non-script assets byte/metadata equal ({sum(e[2] for e in assets.values()):,} bytes); all {len(old_manifest)} prior optional packs unchanged")
    print(f"CHAPTER1_EXPORT exact {len(CHAPTER1_SOURCES)} source assets / {len(chapter)} entries; four-way disjoint ({sum(len(m) for m in maps)} files); shared story text, arrivals and beds remain boot")
if __name__ == "__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("folder", type=Path)
    parser.add_argument("--baseline", type=Path)
    a=parser.parse_args()
    check(a.folder,a.baseline)
