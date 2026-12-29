"""Exact same-source Web pack parity for the two disconnected cavern beds.

Unit guards test route/consumer drift. `packs` compares actual exports or
re-splits of one untouched exported full PCK, not estimated source sizes.
`audio` compares the actual compiled native-headless sound probe receipts.
"""
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import split_web_pack as splitter
from split_web_pack import detached_cavern_ambience, preloaded
from test_cloud_trial_pack_export import inventory, later_pack


def check(base, new):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(new / "index.pck"), inventory(later_pack(new))
    expected = detached_cavern_ambience()
    moved = set(b) - set(n)
    assert len(expected) == 2 and len(moved) == 4
    assert moved == set(nl) - set(bl)
    assert {b[e][0] for e in moved} == expected
    assert all(b[e] == nl[e] for e in moved), "original imported audio and remaps unchanged"
    assert all(bl[e] == nl[e] for e in bl), "before far payload unchanged"
    assert not expected & preloaded()
    assert not expected & {v[0] for v in n.values()}
    for path in ("art/ambience/seedways_rootscape.ogg", "art/ambience/lumenwater_wildscape.ogg", "art/ambience/campaign_finale.ogg"):
        assert path in {v[0] for v in n.values()}, "early/shared/UI track remains resident"
    changed = {e.rstrip(b"\0").removeprefix(b"res://") for e in n if n[e] != b.get(e)}
    assert not changed, f"same-input pack split altered unrelated payloads: {changed}"
    assert set(n) | moved == set(b)
    other = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (base / "packs").glob("*.pck") if not p.name.startswith("later-")}
    other_new = {p.name: hashlib.sha256(p.read_bytes()).hexdigest() for p in (new / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert other == other_new, "optional/chapter packs unchanged"
    assert (base / "index.wasm").read_bytes() == (new / "index.wasm").read_bytes()
    print(f"CAVERN_AMBIENCE_PACK_PARITY_OK {len(moved)} entries, {sum(b[e][1] for e in moved)} exact original bytes; other changes {changed}")
    print(f"boot {(base/'index.pck').stat().st_size} -> {(new/'index.pck').stat().st_size}")
    print(f"far {later_pack(base).stat().st_size} -> {later_pack(new).stat().st_size}")


def compare_audio(base, new):
    def rows(path):
        prefix = "CAVERN_AUDIO "
        return [json.loads(line[len(prefix):]) for line in path.read_text(encoding="utf8").splitlines() if line.startswith(prefix)]
    b, n = rows(base), rows(new)
    assert len(b) == 7 and b == n, (b, n)
    assert len({r["zone"] for r in n}) == 7
    assert all(r["playing"] and r["loop"] and abs(r["length"]-40.0)<0.2 and r["bus"]=="Ambience" for r in n)
    print("CAVERN_AMBIENCE_STREAM_PARITY_OK 7 actual room observations, original duration/loop/path/bus/playback")


class GuardTests(unittest.TestCase):
    def fixture(self, file=None, mutate=None, extra=None):
        with tempfile.TemporaryDirectory() as temp:
            root = Path(temp)
            scripts = root / "scripts"
            scripts.mkdir()
            for name in ("sfx", "bark_caverns", "hinterland_sites", "interiors", "game", "lebellia", "region_stream"):
                text = (splitter.PROJECT / "scripts" / (name + ".gd")).read_text(encoding="utf8")
                (scripts / (name + ".gd")).write_text(mutate(text) if name == file else text, encoding="utf8")
            if extra:
                (scripts / "new_reader.gd").write_text(extra, encoding="utf8")
            with patch.object(splitter, "PROJECT", root):
                return detached_cavern_ambience()

    def test_exact_membership(self):
        self.assertEqual(self.fixture(), {"art/ambience/celestial_works_rootscape.ogg", "art/ambience/submerged_histories_rootscape.ogg"})

    def test_shared_zone_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("sfx", lambda x: x.replace('"Chimecross":return "village"', '"Chimecross":return "celestial_works"'))

    def test_table_new_mainland_zone_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("sfx", lambda x: x.replace('"Seedroot Burrow":"seedways"', '"Seedroot Burrow":"celestial_works"'))

    def test_new_reader_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture(extra='var track = "res://art/ambience/celestial_works_rootscape.ogg"')

    def test_link_from_mainland_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("bark_caverns", lambda x: x.replace('["clover_pavilion","bramble_rootway","bramble_archive","wickbun_nest"]', '["clover_pavilion","bramble_rootway","bramble_archive","wickbun_nest","starweft_crypt"]'))

    def test_wrong_region_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("hinterland_sites", lambda x: x.replace('"starweft_lens":{"name":"Starweft Lens Tower","region":"cloudgrove"', '"starweft_lens":{"name":"Starweft Lens Tower","region":"chimecross"'))

    def test_door_moved_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("interiors", lambda x: x.replace('Vector3(190,0,-213)', 'Vector3(0,0,0)'))

    def test_pack_fence_removed_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("game", lambda x: x.replace('if not require_later_pack():', 'if false:'))

    def test_prefetch_web_guard_removed_rejected(self):
        with self.assertRaises(RuntimeError):
            self.fixture("region_stream", lambda x: x.replace('if eager or capital_transition or current!="" or OS.has_feature("web"):', 'if eager or capital_transition or current!="":'))


if __name__ == "__main__":
    if len(sys.argv) == 4:
        {"packs": check, "audio": compare_audio}[sys.argv[1]](Path(sys.argv[2]), Path(sys.argv[3]))
    else:
        unittest.main()
