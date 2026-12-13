"""Validate both surface-enemy production sheets and make a two-enemy contact sheet."""
from pathlib import Path
import hashlib
import json
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = map(Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=True)
slugs = ("candlecap_mole", "hushdraft_fennec")
names = ("Candlecap Mole", "Hushdraft Fennec")
traits = ("Wax flame / digging claws", "Glider ears / silver coat")
size = 128

def cell(im, facing, col):
    return im.crop((col*size, facing*size, (col+1)*size, (facing+1)*size))

meta = {}
can = Image.new("RGB", (1000, 590), "#efe4ce")
draw = ImageDraw.Draw(can)
font = lambda n, s: ImageFont.truetype(str(Path(r"C:\Windows\Fonts")/n), s)
draw.text((500, 28), "BELLROOT  /  REGIONAL BESTIARY", anchor="mt", font=font("segoeui.ttf",21), fill="#866747")
draw.text((500, 65), "From burrow to cloud", anchor="mt", font=font("georgiab.ttf",43), fill="#43332e")
for i, slug in enumerate(slugs):
    p=src/f"{slug}.png"
    sheet=Image.open(p)
    assert (sheet.mode, sheet.size) == ("RGBA",(1920,1024))
    hashes = {}
    margin_min = size
    mobile = sheet.resize((960,512), Image.Resampling.NEAREST)
    for d in range(8):
        for j in range(15):
            frame = cell(sheet,d,j)
            alpha = frame.getchannel("A")
            b = alpha.getbbox()
            hist = alpha.histogram()
            assert b and hist[255] > 180 and not sum(hist[1:255]), (slug,d,j,b)
            margin_min = min(margin_min,*b[:2],size-b[2],size-b[3])
            assert mobile.crop((j*64,d*64,(j+1)*64,(d+1)*64)).getbbox(), (slug,d,j,"half size")
            hashes[d,j] = hashlib.sha256(frame.tobytes()).digest()
        assert len({hashes[d,j] for j in range(4,10)}) == 6, (slug,d,"walk")
        assert len({hashes[d,j] for j in range(10,14)}) == 4, (slug,d,"attack")
        assert hashes[d,14] != hashes[d,0], (slug,d,"hurt")
    assert margin_min >= 2, (slug,margin_min)
    assert len({hashes[d,0] for d in range(8)}) == 8, (slug, "facing")
    meta[slug] = {"bytes":p.stat().st_size,"sha256":hashlib.sha256(p.read_bytes()).hexdigest(),"min_margin_px":margin_min,
                  "atlas_px":[1920,1024],"cell_px":128,"anchor_px":[64,105],"feet_padding_equivalent_96px":17.25}
    print(slug, meta[slug])
    x = 40 + i*470
    fill, inset = [("#e6d6c5","#d9bcaa"),("#dee6ed","#c4d1e9")][i]
    draw.rounded_rectangle((x,130,x+450,552),18,fill=fill,outline="#aa8e74",width=2)
    draw.text((x+225,146), names[i], anchor="mt", font=font("georgiab.ttf",30),fill="#43332e")
    draw.ellipse((x+105,196,x+345,413),fill=inset)
    def stamp(d,c,cx,cy,bound):
        im=cell(sheet,d,c)
        im=im.crop(im.getbbox())
        t=min(bound/im.width,bound/im.height)
        im=im.resize((round(im.width*t),round(im.height*t)),Image.Resampling.NEAREST)
        can.paste(im,(round(cx-im.width/2),round(cy-im.height/2)),im)
    stamp(1,0,x+225,301,215)
    for j,col in enumerate((6,11,12,13)):
        xx=x+63+j*108
        stamp(2,col,xx,465,78)
        draw.text((xx,505),("WALK","TELL","STRIKE","RECOVER")[j], anchor="mt",font=font("segoeui.ttf",12),fill="#553d35")
    draw.text((x+225,530),traits[i],anchor="mt",font=font("segoeui.ttf",17),fill="#553d35")
can.save(out/"Bellroot_Wave03_Surface_Actual_Sprites.png")
(out/"exclusive_wave03_surface_art_manifest.json").write_text(json.dumps({"facing":["S","SE","E","NE","N","NW","W","SW"],"art":meta},indent=2)+"\n",encoding="utf-8")
