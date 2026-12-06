#!/usr/bin/env python3
"""Deterministic, pixel-aligned Bellroot storybook icon and button refresh.

First run stores original icon art in art/storybook/source_icons. Subsequent
runs always render from immutable source so the process cannot double-apply.
Uses Pillow only; all exported files keep their original dimensions.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter
import hashlib
ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "art" / "storybook"
SOURCE = ART / "source_icons"
SOURCE.mkdir(parents=True, exist_ok=True)

GOLD = (194, 149, 74, 230)
DARK = (33, 53, 43, 210)
INK = (37, 49, 43, 255)
CREAM = (247, 225, 183, 255)

def soft_icon(original, nav=False):
    base = original.convert("RGBA")
    if base.size != (32, 32):
        raise ValueError(f"Unexpected icon size {base.size}")
    # Faint die-cut backing preserves the core artwork against busy scenery.
    under = Image.new("RGBA", (32, 32))
    brush = ImageDraw.Draw(under)
    brush.rounded_rectangle((1, 1, 30, 30), radius=7, fill=(29, 48, 40, 102), outline=(166, 133, 75, 150), width=1)
    brush.line([(5, 3), (25, 3)], fill=(235, 202, 131, 90), width=1)
    brush.line([(5, 28), (25, 28)], fill=(12, 28, 23, 115), width=1)
    if nav:
        brush.line([(4, 16), (4, 10), (10, 4)], fill=(203, 176, 107, 120), width=1)
        brush.line([(28, 16), (28, 22), (22, 28)], fill=(203, 176, 107, 120), width=1)
    else:
        for x,y in ((5, 5), (26,5), (5,26),(26,26)):
            brush.point((x,y), fill=(237, 196, 110, 190))
    # Tight ambient shadow under the recognizable original art.
    alpha = base.getchannel("A")
    edge = Image.new("RGBA", base.size, INK)
    edge.putalpha(alpha.filter(ImageFilter.MaxFilter(3)).point(lambda a: min(190, a//2)))
    under.alpha_composite(edge)
    under.alpha_composite(base)
    return under

def button(state):
    im = Image.new("RGBA", (56,56))
    draw = ImageDraw.Draw(im)
    pressed = state == "pressed"
    off = state == "off"
    hover = state == "hover"
    outer = (109,79,42,255) if not off else (80,79,65,245)
    inner = (214,184,124,255) if hover else (174,142,91,255)
    if pressed: inner=(132,104,64,255)
    if off: inner=(126,123,104,245)
    draw.rounded_rectangle((0,0,55,55),radius=12,fill=(25,39,32,240),outline=(27,38,28,255),width=2)
    draw.rounded_rectangle((2,2,53,53),radius=11,fill=outer,outline=(225,182,95,245) if not off else (108,108,100,200),width=2)
    draw.rounded_rectangle((6,6,49,49),radius=9,fill=inner,outline=(72,68,41,230),width=2)
    draw.rounded_rectangle((10,10,45,45),radius=6,fill=(231,210,164,230) if hover else ((174,150,107,236) if not pressed else (120,104,78,241)))
    # Hand-carved woodgrain in margins, keep nine-patch center legible.
    for y in (13,17,37,41):
        draw.line((13,y,21,y), fill=(61,75,55,48) if not pressed else (37,57,44,76),width=1)
        draw.line((35,y,42,y), fill=(61,75,55,48),width=1)
    for x,y in ((8,8),(47,8),(8,47),(47,47)):
        draw.ellipse((x-2,y-2,x+2,y+2),fill=(79,73,46,255),outline=(236,205,136,230),width=1)
    draw.arc((10,10,45,45),180,350,fill=(249,232,185,115) if not pressed else (20,35,24,90),width=2)
    if pressed:
        draw.rounded_rectangle((12,12,43,43),radius=5,outline=(56,65,50,170),width=1)
    if off:
        shade = Image.new("RGBA",(56,56),(42,49,44,75))
        im=Image.alpha_composite(im,shade)
    return im

icon_paths = sorted([p for p in ART.glob("*.png") if p.name.startswith(("icon_","nav_")) and p.name != "nav_sprig.png"])
for file in icon_paths:
    source=SOURCE/file.name
    if not source.exists():
        source.write_bytes(file.read_bytes())
    original=Image.open(source)
    image=soft_icon(original,file.name.startswith("nav_"))
    image.save(file,optimize=True)

for state,filename in (( "normal","button.png"),("hover","button_hover.png"),("pressed","button_pressed.png"),("off","button_off.png")):
    output=ART/filename
    original=SOURCE/filename
    if not original.exists():
        original.write_bytes(output.read_bytes())
    button(state).save(output,optimize=True)

def story_marker(kind):
    im=Image.new("RGBA",(32,32))
    d=ImageDraw.Draw(im)
    palette={"lore":(145,115,217),"care":(116,196,144),"quest":(229,183,101),"danger":(234,106,89)}
    r,g,b=palette[kind]
    d.ellipse((2,2,29,29),fill=(24,45,38,210),outline=(r,g,b,240),width=2)
    d.arc((5,5,26,26),195,340,fill=(248,222,159,230),width=2)
    if kind=="lore":
        d.rectangle((10,9,21,23),fill=(238,216,174),outline=(79,60,56),width=1)
        d.line((12,13,19,13), fill=(78,84,95),width=1)
        d.line((12,17,19,17), fill=(78,84,95),width=1)
        d.line((12,21,17,21), fill=(78,84,95),width=1)
    elif kind=="care":
        d.line([(16,23),(16,9)],fill=CREAM,width=3)
        d.line([(9,16),(23,16)],fill=CREAM,width=3)
        d.ellipse((12,12,19,19),outline=(43,91,65),width=1)
    elif kind=="quest":
        d.polygon([(16,7),(21,14),(16,21),(11,14)],fill=(246,216,142),outline=(84,73,52))
        d.ellipse((14,24,18,28),fill=CREAM)
    else:
        d.polygon([(16,7),(27,23),(5,23)],fill=(230,151,110),outline=(79,47,42))
        d.line((16,12,16,18),fill=(66,37,37),width=2)
        d.point((16,21),fill=(66,37,37))
    return im

for kind in ("lore","care","quest","danger"):
    story_marker(kind).save(ART/f"marker_{kind}.png",optimize=True)

print(f"REFRESH_PASS: {len(icon_paths)} icon/nav files, four button states, four marker symbols")
