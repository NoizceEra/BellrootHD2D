"""Generate Boughwarden armor and bellstaff pixel layers from existing Bellroot art.
Use C:\\Python314\\python.exe tools/make_boughwarden.py (requires Pillow).
This first visual variant recolors the existing rigged layers; bespoke sculpted geometry
is a later art milestone. Output preserves sheet dimensions and depth maps.
"""
from pathlib import Path
from PIL import Image
import colorsys
import shutil

ROOT = Path(__file__).resolve().parents[1]
LAYERS = ROOT / "art" / "layers"
ICONS = ROOT / "art" / "icons"
POSES = ("cast", "melee", "heavy", "shoot")

def tint(src: Path, dst: Path, mode: str) -> None:
    original = Image.open(src).convert("RGBA")
    pixels = original.load()
    for y in range(original.height):
        for x in range(original.width):
            r,g,b,a = pixels[x,y]
            if a == 0:
                continue
            if mode == "armour":
                # Turn the mostly leather-brown costume into bark and living leaf.
                h,s,v = colorsys.rgb_to_hsv(r/255,g/255,b/255)
                if v < .18:
                    continue
                if .03 < h < .20 and s > .18:
                    h = .25 if v > .55 else .11
                    s = min(.85, max(.38,s*1.1))
                    v = min(1, v*.98)
                    r,g,b = (round(c*255) for c in colorsys.hsv_to_rgb(h,s,v))
            elif mode == "helm":
                h,s,v = colorsys.rgb_to_hsv(r/255,g/255,b/255)
                if v < .16:
                    continue
                # All colored helmet panels, including the old pink crest,
                # become acorn-brown with a green leaf accent.
                if .23 < h < .48 and s > .26:
                    h,s = .29, max(.50,s)
                else:
                    h,s = .085, max(.52,s*.80)
                    v = min(1.0, v*.88)
                r,g,b = (round(c*255) for c in colorsys.hsv_to_rgb(h,min(s,.90),v))
            elif mode == "staff":
                h,s,v = colorsys.rgb_to_hsv(r/255,g/255,b/255)
                if v < .18:
                    continue
                if .5 < h < .82 and s > .25:
                    h = .12
                    s = min(.98,max(.6,s))
                    r,g,b = (round(c*255) for c in colorsys.hsv_to_rgb(h,s,v))
                elif .03 < h < .20 and s > .3:
                    h = .10
                    r,g,b = (round(c*255) for c in colorsys.hsv_to_rgb(h,s,v))
            pixels[x,y] = (r,g,b,a)
    dst.parent.mkdir(parents=True,exist_ok=True)
    original.save(dst,optimize=True)
    print(f"rendered {dst.relative_to(ROOT)} {original.size}")

for pose in POSES:
    for base,target,mode in (("leather1","boughwarden","armour"),("helm","boughcap","helm")):
        source = LAYERS / f"{pose}_{base}.png"
        tint(source,LAYERS/f"{pose}_{target}.png",mode)
        shutil.copy2(LAYERS/f"{pose}_{base}_d.png", LAYERS/f"{pose}_{target}_d.png")

tint(LAYERS/"cast_staff1.png",LAYERS/"cast_staff4.png","staff")
shutil.copy2(LAYERS/"cast_staff1_d.png",LAYERS/"cast_staff4_d.png")
tint(ICONS/"leather1.png",ICONS/"boughwarden.png","armour")
tint(ICONS/"staff1.png",ICONS/"boughstaff.png","staff")

# Purpose-drawn silhouettes fill the inventory slots, unlike the rig-layer previews.
from PIL import ImageDraw

def icon_staff():
    im = Image.new("RGBA", (64, 64))
    d = ImageDraw.Draw(im)
    stem = [(17, 58), (21, 47), (28, 35), (33, 25), (36, 15)]
    d.line(stem, fill="#221820", width=10, joint="curve")
    d.line(stem, fill="#78502f", width=7, joint="curve")
    d.line(stem, fill="#bb8446", width=3, joint="curve")
    d.polygon([(33, 27),(41, 14),(54, 10),(48, 24),(38, 30)], fill="#243325")
    d.polygon([(34, 25),(41, 15),(52, 12),(46, 23),(38, 28)], fill="#65a447")
    d.line([(42,17),(44,23)], fill="#b7db68", width=2)
    d.polygon([(26, 19),(22, 8),(31, 12),(37, 25)], fill="#273823")
    d.polygon([(26, 17),(25, 11),(31, 15),(34, 21)], fill="#91bb53")
    d.ellipse((27, 3, 49, 25), fill="#211823")
    d.ellipse((30, 6, 46, 22), fill="#c57d25")
    d.ellipse((33, 7, 44, 18), fill="#ffa43b")
    d.ellipse((35, 9, 40, 14), fill="#fff0a4")
    d.line([(42,27),(49,35)],fill="#302020",width=3)
    d.ellipse((44, 32, 56, 44),fill="#231821")
    d.polygon([(46,35),(54,35),(55,40),(45,40)],fill="#e8b449")
    d.line([(44,40),(56,40)],fill="#ffffa5",width=2)
    im.save(ICONS/"boughstaff.png", optimize=True)

def icon_armor():
    im=Image.new("RGBA",(64,64))
    d=ImageDraw.Draw(im)
    d.polygon([(19,9),(27,6),(37,6),(45,9),(54,21),(55,50),(42,58),(22,58),(9,50),(10,21)],fill="#251c24")
    d.polygon([(21,12),(28,9),(36,9),(44,12),(49,23),(49,47),(40,54),(24,54),(15,47),(15,23)],fill="#78502f")
    d.polygon([(24,15),(30,14),(34,14),(41,15),(45,45),(39,52),(25,52),(19,45)],fill="#9d683b")
    d.polygon([(10,22),(3,28),(9,41),(21,36),(26,24),(17,15)],fill="#202221")
    d.polygon([(12,22),(6,28),(10,37),(20,33),(23,24),(17,19)],fill="#49733b")
    d.polygon([(54,22),(61,28),(55,41),(43,36),(38,24),(47,15)],fill="#202221")
    d.polygon([(52,22),(58,28),(54,37),(44,33),(41,24),(47,19)],fill="#679a40")
    d.line([(14,26),(19,23),(24,24)],fill="#b3dc72",width=2)
    d.line([(50,26),(45,23),(40,24)],fill="#d0eb88",width=2)
    d.polygon([(29,18),(35,18),(39,25),(37,39),(32,45),(27,39),(25,25)],fill="#2d472c")
    d.polygon([(30,22),(34,22),(36,28),(33,37),(29,39),(28,28)],fill="#88b34c")
    d.rectangle((17,43,47,48),fill="#221b1e")
    d.rectangle((19,44,45,47),fill="#d5aa47")
    d.rectangle((28,42,36,49),fill="#271c1c")
    d.rectangle((30,43,34,47),fill="#f1dc87")
    d.ellipse((27,27,37,37), fill="#2e211a")
    d.ellipse((29,28,35,35),fill="#e8bd4e")
    d.point((31,30),fill="#fff2ac")
    im.save(ICONS/"boughwarden.png",optimize=True)

icon_staff()
icon_armor()
