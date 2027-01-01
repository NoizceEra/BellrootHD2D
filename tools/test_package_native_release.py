"""Native distribution gate: real pinned text, synthetic PE/PCK fixtures."""
import html
import json
import subprocess
import tempfile
import unittest
from pathlib import Path
import struct
import zipfile

from package_native_release import (PROJECT, NAMES, package, offline_notices,
                                    file_sha, verify_archive)


class NativeNoticesTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.exe = self.root / "reviewed.exe"
        self.pck = self.root / "reviewed.pck"
        self.zip = self.root / "release.zip"
        self.revision = subprocess.check_output(["git", "-C", str(PROJECT),
                                                 "rev-parse", "HEAD"]).decode().strip()
        b = bytearray(128)
        b[0:2] = b"MZ"
        struct.pack_into("<I", b, 0x3c, 64)
        b[64:70] = b"PE\0\0\x64\x86"
        self.exe.write_bytes(b)
        self.pck.write_bytes(b"GDPC" + struct.pack("<IIII", 3, 4, 7, 2) + b"fixture")
        (self.root / "private-save.json").write_text("never distribute")
        (self.root / "unreviewed.mp4").write_bytes(b"unknown audio")

    def create(self, **kw):
        args = dict(exe=self.exe, pck=self.pck, output=self.zip,
                    source_revision=self.revision, exe_sha=file_sha(self.exe),
                    pck_sha=file_sha(self.pck))
        args.update(kw)
        return package(**args)

    def test_exact_flat_allowlist_and_offline_credits(self):
        receipt = self.create()
        self.assertEqual(receipt["verified_members"], len(NAMES))
        self.assertEqual(receipt["archive_sha256"], file_sha(self.zip))
        with zipfile.ZipFile(self.zip) as z:
            self.assertEqual(set(z.namelist()), NAMES)
            self.assertIsNone(z.testzip())
            self.assertEqual(z.read("Bellroot.exe"), self.exe.read_bytes())
            self.assertEqual(z.read("Bellroot.pck"), self.pck.read_bytes())
            notice = z.read("THIRD_PARTY_NOTICES.txt").decode()
            ofl = z.read("OFL.txt").decode()
            credits = z.read("credits.html").decode()
            self.assertIn(ofl, notice)
            self.assertEqual(html.unescape(credits.split('<pre id="notices">', 1)[1].split("</pre>", 1)[0]), notice)
            self.assertIn('href="OFL.txt"', credits)
            self.assertIn('href="THIRD_PARTY_NOTICES.txt"', credits)
            self.assertNotIn('href="/', credits)
            self.assertIn("credits.html", z.read("START_HERE.txt").decode())
            self.assertEqual(json.loads(z.read("release-manifest.json")), receipt["manifest"])

    def test_bad_executable_sha_fails_closed(self):
        with self.assertRaisesRegex(ValueError, "EXE SHA-256"):
            self.create(exe_sha="0" * 64)
        self.assertFalse(self.zip.exists())

    def test_bad_pck_sha_fails_closed(self):
        with self.assertRaisesRegex(ValueError, "PCK SHA-256"):
            self.create(pck_sha="a" * 64)
        self.assertFalse(self.zip.exists())

    def test_wrong_pe_architecture_fails_even_with_matching_hash(self):
        self.exe.write_bytes(self.exe.read_bytes().replace(b"\x64\x86", b"\x4c\x01"))
        with self.assertRaisesRegex(ValueError, "x86_64"):
            self.create()
        self.assertFalse(self.zip.exists())

    def test_wrong_engine_pck_fails_even_with_matching_hash(self):
        self.pck.write_bytes(b"GDPC" + struct.pack("<IIII", 3, 4, 6, 7))
        with self.assertRaisesRegex(ValueError, "Godot 4.7.2"):
            self.create()
        self.assertFalse(self.zip.exists())

    def test_existing_output_not_replaced(self):
        self.zip.write_bytes(b"prior")
        with self.assertRaisesRegex(ValueError, "never overwrite"):
            self.create()
        self.assertEqual(self.zip.read_bytes(), b"prior")

    def test_invalid_revision_fails_closed(self):
        with self.assertRaisesRegex(ValueError, "full reviewed"):
            self.create(source_revision="main")
        self.assertFalse(self.zip.exists())

    def test_corrupt_archive_member_is_rejected(self):
        receipt = self.create()
        # Appending duplicates or unrelated paths invalidates even an otherwise
        # valid archive; the verifier never extracts these entries.
        with zipfile.ZipFile(self.zip, "a") as z:
            z.writestr("private-save.json", b"extra")
        with self.assertRaisesRegex(ValueError, "Unexpected"):
            verify_archive(self.zip, receipt["manifest"]["files"], receipt["manifest"])

    def test_same_size_replaced_notice_rejected_by_digest(self):
        receipt = self.create()
        changed = self.root / "tampered.zip"
        with zipfile.ZipFile(self.zip) as source, zipfile.ZipFile(changed, "w") as output:
            for name in source.namelist():
                data = source.read(name)
                if name == "THIRD_PARTY_NOTICES.txt":
                    data = bytes([data[0] ^ 1]) + data[1:]
                output.writestr(name, data)
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            verify_archive(changed, receipt["manifest"]["files"], receipt["manifest"])

    def test_incomplete_expected_file_receipt_rejected(self):
        receipt = self.create()
        files = receipt["manifest"]["files"].copy()
        del files["OFL.txt"]
        with self.assertRaisesRegex(ValueError, "Incomplete expected-file"):
            verify_archive(self.zip, files, receipt["manifest"])

    def test_pinned_source_text_is_not_mutated(self):
        before = offline_notices(PROJECT, self.revision)
        self.create()
        after = offline_notices(PROJECT, self.revision)
        self.assertEqual(before, after)


if __name__ == "__main__":
    unittest.main()
