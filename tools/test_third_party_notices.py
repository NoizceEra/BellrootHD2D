"""Audited third-party attribution sidecars are distributed, unknown AAC is not."""
import re
import html
import tempfile
import unittest
from pathlib import Path

from build_web import PROJECT, copy_static_release_assets


class ReleaseNoticesTests(unittest.TestCase):
    def test_actual_public_copy_and_stale_teaser_cleanup(self):
        with tempfile.TemporaryDirectory() as d:
            out = Path(d)
            for name in ('bellroot-trailer.mp4', 'Bellroot_Vertical_Teaser_01.mp4'):
                (out / name).write_bytes(b'old unsupported teaser fixture')
            copy_static_release_assets(out)
            for name in ('bellroot-trailer.mp4', 'Bellroot_Vertical_Teaser_01.mp4'):
                self.assertFalse((out / name).exists())
                self.assertTrue((PROJECT / 'web' / name).is_file())
            for name in ('Briarhand-Regular.ttf','Briarhand-Bold.ttf','OFL.txt'):
                self.assertEqual((out/name).read_bytes(),(PROJECT/'art/fonts'/name).read_bytes())
            self.assertEqual((out/'credits.html').read_bytes(), (PROJECT/'web/credits.html').read_bytes())
            self.assertEqual((out/'THIRD_PARTY_NOTICES.txt').read_bytes(),
                             (PROJECT/'web/THIRD_PARTY_NOTICES.txt').read_bytes())
            notice=(out/'THIRD_PARTY_NOTICES.txt').read_text(encoding='utf-8')
            ofl=(out/'OFL.txt').read_text(encoding='utf-8')
            self.assertIn(ofl, notice)
            self.assertIn('Copyright (c) 2014-present Godot Engine contributors', notice)
            self.assertIn('Permission is hereby granted, free of charge', notice)
            self.assertIn('Bellroot’s renamed adaptation of Averia Serif Libre by Dan Sayers', notice)
            self.assertIn('Complete license texts:', notice)
            page=(out/'credits.html').read_text(encoding='utf-8')
            self.assertIn('<meta charset="utf-8">', page)
            self.assertIn('white-space:pre-wrap', page)
            self.assertEqual(html.unescape(page.split('<pre id="notices">',1)[1].split('</pre>',1)[0]),notice)

    def test_credits_link_available_on_landing_and_loading_card(self):
        body=(PROJECT/'web/playtest.html').read_text(encoding='utf-8')
        links=re.findall(r'<a href="/credits\.html" target="_blank" rel="noopener noreferrer">Credits &amp; licenses</a>',body)
        self.assertEqual(len(links),2)
        self.assertIn(links[0],body.split('<canvas id="canvas"',1)[0])
        self.assertIn(links[0],body.split('<section id="status"',1)[1])


if __name__ == '__main__':
    unittest.main()
