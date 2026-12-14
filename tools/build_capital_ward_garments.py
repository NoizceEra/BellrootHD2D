"""Capital wardrobe: twelve distinct profiles, using original body anatomy."""
from pathlib import Path
from PIL import Image,ImageDraw
import sys,hashlib
root=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
# Each entry has a different garment silhouette and headpiece, not only a different palette.
rows=[
("ilex","turtle_talla",[(27,45),(53,45),(56,56),(49,68),(40,63),(30,68),(24,55)],[(25,25),(25,17),(34,19),(40,12),(46,19),(55,17),(55,25)],("#51403a","#a57748","#f4d39a")),
("sapphira","owl_archivist",[(28,43),(52,43),(61,51),(56,65),(43,59),(39,69),(25,62),(20,51)],[(23,24),(28,15),(37,10),(48,14),(57,24)],("#3e3656","#8873aa","#e2d1f5")),
("tern","turtle_bracken",[(29,47),(51,47),(54,54),(49,64),(41,67),(31,63),(26,53)],[(22,23),(24,19),(54,17),(59,23),(50,26),(28,26)],("#304d4c","#589c91","#d8ede0")),
("anise","merchant",[(28,45),(52,45),(53,59),(61,65),(45,69),(35,65),(22,68),(25,57)],[(25,25),(18,20),(31,15),(51,15),(61,21),(53,25)],("#5d3931","#c48359","#f5dc9e")),
("flint","tinker",[(28,44),(52,44),(55,57),(49,67),(31,67),(25,56)],[(27,23),(25,17),(34,17),(34,12),(46,12),(46,17),(55,17),(53,23)],("#4d3b30","#ac8247","#f1deac")),
("roselle","farmer",[(30,47),(50,47),(53,54),(60,65),(48,70),(40,64),(29,70),(20,65),(27,54)],[(24,24),(27,15),(34,19),(40,12),(46,19),(53,15),(57,24)],("#42563b","#88ad70","#f1cdd4")),
("swift","npc_lebellia_skip",[(28,46),(50,46),(57,52),(62,60),(49,59),(42,67),(29,64),(23,53)],[(24,24),(27,16),(45,14),(53,18),(60,10),(57,25)],("#36525e","#77aab8","#e2ecd5")),
("myrtle","brewer",[(29,46),(51,46),(53,60),(45,68),(33,68),(25,60)],[(22,24),(23,18),(30,14),(47,14),(56,20),(58,24)],("#573943","#bd8589","#f7e4cc")),
("yarrow","owl_wayfinder",[(29,43),(51,43),(59,51),(57,64),(49,61),(40,69),(31,61),(23,64),(21,51)],[(22,23),(29,9),(34,19),(40,12),(46,19),(51,9),(58,23)],("#3d375e","#9d8bbd","#e7d9b7")),
("cask","npc_lebellia_clove",[(27,46),(53,46),(56,57),(51,64),(45,69),(33,65),(24,63),(24,54)],[(24,25),(21,21),(32,17),(52,17),(60,22),(52,25)],("#584935","#b49a66","#f5e5ba")),
("rime","lebellia_guard_rat",[(28,44),(51,44),(58,53),(51,57),(55,68),(40,64),(27,68),(24,54)],[(24,23),(29,13),(42,10),(51,15),(57,23),(46,20),(32,20)],("#3a4659","#8098b2","#d1e0e6")),
("bramblette","gatherer",[(29,47),(51,47),(55,58),(51,66),(42,61),(35,69),(25,62)],[(25,24),(24,18),(34,15),(40,18),(48,13),(56,22),(52,25)],("#465339","#a5b578","#f0dcb4"))]
for i,(key,base,body,hat,colors) in enumerate(rows):
 im=Image.open(root/'art/heroes'/f'{base}.png').convert('RGBA')
 sheet=Image.new('RGBA',(320,80));a,b,c=colors
 for j in range(4):
  frame=im.crop((80*j,0,80*(j+1),80));d=ImageDraw.Draw(frame)
  y=max(-2,min(2,frame.getbbox()[3]-im.crop((0,0,80,80)).getbbox()[3]))
  d.polygon([(x,z+y) for x,z in body],fill=b,outline=a)
  d.polygon([(x,z+y) for x,z in hat],fill=c,outline=a)
  # Four ornament constructions, varying in individual placement.
  if i%4==0:
   d.line((29,49+y,40,57+y,51,49+y),fill=c,width=2)
   d.rectangle((37,57+y,43,64+y),fill=c,outline=a)
  elif i%4==1:
   for x in (32,40,48):d.polygon([(x,50+y),(x+3,55+y),(x,60+y),(x-3,55+y)],fill=c,outline=a)
  elif i%4==2:
   d.line((30,48+y,48,64+y),fill=c,width=4)
   d.rectangle((46,58+y,50,63+y),fill=a)
  else:
   for yy in (52,59):d.line((30,yy+y,50,yy+y),fill=c,width=2)
   d.ellipse((37,48+y,43,54+y),fill=c,outline=a)
  sheet.alpha_composite(frame,(j*80,0))
 dest=out/f'{key}.png';sheet.save(dest,optimize=True)
 print(key,hashlib.sha256(dest.read_bytes()).hexdigest())
