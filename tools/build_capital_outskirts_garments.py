from pathlib import Path
from PIL import Image,ImageDraw
import sys
q=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
rows=[('rootwarden','turtle_bracken',[(27,46),(51,46),(56,57),(47,67),(40,61),(27,69),(23,55)],[(25,24),(29,16),(39,10),(49,17),(56,24)],'#876b48','#d4c083'),('silkweaver','owl_archivist',[(29,43),(51,43),(60,50),(58,63),(46,61),(40,69),(32,60),(22,64),(20,50)],[(23,24),(24,17),(34,20),(40,10),(48,20),(56,15),(57,24)],'#9c77a0','#e4d5bd'),('orchardkeeper','farmer',[(29,47),(51,47),(54,55),(60,65),(49,68),(36,64),(25,68),(24,55)],[(22,24),(19,21),(29,15),(50,14),(61,21),(53,25)],'#819c58','#efce85')]
for key,base,body,hat,b,c in rows:
 im=Image.open(q/'art/heroes'/f'{base}.png').convert('RGBA').crop((0,0,80,80));d=ImageDraw.Draw(im)
 d.polygon(body,fill=b,outline='#493c32');d.polygon(hat,fill=c,outline='#493c32')
 d.line((29,49,40,58,51,49),fill=c,width=2)
 d.rectangle((37,56,43,64),fill=c,outline='#493c32')
 im.save(out/f'{key}.png',optimize=True)
