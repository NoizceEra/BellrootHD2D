#!/usr/bin/env python3
"""Review Bellroot owl R2 against the shipped owl v1 files, without modifying originals.

Uses the immutable v1 Git commit as baseline; produces art/owls/owl_r2_before_after.png.
"""
from pathlib import Path
from io import BytesIO
import subprocess
from PIL import Image, ImageDraw, ImageChops

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "art/owls"
BASELINE = "f11d1c3"
CHARACTERS = ("archivist", "wayfinder")
DIRECTIONS = (0, 2, 4, 6)
SCALE = 3
TILE = 80 * SCALE
GAP = 12
HEADER = 42
CELL_W = 4 * TILE + 2 * GAP
CELL_H = TILE + HEADER + GAP

canvas = Image.new("RGB", (CELL_W*2, CELL_H*2), (40, 30, 27))
pen = ImageDraw.Draw(canvas)
for row, character in enumerate(CHARACTERS):
    base_bytes = subprocess.check_output(
        ["git", "-C", str(ROOT), "show", f"{BASELINE}:art/heroes/owl_{character}.png"]
    )
    before = Image.open(BytesIO(base_bytes)).convert("RGBA")
    after = Image.open(ROOT / f"art/heroes/owl_{character}.png").convert("RGBA")
    assert before.size == after.size == (1200, 640)
    for col, (name, image) in enumerate((("BEFORE  v1", before), ("REFINED  R2", after))):
        x0 = col*CELL_W
        y0 = row*CELL_H
        pen.rounded_rectangle((x0+4, y0+4, x0+CELL_W-5, y0+CELL_H-5), radius=10,
                              fill=(67, 52, 43), outline=(155, 121, 83), width=2)
        pen.text((x0+20, y0+15), f"{character.upper()}  /  {name}", fill=(255, 231, 191))
        for ix, d in enumerate(DIRECTIONS):
            sprite = image.crop((0, (7-d)*80, 80, (8-d)*80))
            zoom = sprite.resize((TILE, TILE), Image.Resampling.NEAREST)
            xp = x0 + 7 + ix*TILE
            yp = y0 + HEADER
            canvas.paste(zoom, (xp, yp), zoom)
    # Require a meaningful source pixel change in the new work outfit.
    diff = ImageChops.difference(before.convert("RGB"), after.convert("RGB"))
    assert diff.getbbox(), f"No art change detected for {character}"
canvas.save(OUT / "owl_r2_before_after.png", optimize=True)
print("OWL_R2_BEFORE_AFTER_PASS:", OUT / "owl_r2_before_after.png")
