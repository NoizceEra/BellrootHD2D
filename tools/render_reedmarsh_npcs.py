#!/usr/bin/env python3
"""Build Reedmarsh NPC sheets from approved concept portraits; no playable race integration.
The standing 3/4 pixel portrait is reused across the 8 directions with mirrored,
sway/bob/pose cues. This is an NPC-first animation pass, not a full turntable rig.
"""
from pathlib import Path
import math
from PIL import Image, ImageEnhance, ImageOps

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "art" / "reedmarsh"
OUT = ROOT / "art" / "heroes"
COLS, ROWS, CELL = 15, 8, 80

def outfit(im, kind, species):
    if kind == "work":
        return im
    base=im.convert("RGBA")
    px=base.load()
    for y in range(base.height):
        for x in range(base.width):
            r,g,b,a=px[x,y]
            if a<40: continue
            # Recolor cloth, leave olive skin and shell in place.
            is_cloth = (b>r*0.78 and g>r*0.66) if "hesh" in species else (r>g*1.08 and r>b*1.45)
            if is_cloth:
                if kind=="rain": px[x,y]=(int(r*.85),min(255,int(g*1.12)),min(255,int(b*1.35)),a)
                elif kind=="festival": px[x,y]=(min(255,int(r*1.12)),min(255,int(g*1.02)),min(255,int(b*.82)),a)
    return base

def frame(portrait, direction, col):
    canvas=Image.new("RGBA",(CELL,CELL))
    sprite=portrait.copy().convert("RGBA")
    # Different perspectives and natural motion without changing image proportions.
    if direction in (3,4,5,6):
        sprite=ImageOps.mirror(sprite)
    if direction in (2,6): sprite=sprite.resize((45,48),Image.Resampling.NEAREST)
    if direction in (4,0): sprite=sprite.resize((46,47),Image.Resampling.NEAREST)
    walk = 4<=col<=9
    hit = 10<=col<=13
    bob = (0,-1,0,1,-1,0)[col-4] if walk else 0
    if hit: sprite=sprite.rotate((col-10)*2-3,resample=Image.Resampling.NEAREST,expand=False)
    if col==14: sprite=ImageEnhance.Brightness(sprite).enhance(1.15)
    x=(CELL-sprite.width)//2+(1 if walk and col%2 else 0)
    y=75-sprite.height+bob
    canvas.alpha_composite(sprite,(x,y))
    return canvas

for species in ("orra","hesh"):
    original=Image.open(SRC / f"{species}_portrait.png").convert("RGBA")
    for variant in ("work","rain","festival"):
        source = SRC / f"{species}_{variant}_portrait.png"
        picture = Image.open(source).convert("RGBA") if source.is_file() else outfit(original,variant,species)
        sheet=Image.new("RGBA",(CELL*COLS,CELL*ROWS))
        for row in range(ROWS):
            for col in range(COLS):
                sheet.alpha_composite(frame(picture,row,col),(col*CELL,row*CELL))
        path=OUT / f"turtle_{species}_{variant}.png"
        sheet.save(path,optimize=True)
        print(path.name, path.stat().st_size)
