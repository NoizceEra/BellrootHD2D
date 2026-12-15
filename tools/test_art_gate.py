#!/usr/bin/env python3
"""python -m unittest discover -s tools -p test_art_gate.py"""
import contextlib
import io
import tempfile
import unittest
from pathlib import Path

from PIL import Image, ImageDraw

import art_gate

CELL = 80
FUR, TRIM = (60, 120, 70, 255), (230, 200, 90, 255)


def sheet(dx=0, dy=0, height=40, fur=FUR, alpha=255, cell=CELL):
    """Two columns x eight directions of a simple two-colour figure."""
    image = Image.new("RGBA", (cell * 2, cell * 8), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    for row in range(8):
        for col in range(2):
            x, foot = col * cell + 30 + dx, row * cell + 70 + dy
            draw.rectangle((x, foot - height + 1, x + 19, foot), fill=fur[:3] + (alpha,))
            draw.rectangle((x + 4, foot - height + 1, x + 15, foot - height + 6), fill=TRIM[:3] + (alpha,))
    return image


class ArtGateTest(unittest.TestCase):
    def run_gate(self, candidate, shipped=None, extra=()):
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            (shipped or sheet()).save(tmp / "shipped.png")
            candidate.save(tmp / "candidate.png")
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                code = art_gate.main([str(tmp / "candidate.png"), "--against", str(tmp / "shipped.png"),
                                      "--out", str(tmp / "out"), *extra])
            sheets = list((tmp / "out").glob("*.png"))
            self.assertEqual(len(sheets), 1)
            with Image.open(sheets[0]) as contact:
                self.size = contact.size
            return code, out.getvalue()

    def rejects(self, candidate, reason):
        code, text = self.run_gate(candidate)
        self.assertEqual(code, 1, text)
        self.assertIn(reason, text)

    def test_identical_passes_with_native_size_sheet(self):
        code, text = self.run_gate(sheet())
        self.assertEqual(code, 0, text)
        self.assertGreaterEqual(self.size[0], CELL * 2)
        self.assertGreaterEqual(self.size[1], CELL * 8)

    def test_small_shade_change_passes(self):
        self.assertEqual(self.run_gate(sheet(fur=(66, 126, 74, 255)))[0], 0)

    def test_dimensions(self):
        self.rejects(sheet(cell=96), "dimensions")

    def test_soft_alpha(self):
        self.rejects(sheet(alpha=200), "alpha edges softened")

    def test_scale(self):
        self.rejects(sheet(height=50), "scale changed")

    def test_pivot(self):
        self.rejects(sheet(dy=-5), "feet/baseline")
        self.rejects(sheet(dx=6), "horizontal centre")

    def test_clipping(self):
        self.rejects(sheet(dy=9), "cell edge")

    def test_palette(self):
        self.rejects(sheet(fur=(180, 40, 160, 255)), "palette drift")

    def test_empty_frame(self):
        broken = sheet()
        broken.paste((0, 0, 0, 0), (0, 0, CELL, CELL))
        self.rejects(broken, "now empty")

    def test_cell_detection(self):
        self.assertEqual(art_gate.cell_size(Image.new("RGBA", (1440, 768))), 96)
        self.assertEqual(art_gate.cell_size(Image.new("RGBA", (64, 64))), 0)

    def test_shipped_sheet_from_git_passes_against_itself(self):
        with tempfile.TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()) as out:
            code = art_gate.main([str(art_gate.ROOT / "art" / "enemies" / "imp.png"), "--out", tmp])
        self.assertEqual(code, 0, out.getvalue())


if __name__ == "__main__":
    unittest.main()
