"""Deterministic pixel UI art and battle-telegraph source textures.
Pillow, with Bellroot's dark rim and warm parchment-compatible colors.
Run python tools/build_living_world_icons.py.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import math, wave, struct, random
ROOT=Path(__file__).resolve().parents[1]/"art/living_world"
OUT=ROOT/"icons";OUT.mkdir(parents=True,exist_ok=True)
VFX=ROOT/"vfx";VFX.mkdir(exist_ok=True)
AUDIO=ROOT/"audio";AUDIO.mkdir(exist_ok=True)
dark="#271e2d";gold="#d2a34f";light="#f7e2a0";green="#72a651";teal="#559b9c";blue="#6682af";wood="#a17146";cream="#eed5ad";red="#bd6c66"
def draw_icon(name,shape):
 im=Image.new("RGBA",(64,64));d=ImageDraw.Draw(im)
 def poly(points,fill):d.polygon(points,fill=fill,outline=dark,width=2)
 def ell(rect,fill):d.ellipse(rect,fill=fill,outline=dark,width=2)
 def rect(rect,fill):d.rectangle(rect,fill=fill,outline=dark,width=2)
 def line(points,fill,width=3):d.line(points,fill=dark,width=width+4,joint="curve");d.line(points,fill=fill,width=width,joint="curve")
 if shape=="lantern":
  ell((25,5,39,18),gold);poly([(18,22),(26,14),(38,14),(46,22)],gold)
  rect((20,22,44,48),wood);rect((25,24,39,44),light)
  poly([(32,27),(27,36),(32,42),(37,36)],"#fff3bc");rect((17,47,47,53),gold)
 elif shape=="wind":
  poly([(9,43),(18,27),(37,12),(54,8),(48,26),(28,43),(11,50)],teal)
  poly([(19,36),(36,18),(49,12),(41,27),(27,36)],cream)
  line([(9,52),(27,35),(47,16)],gold,2)
 elif shape=="tree":
  line([(32,54),(32,20)],wood,6)
  line([(32,33),(18,18)],wood,4);line([(32,34),(46,18)],wood,4)
  ell((7,9,29,29),green);ell((22,4,44,28),"#90b65d");ell((36,10,57,31),green)
  line([(32,50),(22,56),(13,57)],gold,2);line([(32,50),(42,56),(51,57)],gold,2)
 elif shape=="garden":
  poly([(7,39),(14,31),(50,31),(57,39),(52,52),(12,52)],wood)
  rect((12,39,52,44),gold)
  line([(32,38),(32,12)],green,4)
  poly([(31,24),(12,12),(17,31),(31,32)],green);poly([(33,21),(52,9),(50,28),(33,31)],"#90b65d")
 elif shape=="crate":
  poly([(8,22),(32,11),(56,22),(56,49),(32,60),(8,49)],wood)
  poly([(8,22),(32,33),(56,22),(32,11)],cream)
  poly([(26,14),(40,15),(17,29),(17,53),(10,50),(10,24)],gold)
  line([(32,34),(32,57)],dark,2);rect((26,32,38,41),gold)
 elif shape=="steward":
  poly([(32,5),(49,14),(52,39),(43,51),(32,59),(21,51),(12,39),(15,14)],teal)
  poly([(32,12),(42,18),(44,36),(32,49),(20,36),(22,18)],cream)
  ell((25,19,39,33),green);line([(23,40),(32,46),(41,40)],gold,3)
 elif shape=="cart":
  rect((13,27,50,43),wood);poly([(10,27),(18,12),(46,12),(54,27)],teal)
  for x in (18,44):ell((x-9,39,x+9,57),dark);ell((x-5,43,x+5,53),gold)
  line([(50,37),(60,46)],wood,3)
 elif shape=="boss":
  poly([(10,13),(19,24),(32,14),(45,24),(54,13),(51,44),(42,55),(22,55),(13,44)],wood)
  poly([(20,29),(30,33),(25,40),(16,36)],light);poly([(44,29),(34,33),(39,40),(48,36)],light)
  rect((27,46,37,50),gold)
 elif shape=="event":
  poly([(32,4),(38,23),(58,25),(42,38),(47,58),(32,46),(17,58),(22,38),(6,25),(26,23)],gold)
  poly([(32,15),(36,29),(47,30),(38,37),(41,47),(32,40),(23,47),(26,37),(17,30),(28,29)],light)
 elif shape=="secret":
  ell((9,6,36,33),gold);ell((16,13,29,26),dark)
  poly([(25,26),(32,23),(57,48),(49,56),(43,50),(38,55),(32,49),(37,44)],gold)
 elif shape=="book":
  poly([(5,12),(25,9),(32,16),(39,9),(59,12),(59,51),(39,48),(32,55),(25,48),(5,51)],wood)
  poly([(9,16),(24,14),(30,20),(30,49),(24,43),(9,45)],cream)
  poly([(34,20),(40,14),(55,16),(55,45),(40,43),(34,49)],cream)
  for y in (24,31,38):
   d.line([(13,y),(24,y-1)],fill=wood,width=2);d.line([(40,y-1),(51,y)],fill=wood,width=2)
 elif shape=="amber":
  poly([(12,43),(16,21),(28,7),(47,14),(55,37),(40,55),(23,56)],gold)
  poly([(16,21),(28,7),(32,26),(23,46)],light);poly([(32,26),(47,14),(55,37),(40,55)],"#a96e36")
  line([(24,53),(31,43),(27,31)],green,3)
 elif shape=="glass":
  poly([(31,5),(50,20),(46,44),(31,59),(15,42),(12,20)],teal)
  poly([(31,5),(31,30),(15,42),(12,20)],cream)
  poly([(31,30),(50,20),(46,44),(31,59)],blue)
  line([(31,10),(31,30),(18,40)],light,2)
 elif shape=="bell":
  ell((24,6,40,20),gold);poly([(25,17),(39,17),(44,37),(54,47),(10,47),(20,37)],wood)
  poly([(25,17),(32,17),(32,38),(20,43)],gold)
  rect((9,44,55,50),teal);ell((27,49,37,58),light)
 im.save(OUT/(name+".png"),optimize=True)
for name,shape in {
 "lantern_concord":"lantern","windwright_circle":"wind","rootsong_archive":"tree",
 "journal_project":"garden","journal_contribution":"crate","journal_steward":"steward",
 "journal_caravan":"cart","journal_boss":"boss","journal_event":"event",
 "journal_secret":"secret","journal_collection":"book","mossbound_amber":"amber",
 "skyglass_pin":"glass","hollow_toll_shard":"bell"}.items():draw_icon(name,shape)
# Three different non-color-only warning families, 8 frames each, alpha.
for name in ("root_sweep","armor_open","resonance_ring"):
 sheet=Image.new("RGBA",(128*8,128))
 for i in range(8):
  im=Image.new("RGBA",(128,128));d=ImageDraw.Draw(im);c=(246,198,106,170+10*i);white=(255,239,192,235)
  if name=="root_sweep":
   d.polygon([(6,43),(120,43),(120,85),(6,85)],fill=(189,86,50,60+i*9),outline=c,width=3)
   for x in range(12,110,20):
    d.line([(x,51),(x+12,64),(x,77)],fill=white,width=3)
  elif name=="armor_open":
   r=34+i*2
   for a in (45,135,225,315):d.arc((64-r,64-r,64+r,64+r),a-23,a+23,fill=c,width=5)
   for x,y in ((64,18),(18,64),(110,64),(64,110)):d.line([(x-5,y),(x+5,y)],fill=white,width=3);d.line([(x,y-5),(x,y+5)],fill=white,width=3)
  else:
   r=15+i*5
   for rr in (r,max(5,r-8)):d.ellipse((64-rr,64-rr,64+rr,64+rr),outline=c,width=3)
   for a in range(0,360,45):
    a=math.radians(a);d.line([(64+r*math.cos(a),64+r*math.sin(a)),(64+(r+5)*math.cos(a),64+(r+5)*math.sin(a))],fill=white,width=2)
  sheet.paste(im,(128*i,0))
 sheet.save(VFX/(name+".png"),optimize=True)
# Original synthesized bells. 22.05 kHz mono PCM, short and low memory.
for name,notes,duration in [
 ("mossbound_windup",(164,247),.75),("mossbound_impact",(82,123,164),.55),
 ("mossbound_phase",(220,330,440),1.25),("mossbound_defeat",(261,392,523),1.6)]:
 sr=22050;data=[]
 for n in range(int(sr*duration)):
  t=n/sr;env=min(1,t/.018)*math.exp(-3*t/duration)*min(1,(duration-t)/.09)
  v=sum(math.sin(2*math.pi*f*t)+.24*math.sin(2*math.pi*f*2.01*t) for f in notes)/len(notes)
  data.append(int(max(-1,min(1,v*env*.38))*32767))
 with wave.open(str(AUDIO/(name+".wav")),"wb") as w:w.setparams((1,2,sr,len(data),"NONE","not compressed"));w.writeframes(struct.pack("<"+"h"*len(data),*data))
print("LW_ICONS_VFX_AUDIO",14,3,4)
