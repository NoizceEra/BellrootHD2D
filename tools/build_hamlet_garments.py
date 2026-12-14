"""Nine new gardener garment silhouettes over existing anatomy, four front poses."""
from pathlib import Path
from PIL import Image,ImageDraw
import sys,hashlib
q=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
# garment polygons and headpiece profiles are separately authored per resident
rows=[
("hazel_keeper","hermit",[(27,46),(49,46),(55,58),(48,68),(31,64),(24,55)],[(23,23),(29,15),(48,14),(56,22),(50,27),(26,27)],("#493a31","#99754c","#e7cd8a")),
("seed_keeper","farmer",[(29,47),(51,47),(55,64),(44,69),(35,65),(24,67)],[(23,22),(29,16),(39,19),(49,14),(58,23),(50,26),(30,26)],("#405137","#84a455","#f1df8e")),
("root_keeper","priest",[(30,44),(50,44),(53,52),(46,66),(39,60),(30,69),(26,51)],[(28,25),(29,18),(40,9),(48,16),(52,25)],("#463a4c","#98758c","#f0c9ac")),
("sail_keeper","owl_wayfinder",[(28,45),(52,45),(62,58),(48,57),(43,66),(31,64),(23,55)],[(24,24),(25,18),(48,17),(56,7),(59,20),(54,25)],("#304963","#88bbc6","#f0e5d0")),
("star_keeper","owl_archivist",[(29,43),(51,43),(54,53),(51,68),(40,59),(28,68),(26,53)],[(26,25),(26,18),(35,19),(40,10),(45,19),(54,18),(54,25)],("#3f3a66","#8396bc","#f8dfb6")),
("cloud_keeper","gatherer",[(28,47),(52,47),(55,55),(48,65),(40,62),(32,65),(25,55)],[(22,24),(18,19),(28,16),(39,22),(51,16),(62,19),(58,24)],("#4c3c64","#b89cca","#e6e5fb")),
("reed_keeper","turtle_talla",[(28,48),(51,48),(54,59),(49,68),(37,65),(26,68),(25,56)],[(25,25),(24,20),(32,16),(50,16),(57,22),(52,25)],("#365348","#689f7b","#edd39c")),
("shell_keeper","turtle_talla",[(28,46),(52,46),(56,57),(60,63),(48,67),(39,62),(22,66),(25,54)],[(25,24),(29,14),(40,11),(51,14),(55,24),(47,20),(33,20)],("#50404d","#b98a91","#f7e4c6")),
("tide_keeper","turtle_talla",[(30,47),(50,47),(52,56),(57,68),(43,65),(40,69),(26,66),(28,55)],[(25,23),(30,19),(33,13),(40,19),(48,12),(53,19),(56,23)],("#354a60","#7eafbd","#d8efd3"))]
for i,(key,base,body,hat,colors) in enumerate(rows):
 im=Image.open(q/'art/heroes'/f'{base}.png').convert('RGBA')
 sheet=Image.new('RGBA',(320,80))
 a,b,c=colors
 for j in range(4):
  frame=im.crop((80*j,0,80*(j+1),80));d=ImageDraw.Draw(frame)
  y=max(-2,min(2,frame.getbbox()[3]-im.crop((0,0,80,80)).getbbox()[3]))
  d.polygon([(x,z+y) for x,z in body],fill=b,outline=a)
  d.polygon([(x,z+y) for x,z in hat],fill=c,outline=a)
  if i%3==0:
   for x in (32,40,48):d.line((x,50+y,x-2,61+y),fill=c,width=2)
  elif i%3==1:
   for x in (33,47):d.polygon([(x,49+y),(x+4,54+y),(x,59+y),(x-4,54+y)],fill=c,outline=a)
  else:
   d.line((29,51+y,40,58+y,51,51+y),fill=c,width=2)
   d.line((30,60+y,40,64+y,50,60+y),fill=c,width=2)
  sheet.alpha_composite(frame,(j*80,0))
 dest=out/f'{key}.png';sheet.save(dest,optimize=True)
 print(key,hashlib.sha256(dest.read_bytes()).hexdigest())
