"""Read-only exact original authored detached ambience pack parity.

Use actual before/after Web export folders, not source sizes.
The direct OGG source and imported stream/remap must move together.
"""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import split_web_pack as splitter
from split_web_pack import detached_ambience, preloaded
from test_cloud_trial_pack_export import inventory, later_pack


def check(base, new):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(new / "index.pck"), inventory(later_pack(new))
    expected = detached_ambience()
    moved = set(b) - set(n)
    assert len(expected) == 10 and len(moved) == 20
    assert moved == set(nl) - set(bl)
    assert {b[e][0] for e in moved} == expected
    assert all(b[e] == nl[e] for e in moved), "original audio/remap bytes unchanged"
    assert all(bl[e] == nl[e] for e in bl), "old far payload unchanged"
    assert not expected & preloaded()
    assert not expected & {v[0] for v in n.values()}
    changed = {e.rstrip(b"\0").removeprefix(b"res://") for e in n if n[e] != b.get(e)}
    assert changed <= {b".godot/uid_cache.bin"}, changed
    print(f"DETACHED_AMBIENCE_PACK_PARITY_OK {len(moved)} entries, {sum(b[e][1] for e in moved)} exact original bytes; other changes {changed}")


def compare_audio(base, new):
    def rows(path):
        prefix = "DETACHED_AUDIO "
        return [json.loads(line[len(prefix):]) for line in path.read_text(encoding="utf8").splitlines() if line.startswith(prefix)]
    baseline, candidate = rows(base), rows(new)
    assert len(baseline) == 11 and baseline == candidate
    assert len({r["key"] for r in candidate}) == 10
    assert all(r["loop"] and r["length"] > 0 and r["bus"] == "Ambience" for r in candidate)
    print("DETACHED_AMBIENCE_STREAM_PARITY_OK 10 original loops plus restored Highwind")


class GuardTests(unittest.TestCase):
    def fixture(self, mutate=None, extra=False):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scripts = root / "scripts"
            scripts.mkdir()
            body = (splitter.PROJECT / "scripts/sfx.gd").read_text(encoding="utf8")
            (scripts / "sfx.gd").write_text(mutate(body) if mutate else body, encoding="utf8")
            if extra:
                (scripts / "new_consumer.gd").write_text('var path="res://art/ambience/landing_wildscape.ogg"', encoding="utf8")
            with patch.object(splitter, "PROJECT", root):
                return detached_ambience()

    def test_exact_mapping(self):
        self.assertEqual(len(self.fixture()), 10)

    def test_new_direct_reader_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra=True)

    def test_mixed_zone_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(lambda body: body.replace('"Lower Survey Landing": "landing"', '"Lower Survey Landing": "landing", "Chimecross": "landing"'))

    def test_direct_key_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(lambda body: body + '\nvar future_bed="landing"\n')

    def test_wrong_asset_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(lambda body: body.replace("landing_wildscape.ogg", "orchard_wildscape.ogg"))


if __name__ == "__main__":
    if len(sys.argv) == 4:
        {"packs": check, "audio": compare_audio}[sys.argv[1]](Path(sys.argv[2]), Path(sys.argv[3]))
    else:
        unittest.main()
