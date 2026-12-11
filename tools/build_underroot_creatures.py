"""Original direction-aware pixel creature art. 8 directions x 15 frames.
Orthographic projected primitives, hand-authored silhouettes, deterministic motion.
Not derived from external media. Compatible atlas dimensions; preview only.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import math,json,hashlib
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"art/underroot/creatures"
SPECS={
"sporeling":("underroot","cap","#449b83","#c5e5a0"),
"root_crawler":("underroot","crawler","#94724d","#bbdc8d"),
"lantern_moth":("underroot","moth","#6a719c","#ffe1a0"),
"stream_skitter":("underroot","crab","#377e91","#a1f4df"),
"hollow_sentinel":("underroot","golem","#6b7968","#9cf1b7"),
"mossback_guardian":("underroot","beast","#527d4c","#d9dc93"),
"rootglass_warden":("underroot","boss","#44596a","#94f8df"),
"brasswing_scarab":("lebellia","beetle","#b67b47","#f3d783"),
"galeveil_ray":("cloudgrove","ray","#658cba","#e1f7ff"),
"fen_lantern_crab":("reedmarsh","crab","#716683","#e8b4f0"),
}
def shade(color,f):
 c=tuple(bytes.fromhex(color.lstrip("#")));return tuple(max(0,min(255,round(x*f))) for x in c)
def frame(kind,base,glow,d,col,size):
 im=Image.new("RGBA",(size,size));draw=ImageDraw.Draw(im);parts=[]
 theta=d*math.pi/4;co=math.cos(theta);si=math.sin(theta)
 phase=col/4*math.tau if col<4 else (col-4)/6*math.tau
 bob=.035*math.sin(phase) if col<10 else [.02,.13,-.06,.03,-.12][col-10]
 lean=0 if col<10 else [0,-.1,.17,.08,-.05][col-10]
 def project(x,y,z):
  X=x*co-y*si;Y=x*si+y*co
  scale=size*.32
  return (size*.5+X*scale,size*.77+Y*scale*.48-z*scale),Y
 def oval(x,y,z,rx,rz,c):
  (px,py),depth=project(x,y+lean,z+bob)
  sc=size*.32
  parts.append((depth, "ellipse",(round(px-rx*sc),round(py-rz*sc),round(px+rx*sc),round(py+rz*sc)),c))
 def line(a,b,width,c):
  p1,y1=project(a[0],a[1]+lean,a[2]+bob);p2,y2=project(b[0],b[1]+lean,b[2]+bob)
  parts.append(((y1+y2)/2,"line",([tuple(map(round,p1)),tuple(map(round,p2))],max(2,round(width*size*.32))),c))
 def eyes(z,y=-.33,spread=.13):
  for x in [-spread,spread]:oval(x,y,z,.075,.075,glow)
 def legs(n=3,width=.52):
  for side in [-1,1]:
   for i in range(n):
    y=-.36+i*.34; lift=.14*math.sin(phase+side*i+side) if 4<=col<10 else 0
    line((side*.24,y,.36),(side*width,y-.12,.18+lift),.1,base)
    line((side*width,y-.12,.18+lift),(side*(width+.13),y-.24,.035),.075,base)
 if kind=="cap":
  oval(0,0,.40,.27,.38,"#d3c09b");oval(0,.02,.82,.61,.26,base);oval(0,.01,.95,.47,.18,glow)
  for x,y in [(-.3,-.15),(.28,-.1),(0,.28)]:oval(x,y,1.02,.07,.05,"#fff0c2")
  eyes(.46);legs(2,.31)
 elif kind in ("crawler","beetle"):
  legs(3,.60)
  for y in [.42,.10,-.21]:oval(0,y,.43,.40,.30,base)
  if kind=="crawler":
   for y in [.43,.1,-.21]:line((-.24,y,.62),(.24,y+.08,.68),.055,glow)
  else:
   oval(0,.14,.57,.39,.28,glow);line((0,-.2,.69),(0,.52,.69),.07,base)
  oval(0,-.47,.35,.24,.2,"#384740");eyes(.42,-.67)
  for side in [-1,1]:line((side*.12,-.48,.45),(side*.29,-.83,.7),.04,glow)
 elif kind in ("moth","ray"):
  flap=.18*math.sin(phase) if col<10 else .28
  for side in [-1,1]:
   oval(side*.48,.04,1.02+flap,.46,.24,base);oval(side*.56,.02,1.07+flap,.22,.12,glow)
   line((side*.18,.12,.97),(side*.87,.32,1.12+flap),.07,base)
  oval(0,0,.96,.21,.43,base);oval(0,-.31,1.12,.21,.19,glow);eyes(1.14,-.51,.10)
  if kind=="ray":line((0,.26,.87),(0,.95,.65),.09,base)
  else:
   for side in [-1,1]:line((side*.08,-.4,1.2),(side*.32,-.63,1.55),.04,glow)
 elif kind=="crab":
  legs(3,.55);oval(0,0,.38,.45,.26,base);oval(0,.07,.57,.35,.18,glow)
  for side in [-1,1]:
   line((side*.3,-.22,.35),(side*.61,-.53,.36),.12,base);oval(side*.67,-.55,.39,.2,.15,base)
   line((side*.67,-.55,.44),(side*.78,-.78,.52),.07,glow)
  eyes(.49,-.35)
 elif kind in ("golem","boss"):
  k=1.18 if kind=="boss" else 1.
  for side in [-1,1]:
   oval(side*.23,0,.19,.18,.23,base);line((side*.24,0,.35),(side*.25,0,.71),.22,base)
   oval(side*.48,0,.95,.22,.23,base);line((side*.45,0,.95),(side*.68,-.13,.48 if col<10 else .67),.21,base)
   oval(side*.68,-.13,.48 if col<10 else .67,.21,.21,base)
  oval(0,0,.88,.43*k,.45,base);oval(0,-.18,.93,.17,.24,glow);oval(0,-.02,1.43,.29,.24,base);eyes(1.45,-.26)
  if kind=="boss":
   for side in [-1,1]:
    line((side*.16,.06,1.58),(side*.42,.08,1.91),.11,glow);oval(side*.48,.08,1.03,.15,.21,glow)
 elif kind=="beast":
  legs(2,.42);oval(0,.08,.59,.57,.40,base);oval(0,-.4,.58,.3,.27,base);eyes(.62,-.66)
  for x in [-.24,0,.24]:oval(x,.1,1.03,.18,.2,glow)
  line((0,.48,.49),(0,.88,.65),.12,base)
 # painter depth order with outlines and a top-light highlight.
 for depth,typ,shape,c in sorted(parts,key=lambda a:a[0]):
  dark=shade(c,.35);mid=shade(c,.92);hi=shade(c,1.2)
  if typ=="ellipse":
   x0,y0,x1,y1=shape;draw.ellipse(shape,fill=mid,outline=dark,width=max(1,size//96))
   if x1-x0>5 and y1-y0>5:draw.ellipse((x0+2,y0+2,x0+(x1-x0)*.63,y0+(y1-y0)*.46),fill=hi)
  else:
   coords,width=shape;draw.line(coords,fill=dark,width=width+2);draw.line(coords,fill=mid,width=width)
 return im
def build():
 OUT.mkdir(parents=True,exist_ok=True);records=[]
 for key,(region,kind,base,glow) in SPECS.items():
  size=192 if kind=="boss" else 96
  atlas=Image.new("RGBA",(15*size,8*size));unique=set()
  for d in range(8):
   for col in range(15):
    im=frame(kind,base,glow,d,col,size);bbox=im.getbbox();assert bbox and bbox[0]>0 and bbox[1]>0 and bbox[2]<size and bbox[3]<size,(key,d,col,bbox)
    atlas.paste(im,(col*size,d*size));unique.add(hashlib.sha256(im.tobytes()).digest())
  assert len(unique)>25,(key,len(unique))
  dest=OUT/(key+".png");atlas.save(dest,optimize=True)
  records.append(dict(id=key,region=region,cell=size,frames=120,unique_frames=len(unique),file=dest.name,sha256=hashlib.sha256(dest.read_bytes()).hexdigest()))
 (OUT/"manifest.json").write_text(json.dumps({"schema":1,"style":"original projected pixel prototype","records":records},indent=2)+"\n")
 print("CREATURE_PASS",len(records),sum(r["frames"] for r in records),"frames")
if __name__=="__main__":build()
