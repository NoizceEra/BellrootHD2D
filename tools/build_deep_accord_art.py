"""Original Deep Accord sprites and item icons; no external media."""
from pathlib import Path
from PIL import Image,ImageDraw
import math,hashlib
ROOT=Path(__file__).resolve().parents[1];OUT=ROOT/"art/underroot/deep";OUT.mkdir(parents=True,exist_ok=True)
def rat():
 im=Image.new("RGBA",(80,80));d=ImageDraw.Draw(im)
 d.line([(40,59),(53,65),(64,60),(67,53)],fill="#573c3c",width=5)
 d.line([(40,59),(53,65),(64,60),(67,53)],fill="#bd9d91",width=2)
 d.ellipse((25,54,34,66),fill="#463c40");d.ellipse((45,54,55,66),fill="#463c40")
 d.polygon([(29,30),(49,30),(56,58),(22,58)],fill="#293541",outline="#1b1d2c")
 d.polygon([(29,32),(40,45),(49,32),(50,56),(30,56)],fill="#b98b5a")
 d.line((24,49,53,49),fill="#443636",width=4)
 d.ellipse((17,7,34,26),fill="#4e3d43");d.ellipse((45,7,62,26),fill="#4e3d43")
 d.ellipse((20,10,31,23),fill="#bd958e");d.ellipse((48,10,59,23),fill="#bd958e")
 d.ellipse((24,13,56,39),fill="#998c80",outline="#433a41",width=2)
 d.polygon([(28,27),(40,40),(52,27)],fill="#c6ae98",outline="#6f5c55")
 d.rectangle((29,23,33,27),fill="#252633");d.rectangle((46,23,50,27),fill="#252633")
 d.ellipse((37,35,43,39),fill="#59414b")
 d.rectangle((49,38,59,51),fill="#a78154",outline="#45352e");d.line((54,39,54,51),fill="#e4d5b4",width=2)
 im.save(OUT/"rat.png")
def frame(kind,direction,col):
 im=Image.new("RGBA",(96,96));d=ImageDraw.Draw(im)
 theta=direction*math.pi/4
 phase=(col%4)*math.pi/2 if col<4 else (col-4)*math.pi/3
 bob=round(2*math.sin(phase)); stride=round(4*math.sin(phase)) if 4<=col<10 else 0
 strike=[0,4,8,4,0][col-10] if col>=10 else 0
 turn=math.sin(theta);front=math.cos(theta)
 def box(a,b,c,e,fill,outline=None):d.rectangle((a,b,c,e),fill=fill,outline=outline,width=1)
 def oval(a,b,c,e,fill,outline=None):d.ellipse((a,b,c,e),fill=fill,outline=outline,width=1)
 def line(points,fill,width):d.line(points,fill=fill,width=width)
 x=48+round(turn*3); y=48+bob
 dark="#263039"; bone="#d1c9a7"; rust="#8f7251"; green="#759078"; cyan="#9af0cb"
 if kind=="skeleton":
  for side in [-1,1]:
   k=x+side*8
   line([(k,y+10),(k+side*2+stride*side,y+23),(k+side*3,y+31)],dark,7)
   line([(k,y+10),(k+side*2+stride*side,y+23),(k+side*3,y+31)],bone,3)
   oval(k+side*3-4,y+28,k+side*3+4,y+34,bone,dark)
   line([(x+side*11,y-11),(x+side*20,y+2-strike),(x+side*22,y+12-strike)],dark,6)
   line([(x+side*11,y-11),(x+side*20,y+2-strike),(x+side*22,y+12-strike)],bone,3)
  line([(x,y-15),(x,y+12)],bone,5)
  for j in range(4):oval(x-12,y-12+j*5,x+12,y-6+j*5,bone,dark)
  oval(x-10,y+7,x+10,y+15,bone,dark)
  oval(x-13,y-37,x+13,y-14,bone,dark)
  if front>=-.2:
   ex=x+round(turn*6)
   oval(ex-8,y-29,ex-2,y-22,dark);oval(ex+2,y-29,ex+8,y-22,dark)
   box(ex-2,y-20,ex+2,y-18,dark)
  line([(x+22,y+10-strike),(x+31+round(turn*4),y-16-strike)],rust,4)
 elif kind=="husk":
  for side in [-1,1]:
   line([(x+side*8,y+8),(x+side*12+stride*side,y+30)],dark,13)
   line([(x+side*8,y+8),(x+side*12+stride*side,y+30)],green,8)
   line([(x+side*15,y-9),(x+side*25,y+9-strike)],dark,12)
   line([(x+side*15,y-9),(x+side*25,y+9-strike)],rust,7)
  d.polygon([(x-15,y-15),(x+15,y-13),(x+20,y+13),(x+5,y+18),(x-18,y+11)],fill="#536951",outline=dark)
  for j in range(5):line([(x-12+j*5,y-11),(x-16+j*7,y+12)],"#a9956f",2)
  oval(x-15,y-36,x+14,y-12,"#81917a",dark)
  if front>=-.2:
   ex=x+round(turn*6);box(ex-8,y-27,ex-4,y-24,cyan);box(ex+3,y-27,ex+7,y-24,cyan)
  for side in [-1,1]:line([(x+side*10,y-30),(x+side*19,y-41),(x+side*22,y-37)],rust,3)
 else:
  for side in [-1,1]:
   box(x+side*9-5,y+8,x+side*9+5,y+29,rust,dark)
   oval(x+side*9-6,y+26,x+side*9+7,y+34,"#5c554b",dark)
   oval(x+side*17-8,y-17,x+side*17+8,y-2,rust,dark)
   box(x+side*23-5,y-5-strike,x+side*23+5,y+17-strike,"#a99a78",dark)
  d.polygon([(x-16,y-18),(x+16,y-18),(x+19,y+8),(x+10,y+16),(x-10,y+16),(x-19,y+8)],fill="#9c865f",outline=dark)
  oval(x-9,y-12,x+9,y+6,"#343f45",dark);oval(x-5,y-8,x+5,y+2,cyan)
  box(x-12,y-35,x+12,y-18,"#b6a47f",dark)
  if front>=-.2:
   ex=x+round(turn*6);box(ex-9,y-29,ex+9,y-24,dark);box(ex-5,y-28,ex+5,y-25,cyan)
  line([(x-7,y-35),(x-10,y-42),(x-13,y-42)],rust,3)
  line([(x+7,y-35),(x+10,y-42),(x+13,y-42)],rust,3)
 return im
rat()
for kind in ["skeleton","husk","automaton"]:
 atlas=Image.new("RGBA",(1440,768));unique=set()
 for direction in range(8):
  for col in range(15):
   im=frame(kind,direction,col);b=im.getbbox();assert b and b[0]>0 and b[1]>0 and b[2]<96 and b[3]<96,(kind,b)
   atlas.paste(im,(col*96,direction*96));unique.add(hashlib.sha256(im.tobytes()).digest())
 assert len(unique)>15
 atlas.save(OUT/(kind+".png"));print(kind,len(unique),"distinct cells")
# Item icons, ordered to match explicit catalog order documented below.
ids=["rootglass","reed_fibre","silt_pearl","brass_fragment","memory_thread","bone_dust","lantern_resin","spring_coil","accord_lantern","silt_salve","rootglass_sabre","siltbound_staff","ratchet_bow","hollow_maul","accord_blades","veilcoat","siltguard_mail","brassward_helm","memory_charm","repair_key"]
atlas=Image.new("RGBA",(200,160))
for i,id in enumerate(ids):
 im=Image.new("RGBA",(40,40));d=ImageDraw.Draw(im)
 c=["#86dbc8","#96aa6f","#e3d1be","#bb9965","#ac92ca","#d5caa5","#e4aa59","#998a73"][i%8]
 edge="#303442"; hi="#f0e0ad"
 if i<8:
  d.polygon([(20,5),(32,15),(29,30),(15,34),(7,22),(10,11)],fill=c,outline=edge)
  d.line([(10,11),(20,9),(28,16)],fill=hi,width=2)
 elif i in [8,9]:
  d.rectangle((11,12,29,32),fill=c,outline=edge,width=2);d.rectangle((15,16,25,28),fill=hi);d.arc((13,4,27,16),180,360,fill=c,width=3)
 elif 10<=i<=14:
  if i==12:
   d.arc((5,4,33,34),-85,85,fill=c,width=5);d.line((20,5,20,34),fill=hi,width=1)
  else:
   d.line((9,32,30,9),fill=edge,width=7);d.line((9,32,30,9),fill=c,width=4)
   d.line((16,24,24,32),fill=hi,width=3)
   if i==13:d.rectangle((22,5,35,17),fill=c,outline=edge,width=2)
   elif i==14:d.line((31,32,10,10),fill=c,width=4)
   else:d.polygon([(30,4),(35,7),(30,16),(24,15)],fill=hi,outline=edge)
 elif i<18:
  d.polygon([(12,7),(28,7),(36,15),(29,23),(28,34),(12,34),(11,23),(4,15)],fill=c,outline=edge);d.line((20,9,20,32),fill=hi,width=2)
  if i==17:d.rectangle((11,17,29,21),fill=edge)
 else:
  d.ellipse((7,5,30,28),fill=c,outline=edge,width=3);d.ellipse((14,12,23,21),fill=edge)
  d.line((20,28,30,36),fill=hi,width=4)
 atlas.paste(im,((i%5)*40,(i//5)*40))
atlas.save(OUT/"items.png")
print("DEEP_ART_PASS 3 atlases 360 frames, rat sprite, 20 icons")
