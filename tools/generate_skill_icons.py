"""Maintain the legacy procedural fallback without overwriting approved V2 art.
All 220 active owner-approved skill textures are source-backed and protected.
"""

from pathlib import Path
import hashlib, json, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
rows = json.loads((ROOT / "tools/skill_icon_catalog.json").read_text(encoding="utf-8"))
illustrated_manifest = json.loads((ROOT / "tools/illustrated_skill_icon_manifest.json").read_text(encoding="utf-8"))
active_manifest = json.loads((ROOT / "tools/icon_v2_active_manifest.json").read_text(encoding="utf-8"))
ILLUSTRATED = {(e["calling"], int(e["skill_id"])) for e in illustrated_manifest["icons"]}
ILLUSTRATED |= {(e["calling"], int(e["skill_id"])) for e in active_manifest["icons"]}
OUT = ROOT / "art/storybook"
PALETTE = {
    "bellstaff": ((67, 83, 71), (239, 212, 136), (186, 230, 174)),
    "bow": ((45, 79, 59), (213, 202, 127), (139, 207, 141)),
    "blades": ((57, 59, 91), (243, 204, 125), (172, 194, 247)),
    "hammer": ((89, 64, 46), (251, 190, 113), (224, 180, 135)),
    "windhook": ((44, 77, 88), (217, 210, 155), (163, 226, 233)),
}
ENERGY = {
    "holy": (251, 229, 165), "wind": (164, 238, 192),
    "lightning": (252, 227, 111), "steel": (210, 219, 232),
    "ice": (171, 224, 247), "earth": (185, 216, 137),
    "fire": (255, 148, 87), "none": (199, 188, 247),
}
font = ImageFont.truetype(str(ROOT / "art/fonts/Briarhand-Bold.ttf"), 11)
count = 0
for row in rows:
    cls, idx, kind = row["cls"], int(row["id"]), row["kind"]
    if (cls, idx) in ILLUSTRATED:
        target = OUT / f"icon_skill_{cls}_{idx}.png"
        if not target.is_file():
            raise RuntimeError(f"Illustrated skill art is missing, not regenerating: {target}")
        continue
    name = str(row["name"])
    seed = int.from_bytes(hashlib.sha256(f"{cls}:{idx}:{name}".encode()).digest()[:8], "big")
    wood, gold, leaf = PALETTE[cls]
    element = ENERGY.get(row["element"], ENERGY["none"])
    image = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(image)
    # The handmade parchment tile remains legible even when scaled to 40px.
    d.rounded_rectangle((1, 1, 62, 62), radius=9, fill=(*wood, 255), outline=(*gold, 255), width=2)
    d.rounded_rectangle((5, 5, 58, 58), radius=7, fill=(*[min(255,int(x*.78)) for x in wood], 255),
                        outline=(*leaf, 195), width=1)
    cx, cy = 32, 31
    d.ellipse((10, 9, 54, 53), fill=(*element, 45), outline=(*element, 160), width=2)
    # Unique botanical halo arrangement derived from the ability's name.
    phase = ((seed >> 8) % 360) * math.pi / 180
    for n in range(8):
        ang = phase + n * math.tau / 8
        if (seed >> (n + 17)) & 1:
            x = int(cx + math.cos(ang) * 24)
            y = int(cy + math.sin(ang) * 22)
            d.line((int(cx + math.cos(ang) * 18), int(cy + math.sin(ang) * 16), x, y),
                   fill=(*leaf, 185), width=1)
            d.ellipse((x-1,y-1,x+1,y+1), fill=(*gold, 245))
    src = ROOT / "art/icons" / f"k_{'arrow' if row['style'] == 'arrow' and kind in ('bolt','chain') else kind}.png"
    if not src.exists():
        raise RuntimeError(f"Missing source gameplay icon {src}")
    glyph = Image.open(src).convert("RGBA")
    glyph.thumbnail((34, 34), resample=Image.Resampling.NEAREST)
    # Tint the glyph softly with the calling identity while retaining its alpha.
    place = ((64 - glyph.width)//2, 11)
    outline = Image.new("RGBA", glyph.size, (26, 27, 23, 0))
    outline.putalpha(glyph.getchannel("A").filter(ImageFilter.MaxFilter(5)).point(lambda n: int(n * 0.85)))
    image.alpha_composite(outline, place)
    glow = Image.new("RGBA", glyph.size, (*gold, 255))
    glow.putalpha(glyph.getchannel("A"))
    image.alpha_composite(glow, place)
    d = ImageDraw.Draw(image)
    # A unique upper-right rune and 1..4 wax-seal marks.
    rune_x, rune_y = 49, 14
    if seed % 4 == 0:
        d.polygon([(rune_x,rune_y-5),(rune_x+5,rune_y),(rune_x,rune_y+5),(rune_x-5,rune_y)],
                  fill=(*leaf,240), outline=(*gold,255))
    elif seed % 4 == 1:
        d.arc((rune_x-5,rune_y-5,rune_x+5,rune_y+5), 35, 325, fill=(*gold,255), width=2)
    elif seed % 4 == 2:
        d.line((rune_x-4,rune_y+4,rune_x,rune_y-5,rune_x+4,rune_y+4), fill=(*leaf,245), width=2)
    else:
        d.ellipse((rune_x-4,rune_y-4,rune_x+4,rune_y+4), outline=(*gold,255), width=2)
        d.line((rune_x-4,rune_y,rune_x+4,rune_y),fill=(*leaf,245))
    for j in range(1 + (seed % 4)):
        d.ellipse((8 + j*5, 53, 10 + j*5, 55), fill=(*leaf, 255))
    # Small legend gives stable visual differentiation across 44 skills/calling.
    label = f"{idx+1:02d}"
    bounds = d.textbbox((0,0),label,font=font)
    d.text((53 - (bounds[2]-bounds[0]), 49),label,font=font, fill=(*gold,255),stroke_width=0)
    image.save(OUT / f"icon_skill_{cls}_{idx}.png", optimize=True)
    count += 1

# A transparent-grid contact sheet of sample icon identities, grouped by calling.
samples = [r for r in rows if int(r["id"]) in (0, 1, 2, 3, 8, 12, 19, 25, 30, 43)]
sheet = Image.new("RGB", (10 * 80, 5 * 96 + 28), (233, 220, 187))
d = ImageDraw.Draw(sheet)
for i, cls in enumerate(PALETTE):
    d.text((10, i*96+3),cls,font=ImageFont.truetype(str(ROOT/"art/fonts/Briarhand-Bold.ttf"),13),fill=(55,42,28))
    entries = [r for r in samples if r["cls"]==cls]
    for j, r in enumerate(entries):
        art=Image.open(OUT/f"icon_skill_{cls}_{r['id']}.png").convert("RGBA")
        sheet.paste(art,(j*80+8,i*96+23),art)
sheet.save(ROOT/"docs/images/skill_identity_220_preview.png")
print(f"SKILL_ART_GENERATION_PASS: {count} fallback procedural glyphs, {len(ILLUSTRATED)} illustrated skill paths preserved; 1 atlas preview")
