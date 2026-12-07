#!/usr/bin/env python3
"""Post-process the four R1 species sheets: 48px portraits, 4-view turnarounds, and a review board."""
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
HERO = ROOT / "art/heroes"; OUT = ROOT / "art/species"; OUT.mkdir(exist_ok=True)
CAST = (("fox", "rowan"), ("mouse", "tuck"), ("salamander", "marl"), ("beetle", "brindle"))
board = Image.new("RGB", (4 * 340, 2 * 332), (42, 32, 30)); pen = ImageDraw.Draw(board)
for col, (species, who) in enumerate(CAST):
    sheet = Image.open(HERO / f"{species}_{who}.png").convert("RGBA")
    assert sheet.size == (1200, 640), who
    face = sheet.crop((0, 560, 80, 640)); b = face.getchannel("A").getbbox(); assert b, who
    crop = face.crop(b); k = min(44 / crop.width, 44 / crop.height)
    crop = crop.resize((round(crop.width * k), round(crop.height * k)), Image.Resampling.NEAREST)
    portrait = Image.new("RGBA", (48, 48)); portrait.alpha_composite(crop, ((48 - crop.width) // 2, 47 - crop.height))
    portrait.save(OUT / f"{species}_{who}_portrait.png")
    strip = Image.new("RGBA", (320, 80))
    for i, d in enumerate((0, 2, 4, 6)):
        strip.alpha_composite(sheet.crop((0, (7 - d) * 80, 80, (8 - d) * 80)), (i * 80, 0))
    strip.save(OUT / f"{species}_{who}_turnaround.png")
    for row, (d, label) in enumerate(((0, "FRONT"), (2, "SIDE"))):
        frame = sheet.crop((0, (7 - d) * 80, 80, (8 - d) * 80)).resize((320, 320), Image.Resampling.NEAREST)
        x = col * 340; y = row * 332
        pen.rounded_rectangle((x + 3, y + 3, x + 336, y + 329), radius=12, fill=(62, 51, 44), outline=(170, 133, 79), width=2)
        board.paste(frame, (x + 12, y + 7), frame)
        pen.text((x + 15, y + 310), f"{species.upper()} {who.upper()} / {label}", fill=(255, 230, 183))
board.save(OUT / "species_r1_review.png")
print("SPECIES_R1_REVIEW_PASS: four 48px portraits, four turnarounds, one review board")
