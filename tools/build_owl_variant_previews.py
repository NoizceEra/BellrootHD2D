#!/usr/bin/env python3
"""NPC wardrobe variants: portraits and enlarged art-review contact sheet."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art/heroes"
OUT = ROOT / "art/owls"
NAMES = ("archivist", "wayfinder")
OUTFITS = ("work", "rain", "festival")
W, H = 280, 330
board = Image.new("RGB", (W * 3, H * 2), (38, 31, 29))
paint = ImageDraw.Draw(board)
for row, name in enumerate(NAMES):
    for col, outfit in enumerate(OUTFITS):
        src_name = f"owl_{name}" + ("" if outfit == "work" else "_" + outfit)
        source = Image.open(SRC / (src_name + ".png")).convert("RGBA")
        frame = source.crop((0, 7 * 80, 80, 8 * 80))
        bb = frame.getchannel("A").getbbox()
        assert bb, src_name
        cropped = frame.crop(bb)
        ratio = min(44 / cropped.width, 44 / cropped.height)
        small = cropped.resize((round(cropped.width * ratio), round(cropped.height * ratio)), Image.Resampling.NEAREST)
        portrait = Image.new("RGBA", (48, 48))
        portrait.alpha_composite(small, ((48-small.width)//2, 47-small.height))
        suffix = "" if outfit == "work" else "_" + outfit
        portrait.save(OUT / f"owl_{name}{suffix}_portrait.png", optimize=True)
        large = frame.resize((80 * 3, 80 * 3), Image.Resampling.NEAREST)
        x, y = col*W, row*H
        paint.rounded_rectangle((x+6, y+7, x+W-8, y+H-7), radius=13, fill=(63, 49, 42), outline=(165, 133, 87), width=2)
        board.paste(large, (x+19, y+18), large)
        paint.text((x+20, y+280), f"{name.upper()}  /  {outfit.upper()}", fill=(249, 227, 186))
board.save(OUT / "owl_wardrobe_review.png", optimize=True)
print("OWL_VARIANTS_PORTRAITS_PASS: 2 species art roles x 3 outfits")
