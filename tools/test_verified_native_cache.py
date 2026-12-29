import hashlib
from pathlib import Path
import struct
import tempfile
import unittest
from prepare_verified_native_cache import identical, remap_fields, resource_index
from verify_official_native_export import class_map, uid_map
from split_web_pack import write_pack, HEADER


def make_uid(rows):
    result = bytearray(struct.pack("<I", len(rows)))
    for uid, path in rows:
        result += struct.pack("<QI", uid, len(path)) + path
    return bytes(result)


def make_pack(path, rows):
    header = bytearray(HEADER)
    header[:4] = b"GDPC"
    struct.pack_into("<5I", header, 4, 3, 4, 7, 2, 2)
    body, index = bytearray(), []
    for name, data, tail in rows:
        index.append((name.encode() + b"\0", len(body), len(data), tail))
        body += data
    write_pack(path, header, body, index)
    return path.read_bytes()


class NativeCacheVerification(unittest.TestCase):
    def test_remap_filters_deps_and_preserves_variant(self):
        actual = remap_fields('[remap]\nimporter="texture"\ntype="CompressedTexture2D"\nuid="uid://abc"\npath.s3tc="res://.godot/imported/a.s3tc.ctex"\n[deps]\nuid="not-remap"')
        self.assertEqual(actual["uid"], "uid://abc")
        self.assertIn("path.s3tc", actual)
    def test_uid_order_is_semantically_equal(self):
        a = [(1, b"res://a"), (2, b"res://b")]
        self.assertEqual(uid_map(make_uid(a)), uid_map(make_uid(a[::-1])))
        self.assertNotEqual(uid_map(make_uid(a)), uid_map(make_uid([(3, b"res://a"), (2, b"res://b")])))
    def test_uid_rejects_duplicate_and_truncated(self):
        for malformed in (make_uid([(1,b"a"),(1,b"b")]), make_uid([(1,b"a"),(2,b"a")]), make_uid([(1,b"a")])[:-1], make_uid([(1,b"a")])+b"x"):
            with self.assertRaises(ValueError):
                uid_map(malformed)
    def test_class_order_only(self):
        self.assertEqual(class_map(b"[{one},{two}]"), class_map(b"[{two},{one}]"))
        self.assertNotEqual(class_map(b"[{one}]"), class_map(b"[{changed}]"))
    def test_file_bytes_not_mtime(self):
        with tempfile.TemporaryDirectory() as d:
            a,b=Path(d)/"a",Path(d)/"b"
            a.write_bytes(b"same"); b.write_bytes(b"same")
            self.assertTrue(identical(a,b)); b.write_bytes(b"diff")
            self.assertFalse(identical(a,b))
    def test_pack_md5_and_flags(self):
        body=b"asset"; tail=hashlib.md5(body).digest()+bytes(4)
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"a.pck"
            self.assertIn("ok", resource_index(make_pack(p, [("ok",body,tail)])))
            for bad in (bytes(20), hashlib.md5(body).digest()+b"\x01\x00\x00\x00"):
                with self.assertRaises(ValueError):resource_index(make_pack(p,[("ok",body,bad)]))
    def test_pack_rejects_traversal_duplicate(self):
        body=b"x";tail=hashlib.md5(body).digest()+bytes(4)
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"a.pck"
            for names in (["../bad"],["dupe","dupe"]):
                with self.assertRaises(ValueError): resource_index(make_pack(p,[(n,body,tail) for n in names]))

if __name__ == "__main__": unittest.main()
