"""Finalize the Blender-derived UNAA atlas and preserve the live sprite contracts.
Run using Pillow with --out set to the render directory and --patch to repo root.
"""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import argparse,json,hashlib,shutil
parser=argparse.ArgumentParser()
parser.add_argument("--out",type=Path,required=True)
parser.add_argument("--patch",type=Path,required=True)
args=parser.parse_args();src=args.out;root=args.patch
raw=Image.open(src/"unaa_hybrid.png").convert("RGBA")
assert raw.size==(800,640)
art=root/"art/underroot/deep";art.mkdir(parents=True,exist_ok=True)
# Quantize visible pixels only, shared palette, no dither. Preserve hard-alpha outline.
rgb=raw.convert("RGB").quantize(colors=128,dither=Image.Dither.NONE).convert("RGB")
rgb=rgb.convert("RGBA");rgb.putalpha(raw.getchannel("A"))
bounds=[];directions=set();unique_walk=[]
for d in range(8):
 row=[]
 for col in range(10):
  f=rgb.crop((col*80,d*80,(col+1)*80,(d+1)*80))
  bbox=f.getbbox();assert bbox and bbox[0]>=1 and bbox[1]>=1 and bbox[2]<=79 and bbox[3]<=79,(d,col,bbox)
  assert set(f.getchannel("A").getdata())<={0,255}
  bounds.append(list(bbox));row.append(hashlib.sha256(f.tobytes()).hexdigest())
 directions.add(row[0]);unique_walk.append(len(set(row[4:])))
assert len(directions)==8
assert min(unique_walk)>=4
rgb.save(art/"unaa_hybrid.png",optimize=True)
def legacy(cols,filename):
 sheet=Image.new("RGBA",(128*len(cols),128))
 for i,col in enumerate(cols):
  frame=rgb.crop((col*80,0,(col+1)*80,80))
  sheet.alpha_composite(frame.resize((128,128),Image.Resampling.NEAREST),(i*128,0))
 sheet.save(art/filename,optimize=True)
legacy(range(4),"unaa.png")
legacy([4,5,6,7,8,9,4,5],"unaa_travel.png")
# Source and review images are not runtime dependencies.
review=root/"docs/reviews/unaa-hybrid";review.mkdir(parents=True,exist_ok=True)
source=root/"tools/render_unaa_hybrid.py";source.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src/"render_unaa_hybrid.py",source)
shutil.copyfile(src/"finish_unaa_hybrid.py",root/"tools/finish_unaa_hybrid.py")
# Art QA card: all eight actual rendered facings, plus full-size idle and stride.
bg=(19,32,37);gold=(230,198,137);cream=(236,225,199)
canvas=Image.new("RGB",(1080,760),bg);draw=ImageDraw.Draw(canvas)
font_path=r"C:\Windows\Fonts\georgiab.ttf"
font=ImageFont.truetype(font_path,40);small=ImageFont.truetype(r"C:\Windows\Fonts\georgia.ttf",20)
draw.text((32,20),"UNAA-XII  /  Hybrid Navigator",font=font,fill=gold)
draw.text((35,78),"Bellroot • true 3D rig, rendered HD2.5D pixel character",font=small,fill=cream)
labels=["S","SE","E","NE","N","NW","W","SW"]
for d in range(8):
 x=35+(d%4)*260;y=130+(d//4)*248
 tile=Image.new("RGBA",(230,208),(29,47,50,255))
 f=rgb.crop((0,d*80,80,(d+1)*80)).resize((200,200),Image.Resampling.NEAREST)
 tile.alpha_composite(f,(15,4))
 canvas.paste(tile.convert("RGB"),(x,y))
 draw.text((x+105,y+213),labels[d],font=small,fill=gold)
draw.text((35,650),"Brass • copper condensers • teal enamel • luminous compass core",font=small,fill=cream)
draw.text((35,686),"8 facings / 4 idle poses / 6 walk poses / no combat animations",font=small,fill=gold)
canvas.save(review/"turnaround.jpg",quality=94,optimize=True)
frames=[]
for c in range(4,10):
 f=rgb.crop((c*80,0,(c+1)*80,80)).resize((320,320),Image.Resampling.NEAREST)
 bgim=Image.new("RGBA",(320,320),bg+(255,));bgim.alpha_composite(f);frames.append(bgim.convert("RGB"))
frames[0].save(review/"stride.gif",save_all=True,append_images=frames[1:],duration=125,loop=0,optimize=True)
manifest={"source":"tools/render_unaa_hybrid.py","renderer":"Bellroot render_heroes Blender scene + toon + pixel outline","cell":80,"directions":8,"idle":4,"walk":6,"unique_walk_per_direction":unique_walk,"bounds":bounds,"runtime_assets":{}}
for f in [art/"unaa_hybrid.png",art/"unaa.png",art/"unaa_travel.png"]:
 manifest["runtime_assets"][f.name]={"size":list(Image.open(f).size),"bytes":f.stat().st_size,"sha256":hashlib.sha256(f.read_bytes()).hexdigest()}
(review/"manifest.json").write_text(json.dumps(manifest,indent=2)+"\n",encoding="utf8")
print("UNAA_FINISH_PASS",len(bounds),"bounded frames;",len(directions),"directions;",unique_walk,manifest["runtime_assets"],flush=True)
