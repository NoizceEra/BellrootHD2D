"""Ground-referenced motion strip from the actual in-game cells, not concept images."""
from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
import sys
root, output = map(Path, sys.argv[1:3])
slugs=("candlecap_mole","hushdraft_fennec")
names=("CANDLECAP MOLE","HUSHDRAFT FENNEC")
atlas=[Image.open(root/f"{s}.png") for s in slugs]
font=ImageFont.truetype(r"C:\Windows\Fonts\segoeuib.ttf",19)
frames=[]
for t,col in enumerate([4,5,6,7,8,9,4,5,6,7,8,9,0,10,11,12,13,13,0]):
    frame=Image.new("RGB",(640,343),"#eee5d4")
    pen=ImageDraw.Draw(frame)
    for i,src in enumerate(atlas):
        x=24+305*i
        pen.rounded_rectangle((x,18,x+285,320),14,fill=("#e5d3c4","#dfe5ed")[i],outline="#a99887",width=2)
        pen.text((x+142,36),names[i],font=font,fill="#443a39",anchor="mt")
        y=244
        pen.line((x+14,y+1,x+271,y+1),fill="#9a846d",width=2)
        for tick in range(22,270,18):
            pen.line((x+tick,y+2,x+tick,y+10),fill="#b5a38d",width=1)
        im=src.crop((col*128,2*128,(col+1)*128,3*128)).resize((179,179),Image.Resampling.NEAREST)
        px=x+82+min(t,11)*9
        frame.paste(im,(px-im.width//2,y-int(105*1.4)),im)
        pen.text((x+142,282),"EAST  /  WALK" if t<12 else ("TELL / STRIKE / RECOVERY" if col>=10 else "IDLE"),font=font,fill="#594c47",anchor="mt")
    frames.append(frame)
frames[0].save(output,save_all=True,append_images=frames[1:],loop=0,duration=[95]*12+[110,195,220,145,170,180,160],optimize=True,disposal=2)
