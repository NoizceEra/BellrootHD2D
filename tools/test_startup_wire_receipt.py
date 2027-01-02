import hashlib
import json
import tempfile
import unittest
from pathlib import Path
from startup_wire_receipt import verify, ROLES

ORIGIN='https://www.example.invalid'
COMMIT='a'*40


class ReceiptTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.dir=Path(self.tmp.name)
        self.pins={}
        (self.dir/'release.json').write_text(json.dumps({'commit': COMMIT}))
        for role in ROLES:
            d=b'valid artifact '+role.encode()
            self.pins[role]=hashlib.sha256(d).hexdigest()
            (self.dir/f'{role}.wire-decoded').write_bytes(d)
            (self.dir/f'{role}.headers').write_text('HTTP/1.1 200 OK\n\nHTTP/2 200\nContent-Encoding: br\nContent-Length: 10\n\n')
            self.metadata(role)

    def tearDown(self): self.tmp.cleanup()

    def metadata(self, role=ROLES[0], **overrides):
        d={'http_code':200,'num_redirects':0,'url_effective':ORIGIN+'/'+role,'size_download':10,'exitcode':0}
        d.update(overrides)
        (self.dir/f'{role}.curl.json').write_text(json.dumps(d))

    def check(self, limit=20): return verify(self.dir,ORIGIN,COMMIT,self.pins,limit)

    def change_headers(self, text): (self.dir/'index.pck.headers').write_text(text)

    def test_exact_budget_and_lower_bound(self):
        r=self.check(); self.assertEqual(r['wire_body_bytes'],20);self.assertTrue(r['within_budget'])
        self.assertEqual(self.check(19)['bytes_over_budget'],1)

    def test_no_content_length_chunked(self):
        self.change_headers('HTTP/2 200\nContent-Encoding: br\n\n');self.assertTrue(self.check()['within_budget'])

    def test_corrupt_artifact(self):
        (self.dir/'index.pck.wire-decoded').write_bytes(b'changed')
        with self.assertRaisesRegex(ValueError,'SHA256'):self.check()

    def test_wrong_commit(self):
        (self.dir/'release.json').write_text(json.dumps({'commit':'b'*40}))
        with self.assertRaisesRegex(ValueError,'commit differs'):self.check()

    def test_wrong_encoding(self):
        self.change_headers('HTTP/2 200\nContent-Encoding: gzip\n\n')
        with self.assertRaisesRegex(ValueError,'Brotli'):self.check()

    def test_proxy_not_used_as_origin(self):
        self.change_headers('HTTP/1.1 200 OK\nContent-Encoding: br\n\nHTTP/2 206\nContent-Encoding: br\n\n')
        with self.assertRaisesRegex(ValueError,'final HTTP'):self.check()

    def test_redirect(self):
        self.metadata(num_redirects=1,url_effective=ORIGIN+'/other')
        with self.assertRaisesRegex(ValueError,'redirect'):self.check()

    def test_wrong_length(self):
        self.metadata(size_download=11)
        with self.assertRaisesRegex(ValueError,'Length'):self.check()

    def test_invalid_measured_byte_count(self):
        for n in (False,0,-1,1.5,'10'):
            with self.subTest(n=n):
                self.metadata(size_download=n)
                with self.assertRaises(ValueError):self.check()

    def test_duplicate_encoding(self):
        self.change_headers('HTTP/2 200\nContent-Encoding: br\nContent-Encoding: br\n\n')
        with self.assertRaisesRegex(ValueError,'ambiguous'):self.check()

    def test_partial_range(self):
        self.change_headers('HTTP/2 200\nContent-Encoding: br\nContent-Range: bytes 0-9/20\n\n')
        with self.assertRaisesRegex(ValueError,'partial'):self.check()

    def test_failed_curl(self):
        self.metadata(exitcode=18)
        with self.assertRaisesRegex(ValueError,'failed'):self.check()

    def test_missing_role_pin(self):
        self.pins.pop('index.wasm')
        with self.assertRaisesRegex(ValueError,'both exact'):self.check()

if __name__=='__main__':unittest.main()
