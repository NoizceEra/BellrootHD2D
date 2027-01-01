#!/usr/bin/env python3
"""Audited late-region actor atlas relocation, exact PCK parity controls."""
import argparse
import hashlib
import json
from pathlib import Path
import tempfile
import shutil
from unittest import TestCase, main, mock

import split_web_pack as s
from test_cloud_trial_pack_export import inventory, later_pack
from test_hinterland_room_pack_export import reassemble
from verify_official_native_export import uid_map


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


class LateRegionActors(TestCase):
    def setUp(self):
        self.root = s.PROJECT
        self.owners = [f"art/heroes/{id}.png" for id in s.LATE_REGION_ACTORS for _ in range(2)]

    def test_real_source_contract(self):
        self.assertEqual(s.late_region_actor_atlases(self.owners), set(self.owners))
        self.assertFalse(set(self.owners) & s.preloaded())

    def test_missing_import_rejected(self):
        with self.assertRaisesRegex(RuntimeError, "import closure"):
            s.late_region_actor_atlases(self.owners[:-1])

    def edit_fixture(self, path, edit, match):
        # The full audited runtime scripts/content plus exact original paths;
        # no user profile or game build is modified by the negative controls.
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for folder in ("scripts", "content", "data"):
                if (self.root / folder).exists():
                    shutil.copytree(self.root / folder, root / folder)
            for relative in sorted(set(self.owners)):
                dst = root / relative
                dst.parent.mkdir(parents=True, exist_ok=True)
                dst.touch()
            target = root / path
            target.parent.mkdir(parents=True, exist_ok=True)
            old = target.read_text(encoding="utf8") if target.exists() else ""
            target.write_text(edit(old), encoding="utf8")
            with mock.patch.object(s, "PROJECT", root), self.assertRaisesRegex(RuntimeError, match):
                s.late_region_actor_atlases(self.owners)

    def test_new_reader_rejected(self):
        self.edit_fixture("scripts/new_actor.gd", lambda _: 'var avatar="woodland_raven"', "new reader")

    def test_literal_owner_move_rejected(self):
        self.edit_fixture("scripts/willowmere.gd", lambda text: text.replace('"Orra - Reedsmith"', '"Orra - Starter"'), "literal owner")

    def test_json_reader_relocation_rejected(self):
        self.edit_fixture("content/regions/exterior_services.json", lambda text: text.replace('"woodland_squirrel"', '"woodland_raven"'), "JSON owner")

    def test_new_builder_caller_rejected(self):
        self.edit_fixture("scripts/other.gd", lambda _: 'var actor=load("res://scripts/underroot/exterior_region.gd")', "caller graph")

    def test_gate_weakening_rejected(self):
        self.edit_fixture("scripts/game.gd", lambda text: text.replace('return plains.enabled() and underroot_route_allowed() and plains.eligible(flags)', 'return plains.enabled()'), "mount/loader gate")


def packed_uid_map(path):
    data = path.read_bytes()
    row = next(e for e in s.read_pack(data) if e[0] == b".godot/uid_cache.bin")
    return uid_map(data[row[1]:row[1]+row[2]])


def verify(base, candidate):
    b, bl = inventory(base / "index.pck"), inventory(later_pack(base))
    n, nl = inventory(candidate / "index.pck"), inventory(later_pack(candidate))
    selected = {f"art/heroes/{id}.png" for id in s.LATE_REGION_ACTORS}
    moved = set(b) - set(n)
    assert len(moved) == 24 and {b[k][0] for k in moved} == selected
    assert moved == set(nl) - set(bl) and all(b[k] == nl[k] for k in moved)
    # A fresh official Godot export may serialize its identical UID map in a
    # different ordering. Require exact path membership, exact maps, and no
    # other retained entry changes; the reassembly has byte-identical UIDs.
    uid = b".godot/uid_cache.bin"
    assert set(n) == set(b) - moved
    changed = {k for k in n if n[k] != b[k]}
    assert changed <= {uid}
    old_uid = packed_uid_map(base / "index.pck")
    new_uid = packed_uid_map(candidate / "index.pck")
    assert old_uid == new_uid
    assert bl == {k: row for k, row in nl.items() if k not in moved}
    assert not set(n) & set(nl)
    other = lambda root: {p.name: sha(p) for p in (root / "packs").glob("*.pck") if not p.name.startswith("later-")}
    assert other(base) == other(candidate)
    assert sha(base / "index.wasm") == sha(candidate / "index.wasm")
    return {"moved_sources": sorted(selected), "moved_entries": len(moved),
            "payload_bytes": sum(b[k][1] for k in moved),
            "boot_before": (base / "index.pck").stat().st_size,
            "boot_after": (candidate / "index.pck").stat().st_size,
            "boot_sha": sha(candidate / "index.pck"), "far_sha": sha(later_pack(candidate)),
            "other_pack_count": len(other(base)), "unchanged_nonmoving_entries": len(n) + len(bl) - len(changed),
            "uid_mapping_count": len(new_uid), "uid_serialization_order_changed": uid in changed,
            "wasm_sha": sha(candidate / "index.wasm")}


if __name__ == "__main__":
    import sys
    if len(sys.argv) >= 3 and not sys.argv[1].startswith("-"):
        parser = argparse.ArgumentParser(description=__doc__)
        parser.add_argument("base", type=Path)
        parser.add_argument("candidate", type=Path)
        parser.add_argument("--reassemble", action="store_true")
        args = parser.parse_args()
        if args.reassemble:
            reassemble(args.base, args.candidate)
        print(json.dumps(verify(args.base, args.candidate), indent=2))
    else:
        main()
