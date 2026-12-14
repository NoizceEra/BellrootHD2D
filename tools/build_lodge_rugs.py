"""Original pixel woven rugs for the eight nonroyal lodging palettes."""
from PIL import Image,ImageDraw
from pathlib import Path
out=Path(__file__).resolve().parents[1]/"art/hospitality_lodgings"
styles={"woodland":("#8c4c52","#d3b28b"),"sky":("#477c9f","#d4dbc4"),"marsh":("#4e7452","#bbdcc5"),"root":("#63527f","#d7b472"),"amber":("#8c683d","#e2bc6c"),"glass":("#3f737b","#a9e4dc"),"ember":("#6e3c37","#e7a874"),"star":("#574f81","#b5c7e4")}
for i,(k,(base,trim)) in enumerate(styles.items()):
 im=Image.new("RGB",(96,64),base);d=ImageDraw.Draw(im)
 d.rectangle((2,2,93,61),outline=trim,width=2);d.rectangle((6,6,89,57),outline=trim)
 for x in range(13,86,10):
  for y in [10,53]:d.polygon([(x,y-2),(x+2,y),(x,y+2),(x-2,y)],fill=trim)
 for x,r in [(25,7),(48,12),(71,7)]:
  d.polygon([(x,32-r),(x+r,32),(x,32+r),(x-r,32)],outline=trim,width=2)
  if i%2:d.ellipse((x-2,30,x+2,34),fill=trim)
  else:d.line((x-3,32,x+3,32),fill=trim);d.line((x,29,x,35),fill=trim)
 im.save(out/("rug_"+k+".png"))
