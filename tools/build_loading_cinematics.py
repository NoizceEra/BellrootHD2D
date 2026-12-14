"""Convert six authored regional illustrations into bounded WebP assets.
Compose real 80x80 hero frames into a decorative 20-frame sprite strip per
region. No video, WebGL, gameplay simulation, or additional runtime dependency."""
from pathlib import Path
from PIL import Image, ImageDraw
import argparse,json,hashlib
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"web/loading-lore"
REGIONS={
 "chimecross":("knight","blades","spar"),
 "cloudgrove":("owl_wayfinder","archer","walk"),
 "lebellia":("lebellia_guard_frog","lebellia_guard_owl","spar"),
 "willowmere":("turtle_bracken","turtle_orra_work","walk"),
 "underroot":("salamander_marl","npc_underroot_fen","spar"),
 "great-plains":("fox_rowan","bow","walk"),
}
def webp_bounded(im,path,size,quality,cap):
 im=im.resize(size,Image.Resampling.LANCZOS).convert("RGB")
 while True:
  im.save(path,"WEBP",quality=quality,method=6)
  if path.stat().st_size<=cap:break
  quality-=5
  if quality<35:raise RuntimeError(f"image budget {path}")
 return path.stat().st_size
def sprite_strip(key,first,second,mode):
 sheets=[Image.open(ROOT/"art/heroes"/(n+".png")).convert("RGBA") for n in (first,second)]
 assert all(im.size==(1200,640) for im in sheets)
 # 160 x 80 frame, 20 frames. Walking then idle; sparring uses 10-13.
 strip=Image.new("RGBA",(160*20,80))
 seqs=([0,1,2,3,4,5,6,7,8,9,10,11,12,13,0,1,2,3,0,0],
       [0,1,2,3,4,5,6,7,8,9,0,0,14,0,10,11,12,13,0,0]) if mode=="spar" else (
       [0,1,4,5,6,7,8,9,4,5,6,7,8,9,0,1,2,3,0,1],
       [2,3,6,7,8,9,4,5,6,7,8,9,4,5,2,3,0,1,2,3])
 for f in range(20):
  frame=Image.new("RGBA",(160,80));draw=ImageDraw.Draw(frame)
  # Keep both feet grounded; only shift the walk a little within this vignette.
  dx=(min(max(f-3,0),10)-5) if mode=="walk" else (min(max(f-4,0),6))
  xs=(8+dx,76-dx if mode=="spar" else 78+dx)
  for j,x in enumerate(xs):
   draw.ellipse((x+24,66,x+55,73),fill=(7,17,20,140))
   direction=(2 if j==0 else 6) if mode=="spar" else 1
   c=seqs[j][f];sprite=sheets[j].crop((c*80,direction*80,c*80+80,direction*80+80))
   assert sprite.getbbox() is not None,(key,j,f)
   frame.alpha_composite(sprite,(x,0))
  strip.alpha_composite(frame,(f*160,0))
 target=OUT/(key+"-actors.webp")
 strip.save(target,"WEBP",lossless=True,method=6)
 assert target.stat().st_size<=95000,target
 return target.stat().st_size
def main():
 parser=argparse.ArgumentParser();parser.add_argument("--masters",type=Path,required=True);args=parser.parse_args()
 rows=[]
 for key,(a,b,mode) in REGIONS.items():
  src=args.masters/(key+".png")
  im=Image.open(src);assert im.width>=1500 and im.height>=850
  row={"id":key,"source_sha256":hashlib.sha256(src.read_bytes()).hexdigest(),"source_size":list(im.size),"actors":[a,b],"activity":mode}
  row["desktop_bytes"]=webp_bounded(im,OUT/(key+".webp"),(960,540),82,145000)
  row["lite_bytes"]=webp_bounded(im,OUT/(key+"-lite.webp"),(640,360),76,60000)
  row["actors_bytes"]=sprite_strip(key,a,b,mode)
  rows.append(row)
  print(key,row["desktop_bytes"],row["lite_bytes"],row["actors_bytes"],flush=True)
 (OUT/"cinematics.json").write_text(json.dumps(rows,indent=2)+"\n",encoding="utf8")
if __name__=="__main__":main()
