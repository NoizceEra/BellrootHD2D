"""Original exterior NPC sprites, 15x8 native 80px animation cells.
These are not selectable player species or flight-capable avatars."""
from pathlib import Path
import hashlib,json,math
from PIL import Image,ImageDraw
from build_lebellia_guard_sheets import rect,oval,poly,line,motion,view,PAD,GROUND_Y,CELL
OUT=Path(__file__).resolve().parents[1]/"art/heroes"
INK="#292331"
PALE="#f5dfae"
COLORS={
 "squirrel":("#78402d","#bd7244","#e5a76c","#5c824c","#a4b472"),
 "raven":("#232b40","#44516d","#7f92ad","#724f69","#c3958b"),
 "falcon":("#6c503a","#b58e65","#f1dcab","#3b7279","#91c5b3")
}
def frame(species,direction,col):
 dark,mid,light,cloth,trim=COLORS[species]
 side,depth,back,profile=view(direction)
 bob,stride,swing,reach,lean=motion(col)
 cx=40+side*2+lean*side
 y=47+bob
 im=Image.new("RGBA",(CELL+PAD*2,CELL+PAD*2))
 d=ImageDraw.Draw(im)
 # Recognizable large squirrel plume, or long folded bird tail.
 sx=-1 if side>=0 else 1
 if species=="squirrel":
  tx=cx+sx*18
  oval(d,(tx-12,y-36,tx+12,y+7),dark,INK,2)
  oval(d,(tx-9,y-34,tx+9,y+3),mid,INK)
  poly(d,((tx-6,y-30),(tx+5,y-32),(tx+8,y-14),(tx+3,y-8),(tx-3,y-19)),light,None)
  line(d,((tx,y+4),(cx,y+9)),dark,5)
 else:
  poly(d,((cx-12,y-1),(cx+12,y-1),(cx+side*8+7,y+18),(cx+side*8-7,y+18)),dark,INK)
  for dx in [-5,1,7]:line(d,((cx+dx,y+3),(cx+side*8+dx,y+15)),mid)
 # Feet and trousers.
 for sign in [-1,1]:
  x=cx+sign*7+sign*stride
  rect(d,(x-4,y+7,x+4,GROUND_Y-4),dark)
  if species=="squirrel":oval(d,(x-6,GROUND_Y-6,x+7,GROUND_Y),mid)
  else:
   poly(d,((x-4,GROUND_Y-6),(x+3,GROUND_Y-6),(x+6,GROUND_Y),(x,GROUND_Y-2),(x-6,GROUND_Y)), "#b98747")
 # Layered work tunic and satchel.
 poly(d,((cx-15,y-20),(cx+15,y-20),(cx+17,y+8),(cx+8,y+14),(cx-9,y+14),(cx-17,y+8)),cloth,INK)
 poly(d,((cx-13,y-17),(cx-7,y-15),(cx-8,y+9),(cx-13,y+7)),trim,None)
 line(d,((cx-14,y+5),(cx+14,y+5)),dark,3)
 line(d,((cx-12,y-17),(cx+12,y+5)), "#8e633b",3)
 rect(d,(cx+7,y+1,cx+16,y+12),"#a87a4b")
 rect(d,(cx+7,y+1,cx+16,y+4),PALE)
 # Wings vs fur arms. No actual aerial mechanics.
 for sign in [-1,1]:
  ax=cx+sign*(16+(reach//3 if sign==1 else 0))
  ay=y-12+sign*swing
  if species=="squirrel":
   oval(d,(ax-5,ay-3,ax+5,ay+15),mid)
   oval(d,(ax-4,ay+10,ax+4,ay+16),light)
  else:
   poly(d,((ax-sign*4,ay-5),(ax+sign*7,ay),(ax+sign*5,ay+17),(ax-sign*3,ay+12)),dark)
   for k in range(3):line(d,((ax+sign*k,ay+3+k*3),(ax+sign*4,ay+8+k*3)),mid)
 # Head; same anatomical identity from all eight directions.
 hx=cx+side*(6 if profile else 3)
 if species=="squirrel":
  for sign in [-1,1]:
   poly(d,((hx+sign*9-5,y-33),(hx+sign*10,y-51),(hx+sign*9+5,y-34)),mid)
   poly(d,((hx+sign*9-2,y-36),(hx+sign*10,y-45),(hx+sign*9+2,y-36)),light,None)
  oval(d,(hx-15,y-44,hx+15,y-17),mid,INK,2)
  if not back:
   oval(d,(hx+side*5-10,y-30,hx+side*5+10,y-18),light)
   oval(d,(hx+side*9-2,y-25,hx+side*9+2,y-22),INK)
 else:
  oval(d,(hx-15,y-45,hx+15,y-17),mid,INK,2)
  if species=="falcon":
   poly(d,((hx-13,y-35),(hx+12,y-35),(hx+11,y-19),(hx,y-17),(hx-11,y-22)),light,None)
  if not back:
   bx=hx+side*9
   poly(d,((bx-6,y-28),(bx+6,y-28),(bx+side*5,y-21),(bx+side*2,y-17)), "#c08b44" if species=="falcon" else dark,INK)
   if species=="falcon":line(d,((hx-11,y-33),(hx-8,y-29),(hx-7,y-23)),dark,3)
 if not back:
  for ex in ([hx+side*8] if profile else [hx-8,hx+8]):
   oval(d,(ex-3,y-36,ex+3,y-30),INK)
   rect(d,(ex-1,y-35,ex,y-34),"#fff5df",None)
 else:line(d,((hx-8,y-39),(hx+6,y-40)),light)
 # Worker's kerchief and occasional gesture.
 poly(d,((cx-13,y-19),(cx+12,y-19),(cx+7,y-13),(cx-4,y-10)),trim,INK)
 if col>=10 and col<14:line(d,((cx+17,y-5),(cx+23+reach//2,y-13)),PALE,2)
 if col==14:line(d,((cx+18,y-37),(cx+23,y-42)),PALE,2)
 scaled=im.resize((98,98),Image.Resampling.NEAREST)
 cell=Image.new("RGBA",(80,80))
 cell.alpha_composite(scaled,(40-round((40+PAD)*.875),GROUND_Y-round((GROUND_Y+PAD)*.875)))
 box=cell.getbbox()
 assert box and box[0]>0 and box[1]>0 and box[2]<80 and box[3]<80,(species,direction,col,box)
 return cell
def main():
 records=[]
 for species in COLORS:
  atlas=Image.new("RGBA",(1200,640))
  hashes=set()
  for direction in range(8):
   for col in range(15):
    c=frame(species,direction,col);hashes.add(hashlib.sha256(c.tobytes()).hexdigest())
    atlas.alpha_composite(c,(col*80,direction*80))
  assert len(hashes)>=60,(species,len(hashes))
  dest=OUT/("woodland_"+species+".png");atlas.save(dest,optimize=True)
  records.append({"species":species,"file":str(dest.name),"frames":120,"unique":len(hashes),"sha256":hashlib.sha256(dest.read_bytes()).hexdigest()})
 (OUT/"woodland_species_manifest.json").write_text(json.dumps({"original_procedural_art":True,"dimensions":[1200,640],"records":records},indent=2)+"\n")
 print(json.dumps(records))
if __name__=="__main__":main()
