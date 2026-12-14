"""Original crisp woven runner patterns, one per royal interior."""
from pathlib import Path
from PIL import Image,ImageDraw
out=Path(__file__).resolve().parents[1]/"art/royal_interiors"
styles={"hearth":("#41685d","#d4b37e"),"guildhall":("#416478","#b8d9da"),"archive":("#63517d","#d2bf99"),"court":("#794f40","#e2bc70"),"exchangehall":("#885249","#f1cd94"),"foundry":("#3b686e","#c3e5dd"),"conservatory":("#557449","#e8c5d4"),"embassyhall":("#675681","#dfbada"),"freighthall":("#80613b","#d5af69"),"observatory":("#3c5275","#d1dcf1"),"posthouse":("#446d65","#e8c481")}
for i,(kind,(base,trim)) in enumerate(styles.items()):
 im=Image.new("RGB",(64,96),base);d=ImageDraw.Draw(im)
 d.rectangle((2,2,61,93),outline=trim,width=2);d.rectangle((6,6,57,89),outline=trim,width=1)
 for y in range(10,90,8):
  for x in [9,54]:d.polygon([(x,y-2),(x+2,y),(x,y+2),(x-2,y)],fill=trim)
 for y in [25,48,71]:
  x=32;r=8 if y==48 else 5
  d.polygon([(x,y-r),(x+r,y),(x,y+r),(x-r,y)],outline=trim,width=2)
  if i%3==0:d.line((x-r+3,y,x+r-3,y),fill=trim,width=1);d.line((x,y-r+3,x,y+r-3),fill=trim,width=1)
  elif i%3==1:d.ellipse((x-2,y-2,x+2,y+2),fill=trim)
  else:d.line((x-3,y+2,x+3,y-2),fill=trim,width=2)
 for y in [1,94]:
  for x in range(4,61,4):d.line((x,y,x+1,y),fill=trim)
 im.save(out/("rug_"+kind+".png"))
