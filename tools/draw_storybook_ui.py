"""Pixel UI art for Bellroot's Storybook skin. Original deterministic shapes."""
from pathlib import Path
from PIL import Image, ImageDraw
import random, math
R=Path(__file__).resolve().parents[1]/"art"/"storybook"; R.mkdir(parents=True,exist_ok=True)
INK="#374839"; LEAF="#718e64"; PALE="#c4d3a4"; CREAM="#f7edcf"; DARK="#27392e"
GOLD="#bb8243"; HONEY="#f4c471"; SAGE="#a1b58b"; LIGHT="#fff5db"; CORAL="#d97972"

def pane(name,bg,edge,corner=False,width=96,height=96,radius=9):
    im=Image.new("RGBA",(width,height)); d=ImageDraw.Draw(im)
    d.rounded_rectangle((2,4,width-3,height-1),radius=radius,fill="#26372ea0")
    d.rounded_rectangle((1,1,width-4,height-5),radius=radius,fill=bg,outline=edge,width=2)
    d.rounded_rectangle((4,4,width-7,height-8),radius=max(3,radius-3),outline="#fff9dc98")
    # Notebook corners: original pixel sprigs, restrained so content can breathe.
    if corner:
        for x,y,dx,dy in ((9,9,1,1),(width-12,9,-1,1),(9,height-13,1,-1),(width-12,height-13,-1,-1)):
            def t(a,b):return (x+dx*a,y+dy*b)
            d.line([t(0,11),t(3,5),t(8,2),t(13,0)],fill=edge,width=1)
            for a,b in ((4,5),(8,2)):
                d.polygon([t(a,b),t(a-1,b+4),t(a+4,b+4),t(a+6,b+1)],fill=LEAF)
            d.rectangle((t(3,1)[0]-1,t(3,1)[1]-1,t(3,1)[0]+1,t(3,1)[1]+1),fill=CORAL)
    im.save(R/f"{name}.png")

pane("panel","#f3e8c7","#748e68",True)
pane("parchment","#f8edd5","#a58d60",True)
for n,b,e in [("button","#dfebc8","#638363"),("button_hover","#eef5d7","#53795a"),("button_pressed","#bad8a9","#4e7658"),("button_off","#d8dac2","#889781"),("slot","#f0e8c8","#829367"),("slot_hover","#e5efcb","#668a6a"),("slot_off","#d6d7bd","#8f997f")]:
    pane(n,b,e,width=56,height=56,radius=11 if n.startswith("button") else 7)
for n,c,edge in [("back","#d9d9b5","#9caa80"),("red","#db9685","#ba7969"),("blue","#a1c4ca","#749fa9"),("gold","#e4bf72","#bd9b5e"),("green","#bbd19f","#89ab77"),("enemy","#d4a58b","#b58476")]:
    im=Image.new("RGBA",(34,12));d=ImageDraw.Draw(im)
    d.rounded_rectangle((0,0,33,11),3,fill=c,outline=edge);d.line((3,2,30,2),fill="#fff6d978")
    im.save(R/f"bar_{n}.png")
for n,out,fill in [("ring_map",SAGE,None),("ring_face",LEAF,None),("disc",DARK,"#d8e0b9")]:
    im=Image.new("RGBA",(76,76));d=ImageDraw.Draw(im)
    d.ellipse((3,3,72,72),fill=fill,outline=out,width=3)
    d.ellipse((6,6,69,69),outline=CREAM,width=1)
    if fill is None:
        for a in (45,135,225,315):
            x,y=(38+33*math.cos(math.radians(a)),38+33*math.sin(math.radians(a)))
            d.polygon([(x,y-3),(x+4,y),(x,y+3),(x-4,y)],fill=PALE,outline=DARK)
    im.save(R/f"{n}.png")

def shape(kind):
    im=Image.new("RGBA",(32,32));d=ImageDraw.Draw(im)
    def poly(ps,c,e=INK):d.polygon(ps,fill=c,outline=e)
    def dot(x,y,r,c):d.ellipse((x-r,y-r,x+r,y+r),fill=c)
    def line(ps,c,w=1):d.line(ps,fill=c,width=w)
    def light(x,y,c=LIGHT):
        line([(x-2,y),(x+2,y)],c);line([(x,y-2),(x,y+2)],c)
    if kind=="k_chain":
        line([(6,24),(12,17),(18,18),(23,9)],INK,4);line([(6,24),(12,17),(18,18),(23,9)],"#a6c9d6",2)
        for x,y in ((7,24),(15,16),(24,7)):dot(x,y,3,INK);dot(x,y,2,"#bce2df");light(x,y,LIGHT)
        return im
    if kind in ("k_blast","k_nova"):
        c=HONEY if kind=="k_blast" else "#c8aee2"
        pts=[]
        for i in range(16):
            rad=13 if i%2==0 else (6 if kind=="k_blast" else 8)
            a=i*math.tau/16
            pts.append((16+rad*math.cos(a),16+rad*math.sin(a)))
        poly(pts,c);dot(16,16,4,LIGHT)
        if kind=="k_nova":dot(10,10,1,"#8872aa");dot(23,22,1,"#8872aa")
        return im
    if kind in ("k_parry","k_strike"):
        poly([(8,23),(19,7),(26,4),(24,13),(12,25)],"#dcecd6")
        line([(7,21),(13,25)],GOLD,3);line([(8,25),(5,29)],INK,3)
        if kind=="k_parry":
            line([(4,14),(7,10),(12,8)],"#6eaaa0",3);light(15,6)
        return im
    if kind in ("k_dash","k_charge","k_leap"):
        c={"k_dash":"#a6d2d2","k_charge":CORAL,"k_leap":"#b6cc83"}[kind]
        if kind=="k_leap":
            poly([(13,7),(22,9),(21,17),(25,21),(24,26),(8,26),(7,22),(12,18)],c)
            line([(3,16),(7,11),(11,13)],GOLD,2);light(24,7)
        else:
            poly([(4,8),(12,8),(20,16),(12,24),(4,24),(12,16)],c)
            poly([(14,8),(22,8),(30,16),(22,24),(14,24),(22,16)],c)
        return im
    if kind=="k_pull":
        line([(7,24),(19,15),(24,9),(22,5),(18,5),(15,9)],INK,4)
        line([(7,24),(19,15),(24,9),(22,5),(18,5),(15,9)],HONEY,2)
        poly([(11,17),(8,23),(15,22)],"#88c7b1")
        return im
    if kind=="coin":
        poly([(15,3),(23,6),(27,13),(26,21),(20,27),(12,28),(6,23),(4,15),(7,7)],HONEY)
        d.ellipse((7,6,23,25),fill="#edab57",outline=GOLD);poly([(13,19),(13,13),(19,10),(18,17),(15,20)],"#ffe89d",GOLD);light(10,10)
    elif kind.startswith("potion") or kind=="tonic":
        c={"potion_red":CORAL,"potion_blue":"#82baca","tonic":"#e1b364"}[kind]
        poly([(10,4),(21,4),(21,8),(19,10),(19,13),(25,19),(24,25),(20,28),(11,28),(7,24),(7,19),(13,13),(13,10),(10,8)],"#ddedda")
        poly([(9,19),(12,17),(17,18),(22,17),(24,21),(22,25),(19,26),(11,26),(8,23)],c)
        d.rectangle((11,4,20,7),fill=GOLD,outline=INK)
        light(13,20);dot(18,23,1,CREAM);dot(14,13,1,LIGHT)
    elif kind in ("bark","pith"):
        poly([(11,7),(20,6),(25,10),(24,18),(20,26),(16,29),(11,25),(8,17),(7,11)],"#c58a56")
        poly([(7,12),(9,8),(14,6),(20,6),(25,10),(25,14),(22,16),(10,15)],"#865a42")
        line([(13,7),(14,3),(18,3)],INK,2);line([(14,17),(17,17),(19,15)],HONEY,1)
        dot(13,21,1,LIGHT)
    elif kind=="mist":
        poly([(16,3),(19,9),(24,14),(26,19),(23,24),(17,27),(10,25),(7,21),(8,16),(12,11)],"#a9cfc8")
        line([(12,20),(15,17),(19,17),(22,15)],"#558f94",2);light(16,12)
    elif kind=="feather":
        poly([(7,24),(8,15),(12,9),(24,4),(27,5),(25,11),(22,13),(22,17),(17,20),(13,22)],"#d0bbec")
        line([(5,27),(11,21),(20,12),(25,6)],"#7a6898",2);dot(17,11,1,LIGHT)
    elif kind in ("leaf","k_heal","k_party_heal","k_nova"):
        poly([(6,22),(5,16),(8,11),(13,8),(25,6),(24,13),(21,20),(16,25),(10,25)],PALE)
        line([(5,27),(12,20),(17,16),(23,9)],LEAF,2)
        if kind!="leaf":light(20,17)
        if kind=="k_party_heal":light(10,10)
    elif kind in ("bell","k_resonance","k_pull"):
        line([(14,8),(14,5),(17,3),(20,7)],INK,2)
        poly([(8,22),(10,17),(11,11),(15,8),(21,8),(23,12),(24,19),(27,22),(24,25),(9,25),(6,23)],HONEY)
        dot(16,25,3,GOLD);line([(10,21),(23,21)],GOLD,2);light(16,13)
    elif kind in ("k_shield","k_party_shield","k_dash"):
        poly([(16,4),(26,9),(25,18),(20,25),(16,28),(10,24),(6,17),(6,9)],"#94c2b2")
        poly([(15,9),(22,12),(20,19),(15,23),(11,19),(10,13)],PALE,LEAF)
        light(16,15)
        if kind=="k_party_shield":light(25,5)
    elif kind in ("k_bolt","k_chain","k_blast","k_parry"):
        poly([(18,3),(7,17),(14,18),(12,28),(26,13),(18,12),(22,4)],HONEY)
        line([(14,16),(19,15),(15,24)],GOLD,1);light(7,8);dot(24,22,1,CORAL)
    elif kind in ("k_arrow","k_strike","k_leap","k_charge"):
        line([(8,25),(24,8)],INK,4);line([(8,24),(23,9)],GOLD,2)
        poly([(16,11),(25,5),(25,14),(21,15),(20,11)],"#bbd8d1")
        poly([(5,24),(7,20),(10,20),(11,24),(9,27),(5,28)],CORAL)
    elif kind=="stew":
        poly([(5,16),(27,16),(24,24),(19,27),(13,27),(8,24)],"#a7c29a")
        d.ellipse((5,12,27,19),fill=GOLD,outline=INK)
        for x,y in ((11,15),(16,14),(21,16)):dot(x,y,1,HONEY)
        line([(11,10),(13,7),(12,4)],CREAM,2);line([(18,9),(19,6),(18,3)],CREAM,2)
    elif kind=="nav_bag":
        poly([(9,12),(9,8),(13,5),(20,5),(24,10),(24,13),(27,22),(24,26),(8,26),(5,23)],"#b87b52")
        poly([(8,13),(24,13),(22,19),(11,19)],"#e0ac73");d.rectangle((14,17,18,21),fill=HONEY,outline=INK)
    elif kind=="nav_hero":
        poly([(5,16),(5,10),(9,7),(14,9),(19,9),(23,7),(27,10),(28,19),(25,24),(18,27),(10,25),(6,22)],PALE)
        dot(11,13,2,INK);dot(22,13,2,INK);line([(11,20),(14,22),(18,22),(21,20)],LEAF);dot(8,18,1,CORAL);dot(25,18,1,CORAL)
    elif kind in ("nav_book","nav_map"):
        poly([(4,8),(11,5),(16,8),(22,6),(28,9),(27,25),(20,23),(15,27),(10,23),(4,24)],CREAM)
        line([(16,8),(15,25)],LEAF,2)
        if kind=="nav_map":
            line([(8,19),(11,12),(15,17),(20,12),(24,17)],CORAL,2);dot(22,11,2,GOLD)
        else:
            line([(7,12),(12,13),(13,13)],GOLD);line([(18,13),(24,11)],LEAF)
    elif kind=="nav_wardrobe":
        poly([(10,6),(15,8),(19,8),(23,6),(29,14),(24,18),(22,15),(23,26),(9,26),(10,15),(7,18),(3,13)],"#b8cbb6")
        line([(12,7),(16,13),(21,7)],LIGHT,2);dot(16,20,2,GOLD)
    elif kind=="nav_options":
        for ang in range(0,360,45):
            a=math.radians(ang);x=16+10*math.cos(a);y=16+10*math.sin(a);dot(int(x),int(y),3,GOLD)
        d.ellipse((7,7,25,25),fill=HONEY,outline=INK)
        dot(16,16,4,INK);dot(16,16,2,CREAM)
    return im

keys=["coin","potion_red","potion_blue","tonic","bark","pith","mist","feather","stew","k_bolt","k_chain","k_blast","k_parry","k_heal","k_party_heal","k_nova","k_resonance","k_pull","k_shield","k_party_shield","k_dash","k_arrow","k_strike","k_leap","k_charge"]
for k in keys:shape(k).save(R/f"icon_{k}.png")
for n,k in {"bag":"nav_bag","hero":"nav_hero","skills":"bell","journal":"nav_book","map":"nav_map","wardrobe":"nav_wardrobe","options":"nav_options","sprig":"leaf"}.items():shape(k).save(R/f"nav_{n}.png")
print("Storybook skin art:",len(list(R.glob("*.png"))),"native pixel textures")
