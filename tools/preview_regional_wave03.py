#!/usr/bin/env python3
"""Build a storybook card sheet and pose loop from the real Wave 3 atlases."""
import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

WORK = Path(__file__).resolve().parents[1]
FONT_PATH = Path("C:/Windows/Fonts")
RECORDS = [
    ("candlecap_mole", "Candlecap Mole", "CHIMECROSS", "Burrow Wax", "burrow_wax", "#ead9bd", "#ad7130"),
    ("hushdraft_fennec", "Hushdraft Fennec", "CLOUDGROVE", "Hushdown Tuft", "hushdown_tuft", "#dbe4ee", "#536995"),
    ("reedglass_strider", "Reedglass Strider", "WILLOWMERE", "Amber Reedglass", "amber_reedglass", "#dee6ce", "#537856"),
    ("marchbox", "Marchbox", "LEBELLIA", "Lapis Drumskin", "lapis_drumskin", "#e5dfed", "#665397"),
    ("fossilfern_titan", "Fossilfern Titan", "UNDERROOT", "Fossil Frond", "fossil_frond", "#d9e1c5", "#52692d"),
    ("thistlebeard_bison", "Thistlebeard Bison", "GREAT PLAINS", "Thistle Fleece", "thistle_fleece", "#ebdce3", "#8f5574"),
]
PARCHMENT = "#f2e7d2"
INK = "#342821"


def font(name, size):
    for f in [str(FONT_PATH / name), "DejaVuSerif.ttf"]:
        try:
            return ImageFont.truetype(f, size)
        except OSError:
            pass
    return ImageFont.load_default(size=size)


def pose(atlas, col, scale, row=1):
    im = atlas.crop((col*128, row*128, (col+1)*128, (row+1)*128))
    return im.resize((128*scale, 128*scale), Image.Resampling.NEAREST)


def render(out, records=RECORDS, wave='III', title='Six signs of trouble', file_tag='03'):
    atlases = [Image.open(WORK/"art"/"enemies"/f"{r[0]}.png").convert("RGBA") for r in records]
    base = Image.new("RGBA", (1440, 1198), PARCHMENT)
    d = ImageDraw.Draw(base)
    d.rounded_rectangle((18,18,1421,1179), 26, outline="#ac8c59", width=3)
    d.text((720,49), "B E L L R O O T    /    R E G I O N A L   B E S T I A R Y", font=font("georgia.ttf", 23), fill="#846648", anchor="mm")
    d.text((720,105), title, font=font("georgiab.ttf", 56), fill=INK, anchor="mm")
    d.text((720,151), f"Wave {wave}  •  Original atlas art from the private playtest", font=font("georgia.ttf", 22), fill="#765c44", anchor="mm")
    for n, (enemy, name, region, loot, loot_id, paper, accent) in enumerate(records):
        x, y = 41+685*(n%2), 190+320*(n//2)
        d.rounded_rectangle((x,y,x+661,y+305), 22, fill=paper, outline="#af9d76", width=2)
        d.text((x+29,y+23), region, font=font("georgiab.ttf", 17), fill=accent)
        d.text((x+28,y+53), name, font=font("georgiab.ttf", 36), fill=INK)
        d.ellipse((x+38,y+112,x+278,y+259), fill="#f3ebd4")
        hero = pose(atlases[n], 0, 3)
        hero = hero.crop(hero.getbbox())
        hero.thumbnail((251, 151), Image.Resampling.NEAREST)
        base.alpha_composite(hero, (x+158-hero.width//2,y+260-hero.height))
        for j, (col, label) in enumerate([(11,"TELL"), (12,"STRIKE"), (13,"RECOVER")]):
            ipos = (x+300+j*114,y+103)
            d.rounded_rectangle((ipos[0]+7,ipos[1],ipos[0]+110,ipos[1]+119), 13, outline=accent, width=1)
            base.alpha_composite(pose(atlases[n],col,1), (ipos[0]-6,ipos[1]-22))
            d.text((ipos[0]+58,ipos[1]+110), label, font=font("georgia.ttf", 13), fill=accent, anchor="mm")
        icon = Image.open(WORK/"art"/"icons"/f"{loot_id}.png").convert("RGBA").resize((41,41), Image.Resampling.LANCZOS)
        base.alpha_composite(icon,(x+297,y+241))
        d.text((x+346,y+253), loot, font=font("georgiab.ttf", 20), fill=INK)
    d.text((720,1168), "Tells and recovery poses shown above. Sprite samples, not gameplay footage.", font=font("georgia.ttf", 18), fill="#846648", anchor="mm")
    base.convert("RGB").save(out/f"Bellroot_Wave{file_tag}_Actual_Enemy_Sprites.png", optimize=True)

    # 2-by-3 mobile motion card: real sprite frames, without fabricated gameplay.
    template = Image.new("RGBA",(720,768),PARCHMENT)
    dr = ImageDraw.Draw(template)
    dr.text((360,29),f"BELLROOT   /   WAVE {wave}",font=font("georgiab.ttf",25),fill=INK,anchor="mm")
    dr.text((360,57),"Actual in-game sprite frames",font=font("georgia.ttf",17),fill="#765c44",anchor="mm")
    coords=[]
    for i,r in enumerate(records):
        x,y=15+(i%2)*351,77+(i//2)*221
        dr.rounded_rectangle((x,y,x+340,y+209),14,fill=r[5],outline="#a8946f",width=2)
        dr.text((x+170,y+21),r[1],font=font("georgiab.ttf",19),fill=INK,anchor="mm")
        dr.ellipse((x+74,y+76,x+266,y+186),fill="#f3ead4")
        dr.line((x+60,y+184,x+280,y+184),fill=r[6],width=1)
        coords.append((x,y))
    cols = [0,1,2,3,0,1,2,3,10,10,11,11,12,12,13,13,13,0]
    frames=[]
    for col in cols:
        canvas=template.copy()
        for i,r in enumerate(records):
            x,y=coords[i]
            canvas.alpha_composite(pose(atlases[i],col,1).resize((196,196),Image.Resampling.NEAREST), (x+72,y+22))
        dr=ImageDraw.Draw(canvas)
        phase="WINDUP" if col in (10,11) else ("STRIKE" if col==12 else ("RECOVERY" if col==13 else "IDLE"))
        dr.text((360,754),phase,font=font("georgiab.ttf",14),fill=INK,anchor="mm")
        frames.append(canvas.convert("RGB"))
    frames[0].save(out/f"Bellroot_Wave{file_tag}_Sprite_Motion.gif",save_all=True,append_images=frames[1:],loop=0,duration=[140]*len(cols),optimize=True)

if __name__ == "__main__":
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("output",type=Path)
    args=p.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    render(args.output)
