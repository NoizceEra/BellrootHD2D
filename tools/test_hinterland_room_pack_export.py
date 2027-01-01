#!/usr/bin/env python3
"""Fail-closed reused hinterland props contract and exact split proof."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import tempfile
from unittest import TestCase, main, mock

import split_web_pack as s
from test_cloud_trial_pack_export import inventory, later_pack

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

class HinterlandRoomContract(TestCase):
    def fixture(self, edit=None, extra=None):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = s.PROJECT
            for relative in ("scripts/interiors.gd", "scripts/hinterland_sites.gd",
                             "scripts/thin_room_interior_props.gd",
                             *(f"scripts/{entry[0]}" for entry in s.HINTERLAND_ROOM_KITS.values())):
                text = (source / relative).read_text(encoding="utf8")
                if edit and relative == edit[0]:
                    text = edit[1](text)
                path = root / relative
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(text, encoding="utf8")
            for kit, (_, rows) in s.HINTERLAND_ROOM_KITS.items():
                folder = root / "art/models" / kit
                folder.mkdir(parents=True)
                for prop in (p for props in rows.values() for p in props):
                    (folder / (prop + ".glb")).touch()
            if extra:
                path = root / extra[0]
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(extra[1], encoding="utf8")
            with mock.patch.object(s, "PROJECT", root):
                return s.hinterland_room_glbs()

    def test_exact_membership(self):
        selected = self.fixture()
        self.assertEqual(selected, {f"art/models/{k}/{a}.glb" for k, a in s.HINTERLAND_LATE_REUSE})
        for name in ("moonreed_loom_frame", "moonreed_tide_thread_rack",
                     "aether_sail_pattern_frame", "aether_kite_silk_rack",
                     "starweft_starpip_perch", "tideglass_journey_ribbon_rack"):
            self.assertFalse(any(name in p for p in selected), name)

    def test_new_thin_mainland_reuse_rejected(self):
        def edit(body):
            return body.replace('["hinterland_interiors_b2", "aether_sail_pattern_frame",',
                                '["hinterland_interiors_b2", "nimbus_coppercoil_pack",', 1)
        with self.assertRaisesRegex(RuntimeError, "reuse"):
            self.fixture(edit=("scripts/thin_room_interior_props.gd", edit))

    def test_reused_door_move_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "door"):
            self.fixture(edit=("scripts/interiors.gd", lambda body: body.replace("Vector3(102, 0, -176.5)", "Vector3(0,0,0)")))

    def test_new_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "ownership"):
            self.fixture(extra=("scripts/new.gd", 'var path="res://art/models/hinterland_interiors_b2/nimbus_coppercoil_pack.glb"'))

    def test_new_thin_caller_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "loader"):
            self.fixture(extra=("scripts/new.gd", 'load("res://scripts/thin_room_interior_props.gd")'))

    def test_site_change_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "site"):
            self.fixture(edit=("scripts/hinterland_sites.gd", lambda body: body.replace('"region":"willowmere"', '"region":"chimecross"')))

    def test_new_builder_consumer_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "ownership"):
            self.fixture(extra=("scripts/new.gd", 'load("res://scripts/hinterland_b3_interior_props.gd")'))

    def test_changed_original_plan_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "ownership"):
            self.fixture(edit=("scripts/hinterland_b3_interior_props.gd", lambda body: body.replace('"tideglass_lodge": [', '"inn": [')))

def verify(base, candidate):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    selected = s.hinterland_room_glbs()
    moved = set(b) - set(n)
    assert len(moved) == 22 and {b[k][0] for k in moved} == selected
    assert moved == set(nl) - set(bl)
    assert all(b[k] == nl[k] for k in moved)
    assert n == {k: row for k, row in b.items() if k not in moved}
    assert bl == {k: row for k, row in nl.items() if k not in moved}
    assert not selected & s.preloaded()
    assert not set(n) & set(nl)
    other = lambda root: {p.name: sha(p) for p in (root / "packs").glob("*.pck")
                           if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert sha(base / "index.wasm") == sha(candidate / "index.wasm")
    print(json.dumps({"moved_sources": sorted(selected), "moved_entries": len(moved),
                      "payload_bytes": sum(b[k][1] for k in moved),
                      "boot_before": (base/"index.pck").stat().st_size,
                      "boot_after": (candidate/"index.pck").stat().st_size,
                      "boot_sha":sha(candidate/"index.pck"),"far_sha":sha(later_pack(candidate)),
                      "other_pack_count":len(other(base)), "unchanged_nonmoving_entries":len(n)+len(bl),
                      "wasm_sha":sha(candidate/"index.wasm")}, indent=2))

def reassemble(base, candidate):
    # Existing certified source payload, not a fresh source export.
    # Only write a new clean directory, never the donor.
    if candidate.exists():
        raise FileExistsError(candidate)
    shutil.copytree(base, candidate)
    mp = candidate / "packs/manifest.json"
    manifest = json.loads(mp.read_text(encoding="utf8"))
    old = manifest["later"]
    old_boot = (base / "index.pck").stat().st_size
    data, entries = bytearray(), []
    packs = [base / "index.pck", later_pack(base)]
    packs.extend(base / "packs" / manifest[key]["file"] for key in ("prologue", "chapter1"))
    for pack in packs:
        raw = pack.read_bytes()
        entries.extend((name,len(data)+offset,size,tail) for name,offset,size,tail in s.read_pack(raw))
        data.extend(raw)
    assert len({e[0] for e in entries}) == len(entries)
    s.write_pack(candidate / "index.pck", data, data, entries)
    manifest["later"] = s.split(candidate)
    assert s.split_prologue(candidate) == manifest["prologue"]
    assert s.split_chapter1(candidate) == manifest["chapter1"]
    mp.write_text(json.dumps(manifest)+"\n",encoding="utf8")
    new_boot = (candidate / "index.pck").stat().st_size
    hp = candidate/"index.html"
    html = hp.read_text(encoding="utf8")
    html = html.replace(old["file"],manifest["later"]["file"]).replace(old["sha256"],manifest["later"]["sha256"]).replace(str(old["bytes"]),str(manifest["later"]["bytes"]))
    assert f'"index.pck":{old_boot}' in html
    hp.write_text(html.replace(f'"index.pck":{old_boot}',f'"index.pck":{new_boot}'),encoding="utf8",newline="\n")
    rp = candidate/"release.json"
    release=json.loads(rp.read_text(encoding="utf8"))
    release["pck_bytes"]=new_boot
    rp.write_text(json.dumps(release)+"\n",encoding="utf8")

if __name__=="__main__":
    import sys
    if len(sys.argv)>=3 and not sys.argv[1].startswith("-"):
        p=argparse.ArgumentParser(description=__doc__)
        p.add_argument("base",type=Path)
        p.add_argument("candidate",type=Path)
        p.add_argument("--reassemble",action="store_true")
        a=p.parse_args()
        if a.reassemble: reassemble(a.base,a.candidate)
        verify(a.base,a.candidate)
    else: main()

