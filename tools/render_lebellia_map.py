"""Render labeled raster city atlas using Godot-rasterized SVG and Bellroot font."""
from pathlib import Path
import json,sys
from PIL import Image,ImageDraw,ImageFont
root=Path(__file__).resolve().parents[1]
src=Path(sys.argv[1]); dest=Path(sys.argv[2])
data=json.loads((root/"content/regions/lebellia.json").read_text(encoding="utf-8"))
im=Image.open(src).convert("RGB")
assert im.size==(1280,1150)
d=ImageDraw.Draw(im)
font=root/"art/fonts/Briarhand-Bold.ttf"
def text(x,y,s,size,fill="#453826",anchor="mm"):
    d.text((x,y),s,font=ImageFont.truetype(str(font),size),fill=fill,anchor=anchor)
# Godot's SVG renderer omits text; paint typography with the shipped font.
text(640,75,"LEBELLIA",62)
text(640,126,"THE CITY OF A THOUSAND CHIMES",26,"#786044")
for row in data["districts"]:
    x=640+row["x"]*8
    y=614+row["z"]*8
    text(x,y,row["name"],24)
text(640,705,"Grand Bell Plaza",23)
text(1168,220,"N",24)
text(640,1098,"120 × 108 world units  •  North up  •  Gold marker: city arrival",24)
# Marginal decoration and recognizable wayfinding marks.
for x in (100,1180):
    d.line((x,285,x,965),fill="#9a7d50",width=2)
    for y in (285,965):
        d.polygon([(x,y-10),(x+8,y),(x,y+10),(x-8,y)],fill="#9a7d50")
# add roof ridge accents so wards have their own identifiable visual texture.
for b in data["buildings"]:
    x=640+b["x"]*8; y=614+b["z"]*8; w=b["w"]*8; h=b["d"]*8
    for v in (-.24,0,.24):
        yy=round(y+h*v)
        d.line((round(x-w*.38),yy,round(x-4),yy+4),fill="#cbb290",width=1)
        d.line((round(x+4),yy+4,round(x+w*.38),yy),fill="#cbb290",width=1)
dest.parent.mkdir(parents=True,exist_ok=True)
im.save(dest,optimize=True)
print("LEBELLIA_ATLAS",dest,im.size)
