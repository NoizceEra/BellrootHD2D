from PIL import Image,ImageDraw
from pathlib import Path
import sys
q=Path(sys.argv[1]);o=Path(sys.argv[2]);o.mkdir(parents=True,exist_ok=True)
rows=[
('north','owl_wayfinder',[(28,44),(52,44),(61,56),(49,68),(40,60),(25,67),(20,55)],[(23,24),(30,14),(40,9),(53,17),(58,24)],'#789bb7','#eedfbd'),
('northeast','gatherer',[(29,47),(51,47),(56,55),(58,65),(41,69),(23,65),(26,55)],[(23,24),(26,18),(38,14),(48,17),(57,24)],'#6daba0','#e3efbc'),
('southeast','farmer',[(28,46),(52,46),(55,59),(47,69),(36,64),(23,67)],[(19,23),(28,16),(51,15),(61,22),(52,26),(27,26)],'#bba357','#f7dba6'),
('south','npc_underroot_fen',[(29,44),(51,44),(56,54),(52,65),(39,69),(27,63),(23,54)],[(25,25),(26,17),(40,10),(54,17),(55,25)],'#998274','#d7c8a4'),
('southwest','turtle_talla',[(29,48),(51,48),(55,59),(61,65),(48,69),(40,63),(25,68),(25,55)],[(23,24),(29,13),(36,18),(43,11),(51,18),(58,24)],'#729354','#e4db8c'),
('west','merchant',[(28,45),(51,45),(57,54),(51,63),(42,69),(31,65),(24,55)],[(23,24),(23,20),(33,14),(50,13),(59,21),(52,25)],'#bd8a54','#f5cf85'),
('northwest','owl_archivist',[(29,43),(51,43),(61,51),(57,66),(46,60),(40,69),(32,60),(23,66),(20,51)],[(23,24),(28,17),(34,20),(40,8),(46,20),(53,17),(58,24)],'#897ba9','#e3d4ea')]
for i,(id,base,body,hat,b,c) in enumerate(rows):
 im=Image.open(q/'art/heroes'/f'{base}.png').convert('RGBA').crop((0,0,80,80))
 d=ImageDraw.Draw(im);d.polygon(body,fill=b,outline='#493a37');d.polygon(hat,fill=c,outline='#493a37')
 if i%2==0:
  for x in (32,40,48):d.line((x,50,x-2,62),fill=c,width=2)
 else:d.line((29,49,40,58,51,49),fill=c,width=2)
 im.save(o/f'crown_{id}.png',optimize=True)
