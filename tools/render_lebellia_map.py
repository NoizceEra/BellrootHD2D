"""Generate the Lebellia atlas directly from the canonical city layout.
Run: python tools/render_lebellia_map.py
Both PNG (runtime) and SVG (editable source) derive from the same coordinates.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import json, html
ROOT=Path(__file__).resolve().parents[1]
layout=json.loads((ROOT/"content/regions/lebellia.json").read_text(encoding="utf-8"))
W,H=1280,1190
scale=7
cx,cy=640,610
w,h=layout["size"]
im=Image.new("RGB",(W,H),"#293e36")
draw=ImageDraw.Draw(im)
font=ROOT/"art/fonts/Briarhand-Bold.ttf"
svg=[f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">']
def rect(box,fill,outline=None,width=1,radius=0):
    box=tuple(map(round,box))
    draw.rounded_rectangle(box,radius,fill=fill,outline=outline,width=width)
    x,y,X,Y=box
    svg.append(f'<rect x="{x}" y="{y}" width="{X-x}" height="{Y-y}" rx="{radius}" fill="{fill}" stroke="{outline or "none"}" stroke-width="{width}"/>')
def line(points,fill,width=1):
    draw.line(points,fill=fill,width=width)
    svg.append(f'<polyline points="{" ".join(f"{x},{y}" for x,y in points)}" fill="none" stroke="{fill}" stroke-width="{width}"/>')
def circle(x,y,r,fill,outline=None,width=1):
    draw.ellipse((x-r,y-r,x+r,y+r),fill=fill,outline=outline,width=width)
    svg.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" stroke="{outline or "none"}" stroke-width="{width}"/>')
def polygon(points,fill,outline=None):
    draw.polygon(points,fill=fill,outline=outline)
    svg.append(f'<polygon points="{" ".join(f"{x},{y}" for x,y in points)}" fill="{fill}" stroke="{outline or "none"}"/>')
def text(x,y,s,size,fill="#483928"):
    draw.text((x,y),s,font=ImageFont.truetype(str(font),size),fill=fill,anchor="mm")
    svg.append(f'<text x="{x}" y="{y}" text-anchor="middle" dominant-baseline="central" font-family="Georgia,serif" font-weight="bold" font-size="{size}" fill="{fill}">{html.escape(s)}</text>')
def pt(x,z):return cx+x*scale,cy+z*scale
def area(x,z,ww,dd,fill,outline=None,width=1,radius=0):
    a=pt(x-ww/2,z-dd/2);b=pt(x+ww/2,z+dd/2)
    rect((*a,*b),fill,outline,width,radius)
rect((0,0,W,H),"#293e36")
rect((22,22,W-22,H-22),"#e7d4ac","#b28e56",5,16)
rect((38,38,W-38,H-38),"#e7d4ac","#806340",2,8)
text(cx,74,"LEBELLIA",60)
text(cx,122,"THE CITY OF A THOUSAND CHIMES",24,"#775d40")
area(0,0,w,h,"#7b8b5c","#594e3c",9,4)
for district in layout["districts"]:
    area(district["x"],district["z"],district.get("width",35),district.get("depth",29),district["color"],"#776847",1,5)
for x in [-19,19,-57,57]:area(x,0,4.5,h-5,"#cdb893")
for z in [-18,18,-52,52]:area(0,z,w-5,4.5,"#cdb893")
area(0,0,34,34,"#d3bf95","#8a724c",2,8)
for r,col in [(105,"#b3a47f"),(79,"#e1cba2"),(35,"#507472")]:
    circle(cx,cy,r,col,"#99784c",3)
# Heartroot occupies the same 12x12 reserved footprint as the runtime.
circle(cx,cy,42,"#71513b","#493828",3)
for dx,dy,r in [(-25,-9,25),(25,-9,24),(0,-27,27),(0,15,27),(-12,8,25),(15,8,23)]:
    circle(cx+dx,cy+dy,r,"#537d4c","#3d5c38",2)
circle(cx,cy,12,"#9b764c","#5b422f",3)
for dx,dy in [(-7,0),(7,0),(0,-7),(0,7)]:
    line([(cx,cy),(cx+dx*4,cy+dy*4)],"#b08b5b",3)
for b in layout["buildings"]:
    x,z=b["x"],b["z"];ww,dd=b["w"],b["d"]
    a,c=pt(x-ww/2,z-dd/2);X,Y=pt(x+ww/2,z+dd/2)
    rect((a+4,c+5,X+4,Y+5),"#46513c",radius=3)
    rect((a,c,X,Y),"#ddc8a2","#5a4835",2,2)
    polygon([(a-2,c+5),((a+X)/2,c-7),(X+2,c+5),(X+2,Y-6),((a+X)/2,Y+2),(a-2,Y-6)],b["roof"],"#4f4234")
    line([((a+X)/2,c-7),((a+X)/2,Y+2)],"#e1c59a",2)
    for ratio in [.25,.5,.75]:
        yy=c+(Y-c)*ratio
        line([(a+4,yy),((a+X)/2-3,yy+3)],"#c5ab86")
        line([((a+X)/2+3,yy+3),(X-4,yy)],"#c5ab86")
for x in [-71,71]:
    for z in [-65,65]:
        px,py=pt(x,z);circle(px,py,9,"#4c7370","#504632",2)
for x in [-55,55]:
    for z in range(-48,49,8):
        px,py=pt(x,z);circle(px+2,py+2,7,"#365340");circle(px,py,6,"#507a50","#385a3b")
# Label actual district center. Narrow outer wards use vertical stacks.
for district in layout["districts"]:
    x,y=pt(district["x"],district["z"]);name=district["name"]
    if district["id"] in ("embassy","exchange"):
        parts=name.split(); labelw=83; labelh=51
        rect((x-labelw/2,y-labelh/2,x+labelw/2,y+labelh/2),"#f0dfb5","#805d3e",2,6)
        for i,word in enumerate(parts):text(x,y+(i-.5)*20,word,16)
    else:
        labelw=max(130,round(ImageFont.truetype(str(font),20).getlength(name))+24)
        rect((x-labelw/2,y-15,x+labelw/2,y+15),"#f0dfb5","#805d3e",2,6)
        text(x,y,name,20)
rect((cx-100,cy+69,cx+100,cy+99),"#f0dfb5","#805d3e",2,6)
text(cx,cy+84,"Heartroot Plaza",20)
ax,ay=pt(*layout["arrival"]);circle(ax,ay,7,"#f7d888","#53412b",2)
text(1175,163,"N",25)
polygon([(1175,180),(1166,212),(1175,206),(1184,212)],"#bd985b","#654b31")
text(cx,1137,f'{w} × {h} world units • 12 wards + Heartroot Plaza • Gold marker: city arrival',22)
svg.append("</svg>")
out=ROOT/"art/living_world"
im.save(out/"lebellia_town.png",optimize=True)
(out/"lebellia_town.svg").write_text("".join(svg),encoding="utf-8")
print("LEBELLIA_ATLAS",im.size,"wards",len(layout["districts"]),"buildings",len(layout["buildings"]))
