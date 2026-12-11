"""Original UNAA-XII sprite. Four hand-drawn procedural idle frames, 128 px."""
from PIL import Image, ImageDraw
from pathlib import Path
import math
out=Path(__file__).resolve().parents[1]/"art/underroot/deep/unaa.png"
atlas=Image.new("RGBA",(512,128))
for i in range(4):
 im=Image.new("RGBA",(128,128));d=ImageDraw.Draw(im)
 y=[0,-1,0,1][i]
 dark="#242e37"; shadow="#49545b"; brass="#ba9462"; light="#f4d49a"; teal="#78d9c6"; ivory="#e8dfc1"
 def rect(b,c,o=dark,w=2):d.rounded_rectangle(b,radius=3,fill=c,outline=o,width=w)
 def ellipse(b,c,o=dark,w=2):d.ellipse(b,fill=c,outline=o,width=w)
 # small explorer boots and articulated joints
 ellipse((31,101,95,115),"#26323c")
 for x in [44,77]:
  rect((x-6,82,x+6,100),shadow);ellipse((x-11,96,x+11,107),brass);d.line((x-6,99,x+6,99),fill=light,width=2)
 # padded satchel / archival chassis
 rect((35,46+y,91,91+y),shadow)
 rect((40,49+y,86,87+y),brass)
 d.polygon([(43,51+y),(82,51+y),(78,58+y),(47,58+y)],fill=light)
 for side in [-1,1]:
  x=64+side*32
  ellipse((x-8,53+y,x+8,69+y),brass);rect((x-6,66+y,x+6,82+y),shadow)
  ellipse((x-7,78+y,x+7,91+y),brass)
 # round compass in chest, cardinal markers and rotating needle
 ellipse((48,59+y,80,83+y),dark);ellipse((51,62+y,77,80+y),teal,shadow)
 a=i*math.pi/8
 d.line((64,71+y,64+int(9*math.sin(a)),71+y-int(7*math.cos(a))),fill=dark,width=3)
 for x,z in [(64,64),(64,78),(54,71),(74,71)]:d.point((x,z+y),fill=ivory)
 # broad domed face, warm bronze rim and glowing eyes
 ellipse((32,15+y,96,57+y),dark)
 ellipse((35,17+y,93,54+y),brass)
 d.arc((39,21+y,89,52+y),180,300,fill=light,width=3)
 rect((43,28+y,85,47+y),dark,shadow,2)
 for x in [53,73]:
  rect((x-4,32+y,x+4,40+y),teal,teal,1);d.point((x-1,33+y),fill=ivory)
 d.line((59,44+y,69,44+y),fill="#a4bfb0",width=1)
 # antique navigator antenna, asymmetrical little scroll holder
 d.line((64,18+y,64,9+y,72,5+y),fill=brass,width=4);ellipse((69,2+y,76,9+y),teal,shadow,1)
 rect((90,63+y,103,85+y),ivory);d.line((94,68+y,99,68+y),fill=shadow,width=1);d.line((94,73+y,99,73+y),fill=shadow,width=1)
 # chest serial marks
 for x in [46,49,52]:d.line((x,86+y,x+1,86+y),fill=dark,width=1)
 bbox=im.getbbox();assert bbox and bbox[0]>0 and bbox[1]>0 and bbox[2]<128 and bbox[3]<128
 atlas.paste(im,(i*128,0))
atlas.save(out)
print("UNAA_ART_PASS",atlas.size)
