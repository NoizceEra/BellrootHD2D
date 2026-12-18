"""Full-payload contract for tools/m25_package_audit.py.

Synthetic deploy folders only: essential Godot export + packs/ sidecars +
copied static, mirroring what tools/build_web.py leaves in build/web.
Run: python3 -m unittest discover -s tools -p test_m25_package_audit.py -v
"""
import hashlib
import json
import tempfile
import unittest
from pathlib import Path

from m25_package_audit import audit


def _write(folder: Path, relative: str, data: bytes) -> Path:
    path = folder / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return path


def _pack(folder: Path, pack_id: str, payload: bytes) -> dict:
    data = b"GDPC" + payload
    sha = hashlib.sha256(data).hexdigest()
    name = f"{pack_id}-{sha}.pck"
    _write(folder, f"packs/{name}", data)
    return {"file": name, "sha256": sha, "bytes": len(data)}


class FullPayloadAudit(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.web = Path(self.tmp.name)
        _write(self.web, "index.html",
               b"<canvas></canvas><script src='index.js'></script>" + b" " * 2048)
        _write(self.web, "index.js", b"// godot" + b" " * 2048)
        _write(self.web, "index.wasm", b"\0asm" + b"\0" * 4096)
        _write(self.web, "index.pck", b"GDPC" + b"\0" * 8192)
        manifest = {"underroot": _pack(self.web, "underroot", b"u" * 3000),
                    "plains": _pack(self.web, "plains", b"p" * 1000)}
        _write(self.web, "packs/manifest.json", json.dumps(manifest).encode())
        _write(self.web, "Bellroot_Vertical_Teaser_01.mp4", b"v" * 5000)
        _write(self.web, "loading-lore/lebellia.webp", b"w" * 2000)
        _write(self.web, "release.json", b"{}")

    def tearDown(self):
        self.tmp.cleanup()

    def test_full_payload_counts_packs_and_static(self):
        result = audit(self.web)
        self.assertEqual(result["file_count"], 10)
        self.assertEqual(result["packs"]["packs"], 2)
        cats = result["categories"]
        self.assertEqual(cats["essential"]["files"], 4)
        self.assertEqual(cats["packs"]["files"], 3)  # 2 pck + manifest.json
        self.assertEqual(cats["static"]["files"], 3)
        self.assertGreater(result["full_total_mib"], result["total_mib"])
        self.assertEqual(
            sum(b["bytes"] for b in cats.values()),
            sum(f["bytes"] for f in result["files"].values()))

    def test_own_manifest_is_not_payload(self):
        _write(self.web, "m25-release-manifest.json", b"x" * 99999)
        self.assertEqual(audit(self.web)["file_count"], 10)

    def test_full_budget_is_opt_in(self):
        audit(self.web)  # no full budget: report only, never fails on size
        with self.assertRaisesRegex(ValueError, "full payload exceeds"):
            audit(self.web, max_full_mb=0.001)
        with self.assertRaisesRegex(ValueError, "download budget"):
            audit(self.web, max_total_mb=0.001)

    def test_stale_unlisted_pack_fails(self):
        _write(self.web, "packs/ghost-" + "0" * 64 + ".pck", b"GDPC" + b"g" * 100)
        with self.assertRaisesRegex(ValueError, "unlisted pack"):
            audit(self.web)

    def test_pack_manifest_mismatch_fails(self):
        manifest = json.loads((self.web / "packs/manifest.json").read_text())
        manifest["plains"]["bytes"] += 1
        _write(self.web, "packs/manifest.json", json.dumps(manifest).encode())
        with self.assertRaisesRegex(ValueError, "bytes .* != manifest"):
            audit(self.web)

    def test_missing_listed_pack_fails(self):
        manifest = json.loads((self.web / "packs/manifest.json").read_text())
        (self.web / "packs" / manifest["plains"]["file"]).unlink()
        with self.assertRaisesRegex(ValueError, "listed file missing"):
            audit(self.web)

    def test_essential_contract_unchanged(self):
        (self.web / "index.wasm").unlink()
        with self.assertRaisesRegex(ValueError, "missing exported file: index.wasm"):
            audit(self.web)


if __name__ == "__main__":
    unittest.main()
