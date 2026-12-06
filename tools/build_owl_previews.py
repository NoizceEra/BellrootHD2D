#!/usr/bin/env python3
"""Build 48px owl portraits and a large art review contact sheet from our 3D renders."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art" / "heroes"
DEST = ROOT / "art" / "owls"
DEST.mkdir(parents=True, exist_ok=True)

rows = []
for ident in ("archivist", "wayfinder"):
    sprite = Image.open(SOURCE / f"owl_{ident}.png").convert("RGBA")
    assert sprite.size == (1200, 640)
    front = sprite.crop((0, 560, 80, 640))
    bb = front.getchannel("A").getbbox()
    assert bb is not None, ident
    cut = front.crop(bb)
    scale = min(44 / cut.width, 44 / cut.height)
    cut = cut.resize((round(cut.width*scale), round(cut.height*scale)), Image.Resampling.NEAREST)
    portrait = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    portrait.alpha_composite(cut, ((48-cut.width)//2, 47-cut.height))
    portrait.save(DEST / f"owl_{ident}_portrait.png", optimize=True)
    for facing, direction in (("FRONT", 0), ("RIGHT", 2), ("BACK", 4), ("LEFT", 6)):
        tile = sprite.crop((0, (7-direction)*80, 80, (8-direction)*80))
        rows.append((ident, facing, tile))

scale = 4
cw, ch = 350, 370
sheet = Image.new("RGB", (4*cw, 2*ch), (39, 31, 31))
draw = ImageDraw.Draw(sheet)
for row in range(2):
    name = ("archivist", "wayfinder")[row]
    for col in range(4):
        ident, facing, tile = rows[row*4+col]
        x, y = col*cw, row*ch
        draw.rounded_rectangle((x+6, y+8, x+cw-8, y+ch-8), radius=14, fill=(62, 49, 43), outline=(163, 130, 89), width=3)
        # Opaque board color is for the review image only; actual PNGs have alpha.
        tile = tile.resize((80*scale, 80*scale), Image.Resampling.NEAREST)
        sheet.paste(tile, (x+15, y+12), tile)
        draw.text((x+17, y+335), f"{ident.upper()}  /  {facing}", fill=(248, 226, 178))
sheet.save(DEST / "owl_species_review.png", optimize=True)
print("OWL_PORTRAITS_AND_CONTACT_SHEET_OK")
