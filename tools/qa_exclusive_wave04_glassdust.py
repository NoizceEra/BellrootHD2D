"""Validate both surface-enemy production sheets and make a two-enemy contact sheet."""
from pathlib import Path
import hashlib
import json
import sys
from PIL import Image, ImageDraw, ImageFont

src, out = map(Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=True)
slugs = ("lilyglass_lurker", "prairie_dustcloak")
names = ("Lilyglass Lurker", "Prairie Dustcloak")
traits = ("Lilyglass lids / opal limbs", "Saffron down / amber tuft")
size = 128

def cell(im, facing, col):
    return im.crop((col*size, facing*size, (col+1)*size, (facing+1)*size))

meta = {}
can = Image.new("RGB", (1000, 590), "#efe4ce")
draw = ImageDraw.Draw(can)
font = lambda n, s: ImageFont.truetype(str(Path(r"C:\Windows\Fonts")/n), s)
draw.text((500, 28), "BELLROOT  /  REGIONAL BESTIARY", anchor="mt", font=font("segoeui.ttf",21), fill="#866747")
draw.text((500, 65), "Petals on the tide", anchor="mt", font=font("georgiab.ttf",43), fill="#43332e")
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
    fill, inset = [("#e3d6e5","#cbafd0"),("#e9dfc5","#d9c694")][i]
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
        draw.text((xx,505),("GLIDE","TELL","STRIKE","RECOVER")[j], anchor="mt",font=font("segoeui.ttf",12),fill="#553d35")
    draw.text((x+225,530),traits[i],anchor="mt",font=font("segoeui.ttf",17),fill="#553d35")
can.save(out/"Bellroot_Wave04_Glassdust_Actual_Sprites.png")
(out/"exclusive_wave04_glassdust_art_manifest.json").write_text(json.dumps({"facing":["S","SE","E","NE","N","NW","W","SW"],"art":meta},indent=2)+"\n",encoding="utf-8")

# Optional actual-sprite action loop (same engine cells, not a concept render).
frames=[]
small_font=font("segoeuib.ttf",14)
seq=[(0,"HOVER",125),(1,"HOVER",125),(2,"HOVER",125),(3,"HOVER",125),
     (7,"GLIDE",110),(8,"GLIDE",110),(9,"GLIDE",110),(10,"WINDUP",250),
     (11,"WINDUP",450),(12,"STRIKE",250),(13,"RECOVERY",320),(13,"RECOVERY",270),(14,"HIT REACTION",180),(0,"HOVER",200)]
images=[Image.open(src/f"{slug}.png") for slug in slugs]
for col,label,ms in seq:
    im=Image.new("RGB",(630,290),"#efe4ce")
    pen=ImageDraw.Draw(im)
    for i,sheet in enumerate(images):
        x=16+i*307
        pen.rounded_rectangle((x,11,x+292,278),12,fill=("#e3d6e5","#e9dfc5")[i],outline="#a59077",width=2)
        pen.text((x+146,24),names[i],anchor="mt",font=font("georgiab.ttf",19),fill="#43332e")
        pen.ellipse((x+55,66,x+237,241),fill=("#d4bcd8","#dfc990")[i])
        sprite=cell(sheet,1,col).resize((244,244),Image.Resampling.NEAREST)
        im.paste(sprite,(x+24,18),sprite)
        pen.text((x+146,249),label,anchor="mt",font=small_font,fill="#43332e")
    frames.append(im)
frames[0].save(out/"Bellroot_Wave04_Glassdust_Sprite_Motion.gif",save_all=True,append_images=frames[1:],loop=0,duration=[e[2] for e in seq],optimize=True,disposal=2)
