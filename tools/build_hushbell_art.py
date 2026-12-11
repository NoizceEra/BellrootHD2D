"""Original Bellroot Hushbell texture and spirit art. Deterministic, no external media."""
from pathlib import Path
from PIL import Image,ImageDraw
import random,math
out=Path(__file__).resolve().parents[1]/"art/underroot/hushbell"
out.mkdir(parents=True,exist_ok=True)
rng=random.Random(731)
def texture(name,base,kind):
 im=Image.new("RGB",(128,128),base);d=ImageDraw.Draw(im)
 for y in range(128):
  for x in range(128):
   n=rng.randint(-9,9)
   im.putpixel((x,y),tuple(max(0,min(255,c+n)) for c in base))
 if kind=="stone":
  for y in range(0,128,16):
   d.line((0,y,128,y),fill=(35,35,42),width=2)
   for x in range(-16,128,32):
    x+=(y//16%2)*16
    d.line((x,y,x,y+16),fill=(35,35,42),width=2)
    d.line((x+2,y+2,x+29,y+2),fill=(105,101,111),width=1)
 elif kind=="slate":
  for y in range(0,128,12):
   for x in range(-16,128,16):
    x+=(y//12%2)*8
    d.polygon([(x,y),(x+15,y),(x+15,y+9),(x+12,y+11),(x+3,y+11),(x,y+9)],fill=tuple(c+rng.randint(-13,13) for c in base),outline=(33,30,43))
    d.line((x+3,y+2,x+12,y+2),fill=(91,86,110))
 else:
  for x in range(0,128,16):
   d.line((x,0,x,127),fill=(38,28,32),width=2)
   for k in range(3):
    u=x+3+k*4
    pts=[(u+round(1.6*math.sin(y*.13+k)),y) for y in range(128)]
    d.line(pts,fill=(100,68,55),width=1)
 im.save(out/(name+".png"))
texture("stone",(76,74,83),"stone")
texture("slate",(65,60,82),"slate")
texture("wood",(77,52,45),"wood")
# Original spectral keeper, 64px pixel-art. No source sprites.
im=Image.new("RGBA",(64,64));d=ImageDraw.Draw(im)
d.ellipse((13,50,51,57),fill=(49,75,91,90))
outline=(29,37,62,255);robe=(79,104,139,240);light=(145,189,199,245)
d.polygon([(31,5),(20,11),(15,25),(10,44),(19,52),(24,47),(31,54),(38,48),(45,51),(53,43),(48,25),(42,11)],fill=outline)
d.polygon([(31,8),(21,15),(19,26),(14,43),(21,47),(28,44),(34,49),(42,44),(49,43),(44,26),(40,14)],fill=robe)
d.polygon([(31,9),(22,17),(22,28),(18,39),(24,40),(27,33),(25,21),(31,15)],fill=light)
d.ellipse((22,15,42,32),fill=(26,34,53))
d.rectangle((26,21,29,24),fill=(205,250,213));d.rectangle((35,21,38,24),fill=(205,250,213))
d.line((23,32,31,38,41,32),fill=(211,169,95),width=2)
d.rectangle((29,38,34,45),fill=(45,49,61));d.rectangle((30,39,33,43),fill=(255,206,121))
im.save(out/"echo.png")
print("HUSHBELL_ART_PASS",len(list(out.glob("*.png"))))
