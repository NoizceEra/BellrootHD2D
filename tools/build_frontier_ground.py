"""Seamless low-contrast pixel ground tiles; original procedural texture art."""
from pathlib import Path
from PIL import Image, ImageDraw
import random
out=Path(__file__).resolve().parents[1]/"art/frontier_polish"
for i,name in enumerate(["meadow","wheat","forest","ridge","road"]):
 rng=random.Random(810+i)
 im=Image.new("RGB",(64,64),(232,232,232));d=ImageDraw.Draw(im)
 for y in range(0,64,4):
  for x in range(0,64,4):
   v=rng.choice([216,224,232,240,244]);d.rectangle((x,y,x+3,y+3),fill=(v,v,v))
 for j in range(105):
  x,y=rng.randrange(64),rng.randrange(64);v=rng.choice([192,204,248,255])
  length=rng.randint(1,3)
  for a in range(length):
   im.putpixel(((x+a)%64,(y+(a%2 if name!="road" else 0))%64),(v,v,v))
 im.save(out/("ground_"+name+".png"))
