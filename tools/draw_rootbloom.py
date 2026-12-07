"""Bellroot Rootbloom art. Original, deterministic, Godot nine-slice-ready."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import math
import random

OUT = Path(__file__).resolve().parents[1] / "art" / "storybook"
WOOD, BARK, ROOT, LIGHT = "#50372b", "#7b5338", "#aa7950", "#d1a470"
LEAF, LEAF_LIT = "#61794a", "#a0a864"
FLOWERS = {"rose":("#934f58","#d78283","#f4b4a3"), "cream":("#98704b","#e8bc77","#fff0bd"),"lilac":("#644966","#ab7a9d","#ecc6d5")}

def leaf(d,x,y,angle,span=6):
    u,v=math.cos(angle),math.sin(angle)
    p=lambda a,b:(x+a*u-b*v,y+a*v+b*u)
    d.polygon([p(0,0),p(3,2),p(span,0),p(3,-2)],fill=LEAF_LIT,outline=LEAF)
    d.line([p(0,0),p(span-1,0)],fill=LEAF,width=1)

def flower(d,x,y,family="rose",r=3.4):
    edge,mid,petal=FLOWERS[family]
    for i in range(5):
        a=math.tau*i/5-math.pi/2
        px,py=x+math.cos(a)*r,y+math.sin(a)*r
        d.ellipse((px-r*.78,py-r*.78,px+r*.78,py+r*.78),fill=mid,outline=edge)
        d.point((int(px),int(py-1)),fill=petal)
    d.ellipse((x-1.6,y-1.6,x+1.6,y+1.6), fill="#f8d594",outline="#af7740")

def sprig(d,x,y,dx,dy,family,full):
    t=lambda a,b:(x+a*dx,y+b*dy)
    # Uneven three-pronged root, carved grain, and living ends.
    paths=[[(0,20),(2,15),(3,9),(7,5),(12,4),(19,3),(24,0)],
           [(3,10),(8,11),(13,10),(16,7)],
           [(5,6),(5,2),(9,-1)]]
    for i,path in enumerate(paths):
        pts=[t(*p) for p in path]
        d.line(pts,fill=WOOD if full else "#93744e",width=4 if full and not i else 2)
        if full:
            d.line(pts,fill=ROOT if not i else BARK,width=2 if not i else 1)
    for a,b,s,h in ((15,4,5,3),(9,10,4,4),(3,12,4,3)):
        xx,yy=t(a,b)
        leaf(d,xx,yy,math.atan2(-h*dy,s*dx),s+2)
    xx,yy=t(8,4)
    flower(d,xx,yy,family,3.3 if full else 2.8)
    if full:
        xx,yy=t(17,9)
        flower(d,xx,yy,"cream",2.1)

def paper(name,kind="book",seed=14):
    n=112
    im=Image.new("RGBA",(n,n))
    rng=random.Random(seed)
    edge=[(3,16),(5,9),(10,5),(17,3),(31,4),(41,3),(75,3),(92,4),(99,5),(105,8),(108,14),
          (109,29),(108,42),(108,73),(109,92),(106,99),(104,104),(96,107),(83,107),(71,108),
          (41,108),(24,107),(13,108),(6,103),(3,95),(4,81),(3,69),(3,40),(4,29)]
    mask=Image.new("L",(n,n))
    ImageDraw.Draw(mask).polygon(edge,fill=255)
    shadow=Image.new("L",(n,n))
    ImageDraw.Draw(shadow).polygon([(x+1,y+3) for x,y in edge],fill=158)
    im.paste((36,28,24,255),(0,0,n,n),shadow.filter(ImageFilter.GaussianBlur(1.15)))
    colors={"book":((249,233,190),(166,114,66)), "note":((255,240,204),(176,126,75)),
            "hud":((247,226,175),(112,73,47)), "belt":((230,217,167),(107,75,51))}
    base,trim=colors[kind]
    paper_img=Image.new("RGB",(n,n))
    flecks=Image.new("L",(n,n))
    f=ImageDraw.Draw(flecks)
    for _ in range(197):
        x,y=rng.randrange(7,n-7),rng.randrange(7,n-7)
        f.line((x,y,x+rng.randint(0,2),y+(rng.randrange(3)==0)),fill=rng.randint(2,15))
    for y in range(n):
        for x in range(n):
            d=max(0,min(x-4,y-4,108-x,108-y))
            toasted=max(0,1-d/17)**2
            waves=(math.sin(x*.139+y*.16)+math.cos(y*.22-x*.11))*1.6
            fiber=flecks.getpixel((x,y))
            grain=rng.uniform(-3.5,3.5)+waves-fiber*.55
            paper_img.putpixel((x,y),tuple(round(max(0,min(255,v+grain-toasted*c))) for v,c in zip(base,(18,23,29))))
    im.paste(paper_img,(0,0),mask)
    d=ImageDraw.Draw(im)
    d.line(edge+[edge[0]],fill=tuple(trim)+(255,),width=2)
    d.rounded_rectangle((7,7,104,104),radius=9,outline="#d0a36d",width=1)
    d.rounded_rectangle((9,9,102,102),radius=8,outline="#fff1c7",width=1)
    # Flecked, hand-cut corners; all flourishes stay within the nine-slice margins.
    if kind in ("hud","belt"):
        for x,y,dx,dy,family in ((7,11,1,1,"rose"),(104,11,-1,1,"lilac"),(7,101,1,-1,"cream"),(104,101,-1,-1,"rose")):
            sprig(d,x,y,dx,dy,family,True)
    else:
        for x,y,dx,dy,family in ((8,12,1,1,"cream"),(103,12,-1,1,"rose"),(8,100,1,-1,"lilac"),(103,100,-1,-1,"cream")):
            sprig(d,x,y,dx,dy,family,False)
    im.save(OUT/f"{name}.png")

def wreath(name,kind):
    n=144
    im=Image.new("RGBA",(n,n)); d=ImageDraw.Draw(im)
    r={"map":65,"face":63,"touch":64}[kind]
    if kind=="touch":
        d.ellipse((7,7,137,137),fill="#26382add")
        d.ellipse((11,11,133,133),fill="#364a39bc",outline="#89946a")
    def ring(radius,amp,phase):
        pts=[]
        for i in range(181):
            a=i*math.tau/180
            z=radius+math.sin(a*6+phase)*amp+math.sin(a*11+phase)*amp*.28
            pts.append((72+math.cos(a)*z,72+math.sin(a)*z))
        return pts
    thick={"map":8,"face":8,"touch":6}[kind]
    d.line(ring(r,1.1,0),fill=WOOD,width=thick+2)
    d.line(ring(r,1.7,.4),fill=BARK,width=thick)
    d.line(ring(r-1.3,1.5,.9),fill=ROOT,width=2)
    d.line(ring(r+1.5,1.65,1.6),fill=LIGHT,width=1)
    for a0,k in ((-148,"cream"),(-35,"cream"),(42,"rose"),(141,"lilac")):
        if kind=="face" and a0==42:  # Keep the level marker clear.
            continue
        if kind=="touch" and a0 not in (-148,42):
            continue
        a=math.radians(a0)
        aa=[a+v for v in (-.31,-.15,.035,.19)]
        stalk=[(72+math.cos(v)*(r-5+i*1.3),72+math.sin(v)*(r-5+i*1.3)) for i,v in enumerate(aa)]
        d.line(stalk,fill=LEAF,width=2)
        for j,(x,y) in enumerate(stalk[:-1]):
            leaf(d,x,y,aa[j]+(-.7 if j%2 else 2.75),9 if kind=="map" else 7)
        x,y=stalk[-1]
        flower(d,x,y,k,4.6 if kind=="map" else (5.8 if kind=="face" else 4.4))
    im.save(OUT/f"{name}.png")

def pressed_flowers():
    im=Image.new("RGBA",(36,32)); d=ImageDraw.Draw(im)
    d.line([(5,27),(11,23),(16,13),(23,8)],fill=LEAF,width=2)
    d.line([(13,19),(22,22),(28,19)],fill=LEAF,width=2)
    leaf(d,11,23,-2.7,9); leaf(d,16,13,-.3,7)
    flower(d,23,8,"rose",4.1); flower(d,28,19,"cream",3.0)
    im.save(OUT/"bloom_sprig.png")

def button(name, color, rim, inset, active=False):
    # Small cut-paper navigation tabs. The inner line stays away from labels.
    n=58
    im=Image.new("RGBA",(n,n))
    d=ImageDraw.Draw(im)
    d.rounded_rectangle((2,4,n-2,n-2),radius=9,fill="#392b2155")
    d.rounded_rectangle((1,1,n-3,n-4),radius=8,fill=color,outline=rim,width=2)
    d.rounded_rectangle((4,4,n-6,n-7),radius=5,outline=inset)
    for x,y,dx,dy in ((7,7,1,1),(n-9,7,-1,1),(7,n-10,1,-1),(n-9,n-10,-1,-1)):
        d.line([(x,y+dy*3),(x,y),(x+dx*3,y)],fill=rim,width=1)
    if active:
        d.line((10,n-7,n-13,n-7),fill=rim)
    im.save(OUT/f"{name}.png")


if __name__ == "__main__":
    paper("panel","book",97)
    paper("parchment","note",31)
    paper("bloom_hud","hud",61)
    paper("bloom_belt","belt",223)
    wreath("ring_face","face")
    wreath("ring_map","map")
    wreath("bloom_touch","touch")
    pressed_flowers()
    button("button", "#eee1b7", "#806143", "#fff3d5")
    button("button_hover", "#fcf1cf", "#56734e", "#bccc9a")
    button("button_pressed", "#d3dfaa", "#52694b", "#e8edc2", True)
    button("button_off", "#e0d3aa", "#a4936b", "#ece2c1")
