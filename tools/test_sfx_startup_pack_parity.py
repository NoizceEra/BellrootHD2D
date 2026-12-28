"""Generate isolated missing-sample fixture and compare actual Sfx probe logs.

python tools/test_sfx_startup_pack_parity.py strip <boot> <new-fixture>
python tools/test_sfx_startup_pack_parity.py packs <prior-export> <new-export>
python tools/test_sfx_startup_pack_parity.py compare <baseline-log> <candidate-log>

The fault fixture must never ship; only the output PCK is written, never
the provided original. Probe timings are diagnostic, not pass thresholds.
"""
import json
import sys
from pathlib import Path

from split_web_pack import read_pack, sources, write_pack
from test_cloud_trial_pack_export import inventory, later_pack


def strip(source, dest):
    source, dest = source.resolve(), dest.resolve()
    assert source != dest and not dest.exists()
    raw = source.read_bytes()
    entries = read_pack(raw)
    keep, missing = [], set()
    for entry, owner in zip(entries, sources(raw, entries)):
        if owner.startswith(("art/ui_audio/", "art/adventure_audio/")) and owner.endswith(".wav"):
            missing.add(owner)
        else:
            keep.append(entry)
    assert len(missing) == 33, f"expected all 33 shipped cue samples, got {missing}"
    write_pack(dest, raw, raw, keep)
    print(f"{len(missing)} original samples withheld, isolated fixture {dest}")


def packs(base, after):
    b = inventory(base / "index.pck")
    a = inventory(after / "index.pck")
    assert set(b) == set(a), "boot entry membership must be identical"
    changed = {x.rstrip(b"\0").removeprefix(b"res://") for x in b if a[x] != b[x]}
    assert changed <= {b"scripts/sfx.gdc", b".godot/uid_cache.bin"}
    assert b"scripts/sfx.gdc" in changed, "candidate runtime must change"
    assert inventory(later_pack(base)) == inventory(later_pack(after))
    print(f"STARTUP_AUDIO_PACK_PARITY_OK only {changed}; all other boot and far original payloads byte-for-byte equal")


def read_log(path):
    prefix = "AUDIO_PARITY "
    return json.loads(next(line[len(prefix):] for line in path.read_text(encoding="utf-8").splitlines()
                           if line.startswith(prefix)))


def compare(base, after):
    b, a = read_log(base), read_log(after)
    assert len(b["streams"]) == 32
    assert b == a, {key: (b[key], a.get(key)) for key in b if b[key] != a.get(key)}
    print("STARTUP_AUDIO_STREAM_PARITY_OK 32 cues incl PCM data/format/rate/loop/path; title, buses, players, volume/pitch unchanged")


if __name__ == "__main__":
    {"strip": strip, "packs": packs, "compare": compare}[sys.argv[1]](Path(sys.argv[2]), Path(sys.argv[3]))
