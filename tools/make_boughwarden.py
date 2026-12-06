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
                if v < .18:
                    continue
                if .03 < h < .22 and s > .20:
                    h = .10 if v < .55 else .23
                    s = min(1,max(.45,s))
                    r,g,b = (round(c*255) for c in colorsys.hsv_to_rgb(h,s,v))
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
