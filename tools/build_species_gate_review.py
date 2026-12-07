#!/usr/bin/env python3
"""Game-native species art review; samples original 80px cells, not concept art.
Writes art/reviews/species_gate.png with frogs, turtles, and owls side-by-side.
"""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art" / "reviews"
OUT.mkdir(parents=True, exist_ok=True)
NAMES = (
    ("PLAYABLE BASELINE", "bellstaff"),
    ("ESTABLISHED TURTLE", "turtle_orra_work"),
    ("TURTLE R1 / BRACKEN", "turtle_bracken"),
    ("TURTLE R1 / TALLA", "turtle_talla"),
    ("OWL R2 / ARCHIVIST", "owl_archivist"),
    ("OWL R2 / WAYFINDER", "owl_wayfinder"),
)
VIEWS = (("FRONT", 0), ("SIDE", 2), ("BACK", 4), ("OTHER", 6))
SCALE = 3
PW, PH = 270, 305
board = Image.new("RGB", (PW * 4, PH * len(NAMES)), (33, 25, 23))
pen = ImageDraw.Draw(board)
for row, (title, name) in enumerate(NAMES):
    png = ROOT / "art" / "heroes" / f"{name}.png"
    sheet = Image.open(png).convert("RGBA")
    assert sheet.size == (1200, 640), f"Bad sprite layout: {png}"
    for column, (direction, d) in enumerate(VIEWS):
        tile = sheet.crop((0, (7 - d) * 80, 80, (8 - d) * 80))
        assert tile.getchannel("A").getbbox(), f"Blank {name} {direction}"
        x, y = PW * column, PH * row
        pen.rounded_rectangle((x + 6, y + 6, x + PW - 7, y + PH - 7), radius=10, fill=(64, 49, 40), outline=(145, 115, 74), width=2)
        large = tile.resize((240, 240), Image.Resampling.NEAREST)
        board.paste(large, (x + 14, y + 32), large)
        pen.text((x + 14, y + 14), title, fill=(244, 218, 172))
        pen.text((x + 14, y + 280), direction + " / NATIVE 80PX", fill=(214, 187, 150))
output = OUT / "species_gate.png"
board.save(output, optimize=True)
print("SPECIES_REVIEW_PASS: 6 genuine game sheets x 4 actual directions", output)
