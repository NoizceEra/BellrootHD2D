#!/usr/bin/env python3
"""Review R2.1 walking motion from actual 80x80 Bellroot Blender sprite cells.

No image generation; samples columns 4..9 of the authentic hero sheets and magnifies
with nearest-neighbor for human review.
"""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/heroes"
DEST = ROOT / "art/owls/owl_r21_walk_review.gif"
SCALE = 4
CELL = 80
FRAMES = []
for col in range(4, 10):
    frame = Image.new("RGBA", (CELL*SCALE*2, CELL*SCALE + 45), (43, 34, 29, 255))
    ink = ImageDraw.Draw(frame)
    for i, name in enumerate(("archivist", "wayfinder")):
        sheet = Image.open(SOURCE / f"owl_{name}.png").convert("RGBA")
        assert sheet.size == (1200, 640)
        cropped = sheet.crop((col*CELL, 7*CELL, (col+1)*CELL, 8*CELL))
        scale = cropped.resize((CELL*SCALE, CELL*SCALE), Image.Resampling.NEAREST)
        frame.alpha_composite(scale, (i*CELL*SCALE, 16))
        ink.text((i*CELL*SCALE+10, 5), name.upper(), fill=(250, 226, 180, 255))
    ink.text((10, CELL*SCALE+17), "BELLROOT  /  TRUE RIGGED OWL WALK   80PX SOURCE", fill=(250, 226, 180, 255))
    FRAMES.append(frame.convert("P", palette=Image.Palette.ADAPTIVE))
FRAMES[0].save(DEST, save_all=True, append_images=FRAMES[1:], duration=150,
               loop=0, disposal=2, optimize=False)
print("OWL_R21_WALK_REVIEW_PASS:", DEST)
