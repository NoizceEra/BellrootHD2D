"""Regional patterned color/depth variants of Bellroot's authored rigs.
Reproducible, no external assets; original surface motifs, reused geometry.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import json, shutil, hashlib
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"art/underroot/wardrobe"
VARIANTS=[
("survey-lantern-coat","wayfarer-coat","underroot_landing",("202d32","466b65","d2bd80"),"chevron"),
("rootside-hearth-apron","hearth-apron","underroot_refuge",("382927","a3684b","f2ce96"),"stitch"),
("rootside-archive-robe","archive-robe","underroot_refuge",("272d43","626a94","d5c3a5"),"diamond"),
("lumenwater-trail-mail","rootwarden-mail","underroot_lumenwater",("1b3838","428a86","a7ebd1"),"wave"),
("lebellia-civic-coat","wayfarer-coat","lebellia",("343047","8e5368","f5d68e"),"diamond"),
("cloudgrove-wind-robe","archive-robe","cloudgrove",("263b50","5985a0","e0ece0"),"chevron"),
("rootglass-greaves","guard-greaves","underroot_lumenwater",("243432","55776c","c0e5a8"),"stitch"),
("survey-step-boots","shellguard-boots","underroot_landing",("342b28","986c48","e7bb78"),"stitch"),
]
POSES=("cast","heavy","melee","shoot")
def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def render():
 OUT.mkdir(parents=True,exist_ok=True); records=[]
 for key,base,region,palette,motif in VARIANTS:
  colors=[tuple(bytes.fromhex(x)) for x in palette]
  for pose in POSES:
   src=ROOT/"art/renaissance_wardrobe"/f"{pose}_{base}.png"
   depth=src.with_name(src.stem+"_d.png")
   im=Image.open(src).convert("RGBA"); assert im.size==(1200,640)
   lum=im.convert("L"); alpha=im.getchannel("A")
   luts=[[round(colors[min(1,v//128)][c]*(1-(v%128)/127)+colors[min(1,v//128)+1][c]*((v%128)/127)) for v in range(256)] for c in range(3)]
   recolor=Image.merge("RGBA",(*(lum.point(lut) for lut in luts),alpha))
   # Add a woven motif to interior opaque pixels only; original depth unchanged.
   # Frame-local pattern uses garment bounding box, not world-space coordinates.
   for row in range(8):
    for col in range(15):
     x0,y0=col*80,row*80
     frame=recolor.crop((x0,y0,x0+80,y0+80))
     a=frame.getchannel("A"); bbox=a.getbbox(); assert bbox
     px=frame.load(); ax,ay,bx,by=bbox
     for y in range(ay+2,by-2):
      for x in range(ax+2,bx-2):
       if min(a.getpixel((x+dx,y+dy)) for dx,dy in ((0,0),(-1,0),(1,0),(0,-1),(0,1)))<250:continue
       u,v=x-ax,y-ay
       match=(abs(u%8-4)+abs(v%8-4)==2 if motif=="diamond" else (v%8==5 and u%5<2) if motif=="stitch" else (v%8==(u%8 if u%8<4 else 8-u%8)) if motif=="chevron" else (v%9==int(2+1.5*__import__("math").sin(u*.7))))
       if match:
        r,g,b,aa=px[x,y]
        if max(r,g,b)>55: px[x,y]=(*(round(c*.70+h*.30) for c,h in zip((r,g,b),colors[2])),aa)
     recolor.paste(frame,(x0,y0))
   assert recolor.getchannel("A").tobytes()==alpha.tobytes()
   dest=OUT/f"{pose}_{key}.png"; d=OUT/f"{pose}_{key}_d.png"
   recolor.save(dest,optimize=True); shutil.copyfile(depth,d);assert digest(depth)==digest(d)
   records.append(dict(id=key,region=region,source=base,pose=pose,color=dest.name,depth=d.name,motif=motif,sha256=digest(dest),depth_sha256=digest(d)))
 (OUT/"manifest.json").write_text(json.dumps({"schema":1,"geometry":"reused existing Bellroot rig","records":records},indent=2)+"\n")
 print("WARDROBE_PASS",len(VARIANTS),len(records)*2,"color/depth files",len(records)*120,"paired frame positions")
if __name__=="__main__":render()
